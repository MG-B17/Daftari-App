import 'package:daftariapp/app.dart';
import 'package:daftariapp/core/di/service_locator.dart';
import 'package:daftariapp/core/errors/app_exception.dart';
import 'package:daftariapp/core/errors/app_failure.dart';
import 'package:daftariapp/core/errors/error_handler.dart';
import 'package:daftariapp/core/extensions/context_extensions.dart';
import 'package:daftariapp/core/routing/app_router.dart';
import 'package:daftariapp/core/routing/app_routes.dart';
import 'package:daftariapp/core/services/date/date_service.dart';
import 'package:daftariapp/core/services/loacl_storage/local_storage_service.dart';
import 'package:daftariapp/core/services/logger/app_logger.dart';
import 'package:daftariapp/core/services/seasonal_icon/seasonal_icon_platform_bridge.dart';
import 'package:daftariapp/core/services/seasonal_icon/seasonal_icon_service.dart';
import 'package:daftariapp/core/services/seasonal_icon/seasonal_icon_type.dart';
import 'package:daftariapp/core/theme/theme_controller/theme_switcher_cubit.dart';
import 'package:daftariapp/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:daftariapp/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:daftariapp/features/settings/domain/usecases/change_language_usecase.dart';
import 'package:daftariapp/features/settings/domain/usecases/get_settings_usecase.dart';
import 'package:daftariapp/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:daftariapp/features/settings/presentation/screens/settings_screen.dart';
import 'package:daftariapp/main.dart' show startDaftariApp;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../dashboard_test_setup.dart';
import '../../security_test_setup.dart';

class _FakeDateService implements DateService {
  _FakeDateService(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

class _FakeBridge implements SeasonalIconPlatformBridge {
  final List<SeasonalIconType> applied = [];

  @override
  Future<void> setIcon(SeasonalIconType icon) async {
    applied.add(icon);
  }
}

class _MockStorage extends Mock implements LocalStorageService {}

class _MockErrorHandler extends Mock implements ErrorHandler {}

class _MockBackupCubit extends Mock implements BackupCubit {}

ErrorHandler _errorHandler() =>
    ErrorHandler(AppLogger(output: (_) {}, enableCrashReporting: false));

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(setupDashboardTests);
  tearDown(() => sl.reset());

  testWidgets(
    'seasonal icon switch starts off, enables Ramadan icon during window, and restores standard when turned off',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'localeCode': 'en',
        'themeMode': ThemeMode.light.name,
        'onboardingCompleted': true,
      });
      final storage = LocalStorageService(
        await SharedPreferences.getInstance(),
      );
      final clock = _FakeDateService(DateTime.utc(2027, 2, 10, 12, 0));
      final bridge = _FakeBridge();
      final seasonalIconService = SeasonalIconService(
        dateService: clock,
        localStorage: storage,
        platformBridge: bridge,
        errorHandler: _errorHandler(),
      );
      final cubit = SettingsCubit(
        GetSettingsUseCase(SettingsRepositoryImpl(storage)),
        ChangeLanguageUseCase(SettingsRepositoryImpl(storage)),
        _errorHandler(),
        seasonalIconService: seasonalIconService,
      );
      final themeSwitcher = ThemeSwitcherCubit(storage, _errorHandler());
      final security = await testAppLock();
      final router = AppRouter.create(localStorage: storage, appLock: security);

      await tester.pumpWidget(
        DaftariApp(
          router: router,
          settingsCubit: cubit,
          themeSwitcherCubit: themeSwitcher,
          appLockCubit: security,
          seasonalIconService: seasonalIconService,
        ),
      );
      await tester.pumpAndSettle();
      router.go(AppRoutes.settings);
      await tester.pumpAndSettle();

      final switchFinder = find.byKey(const ValueKey('seasonal-icon-switch'));
      await _scrollTo(tester, switchFinder);
      expect(find.text('Seasonal app icon'), findsOneWidget);
      expect(tester.widget<SwitchListTile>(switchFinder).value, isFalse);

