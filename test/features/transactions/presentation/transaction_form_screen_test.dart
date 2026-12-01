import 'package:daftariapp/app.dart';
import 'package:daftariapp/core/database/app_database.dart';
import 'package:daftariapp/core/di/service_locator.dart';
import 'package:daftariapp/core/routing/app_router.dart';
import 'package:daftariapp/core/routing/app_routes.dart';
import 'package:daftariapp/core/services/loacl_storage/local_storage_service.dart';
import 'package:daftariapp/core/theme/theme_controller/theme_switcher_cubit.dart';
import 'package:daftariapp/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:daftariapp/features/settings/presentation/screens/settings_screen.dart';
import 'package:daftariapp/features/settings/presentation/widgets/settings_section_card.dart';
import 'package:daftariapp/features/transactions/presentation/widgets/transaction_amount_card.dart';
import 'package:daftariapp/features/transactions/presentation/widgets/transaction_customer_card.dart';
import 'package:daftariapp/features/transactions/presentation/widgets/transaction_date_card.dart';
import 'package:daftariapp/features/transactions/presentation/widgets/transaction_form_body.dart';
import 'package:daftariapp/features/transactions/presentation/widgets/transaction_keypad.dart';
import 'package:daftariapp/features/transactions/presentation/widgets/transaction_type_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../customer_test_setup.dart';
import '../../../security_test_setup.dart';

