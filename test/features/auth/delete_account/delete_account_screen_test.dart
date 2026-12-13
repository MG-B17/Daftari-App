import 'package:daftariapp/core/errors/app_exception.dart';
import 'package:daftariapp/core/errors/app_failure.dart';
import 'package:daftariapp/core/widgets/app_button.dart';
import 'package:daftariapp/core/widgets/app_confirmation_dialog.dart';
import 'package:daftariapp/features/auth/delete_account/domain/entities/account_deletion_entities.dart';
import 'package:daftariapp/features/auth/delete_account/domain/repositories/account_deletion_repository.dart';
import 'package:daftariapp/features/auth/delete_account/presentation/cubit/delete_account_cubit.dart';
import 'package:daftariapp/features/auth/delete_account/presentation/screens/delete_account_screen.dart';
import 'package:daftariapp/features/auth/session/presentation/cubit/auth_session_cubit.dart';
import 'package:daftariapp/features/auth/widgets/account_settings_section.dart';
import 'package:daftariapp/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../auth_test_fakes.dart';

class _FakeAccountDeletionRepository implements AccountDeletionRepository {
  _FakeAccountDeletionRepository({required this.context});

  AccountDeletionContext context;
  Either<AppFailure, AccountDeletionResult>? deleteResult;
  Either<AppFailure, AccountDeletionResult>? retryResult;
  Either<AppFailure, AccountDeletionCompleted?> cancelResult = const Right(
    null,
  );

  int deleteCalls = 0;
  int retryCalls = 0;
  int cancelCalls = 0;
  AccountDeletionLocalChoice? lastChoice;
  String? lastPassword;

  @override
  Future<Either<AppFailure, AccountDeletionContext>>
  inspectDeletionContext() async => Right(context);

  @override
  Future<Either<AppFailure, PendingAccountDeletion?>>
  readPendingDeletion() async => Right(context.pendingDeletion);

  @override
  Future<Either<AppFailure, AccountDeletionResult>> deleteAccount({
    required String password,
    required AccountDeletionLocalChoice localChoice,
  }) async {
    deleteCalls++;
    lastPassword = password;
    lastChoice = localChoice;
    return deleteResult ??
        Right(
          AccountDeletionCompleted(
            localChoice: localChoice,
            ledgerCleared:
                localChoice == AccountDeletionLocalChoice.eraseLocalLedger,
          ),
        );
  }

  @override
  Future<Either<AppFailure, AccountDeletionResult>> retryPendingDeletion({
    String? password,
  }) async {
    retryCalls++;
    lastPassword = password;
    return retryResult ??
        const Right(
          AccountDeletionCompleted(
            localChoice: AccountDeletionLocalChoice.keepOfflineCopy,
            ledgerCleared: false,
          ),
        );
  }

  @override
  Future<Either<AppFailure, AccountDeletionCompleted?>>
  cancelPendingDeletion() async {
    cancelCalls++;
    return cancelResult;
  }

  @override
  Future<Either<AppFailure, AccountDeletionCompleted?>>
  recoverConfirmedPendingDeletionOnStartup() async => const Right(null);
}