      // Enable -> Ramadan icon applied immediately
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(switchFinder).value, isTrue);
      expect(storage.seasonalIconEnabled, isTrue);
      expect(bridge.applied, [SeasonalIconType.ramadan]);

      // Disable -> standard icon restored immediately
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(switchFinder).value, isFalse);
      expect(storage.seasonalIconEnabled, isFalse);
      expect(bridge.applied, [
        SeasonalIconType.ramadan,
        SeasonalIconType.standard,
      ]);

      await tester.pumpWidget(const SizedBox());
      router.dispose();
      await cubit.close();
      await themeSwitcher.close();
      await security.close();
    },
  );

  testWidgets('seasonal icon switch renders Arabic RTL copy cleanly', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'localeCode': 'ar',
      'themeMode': ThemeMode.dark.name,
      'onboardingCompleted': true,
    });
    final storage = LocalStorageService(await SharedPreferences.getInstance());
    final seasonalIconService = SeasonalIconService(
      dateService: _FakeDateService(DateTime.utc(2027, 2, 10, 12, 0)),
      localStorage: storage,
      platformBridge: _FakeBridge(),
      errorHandler: _errorHandler(),
    );
    final cubit = SettingsCubit(
      GetSettingsUseCase(SettingsRepositoryImpl(storage)),
      ChangeLanguageUseCase(SettingsRepositoryImpl(storage)),
      _errorHandler(),
      seasonalIconService: seasonalIconService,
    );
    final themeSwitcher = ThemeSwitcherCubit(storage, _errorHandler());
    final security = await testAppLock();
    final router = AppRouter.create(localStorage: storage, appLock: security);

    await tester.pumpWidget(
      DaftariApp(
        router: router,
        settingsCubit: cubit,
        themeSwitcherCubit: themeSwitcher,
        appLockCubit: security,
        seasonalIconService: seasonalIconService,
      ),
    );
    await tester.pumpAndSettle();
    router.go(AppRoutes.settings);
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(SettingsScreen));
    expect(Directionality.of(context), TextDirection.rtl);
    final switchFinder = find.byKey(const ValueKey('seasonal-icon-switch'));
    await _scrollTo(tester, switchFinder);
    expect(find.text(context.l10n.settingsSeasonalIconTitle), findsOneWidget);
    expect(
      find.text(context.l10n.settingsSeasonalIconDescription),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
    router.dispose();
    await cubit.close();
    await themeSwitcher.close();
    await security.close();
  });

  testWidgets(
    'storage failure reverts seasonal icon switch and shows snackbar',
    (tester) async {
      final storage = _MockStorage();
      final handler = _MockErrorHandler();
      when(() => storage.localeCode).thenReturn('en');
      when(() => storage.themeMode).thenReturn(ThemeMode.light);
      when(() => storage.seasonalIconEnabled).thenReturn(false);
      when(() => storage.onboardingCompleted).thenReturn(true);
      when(() => storage.setSeasonalIconEnabled(any()))
          .thenThrow(const StorageException());
      when(() => handler.handle(any()))
          .thenAnswer((_) async => const AppFailure(AppErrorCode.storage));

      final bridge = _FakeBridge();
      final seasonalIconService = SeasonalIconService(
        dateService: _FakeDateService(DateTime.utc(2027, 2, 10, 12, 0)),
        localStorage: storage,
        platformBridge: bridge,
        errorHandler: handler,
      );
      final cubit = SettingsCubit(
        GetSettingsUseCase(SettingsRepositoryImpl(storage)),
        ChangeLanguageUseCase(SettingsRepositoryImpl(storage)),
        handler,
        seasonalIconService: seasonalIconService,
      );
      final themeSwitcher = ThemeSwitcherCubit(storage, handler);
      final security = await testAppLock();
      final router = AppRouter.create(localStorage: storage, appLock: security);

      await tester.pumpWidget(
        DaftariApp(
          router: router,
          settingsCubit: cubit,
          themeSwitcherCubit: themeSwitcher,
          appLockCubit: security,
          seasonalIconService: seasonalIconService,
        ),
      );
      await tester.pumpAndSettle();
      router.go(AppRoutes.settings);
      await tester.pumpAndSettle();

      final switchFinder = find.byKey(const ValueKey('seasonal-icon-switch'));
      await _scrollTo(tester, switchFinder);
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(SettingsScreen));
      expect(cubit.state.seasonalIconEnabled, isFalse);
      expect(cubit.state.hasError, isTrue);
      expect(tester.widget<SwitchListTile>(switchFinder).value, isFalse);
      expect(find.text(context.l10n.settingsStorageError), findsOneWidget);
      expect(bridge.applied, isEmpty);
      verify(() => handler.handle(any())).called(1);

      await tester.pumpWidget(const SizedBox());
      router.dispose();
      await cubit.close();
      await themeSwitcher.close();
      await security.close();
    },
  );

  testWidgets('refreshes seasonal icon on launch and foreground resume', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'localeCode': 'en',
      'onboardingCompleted': true,
      'seasonalIconEnabled': true,
    });
    final storage = LocalStorageService(await SharedPreferences.getInstance());
    final clock = _FakeDateService(DateTime.utc(2027, 2, 8, 10, 0));
    final bridge = _FakeBridge();
    final seasonalIconService = SeasonalIconService(
      dateService: clock,
      localStorage: storage,
      platformBridge: bridge,
    );
    final backupCubit = _MockBackupCubit();
    when(() => backupCubit.initialize()).thenAnswer((_) async {});
    when(() => backupCubit.onAppResumed()).thenAnswer((_) async {});

    Widget? mountedApp;
    final router = AppRouter.create(localStorage: storage);
    startDaftariApp(
      logger: AppLogger(output: (_) {}, enableCrashReporting: false),
      backupCubit: backupCubit,
      seasonalIconService: seasonalIconService,
      app: DaftariApp(router: router, seasonalIconService: seasonalIconService),
      runAppCallback: (widget) => mountedApp = widget,
    );
    await tester.pumpWidget(mountedApp!);
    await tester.pumpAndSettle();

    // Launch refresh applied Ramadan icon.
    expect(bridge.applied, [SeasonalIconType.ramadan]);

    // Advance past Egypt Ramadan end date (2027-03-09 00:00 Cairo) and resume.
    clock.current = DateTime.utc(2027, 3, 8, 22, 0, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(bridge.applied, [
      SeasonalIconType.ramadan,
      SeasonalIconType.standard,
    ]);

    await tester.pumpWidget(const SizedBox());
    router.dispose();
  });
}