void main() {
  setUp(() async => setupCustomerTests());
  tearDown(() => sl.reset());

  for (final locale in [const Locale('ar'), const Locale('en')]) {
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('${locale.languageCode} $theme chooser and amount entry', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(400, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final router = AppRouter.create();
        await tester.pumpWidget(
          DaftariApp(router: router, locale: locale, themeMode: theme),
        );
        await tester.pumpAndSettle();
        router.go('/transactions/new');
        await tester.pumpAndSettle();

        final save = find.byIcon(Icons.check_circle_outline);
        expect(save.hitTestable(), findsOneWidget);
        final savePosition = tester.getCenter(save);
        final customerCard = find.byType(TransactionCustomerCard);
        expect(
          Directionality.of(tester.element(customerCard)),
          locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
        expect(
          Theme.of(tester.element(customerCard)).brightness,
          theme == ThemeMode.dark ? Brightness.dark : Brightness.light,
        );
        await tester.tap(
          find.descendant(of: customerCard, matching: find.byType(TextButton)),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ahmed El Shenawy').last);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: customerCard,
            matching: find.text('Ahmed El Shenawy'),
          ),
          findsOneWidget,
        );

        final amountCard = find.byType(TransactionAmountCard);
        final scrollable = find
            .descendant(
              of: find.byType(TransactionFormBody),
              matching: find.byType(Scrollable),
            )
            .first;
        for (final value in [50, 100, 200, 500]) {
          await tester.ensureVisible(find.text('+$value'));
          await tester.tap(find.text('+$value'));
          await tester.pump();
        }
        expect(tester.widget<TransactionAmountCard>(amountCard).amount, '850');
        await tester.scrollUntilVisible(
          find.byType(TransactionKeypad),
          200,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        expect(save.hitTestable(), findsOneWidget);
        expect(tester.getCenter(save), savePosition);
        final keypad = find.byType(TransactionKeypad);
        expect(
          Directionality.of(
            tester.element(
              find.descendant(of: keypad, matching: find.text('1')),
            ),
          ),
          TextDirection.ltr,
        );
        for (final key in ['.', '1', '2', '3']) {
          await tester.ensureVisible(
            find.descendant(of: keypad, matching: find.text(key)),
          );
          await tester.tap(
            find.descendant(of: keypad, matching: find.text(key)),
          );
          await tester.pump();
        }
        await tester.scrollUntilVisible(
          amountCard,
          -200,
          scrollable: scrollable,
        );
        expect(
          tester.widget<TransactionAmountCard>(amountCard).amount,
          '850.12',
        );
        await tester.scrollUntilVisible(
          find.byType(TransactionKeypad),
          200,
          scrollable: scrollable,
        );
        await tester.ensureVisible(find.byIcon(Icons.backspace_outlined));
        await tester.tap(find.byIcon(Icons.backspace_outlined));
        await tester.pump();
        await tester.scrollUntilVisible(
          amountCard,
          -200,
          scrollable: scrollable,
        );
        expect(
          tester.widget<TransactionAmountCard>(amountCard).amount,
          '850.1',
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 1));
        router.dispose();
      });
    }
  }

  for (final size in const [Size(800, 1280), Size(1280, 800)]) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets(
        'tablet ${size.width.toInt()}x${size.height.toInt()} ${locale.languageCode}: create and edit transaction forms match Settings width and scroll with keyboard open',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final editTxId = await tester.runAsync(() async {
            final db = sl<AppDatabase>();
            await sl<LocalStorageService>().setOnboardingCompleted(true);
            await sl<SettingsCubit>().setLocaleCode(locale.languageCode);
            final active = await db.customerDao.watchActiveCustomers().first;
            final tx = await db.transactionDao.createTransaction(
              customerId: active.first.id,
              type: TransactionTypes.credit,
              amountPiasters: 15000,
              transactionDate: DateTime(2026, 11, 18),
              note: 'Tablet edit check',
            );
            return tx.id;
          });

          final security = await testAppLock();
          addTearDown(security.close);
          final router = AppRouter.create(
            localStorage: sl<LocalStorageService>(),
            appLock: security,
          );
          await tester.pumpWidget(
            DaftariApp(
              router: router,
              locale: locale,
              settingsCubit: sl<SettingsCubit>(),
              themeSwitcherCubit: sl<ThemeSwitcherCubit>(),
              appLockCubit: security,
            ),
          );
          await tester.pumpAndSettle();

          router.go(AppRoutes.settings);
          await tester.pumpAndSettle();
          expect(find.byType(SettingsScreen), findsOneWidget);
          final settingsRect = tester.getRect(
            find.byType(SettingsSectionCard).first,
          );
          expect(settingsRect.width, greaterThan(520));

          for (final route in [
            AppRoutes.transactionNew,
            '/transactions/$editTxId/edit',
          ]) {
            router.go(route);
            await tester.pumpAndSettle();

            final toggleRect = tester.getRect(
              find.byType(TransactionTypeToggle),
            );
            final customerRect = tester.getRect(
              find.byType(TransactionCustomerCard),
            );
            final amountRect = tester.getRect(
              find.byType(TransactionAmountCard),
            );
            final saveRect = tester.getRect(
              find.byKey(const ValueKey('transaction-save')),
            );

            for (final rect in [
              toggleRect,
              customerRect,
              amountRect,
              saveRect,
            ]) {
              expect(rect.left, closeTo(settingsRect.left, 1.0));
              expect(rect.right, closeTo(settingsRect.right, 1.0));
              expect(rect.width, closeTo(settingsRect.width, 1.0));
            }

            final scrollable = find
                .descendant(
                  of: find.byType(TransactionFormBody),
                  matching: find.byType(Scrollable),
                )
                .first;
            await tester.scrollUntilVisible(
              find.byType(TransactionDateCard),
              200,
              scrollable: scrollable,
            );
            final dateRect = tester.getRect(find.byType(TransactionDateCard));
            expect(dateRect.left, closeTo(settingsRect.left, 1.0));
            expect(dateRect.right, closeTo(settingsRect.right, 1.0));

            await tester.scrollUntilVisible(
              find.byType(TransactionKeypad),
              200,
              scrollable: scrollable,
            );
            final keypadRect = tester.getRect(find.byType(TransactionKeypad));
            expect(keypadRect.left, closeTo(settingsRect.left, 1.0));
            expect(keypadRect.right, closeTo(settingsRect.right, 1.0));
            expect(tester.takeException(), isNull);
          }

          // Keyboard open keeps primary save button visible and hit-testable.
          tester.view.viewInsets = const FakeViewPadding(bottom: 320);
          addTearDown(tester.view.resetViewInsets);
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('transaction-save')).hitTestable(),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(milliseconds: 1));
          router.dispose();
        },
      );
    }
  }
}
