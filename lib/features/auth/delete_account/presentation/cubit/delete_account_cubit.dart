import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../core/errors/app_exception.dart';
import '../../../../../core/errors/app_failure.dart';
import '../../domain/entities/account_deletion_entities.dart';
import '../../domain/repositories/account_deletion_repository.dart';
import 'delete_account_state.dart';

/// Coordinates the authenticated account deletion flow, requiring an explicit
/// keep-or-erase choice when this phone holds the account's ledger and
/// recovering interrupted requests across lost responses or restarts.
class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  DeleteAccountCubit({
    required AccountDeletionRepository repository,
    FutureOr<void> Function(AccountDeletionCompleted completed)? onDeleted,
    FutureOr<void> Function()? onPendingChanged,
  }) : this._(repository, onDeleted, onPendingChanged);

  DeleteAccountCubit._(
    this._repository,
    this._onDeleted,
    this._onPendingChanged,
  ) : super(const DeleteAccountState());

  final AccountDeletionRepository _repository;
  final FutureOr<void> Function(AccountDeletionCompleted completed)? _onDeleted;
  final FutureOr<void> Function()? _onPendingChanged;

  Future<void> load() async {
    if (isClosed) return;
    emit(
      state.copyWith(
        phase: DeleteAccountPhase.loading,
        error: DeleteAccountError.none,
        retryReason: () => null,
      ),
    );
    final result = await _repository.inspectDeletionContext();
    if (isClosed) return;

    await result.fold(
      (failure) async {
        emit(
          state.copyWith(
            phase: DeleteAccountPhase.error,
            error: _mapFailure(failure.errorCode),
          ),
        );
      },
      (deletionContext) async {
        final pending = deletionContext.pendingDeletion;
        if (pending != null) {
          emit(
            state.copyWith(
              phase: DeleteAccountPhase.pendingRecovery,
              context: () => deletionContext,
              selectedChoice: () => pending.localChoice,
              error: DeleteAccountError.none,
            ),
          );
          if (pending.isServerConfirmed) {
            await retryPending();
          }
          return;
        }
        if (!deletionContext.isConfigured) {
          emit(
            state.copyWith(
              phase: DeleteAccountPhase.unavailable,
              context: () => deletionContext,
              selectedChoice: () => null,
              error: DeleteAccountError.unconfigured,
            ),
          );
          return;
        }
        if (deletionContext.user == null) {
          emit(
            state.copyWith(
              phase: DeleteAccountPhase.unavailable,
              context: () => deletionContext,
              selectedChoice: () => null,
              error: DeleteAccountError.auth,
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            phase: DeleteAccountPhase.ready,
            context: () => deletionContext,
            // Neither keep nor erase is preselected.
            selectedChoice: () => null,
            error: DeleteAccountError.none,
          ),
        );
      },
    );
  }

  void selectLocalChoice(AccountDeletionLocalChoice choice) {
    if (isClosed || state.phase != DeleteAccountPhase.ready || state.isBusy) {
      return;
    }
    if (choice == AccountDeletionLocalChoice.none) return;
    emit(
      state.copyWith(
        selectedChoice: () => choice,
        error: DeleteAccountError.none,
      ),
    );
  }

  Future<void> submitDeletion({required String password}) async {
    if (isClosed || !state.canSubmit(password)) return;

    final effectiveChoice = state.requiresLocalChoice
        ? state.selectedChoice!
        : AccountDeletionLocalChoice.none;

    emit(
      state.copyWith(
        phase: DeleteAccountPhase.submitting,
        error: DeleteAccountError.none,
        retryReason: () => null,
      ),
    );

    final result = await _repository.deleteAccount(
      password: password,
      localChoice: effectiveChoice,
    );
    if (isClosed) return;

    await _handleDeletionResult(
      result,
      fallbackPhase: DeleteAccountPhase.ready,
    );
  }

  Future<void> retryPending({String? password}) async {
    if (isClosed || state.isBusy) return;
    if (state.phase != DeleteAccountPhase.pendingRecovery) return;

    emit(
      state.copyWith(
        phase: DeleteAccountPhase.submitting,
        error: DeleteAccountError.none,
      ),
    );

    final result = await _repository.retryPendingDeletion(password: password);
    if (isClosed) return;

    await _handleDeletionResult(
      result,
      fallbackPhase: DeleteAccountPhase.pendingRecovery,
    );
  }

  Future<void> cancelPending() async {
    if (isClosed || state.isBusy) return;
    if (state.phase != DeleteAccountPhase.pendingRecovery) return;

    emit(
      state.copyWith(isCancellingPending: true, error: DeleteAccountError.none),
    );

    final result = await _repository.cancelPendingDeletion();
    if (isClosed) return;

    await result.fold(
      (failure) async {
        emit(
          state.copyWith(
            isCancellingPending: false,
            error: _mapFailure(failure.errorCode),
          ),
        );
      },
      (completed) async {
        if (completed != null) {
          await _completeDeletion(completed);
          return;
        }
        await _notifyPendingChangedSafely();
        if (isClosed) return;
        emit(state.copyWith(isCancellingPending: false));
        await load();
      },
    );
  }

  Future<void> _handleDeletionResult(
    Either<AppFailure, AccountDeletionResult> result, {
    required DeleteAccountPhase fallbackPhase,
  }) async {
    await result.fold(
      (failure) async {
        await _notifyPendingChangedSafely();
        if (isClosed) return;
        emit(
          state.copyWith(
            phase: fallbackPhase,
            error: _mapFailure(failure.errorCode),
          ),
        );
      },
      (AccountDeletionResult outcome) async {
        switch (outcome) {
          case AccountDeletionCompleted():
            await _completeDeletion(outcome);
          case AccountDeletionInvalidPassword():
            await _notifyPendingChangedSafely();
            if (isClosed) return;
            emit(
              state.copyWith(
                phase: fallbackPhase,
                error: DeleteAccountError.invalidPassword,
              ),
            );
          case AccountDeletionBlockedBusy():
            emit(
              state.copyWith(
                phase: fallbackPhase,
                error: DeleteAccountError.busy,
              ),
            );
          case AccountDeletionRequiresRetry(
            :final pendingDeletion,
            :final reason,
          ):
            await _notifyPendingChangedSafely();
            if (isClosed) return;
            final currentContext = state.context;
            emit(
              state.copyWith(
                phase: DeleteAccountPhase.pendingRecovery,
                context: () => currentContext == null
                    ? null
                    : AccountDeletionContext(
                        isConfigured: currentContext.isConfigured,
                        user: currentContext.user,
                        holdsAccountLedger: currentContext.holdsAccountLedger,
                        hasLocalLedgerData: currentContext.hasLocalLedgerData,
                        customerCount: currentContext.customerCount,
                        transactionCount: currentContext.transactionCount,
                        pendingChangesCount: currentContext.pendingChangesCount,
                        hasAppLockEnabled: currentContext.hasAppLockEnabled,
                        pendingDeletion: pendingDeletion,
                      ),
                selectedChoice: () => pendingDeletion.localChoice,
                retryReason: () => reason,
                error: switch (reason) {
                  AccountDeletionRetryReason.invalidPassword =>
                    DeleteAccountError.invalidPassword,
                  AccountDeletionRetryReason.sessionExpired =>
                    DeleteAccountError.auth,
                  AccountDeletionRetryReason.confirmationExpired =>
                    DeleteAccountError.confirmationExpired,
                  AccountDeletionRetryReason.unconfirmedNetworkOrServer =>
                    DeleteAccountError.network,
                },
              ),
            );
        }
      },
    );
  }

  Future<void> _completeDeletion(AccountDeletionCompleted completed) async {
    try {
      await _onDeleted?.call(completed);
    } catch (_) {
      // Best-effort session/backup refresh after deletion already finalized.
    }
    if (isClosed) return;
    emit(
      state.copyWith(
        phase: DeleteAccountPhase.completed,
        completed: () => completed,
        isCancellingPending: false,
        error: DeleteAccountError.none,
        retryReason: () => null,
      ),
    );
  }

  Future<void> _notifyPendingChangedSafely() async {
    try {
      await _onPendingChanged?.call();
    } catch (_) {
      // Best-effort pending status refresh.
    }
  }

  static DeleteAccountError _mapFailure(AppErrorCode code) => switch (code) {
    AppErrorCode.network => DeleteAccountError.network,
    AppErrorCode.auth => DeleteAccountError.auth,
    _ => DeleteAccountError.generic,
  };
}
