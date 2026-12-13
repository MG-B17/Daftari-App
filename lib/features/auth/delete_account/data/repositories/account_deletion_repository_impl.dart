import 'dart:async';
import 'dart:math';

import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uuid/uuid.dart';

import '../../../../../core/database/app_database.dart';
import '../../../../../core/errors/app_exception.dart';
import '../../../../../core/errors/app_failure.dart';
import '../../../../../core/errors/error_handler.dart';
import '../../../../../core/services/connectivity/connectivity_service.dart';
import '../../../../../core/services/date/date_service.dart';
import '../../../../../core/services/ledger_name/ledger_name_service.dart';
import '../../../../backup/data/services/backup_device_storage.dart';
import '../../../../backup/domain/repositories/backup_run_lock.dart';
import '../../../../backup/domain/repositories/backup_scheduler.dart';
import '../../../../restore/data/services/restore_transfer_storage.dart';
import '../../../session/data/services/ledger_owner_storage.dart';
import '../../../session/data/services/supabase_auth_service.dart';
import '../../domain/entities/account_deletion_entities.dart';
import '../../domain/repositories/account_deletion_repository.dart';
import '../services/pending_account_deletion_storage.dart';
import '../services/supabase_account_deletion_service.dart';

/// Coordinates authenticated cloud account deletion, explicit keep-or-erase
/// local ledger finalization, ownership re-verification, backup/restore mutual
/// exclusion, and crash / lost-response recovery.
class AccountDeletionRepositoryImpl implements AccountDeletionRepository {
  AccountDeletionRepositoryImpl({
    required this._cloudService,
    required this._pendingStorage,
    required this._authService,
    required this._ownerStorage,
    required this._deviceStorage,
    required this._backupDao,
    required this._restoreTransferStorage,
    required this._runLock,
    required this._scheduler,
    required this._connectivityService,
    required this._dateService,
    required this._errorHandler,
    this._isAppLockEnabled,
    this._ledgerNameService,
    this._notifyExternalStateChanged,
    String Function()? generateRequestId,
    String Function()? generateConfirmationToken,
    this.beforeCloudRequestHook,
    this.afterServerConfirmedBeforeLocalCleanupHook,
    this.afterSqlCleanupBeforeSecureStorageHook,
  }) : _generateRequestId = generateRequestId ?? _defaultRequestId,
       _generateConfirmationToken =
           generateConfirmationToken ?? _defaultConfirmationToken {
    _ownerStorage.bindDurableOwnerCallbacks(
      readDurableOwnerId: _backupDao.readDurableOwnerId,
      claimDurableOwnerId: _backupDao.claimOrReadDurableOwnerId,
      clearDurableOwnerId: _backupDao.clearDurableOwnerIdIfMatches,
    );
  }

  static const _uuid = Uuid();
  static String _defaultRequestId() => _uuid.v4();

