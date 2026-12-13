import 'package:daftariapp/app.dart';
import 'package:daftariapp/core/constants/app_constants.dart';
import 'package:daftariapp/core/di/service_locator.dart';
import 'package:daftariapp/core/errors/error_handler.dart';
import 'package:daftariapp/core/extensions/context_extensions.dart';
import 'package:daftariapp/core/routing/app_router.dart';
import 'package:daftariapp/core/routing/app_routes.dart';
import 'package:daftariapp/core/services/loacl_storage/local_storage_service.dart';
import 'package:daftariapp/core/services/logger/app_logger.dart';
import 'package:daftariapp/core/theme/theme_controller/theme_switcher_cubit.dart';
import 'package:daftariapp/features/auth/session/domain/entities/auth_user.dart';
import 'package:daftariapp/features/auth/session/presentation/cubit/auth_session_cubit.dart';
import 'package:daftariapp/features/auth/session/presentation/cubit/auth_session_state.dart';
import 'package:daftariapp/features/security/presentation/cubit/app_lock_cubit.dart';
import 'package:daftariapp/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:daftariapp/features/settings/data/services/app_version_service.dart';
import 'package:daftariapp/features/settings/domain/usecases/change_language_usecase.dart';
import 'package:daftariapp/features/settings/domain/usecases/get_settings_usecase.dart';
import 'package:daftariapp/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:daftariapp/features/settings/presentation/screens/about_screen.dart';
import 'package:daftariapp/features/settings/presentation/screens/privacy_policy_screen.dart';
import 'package:daftariapp/features/settings/presentation/screens/settings_screen.dart';
import 'package:daftariapp/features/settings/presentation/widgets/info_section_card.dart';
import 'package:daftariapp/features/settings/presentation/widgets/support_email_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../dashboard_test_setup.dart';
import '../../security_test_setup.dart';

class _StubVersionService extends AppVersionService {
  _StubVersionService(this._info);

  final AppVersionInfo _info;

  @override
  AppVersionInfo get current => _info;

  @override
  Future<AppVersionInfo> load() async => _info;
}

class _MockAuthSessionCubit extends Mock implements AuthSessionCubit {}

typedef _Harness = ({
  GoRouter router,
  SettingsCubit settings,
  ThemeSwitcherCubit theme,
  AppLockCubit security,
});

ErrorHandler _errorHandler() =>
    ErrorHandler(AppLogger(output: (_) {}, enableCrashReporting: false));