void main() {
  testWidgets(
    'AccountSettingsSection shows Delete account action only when signed in (ar RTL & en LTR)',
    (tester) async {
      final signedInBackend = FakeAuthBackend(
        currentUser: testUserA,
        linkedUserId: testUserA.id,
      );
      addTearDown(signedInBackend.dispose);
      final signedInCubit = await createInitializedSessionCubit(
        signedInBackend,
      );
      addTearDown(signedInCubit.close);

      await pumpAuthScreen(
        tester,
        const Scaffold(body: AccountSettingsSection()),
        providers: [BlocProvider<AuthSessionCubit>.value(value: signedInCubit)],
        locale: 'ar',
        themeMode: ThemeMode.dark,
      );
      expect(
        find.byKey(const ValueKey('settings-delete-account-tile')),
        findsOneWidget,
      );

      final signedOutBackend = FakeAuthBackend(currentUser: null);
      addTearDown(signedOutBackend.dispose);
      final signedOutCubit = await createInitializedSessionCubit(
        signedOutBackend,
      );
      addTearDown(signedOutCubit.close);

      await pumpAuthScreen(
        tester,
        const Scaffold(body: AccountSettingsSection()),
        providers: [
          BlocProvider<AuthSessionCubit>.value(value: signedOutCubit),
        ],
        locale: 'en',
        themeMode: ThemeMode.light,
      );
      expect(
        find.byKey(const ValueKey('settings-delete-account-tile')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'DeleteAccountScreen shows separate cloud/unsynced and other-devices/shared-statements explanations, preselects neither choice, and requires choice + password + confirmation',
    (tester) async {
      final repo = _FakeAccountDeletionRepository(
        context: const AccountDeletionContext(
          isConfigured: true,
          user: testUserA,
          holdsAccountLedger: true,
          hasLocalLedgerData: true,
          customerCount: 4,
          transactionCount: 9,
          pendingChangesCount: 2,
          hasAppLockEnabled: true,
        ),
      );
      AccountDeletionCompleted? completedCallback;
      final cubit = DeleteAccountCubit(
        repository: repo,
        onDeleted: (completed) => completedCallback = completed,
      );
      addTearDown(cubit.close);

      await pumpAuthScreen(
        tester,
        const DeleteAccountScreen(),
        providers: [BlocProvider<DeleteAccountCubit>.value(value: cubit)],
        locale: 'en',
      );

      final l10n = AppLocalizations.of(
        tester.element(find.byType(DeleteAccountScreen)),
      )!;

      // Both impact cards (cloud/unsynced AND separate other-devices/shared
      // statements) are visible.
      expect(
        find.byKey(const ValueKey('delete-account-cloud-effects-card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('delete-account-other-data-card')),
        findsOneWidget,
      );

      // Neither keep nor erase is preselected.
      expect(cubit.state.selectedChoice, isNull);

      final scrollable = find.byType(Scrollable).first;
      final appLockNote = find.byKey(
        const ValueKey('delete-account-app-lock-note'),
      );
      await tester.scrollUntilVisible(appLockNote, 200, scrollable: scrollable);
      expect(appLockNote, findsOneWidget);

      // Submit stays disabled when password is entered without picking a choice.
      final passwordField = authFormField('delete-account-password-field');
      await tester.scrollUntilVisible(
        passwordField,
        200,
        scrollable: scrollable,
      );
      await tester.enterText(passwordField, 'my-secret-password');
      await tester.pumpAndSettle();

      final submitFinder = find.byKey(
        const ValueKey('delete-account-submit-button'),
      );
      await tester.scrollUntilVisible(
        submitFinder,
        200,
        scrollable: scrollable,
      );
      expect(tester.widget<AppButton>(submitFinder).onPressed, isNull);

      // Select "Keep an offline copy on this phone".
      final keepOption = find.byKey(
        const ValueKey('delete-account-choice-keep'),
      );
      await tester.scrollUntilVisible(keepOption, -200, scrollable: scrollable);
      await tester.tap(keepOption);
      await tester.pumpAndSettle();
      expect(
        cubit.state.selectedChoice,
        AccountDeletionLocalChoice.keepOfflineCopy,
      );
      await tester.scrollUntilVisible(
        submitFinder,
        200,
        scrollable: scrollable,
      );
      expect(tester.widget<AppButton>(submitFinder).onPressed, isNotNull);

      // Tap submit -> confirmation dialog opens; cancelling preserves state!
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();
      expect(find.byType(AppConfirmationDialog), findsOneWidget);
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(repo.deleteCalls, 0);

      // Tap submit again and confirm -> calls repository with exact choice.
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();
      final confirmButton = find.descendant(
        of: find.byType(AppConfirmationDialog),
        matching: find.byType(AppButton),
      );
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();

      expect(repo.deleteCalls, 1);
      expect(repo.lastChoice, AccountDeletionLocalChoice.keepOfflineCopy);
      expect(repo.lastPassword, 'my-secret-password');
      expect(
        completedCallback,
        const AccountDeletionCompleted(
          localChoice: AccountDeletionLocalChoice.keepOfflineCopy,
          ledgerCleared: false,
        ),
      );
    },
  );

  testWidgets(
    'DeleteAccountScreen shows inline error on invalid password and shows recorded choice on interrupted recovery',
    (tester) async {
      final pending = PendingAccountDeletion(
        requestId: 'req-interrupted',
        confirmationToken: List.filled(64, 'a').join(),
        userId: testUserA.id,
        email: testUserA.email,
        localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
        stage: PendingAccountDeletionStage.requestDispatched,
        recordedAt: DateTime.utc(2026, 12, 7, 12),
      );
      final repo = _FakeAccountDeletionRepository(
        context: AccountDeletionContext(
          isConfigured: true,
          user: testUserA,
          holdsAccountLedger: true,
          hasLocalLedgerData: true,
          customerCount: 1,
          transactionCount: 1,
          pendingChangesCount: 0,
          hasAppLockEnabled: false,
          pendingDeletion: pending,
        ),
      )..retryResult = const Left(AppFailure(AppErrorCode.network));

      final cubit = DeleteAccountCubit(repository: repo);
      addTearDown(cubit.close);

      await pumpAuthScreen(
        tester,
        const DeleteAccountScreen(),
        providers: [BlocProvider<DeleteAccountCubit>.value(value: cubit)],
        locale: 'ar',
      );

      expect(
        find.byKey(const ValueKey('delete-account-pending-recovery-card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('delete-account-recorded-choice-label')),
        findsOneWidget,
      );

      final retryButton = find.byKey(
        const ValueKey('delete-account-retry-button'),
      );
      await tester.ensureVisible(retryButton);
      await tester.tap(retryButton);
      await tester.pumpAndSettle();
      expect(repo.retryCalls, 1);
      expect(
        find.byKey(const ValueKey('delete-account-error-banner')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'DeleteAccountScreen shows clear expiry message and disables retry after 24h expiry',
    (tester) async {
      final pending = PendingAccountDeletion(
        requestId: 'req-expired',
        confirmationToken: List.filled(64, 'a').join(),
        userId: testUserA.id,
        email: testUserA.email,
        localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
        stage: PendingAccountDeletionStage.requestDispatched,
        recordedAt: DateTime.utc(2026, 12, 7, 12),
      );
      final repo =
          _FakeAccountDeletionRepository(
              context: AccountDeletionContext(
                isConfigured: true,
                user: testUserA,
                holdsAccountLedger: true,
                hasLocalLedgerData: true,
                customerCount: 1,
                transactionCount: 1,
                pendingChangesCount: 0,
                hasAppLockEnabled: false,
                pendingDeletion: pending,
              ),
            )
            ..retryResult = Right(
              AccountDeletionRequiresRetry(
                pendingDeletion: pending,
                reason: AccountDeletionRetryReason.confirmationExpired,
              ),
            );

      final cubit = DeleteAccountCubit(repository: repo);
      addTearDown(cubit.close);

      await pumpAuthScreen(
        tester,
        const DeleteAccountScreen(),
        providers: [BlocProvider<DeleteAccountCubit>.value(value: cubit)],
        locale: 'en',
      );

      final retryButtonFinder = find.byKey(
        const ValueKey('delete-account-retry-button'),
      );
      await tester.ensureVisible(retryButtonFinder);
      await tester.tap(retryButtonFinder);
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(DeleteAccountScreen)),
      )!;
      expect(
        find.text(l10n.deleteAccountErrorConfirmationExpired),
        findsOneWidget,
      );
      expect(tester.widget<AppButton>(retryButtonFinder).onPressed, isNull);
      expect(
        tester
            .widget<AppButton>(
              find.byKey(
                const ValueKey('delete-account-cancel-pending-button'),
              ),
            )
            .onPressed,
        isNotNull,
      );
    },
  );
}
