import 'package:fpdart/fpdart.dart';

import '../../../../../core/errors/app_failure.dart';
import '../entities/account_deletion_entities.dart';

abstract interface class AccountDeletionRepository {
  Future<Either<AppFailure, AccountDeletionContext>> inspectDeletionContext();

  Future<Either<AppFailure, PendingAccountDeletion?>> readPendingDeletion();

  /// Records [localChoice] before requesting server deletion, verifies
  /// [password] on the server via the `delete-account` Edge Function, and
  /// finalizes local state only after server deletion is confirmed.
  Future<Either<AppFailure, AccountDeletionResult>> deleteAccount({
    required String password,
    required AccountDeletionLocalChoice localChoice,
  });

  /// Reconciles or retries a previously recorded [PendingAccountDeletion].
  ///
  /// Checks server confirmation first so a lost-response retry can finalize
  /// local cleanup immediately without requiring a password again when the
  /// server already deleted the account.
  Future<Either<AppFailure, AccountDeletionResult>> retryPendingDeletion({
    String? password,
  });

  /// Attempts to cancel a pending deletion that has not been confirmed as
  /// deleted on the server.
  ///
  /// Verifies server status first: if the server already deleted the account,
  /// finalizes local cleanup and returns [AccountDeletionCompleted]. If the
  /// server confirms `not_deleted`, discards the pending deletion record and
  /// returns `null`.
  Future<Either<AppFailure, AccountDeletionCompleted?>> cancelPendingDeletion();

  /// Completes any pending deletion whose server confirmation was already
  /// persisted (`stage == serverDeleted`) before an interrupted local cleanup.
  Future<Either<AppFailure, AccountDeletionCompleted?>>
  recoverConfirmedPendingDeletionOnStartup();
}
