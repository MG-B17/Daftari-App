import 'package:daftariapp/app.dart';
import 'package:daftariapp/core/constants/app_constants.dart';
import 'package:daftariapp/core/di/service_locator.dart';
import 'package:daftariapp/core/errors/error_handler.dart';
import 'package:daftariapp/core/routing/app_router.dart';
import 'package:daftariapp/core/routing/app_routes.dart';
import 'package:daftariapp/core/services/loacl_storage/local_storage_service.dart';
import 'package:daftariapp/core/services/logger/app_logger.dart';
import 'package:daftariapp/core/theme/app_theme.dart';
import 'package:daftariapp/core/theme/theme_controller/theme_switcher_cubit.dart';
import 'package:daftariapp/core/widgets/app_bar.dart';
import 'package:daftariapp/core/widgets/app_scaffold.dart';
import 'package:daftariapp/features/customers/presentation/screens/customer_details_screen.dart';
import 'package:daftariapp/features/customers/presentation/screens/customers_list_screen.dart';
import 'package:daftariapp/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:daftariapp/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:daftariapp/features/security/presentation/screens/pin_lock_screen.dart';
import 'package:daftariapp/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:daftariapp/features/settings/domain/usecases/change_language_usecase.dart';
import 'package:daftariapp/features/settings/domain/usecases/get_settings_usecase.dart';
import 'package:daftariapp/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:daftariapp/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../customer_test_setup.dart';
import '../../dashboard_test_setup.dart';
import '../../security_test_setup.dart';

