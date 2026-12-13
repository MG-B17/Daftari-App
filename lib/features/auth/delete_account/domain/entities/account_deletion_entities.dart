import 'package:equatable/equatable.dart';

import '../../../session/domain/entities/auth_user.dart';

/// User's explicit choice for what happens to this phone's local ledger once
/// cloud account deletion is confirmed on the server.
enum AccountDeletionLocalChoice {
  /// Preserve all local customers, balances, credits, payments, audit history,
  /// and unsynced entries for offline use while clearing cloud bindings.
  keepOfflineCopy,

  /// Permanently erase this phone's matching local ledger rows and cloud
  /// bindings after server deletion is confirmed.
  eraseLocalLedger,

  /// This phone does not hold the deleted account's ledger (guest or different
  /// account's ledger), so local ledger data stays untouched.
  none,
}

/// Durable progress stage of a persisted account deletion request.
enum PendingAccountDeletionStage {
  /// Choice recorded before dispatching to the Edge Function; server outcome is
  /// not yet confirmed. Local ledger must stay untouched until confirmed.
  requestDispatched,

  /// Server deletion has been confirmed; local cleanup (keep or erase + clear
  /// bindings/session) must complete and can recover offline after restart.
  serverDeleted,
}

/// Durable account deletion record persisted in secure storage before
/// contacting the server so lost responses or restarts can complete the
/// previously selected local choice safely.
final class PendingAccountDeletion extends Equatable {
  const PendingAccountDeletion({
    required this.requestId,
    required this.confirmationToken,
    required this.userId,
    required this.email,
    required this.localChoice,
    required this.stage,
    required this.recordedAt,
    this.localLedgerFinalized = false,
    this.knownDeviceId,
  });

  final String requestId;
  final String confirmationToken;
  final String userId;
  final String email;
  final AccountDeletionLocalChoice localChoice;
  final PendingAccountDeletionStage stage;
  final DateTime recordedAt;
  final bool localLedgerFinalized;
  final String? knownDeviceId;

  static const Duration recoveryWindow = Duration(hours: 24);

  bool get isServerConfirmed =>
      stage == PendingAccountDeletionStage.serverDeleted;

  bool isRecoveryWindowExpired(DateTime nowUtc) =>
      !nowUtc.toUtc().isBefore(recordedAt.toUtc().add(recoveryWindow));

  PendingAccountDeletion copyWith({
    PendingAccountDeletionStage? stage,
    bool? localLedgerFinalized,
    String? knownDeviceId,
  }) => PendingAccountDeletion(
    requestId: requestId,
    confirmationToken: confirmationToken,
    userId: userId,
    email: email,
    localChoice: localChoice,
    stage: stage ?? this.stage,
    recordedAt: recordedAt,
    localLedgerFinalized: localLedgerFinalized ?? this.localLedgerFinalized,
    knownDeviceId: knownDeviceId ?? this.knownDeviceId,
  );

  @override
  bool get stringify => false;

  @override
  String toString() =>
      'PendingAccountDeletion(requestId: $requestId, userId: $userId, '
      'localChoice: $localChoice, stage: $stage, '
      'localLedgerFinalized: $localLedgerFinalized)';

  @override
  List<Object?> get props => [
    requestId,
    confirmationToken,
    userId,
    email,
    localChoice,
    stage,
    recordedAt,
    localLedgerFinalized,
    knownDeviceId,
  ];
}

/// Snapshot inspected before showing the Delete Account flow so the screen can
/// require an explicit keep-or-erase choice when this phone holds the account's
/// ledger, or recover an interrupted deletion.
final class AccountDeletionContext extends Equatable {
  const AccountDeletionContext({
    required this.isConfigured,
    required this.user,
    required this.holdsAccountLedger,
    required this.hasLocalLedgerData,
    required this.customerCount,
    required this.transactionCount,
    required this.pendingChangesCount,
    required this.hasAppLockEnabled,
    this.pendingDeletion,
  });

  final bool isConfigured;
  final AuthUser? user;
  final bool holdsAccountLedger;
  final bool hasLocalLedgerData;
  final int customerCount;
  final int transactionCount;
  final int pendingChangesCount;
  final bool hasAppLockEnabled;
  final PendingAccountDeletion? pendingDeletion;

  bool get hasPendingDeletion => pendingDeletion != null;

  @override
  List<Object?> get props => [
    isConfigured,
    user,
    holdsAccountLedger,
    hasLocalLedgerData,
    customerCount,
    transactionCount,
    pendingChangesCount,
    hasAppLockEnabled,
    pendingDeletion,
  ];
}

/// Reason a dispatched account deletion could not be finalized yet.
enum AccountDeletionRetryReason {
  /// Network or server error left the server outcome unconfirmed; local data
  /// remains untouched until retrying confirms or completes server deletion.
  unconfirmedNetworkOrServer,

  /// Password verification failed before deletion on the server.
  invalidPassword,

  /// Session could not be verified on the server (e.g. expired session before
  /// deletion happened).
  sessionExpired,

  /// The 24-hour server confirmation window elapsed before deletion could be
  /// confirmed, so local data remains untouched and retrying cannot confirm it.
  confirmationExpired,
}

/// Result of executing or retrying an account deletion flow.
sealed class AccountDeletionResult extends Equatable {
  const AccountDeletionResult();
}

final class AccountDeletionCompleted extends AccountDeletionResult {
  const AccountDeletionCompleted({
    required this.localChoice,
    required this.ledgerCleared,
  });

  final AccountDeletionLocalChoice localChoice;
  final bool ledgerCleared;

  @override
  List<Object?> get props => [localChoice, ledgerCleared];
}

final class AccountDeletionRequiresRetry extends AccountDeletionResult {
  const AccountDeletionRequiresRetry({
    required this.pendingDeletion,
    required this.reason,
  });

  final PendingAccountDeletion pendingDeletion;
  final AccountDeletionRetryReason reason;

  @override
  List<Object?> get props => [pendingDeletion, reason];
}

final class AccountDeletionBlockedBusy extends AccountDeletionResult {
  const AccountDeletionBlockedBusy();

  @override
  List<Object?> get props => const [];
}

final class AccountDeletionInvalidPassword extends AccountDeletionResult {
  const AccountDeletionInvalidPassword();

  @override
  List<Object?> get props => const [];
}
