import 'package:equatable/equatable.dart';

import '../../domain/entities/account_deletion_entities.dart';

enum DeleteAccountPhase {
  loading,
  ready,
  pendingRecovery,
  submitting,
  completed,
  unavailable,
  error,
}

enum DeleteAccountError {
  none,
  invalidPassword,
  busy,
  network,
  auth,
  confirmationExpired,
  unconfigured,
  generic,
}

final class DeleteAccountState extends Equatable {
  const DeleteAccountState({
    this.phase = DeleteAccountPhase.loading,
    this.context,
    this.selectedChoice,
    this.retryReason,
    this.completed,
    this.error = DeleteAccountError.none,
    this.isCancellingPending = false,
  });

  final DeleteAccountPhase phase;
  final AccountDeletionContext? context;
  final AccountDeletionLocalChoice? selectedChoice;
  final AccountDeletionRetryReason? retryReason;
  final AccountDeletionCompleted? completed;
  final DeleteAccountError error;
  final bool isCancellingPending;

  bool get requiresLocalChoice => context?.holdsAccountLedger == true;

  bool get isBusy =>
      phase == DeleteAccountPhase.loading ||
      phase == DeleteAccountPhase.submitting ||
      isCancellingPending;

  bool get hasValidLocalChoice =>
      !requiresLocalChoice ||
      selectedChoice == AccountDeletionLocalChoice.keepOfflineCopy ||
      selectedChoice == AccountDeletionLocalChoice.eraseLocalLedger;

  bool canSubmit(String password) =>
      !isBusy &&
      phase == DeleteAccountPhase.ready &&
      password.isNotEmpty &&
      hasValidLocalChoice;

  DeleteAccountState copyWith({
    DeleteAccountPhase? phase,
    AccountDeletionContext? Function()? context,
    AccountDeletionLocalChoice? Function()? selectedChoice,
    AccountDeletionRetryReason? Function()? retryReason,
    AccountDeletionCompleted? Function()? completed,
    DeleteAccountError? error,
    bool? isCancellingPending,
  }) => DeleteAccountState(
    phase: phase ?? this.phase,
    context: context != null ? context() : this.context,
    selectedChoice: selectedChoice != null
        ? selectedChoice()
        : this.selectedChoice,
    retryReason: retryReason != null ? retryReason() : this.retryReason,
    completed: completed != null ? completed() : this.completed,
    error: error ?? this.error,
    isCancellingPending: isCancellingPending ?? this.isCancellingPending,
  );

  @override
  List<Object?> get props => [
    phase,
    context,
    selectedChoice,
    retryReason,
    completed,
    error,
    isCancellingPending,
  ];
}