void main() {
  setUp(setupDashboardTests);
  tearDown(() => sl.reset());

  for (final size in const [Size(800, 1280), Size(1280, 800), Size(320, 640)]) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final textScale in const [1.0, 1.6]) {
        testWidgets(
          'DaftariAppBar fits title, subtitle, leading, and action at ${size.width.toInt()}x${size.height.toInt()} ${locale.languageCode} scale $textScale with insets',
          (tester) async {
            const topInset = 24.0;
            const sideInset = 16.0;
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1;
            tester.view.padding = const FakeViewPadding(
              top: topInset,
              left: sideInset,
              right: sideInset,
              bottom: 16,
            );
            tester.platformDispatcher.textScaleFactorTestValue = textScale;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            addTearDown(tester.view.resetPadding);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );

            var actionTapped = 0;
            var leadingTapped = 0;
            final title = locale.languageCode == 'ar'
                ? 'دفتر الحسابات'
                : 'Account ledger';
            final subtitle = locale.languageCode == 'ar' ? 'الرئيسية' : 'Home';

            await tester.pumpWidget(
              ScreenUtilInit(
                designSize: AppConstants.designSize,
                minTextAdapt: true,
                splitScreenMode: true,
                builder: (context, _) => MaterialApp(
                  locale: locale,
                  supportedLocales: AppConstants.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  theme: AppTheme.light,
                  home: AppScaffold(
                    title: title,
                    subtitle: subtitle,
                    leading: IconButton(
                      key: const ValueKey('test-leading'),
                      onPressed: () => leadingTapped++,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    actions: [
                      IconButton(
                        key: const ValueKey('test-action'),
                        onPressed: () => actionTapped++,
                        icon: const Icon(Icons.more_vert),
                      ),
                    ],
                    body: Container(
                      key: const ValueKey('body-probe'),
                      color: Colors.transparent,
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();

            final daftariAppBar = tester.widget<DaftariAppBar>(
              find.byType(DaftariAppBar),
            );
            final appBarRect = tester.getRect(find.byType(AppBar));
            final titleRect = tester.getRect(find.text(title));
            final subtitleRect = tester.getRect(find.text(subtitle));
            final leadingRect = tester.getRect(
              find.byKey(const ValueKey('test-leading')),
            );
            final actionRect = tester.getRect(
              find.byKey(const ValueKey('test-action')),
            );
            final bodyRect = tester.getRect(
              find.byKey(const ValueKey('body-probe')),
            );

            // Reported preferred height agrees with actual toolbar height + single top inset.
            expect(
              appBarRect.height,
              closeTo(daftariAppBar.preferredSize.height + topInset, 0.5),
            );
            // Top inset is handled once (body begins at appBar bottom, not shifted again).
            expect(bodyRect.top, greaterThanOrEqualTo(appBarRect.bottom));
            expect(
              titleRect.top,
              greaterThanOrEqualTo(appBarRect.top + topInset),
            );
            expect(subtitleRect.bottom, lessThanOrEqualTo(appBarRect.bottom));
            expect(
              leadingRect.top,
              greaterThanOrEqualTo(appBarRect.top + topInset),
            );
            expect(leadingRect.bottom, lessThanOrEqualTo(appBarRect.bottom));
            expect(
              actionRect.top,
              greaterThanOrEqualTo(appBarRect.top + topInset),
            );
            expect(actionRect.bottom, lessThanOrEqualTo(appBarRect.bottom));

            // RTL vs LTR placement of leading and action controls.
            if (locale.languageCode == 'ar') {
              expect(leadingRect.left, greaterThan(actionRect.right));
            } else {
              expect(leadingRect.right, lessThan(actionRect.left));
            }

            await tester.tap(find.byKey(const ValueKey('test-leading')));
            await tester.tap(find.byKey(const ValueKey('test-action')));
            await tester.pump();
            expect(leadingTapped, 1);
            expect(actionTapped, 1);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets(
      'routes verify dashboard no-search, customer back navigation, PIN conditional toolbar, and onboarding branded Skip in ${locale.languageCode}',
      (tester) async {
        const topInset = 28.0;
        tester.view.physicalSize = const Size(800, 1280);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: topInset);
        tester.platformDispatcher.textScaleFactorTestValue = 1.4;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final firstCustomerId = await tester.runAsync(() async {
          final db = await setupCustomerTests();
          await sl<LocalStorageService>().setOnboardingCompleted(false);
          final active = await db.customerDao.watchActiveCustomers().first;
          await sl<SettingsCubit>().setLocaleCode(locale.languageCode);
          return active.first.id;
        });

        final storage = sl<LocalStorageService>();
        final security = await testAppLock();
        addTearDown(security.close);
        final router = AppRouter.create(
          localStorage: storage,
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

        // 1. Onboarding branded toolbar uses DaftariAppBar, respects RTL, and Skip works.
        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(find.byType(DaftariAppBar), findsOneWidget);
        final onboardingBar = tester.getRect(find.byType(AppBar));
        final brandTitle = tester.getRect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byIcon(Icons.menu_book_rounded),
          ),
        );
        final skipRect = tester.getRect(
          find.byKey(const ValueKey('onboarding-skip')),
        );
        expect(
          brandTitle.top,
          greaterThanOrEqualTo(onboardingBar.top + topInset),
        );
        expect(
          skipRect.top,
          greaterThanOrEqualTo(onboardingBar.top + topInset),
        );
        expect(skipRect.bottom, lessThanOrEqualTo(onboardingBar.bottom));
        if (locale.languageCode == 'ar') {
          expect(brandTitle.left, greaterThan(skipRect.right));
        } else {
          expect(brandTitle.right, lessThan(skipRect.left));
        }

        await tester.tap(find.byKey(const ValueKey('onboarding-skip')));
        await tester.pumpAndSettle();

        // 2. Dashboard toolbar fits title + subtitle and has no search action.
        expect(find.byType(DashboardScreen), findsOneWidget);
        expect(find.byKey(const ValueKey('dashboard-search')), findsNothing);
        final dashL10n = AppLocalizations.of(
          tester.element(find.byType(DashboardScreen)),
        )!;
        expect(find.byTooltip(dashL10n.searchTitle), findsNothing);
        expect(tester.widget<AppBar>(find.byType(AppBar)).actions, isNull);
        final dashBar = tester.getRect(find.byType(AppBar));
        final dashTitle = tester.getRect(find.text(dashL10n.dashboardTitle));
        final dashSubtitle = tester.getRect(
          find.text(dashL10n.dashboardSubtitle),
        );
        expect(dashTitle.top, greaterThanOrEqualTo(dashBar.top + topInset));
        expect(dashSubtitle.bottom, lessThanOrEqualTo(dashBar.bottom));

        // 3. Pushed route (CustomerDetailsScreen) back button fits and pops cleanly.
        router.go(AppRoutes.customers);
        await tester.pumpAndSettle();
        expect(find.byType(CustomersListScreen), findsOneWidget);
        router.pushNamed(
          AppRoutes.customerDetailsName,
          pathParameters: {'id': firstCustomerId!},
        );
        await tester.pumpAndSettle();
        expect(find.byType(CustomerDetailsScreen), findsOneWidget);
        final detailsBar = tester.getRect(find.byType(AppBar));
        final backButton = find.byType(BackButton);
        expect(backButton, findsOneWidget);
        final backRect = tester.getRect(backButton);
        expect(backRect.top, greaterThanOrEqualTo(detailsBar.top + topInset));
        expect(backRect.bottom, lessThanOrEqualTo(detailsBar.bottom));
        if (locale.languageCode == 'ar') {
          expect(backRect.center.dx, greaterThan(400));
        } else {
          expect(backRect.center.dx, lessThan(400));
        }
        await tester.tap(backButton);
        await tester.pumpAndSettle();
        expect(find.byType(CustomersListScreen), findsOneWidget);

        // 4. Conditional PIN setup toolbar uses DaftariAppBar and pops back.
        router.go(AppRoutes.settings);
        await tester.pumpAndSettle();
        router.push('${AppRoutes.settingsPin}?mode=setup');
        await tester.pumpAndSettle();
        expect(find.byType(PinLockScreen), findsOneWidget);
        expect(find.byType(DaftariAppBar), findsOneWidget);
        final pinBar = tester.getRect(find.byType(AppBar));
        final pinBackRect = tester.getRect(find.byType(BackButton));
        expect(pinBackRect.top, greaterThanOrEqualTo(pinBar.top + topInset));
        expect(pinBackRect.bottom, lessThanOrEqualTo(pinBar.bottom));
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byType(PinLockScreen), findsNothing);

        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 1));
        router.dispose();
      },
    );
  }

  testWidgets('PIN unlock route intentionally renders without a toolbar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({'onboardingCompleted': true});
    final storage = LocalStorageService(await SharedPreferences.getInstance());
    final errorHandler = ErrorHandler(
      AppLogger(output: (_) {}, enableCrashReporting: false),
    );
    final settingsCubit = SettingsCubit(
      GetSettingsUseCase(SettingsRepositoryImpl(storage)),
      ChangeLanguageUseCase(SettingsRepositoryImpl(storage)),
      errorHandler,
    );
    final themeSwitcher = ThemeSwitcherCubit(storage, errorHandler);
    final security = await testAppLock(
      repository: TestSecurityRepository(pin: '2468'),
    );
    final router = AppRouter.create(localStorage: storage, appLock: security);

    await tester.pumpWidget(
      DaftariApp(
        router: router,
        settingsCubit: settingsCubit,
        themeSwitcherCubit: themeSwitcher,
        appLockCubit: security,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PinLockScreen), findsWidgets);
    expect(find.byType(DaftariAppBar), findsNothing);
    expect(find.byType(AppBar), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    await settingsCubit.close();
    await themeSwitcher.close();
    await security.close();
  });
}