Future<_Harness> _pumpApp(
  WidgetTester tester, {
  String localeCode = 'ar',
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(400, 900),
  AppVersionService? versionService,
  ExternalUrlLauncher? launchExternalUrl,
  AuthSessionCubit? authSessionCubit,
  String initialPath = AppRoutes.settings,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({
    'localeCode': localeCode,
    'themeMode': themeMode.name,
    'onboardingCompleted': true,
  });
  final storage = LocalStorageService(await SharedPreferences.getInstance());
  final settings = SettingsCubit(
    GetSettingsUseCase(SettingsRepositoryImpl(storage)),
    ChangeLanguageUseCase(SettingsRepositoryImpl(storage)),
    _errorHandler(),
  );
  final theme = ThemeSwitcherCubit(storage, _errorHandler());
  final security = await testAppLock();
  final resolvedVersion =
      versionService ??
      _StubVersionService(
        const AppVersionInfo(versionName: '1.3.0', buildNumber: '17'),
      );
  if (sl.isRegistered<AppVersionService>()) {
    sl.unregister<AppVersionService>();
  }
  sl.registerSingleton<AppVersionService>(resolvedVersion);

  final router = AppRouter.create(
    localStorage: storage,
    appLock: security,
    authSessionCubit: authSessionCubit,
    appVersionService: resolvedVersion,
    launchExternalUrl: launchExternalUrl,
  );
  await tester.pumpWidget(
    DaftariApp(
      router: router,
      settingsCubit: settings,
      themeSwitcherCubit: theme,
      appLockCubit: security,
      authSessionCubit: authSessionCubit,
    ),
  );
  await tester.pumpAndSettle();
  router.go(initialPath);
  await tester.pumpAndSettle();
  return (router: router, settings: settings, theme: theme, security: security);
}

Future<void> _dispose(WidgetTester tester, _Harness harness) async {
  await tester.pumpWidget(const SizedBox());
  harness.router.dispose();
  await harness.settings.close();
  await harness.theme.close();
  await harness.security.close();
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      240,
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
    'guest can open About and Privacy Policy offline from Settings in Arabic RTL',
    (tester) async {
      final harness = await _pumpApp(tester, localeCode: 'ar');

      await _scrollTo(
        tester,
        find.byKey(const ValueKey('settings-privacy-policy-tile')),
      );
      expect(
        find.byKey(const ValueKey('settings-privacy-policy-tile')),
        findsOneWidget,
      );
      await _scrollTo(
        tester,
        find.byKey(const ValueKey('settings-about-tile')),
      );
      expect(find.byKey(const ValueKey('settings-about-tile')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('settings-about-tile')));
      await tester.pumpAndSettle();

      expect(find.byType(AboutScreen), findsOneWidget);
      expect(harness.router.state.uri.path, AppRoutes.settingsAbout);
      final aboutContext = tester.element(find.byType(AboutScreen));
      expect(Directionality.of(aboutContext), TextDirection.rtl);
      expect(find.text(aboutContext.l10n.aboutPurposeBody), findsOneWidget);
      expect(find.text('1.3.0 (17)'), findsOneWidget);
      expect(find.text(AppConstants.supportEmail), findsOneWidget);

      await _scrollTo(
        tester,
        find.byKey(const ValueKey('about-privacy-policy-tile')),
      );
      await tester.tap(find.byKey(const ValueKey('about-privacy-policy-tile')));
      await tester.pumpAndSettle();

      expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
      expect(harness.router.state.uri.path, AppRoutes.settingsPrivacyPolicy);
      final privacyContext = tester.element(find.byType(PrivacyPolicyScreen));
      expect(Directionality.of(privacyContext), TextDirection.rtl);
      expect(
        find.text(privacyContext.l10n.privacyPolicyOverviewTitle),
        findsOneWidget,
      );

      harness.router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsOneWidget);

      harness.router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      await _dispose(tester, harness);
    },
  );

  testWidgets(
    'signed-in user can open Privacy Policy directly from Settings in English LTR dark mode',
    (tester) async {
      final authCubit = _MockAuthSessionCubit();
      final authState = const AuthSessionState(
        initialized: true,
        isConfigured: true,
        status: AuthStatus.authenticated,
        user: AuthUser(
          id: 'user-1',
          email: 'shop@example.com',
          emailVerified: true,
          shopName: 'Al Noor',
        ),
      );
      when(() => authCubit.state).thenReturn(authState);
      when(() => authCubit.stream)
          .thenAnswer((_) => const Stream<AuthSessionState>.empty());

      final harness = await _pumpApp(
        tester,
        localeCode: 'en',
        themeMode: ThemeMode.dark,
        authSessionCubit: authCubit,
      );

      await _scrollTo(
        tester,
        find.byKey(const ValueKey('settings-about-tile')),
      );
      await tester.tap(find.byKey(const ValueKey('settings-about-tile')));
      await tester.pumpAndSettle();

      await _scrollTo(
        tester,
        find.byKey(const ValueKey('about-privacy-policy-tile')),
      );
      await tester.tap(find.byKey(const ValueKey('about-privacy-policy-tile')));
      await tester.pumpAndSettle();

      expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
      final context = tester.element(find.byType(PrivacyPolicyScreen));
      expect(Directionality.of(context), TextDirection.ltr);
      expect(Theme.of(context).brightness, Brightness.dark);

      final l10n = context.l10n;
      for (final sectionKey in const [
        'privacy-overview-card',
        'privacy-local-data-card',
        'privacy-cloud-card',
        'privacy-sharing-card',
        'privacy-crashlytics-card',
        'privacy-shorebird-card',
        'privacy-retention-card',
        'privacy-deletion-card',
        'privacy-contact-card',
      ]) {
        await _scrollTo(tester, find.byKey(ValueKey(sectionKey)));
        expect(find.byKey(ValueKey(sectionKey)), findsOneWidget);
      }
      expect(find.text(l10n.privacyPolicyDeletionTitle), findsOneWidget);
      expect(find.text(AppConstants.supportEmail), findsOneWidget);

      await _dispose(tester, harness);
    },
  );

  testWidgets(
    'email launch succeeds when mail app is available and falls back to copy when unavailable',
    (tester) async {
      final launchedUris = <Uri>[];
      var shouldLaunchSucceed = true;
      final copiedTexts = <String>[];

      await tester.pumpWidget(
        DaftariApp(
          locale: const Locale('en'),
          router: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => AboutScreen(
                  versionService: _StubVersionService(
                    const AppVersionInfo(
                      versionName: '1.0.0',
                      buildNumber: '1',
                    ),
                  ),
                  launchExternalUrl: (uri) async {
                    launchedUris.add(uri);
                    return shouldLaunchSucceed;
                  },
                  copyToClipboard: (text) async => copiedTexts.add(text),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _scrollTo(
        tester,
        find.byKey(const ValueKey('about-send-email-button')),
      );
      await tester.tap(find.byKey(const ValueKey('about-send-email-button')));
      await tester.pumpAndSettle();

      expect(launchedUris, hasLength(1));
      expect(launchedUris.single.scheme, 'mailto');
      expect(launchedUris.single.path, AppConstants.supportEmail);
      expect(find.byType(SnackBar), findsNothing);

      shouldLaunchSucceed = false;
      await tester.tap(find.byKey(const ValueKey('about-send-email-button')));
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(AboutScreen)).l10n;
      expect(
        find.text(l10n.aboutEmailLaunchError(AppConstants.supportEmail)),
        findsOneWidget,
      );
      await tester.tap(find.byType(SnackBarAction));
      await tester.pumpAndSettle();
      expect(copiedTexts, [AppConstants.supportEmail]);

      await tester.tap(find.byKey(const ValueKey('about-copy-email-button')));
      await tester.pumpAndSettle();
      expect(copiedTexts, [
        AppConstants.supportEmail,
        AppConstants.supportEmail,
      ]);
      expect(find.text(l10n.aboutEmailCopied), findsOneWidget);
    },
  );

  testWidgets(
    'Privacy Policy email fallback handles thrown launcher exception gracefully',
    (tester) async {
      final copiedTexts = <String>[];

      await tester.pumpWidget(
        DaftariApp(
          locale: const Locale('ar'),
          router: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => PrivacyPolicyScreen(
                  launchExternalUrl: (_) async =>
                      throw Exception('no mail app'),
                  copyToClipboard: (text) async => copiedTexts.add(text),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _scrollTo(
        tester,
        find.byKey(const ValueKey('privacy-send-email-button')),
      );
      await tester.tap(find.byKey(const ValueKey('privacy-send-email-button')));
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(PrivacyPolicyScreen)).l10n;
      expect(
        find.text(l10n.aboutEmailLaunchError(AppConstants.supportEmail)),
        findsOneWidget,
      );
      await tester.tap(find.byType(SnackBarAction));
      await tester.pumpAndSettle();
      expect(copiedTexts, [AppConstants.supportEmail]);
    },
  );

  testWidgets(
    'About and Privacy Policy fit narrow RTL screen with enlarged text',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final harness = await _pumpApp(
        tester,
        localeCode: 'ar',
        size: const Size(320, 640),
        initialPath: AppRoutes.settingsAbout,
      );
      expect(find.byType(AboutScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      harness.router.go(AppRoutes.settingsPrivacyPolicy);
      await tester.pumpAndSettle();
      expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
      await _scrollTo(
        tester,
        find.byKey(const ValueKey('privacy-contact-card')),
      );
      expect(tester.takeException(), isNull);

      await _dispose(tester, harness);
    },
  );

  for (final size in const [Size(800, 1280), Size(1280, 800)]) {
    for (final locale in const ['ar', 'en']) {
      testWidgets(
        'tablet ${size.width.toInt()}x${size.height.toInt()} $locale: About and Privacy Policy align symmetrically',
        (tester) async {
          final harness = await _pumpApp(
            tester,
            localeCode: locale,
            size: size,
            initialPath: AppRoutes.settingsAbout,
          );
          final aboutCardRect = tester.getRect(
            find.byType(InfoSectionCard).first,
          );
          expect(
            aboutCardRect.left,
            closeTo(size.width - aboutCardRect.right, 0.1),
          );
          expect(tester.takeException(), isNull);

          harness.router.go(AppRoutes.settingsPrivacyPolicy);
          await tester.pumpAndSettle();
          final privacyCardRect = tester.getRect(
            find.byType(InfoSectionCard).first,
          );
          expect(
            privacyCardRect.left,
            closeTo(size.width - privacyCardRect.right, 0.1),
          );
          expect(tester.takeException(), isNull);

          await _dispose(tester, harness);
        },
      );
    }
  }
}