  static String _defaultConfirmationToken() {
    final random = Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < 32; i++) {
      buffer.write(random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  final AccountDeletionCloudService _cloudService;
  final PendingAccountDeletionStorage _pendingStorage;
  final AuthService _authService;
  final LedgerOwnerStorage _ownerStorage;
  final BackupDeviceStorage _deviceStorage;
  final BackupDao _backupDao;
  final RestoreTransferStorage _restoreTransferStorage;
  final BackupRunLock _runLock;
  final BackupScheduler _scheduler;
  final ConnectivityService _connectivityService;
  final DateService _dateService;
  final ErrorHandler _errorHandler;
  final Future<bool> Function()? _isAppLockEnabled;
  final LedgerNameService? _ledgerNameService;
  final Future<void> Function()? _notifyExternalStateChanged;
  final String Function() _generateRequestId;
  final String Function() _generateConfirmationToken;

  /// Deterministic test hooks for simulating network drops or crashes at
  /// specific stages of account deletion.
  Future<void> Function(PendingAccountDeletion pending)? beforeCloudRequestHook;
  Future<void> Function(PendingAccountDeletion pending)?
  afterServerConfirmedBeforeLocalCleanupHook;
  Future<void> Function(PendingAccountDeletion pending)?
  afterSqlCleanupBeforeSecureStorageHook;

  Future<void> _operationQueue = Future<void>.value();

  Future<T> _serialize<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _operationQueue = _operationQueue.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  @override
  Future<Either<AppFailure, PendingAccountDeletion?>>
  readPendingDeletion() async {
    try {
      return Right(await _pendingStorage.readPendingDeletion());
    } catch (error) {
      return Left(await _errorHandler.handle(error));
    }
  }

  @override
  Future<Either<AppFailure, AccountDeletionContext>>
  inspectDeletionContext() async {
    try {
      final user = await _authService.getCurrentUser();
      final ownerId = await _ownerStorage.readOwnerId();
      final counts = await _backupDao.readRestoreLedgerCounts();
      final pending = await _pendingStorage.readPendingDeletion();
      final hasAppLock =
          await (_isAppLockEnabled?.call() ?? Future.value(false));

      final matchingPending =
          pending != null && (user == null || pending.userId == user.id)
          ? pending
          : null;
      final holdsAccountLedger = user != null && ownerId == user.id;

      return Right(
        AccountDeletionContext(
          isConfigured: _authService.isConfigured && _cloudService.isConfigured,
          user: user,
          holdsAccountLedger: holdsAccountLedger,
          hasLocalLedgerData: counts.isPopulated,
          customerCount: counts.customerCount,
          transactionCount: counts.transactionCount,
          pendingChangesCount: counts.pendingChangesCount,
          hasAppLockEnabled: hasAppLock,
          pendingDeletion: matchingPending,
        ),
      );
    } catch (error) {
      return Left(await _errorHandler.handle(error));
    }
  }

  @override
  Future<Either<AppFailure, AccountDeletionResult>> deleteAccount({
    required String password,
    required AccountDeletionLocalChoice localChoice,
  }) => _serialize(
    () => _runWithExclusiveLock(
      () => _deleteAccountLocked(password: password, localChoice: localChoice),
    ),
  );

  @override
  Future<Either<AppFailure, AccountDeletionResult>> retryPendingDeletion({
    String? password,
  }) => _serialize(
    () => _runWithExclusiveLock(
      () => _retryPendingDeletionLocked(password: password),
    ),
  );

  @override
  Future<Either<AppFailure, AccountDeletionCompleted?>>
  cancelPendingDeletion() => _serialize(
    () => _runWithExclusiveLockNullable(_cancelPendingDeletionLocked),
  );

  @override
  Future<Either<AppFailure, AccountDeletionCompleted?>>
  recoverConfirmedPendingDeletionOnStartup() => _serialize(() async {
    final pending = await _pendingStorage.readPendingDeletion();
    if (pending == null || !pending.isServerConfirmed) {
      return const Right(null);
    }
    return _runWithExclusiveLockNullable(() async {
      final latest = await _pendingStorage.readPendingDeletion();
      if (latest == null || !latest.isServerConfirmed) {
        return const Right(null);
      }
      final completed = await _finalizeLocalCleanup(latest);
      return Right(completed);
    });
  });

  Future<Either<AppFailure, AccountDeletionResult>> _runWithExclusiveLock(
    Future<Either<AppFailure, AccountDeletionResult>> Function() action,
  ) async {
    BackupRunLease? lease;
    for (var attempt = 0; attempt < 20; attempt++) {
      lease = await _runLock.tryAcquire();
      if (lease != null) break;
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }
    if (lease == null) {
      return const Right(AccountDeletionBlockedBusy());
    }
    try {
      return await action();
    } catch (error) {
      return Left(await _errorHandler.handle(error));
    } finally {
      await lease.release();
    }
  }

  Future<Either<AppFailure, AccountDeletionCompleted?>>
  _runWithExclusiveLockNullable(
    Future<Either<AppFailure, AccountDeletionCompleted?>> Function() action,
  ) async {
    BackupRunLease? lease;
    for (var attempt = 0; attempt < 20; attempt++) {
      lease = await _runLock.tryAcquire();
      if (lease != null) break;
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }
    if (lease == null) {
      return const Left(AppFailure(AppErrorCode.unexpected));
    }
    try {
      return await action();
    } catch (error) {
      return Left(await _errorHandler.handle(error));
    } finally {
      await lease.release();
    }
  }

  Future<Either<AppFailure, AccountDeletionResult>> _deleteAccountLocked({
    required String password,
    required AccountDeletionLocalChoice localChoice,
  }) async {
    if (!_authService.isConfigured || !_cloudService.isConfigured) {
      return const Left(AppFailure(AppErrorCode.auth));
    }
    if (password.isEmpty) {
      return const Left(AppFailure(AppErrorCode.validation));
    }

    final user = await _authService.getCurrentUser();
    if (user == null || user.id.trim().isEmpty || user.email.trim().isEmpty) {
      return const Left(AppFailure(AppErrorCode.auth));
    }

    // If a deletion request for this account was already recorded earlier,
    // honor the previously recorded local choice and recover it.
    final existingPending = await _pendingStorage.readPendingDeletion();
    if (existingPending != null && existingPending.userId == user.id) {
      return _retryPendingDeletionLocked(password: password);
    }

    final ownerId = await _ownerStorage.readOwnerId();
    final holdsAccountLedger = ownerId == user.id;

    final AccountDeletionLocalChoice effectiveChoice;
    if (holdsAccountLedger) {
      if (localChoice == AccountDeletionLocalChoice.none) {
        return const Left(AppFailure(AppErrorCode.validation));
      }
      effectiveChoice = localChoice;
    } else {
      effectiveChoice = AccountDeletionLocalChoice.none;
    }

    if (!await _connectivityService.isConnected) {
      return const Left(AppFailure(AppErrorCode.network));
    }

    // Re-authenticate with the entered password before recording pending state
    // so wrong passwords fail fast and the caller JWT is fresh.
    final reauthOutcome = await _reauthenticate(
      expectedUserId: user.id,
      email: user.email,
      password: password,
    );
    switch (reauthOutcome) {
      case _ReauthValid():
        break;
      case _ReauthInvalidPassword():
        return const Right(AccountDeletionInvalidPassword());
      case _ReauthNetworkError():
        return const Left(AppFailure(AppErrorCode.network));
      case _ReauthAuthError():
        return const Left(AppFailure(AppErrorCode.auth));
    }

    final knownDeviceId = await _deviceStorage.readDeviceId();
    final pending = PendingAccountDeletion(
      requestId: _generateRequestId(),
      confirmationToken: _generateConfirmationToken(),
      userId: user.id,
      email: user.email,
      localChoice: effectiveChoice,
      stage: PendingAccountDeletionStage.requestDispatched,
      recordedAt: _dateService.now().toUtc(),
      knownDeviceId: knownDeviceId,
    );

    // Record the user's explicit local choice durably BEFORE contacting the
    // server so a lost response or restart completes the recorded choice.
    await _pendingStorage.writePendingDeletion(pending);
    await _notifyExternalStateChanged?.call();

    return _dispatchCloudDeletion(
      pending,
      password: password,
      clearPendingOnInvalidPassword: true,
    );
  }

  Future<Either<AppFailure, AccountDeletionResult>>
  _retryPendingDeletionLocked({String? password}) async {
    final pending = await _pendingStorage.readPendingDeletion();
    if (pending == null) {
      return const Left(AppFailure(AppErrorCode.validation));
    }

    if (pending.isServerConfirmed) {
      final completed = await _finalizeLocalCleanup(pending);
      return Right(completed);
    }

    if (!_cloudService.isConfigured) {
      return const Left(AppFailure(AppErrorCode.auth));
    }

    if (!await _connectivityService.isConnected) {
      return Right(
        AccountDeletionRequiresRetry(
          pendingDeletion: pending,
          reason: AccountDeletionRetryReason.unconfirmedNetworkOrServer,
        ),
      );
    }

    // Reconcile server confirmation first so a lost response after server
    // deletion completes the previously selected local choice without requiring
    // password verification again.
    final CloudAccountDeletionStatus status;
    try {
      status = await _cloudService.checkDeletionStatus(
        requestId: pending.requestId,
        confirmationToken: pending.confirmationToken,
      );
    } on AuthException catch (error) {
      return Left(await _errorHandler.handle(error));
    } catch (_) {
      return Right(
        AccountDeletionRequiresRetry(
          pendingDeletion: pending,
          reason: AccountDeletionRetryReason.unconfirmedNetworkOrServer,
        ),
      );
    }

    if (status == CloudAccountDeletionStatus.deleted) {
      final confirmed = pending.copyWith(
        stage: PendingAccountDeletionStage.serverDeleted,
      );
      await _pendingStorage.writePendingDeletion(confirmed);
      if (afterServerConfirmedBeforeLocalCleanupHook case final hook?) {
        await hook(confirmed);
      }
      final completed = await _finalizeLocalCleanup(confirmed);
      return Right(completed);
    }

    // Expired recovery receipts (>24h) are treated as non-existent on every
    // server read, so once the window has elapsed we must fail safely without
    // modifying local data or assuming the account was never deleted.
    if (pending.isRecoveryWindowExpired(_dateService.now().toUtc())) {
      return Right(
        AccountDeletionRequiresRetry(
          pendingDeletion: pending,
          reason: AccountDeletionRetryReason.confirmationExpired,
        ),
      );
    }

    // Server confirmed the account is NOT deleted yet. Require password to
    // re-authenticate and retry deletion with the same recorded request_id and
    // local choice.
    final trimmedPassword = password ?? '';
    if (trimmedPassword.isEmpty) {
      return Right(
        AccountDeletionRequiresRetry(
          pendingDeletion: pending,
          reason: AccountDeletionRetryReason.invalidPassword,
        ),
      );
    }

    final reauthOutcome = await _reauthenticate(
      expectedUserId: pending.userId,
      email: pending.email,
      password: trimmedPassword,
    );
    switch (reauthOutcome) {
      case _ReauthValid():
        break;
      case _ReauthInvalidPassword():
        return Right(
          AccountDeletionRequiresRetry(
            pendingDeletion: pending,
            reason: AccountDeletionRetryReason.invalidPassword,
          ),
        );
      case _ReauthNetworkError():
        return Right(
          AccountDeletionRequiresRetry(
            pendingDeletion: pending,
            reason: AccountDeletionRetryReason.unconfirmedNetworkOrServer,
          ),
        );
      case _ReauthAuthError():
        return Right(
          AccountDeletionRequiresRetry(
            pendingDeletion: pending,
            reason: AccountDeletionRetryReason.sessionExpired,
          ),
        );
    }

    return _dispatchCloudDeletion(
      pending,
      password: trimmedPassword,
      clearPendingOnInvalidPassword: false,
    );
  }

  Future<Either<AppFailure, AccountDeletionCompleted?>>
  _cancelPendingDeletionLocked() async {
    final pending = await _pendingStorage.readPendingDeletion();
    if (pending == null) {
      return const Right(null);
    }

    if (pending.isServerConfirmed) {
      final completed = await _finalizeLocalCleanup(pending);
      return Right(completed);
    }

    if (!await _connectivityService.isConnected) {
      return const Left(AppFailure(AppErrorCode.network));
    }

    final CloudAccountDeletionStatus status;
    try {
      status = await _cloudService.checkDeletionStatus(
        requestId: pending.requestId,
        confirmationToken: pending.confirmationToken,
      );
    } catch (error) {
      return Left(await _errorHandler.handle(error));
    }

    if (status == CloudAccountDeletionStatus.deleted) {
      final confirmed = pending.copyWith(
        stage: PendingAccountDeletionStage.serverDeleted,
      );
      await _pendingStorage.writePendingDeletion(confirmed);
      if (afterServerConfirmedBeforeLocalCleanupHook case final hook?) {
        await hook(confirmed);
      }
      final completed = await _finalizeLocalCleanup(confirmed);
      return Right(completed);
    }

    await _pendingStorage.clearPendingDeletion(requestId: pending.requestId);
    await _notifyExternalStateChanged?.call();
    return const Right(null);
  }

  Future<Either<AppFailure, AccountDeletionResult>> _dispatchCloudDeletion(
    PendingAccountDeletion pending, {
    required String password,
    required bool clearPendingOnInvalidPassword,
  }) async {
    if (beforeCloudRequestHook case final hook?) {
      await hook(pending);
    }

    final CloudAccountDeletionOutcome outcome;
    try {
      outcome = await _cloudService.requestDeletion(
        password: password,
        requestId: pending.requestId,
        confirmationToken: pending.confirmationToken,
      );
    } on AuthException catch (error) {
      return Left(await _errorHandler.handle(error));
    } catch (_) {
      // Unconfirmed server result: preserve local ledger, session, and
      // recorded choice so retry can safely reconcile.
      return Right(
        AccountDeletionRequiresRetry(
          pendingDeletion: pending,
          reason: AccountDeletionRetryReason.unconfirmedNetworkOrServer,
        ),
      );
    }

    switch (outcome) {
      case CloudAccountDeleted():
        final confirmed = pending.copyWith(
          stage: PendingAccountDeletionStage.serverDeleted,
        );
        await _pendingStorage.writePendingDeletion(confirmed);
        if (afterServerConfirmedBeforeLocalCleanupHook case final hook?) {
          await hook(confirmed);
        }
        final completed = await _finalizeLocalCleanup(confirmed);
        return Right(completed);

      case CloudAccountDeletionInvalidPassword():
        if (clearPendingOnInvalidPassword) {
          await _pendingStorage.clearPendingDeletion(
            requestId: pending.requestId,
          );
          await _notifyExternalStateChanged?.call();
          return const Right(AccountDeletionInvalidPassword());
        }
        return Right(
          AccountDeletionRequiresRetry(
            pendingDeletion: pending,
            reason: AccountDeletionRetryReason.invalidPassword,
          ),
        );

      case CloudAccountDeletionUnauthorized():
        return Right(
          AccountDeletionRequiresRetry(
            pendingDeletion: pending,
            reason: AccountDeletionRetryReason.sessionExpired,
          ),
        );
    }
  }

  Future<AccountDeletionCompleted> _finalizeLocalCleanup(
    PendingAccountDeletion confirmedPending,
  ) async {
    final deletedUserId = confirmedPending.userId;

    // 1. Invalidate the deleted account's local session first via AuthService
    //    (which coordinates through SessionCommitGate across isolates so any
    //    in-flight backup commit settles and future stale commits are blocked).
    try {
      await _authService.signOut(expectedUserId: deletedUserId);
    } catch (_) {
      // Best-effort session clear; proceed with confirmed deletion cleanup.
    }

    final knownDeviceId =
        confirmedPending.knownDeviceId ?? await _deviceStorage.readDeviceId();
    final secureOwnerId = await _ownerStorage.readOwnerId();

    // 2. Finalize SQLite state inside a single transaction, re-checking
    //    ownership right before cleanup so a guest or different owner's ledger
    //    is never modified.
    final eraseLocalLedger =
        confirmedPending.localChoice ==
        AccountDeletionLocalChoice.eraseLocalLedger;
    final sqlOwned = await _backupDao.finalizeDeletedAccountLocalState(
      deletedUserId: deletedUserId,
      eraseLocalLedger: eraseLocalLedger,
      verifyOwnsLedger: (durableOwnerId) async {
        if (confirmedPending.localLedgerFinalized) return false;
        if (confirmedPending.localChoice == AccountDeletionLocalChoice.none) {
          return false;
        }
        if (durableOwnerId != null && durableOwnerId != deletedUserId) {
          return false;
        }
        if (secureOwnerId != null && secureOwnerId != deletedUserId) {
          return false;
        }
        return durableOwnerId == deletedUserId ||
            secureOwnerId == deletedUserId;
      },
    );

    final afterSqlPending = confirmedPending.copyWith(
      localLedgerFinalized: true,
      knownDeviceId: knownDeviceId,
    );
    await _pendingStorage.writePendingDeletion(afterSqlPending);

    if (afterSqlCleanupBeforeSecureStorageHook case final hook?) {
      await hook(afterSqlPending);
    }

    // 3. Clear device backup credentials, owner binding in secure storage, and
    //    scheduled backup work only if the deleted account owned this ledger.
    final ownedByDeletedAccount =
        sqlOwned ||
        (confirmedPending.localChoice != AccountDeletionLocalChoice.none &&
            secureOwnerId == deletedUserId);
    if (ownedByDeletedAccount) {
      await _deviceStorage.clearIdentity(knownDeviceId: knownDeviceId);
      await _ownerStorage.clearOwnerIdIfMatches(deletedUserId);
      try {
        await _scheduler.cancelScheduledBackup();
      } catch (_) {
        // Best-effort WorkManager cancellation.
      }
    }

    // 4. Clear any staged restore transfer belonging to the deleted account.
    await _restoreTransferStorage.clearPendingTransferForOwner(deletedUserId);

    // 5. Clear cached ledger name if active for the deleted account.
    if (_ledgerNameService?.activeAccountId == deletedUserId) {
      await _ledgerNameService?.syncSession(
        status: LedgerNameSessionStatus.cleared,
      );
    }

    // 6. Remove the pending deletion marker and notify backup observers.
    await _pendingStorage.clearPendingDeletion(
      requestId: confirmedPending.requestId,
    );
    await _notifyExternalStateChanged?.call();

    return AccountDeletionCompleted(
      localChoice: confirmedPending.localChoice,
      ledgerCleared:
          (sqlOwned || confirmedPending.localLedgerFinalized) &&
          eraseLocalLedger &&
          confirmedPending.localChoice ==
              AccountDeletionLocalChoice.eraseLocalLedger,
    );
  }

  Future<_ReauthOutcome> _reauthenticate({
    required String expectedUserId,
    required String email,
    required String password,
  }) async {
    try {
      final user = await _authService.signInWithPassword(
        email: email,
        password: password,
      );
      if (user.id != expectedUserId) {
        return const _ReauthAuthError();
      }
      return const _ReauthValid();
    } on sb.AuthRetryableFetchException {
      return const _ReauthNetworkError();
    } on sb.AuthException catch (error) {
      final code = error.code?.toLowerCase();
      if (code == 'invalid_credentials' ||
          error.statusCode == '400' ||
          error.statusCode == '401') {
        return const _ReauthInvalidPassword();
      }
      return const _ReauthAuthError();
    } on NetworkException {
      return const _ReauthNetworkError();
    } on AuthException {
      return const _ReauthInvalidPassword();
    } catch (_) {
      return const _ReauthNetworkError();
    }
  }
}

sealed class _ReauthOutcome {
  const _ReauthOutcome();
}

final class _ReauthValid extends _ReauthOutcome {
  const _ReauthValid();
}

final class _ReauthInvalidPassword extends _ReauthOutcome {
  const _ReauthInvalidPassword();
}

final class _ReauthNetworkError extends _ReauthOutcome {
  const _ReauthNetworkError();
}

final class _ReauthAuthError extends _ReauthOutcome {
  const _ReauthAuthError();
}
