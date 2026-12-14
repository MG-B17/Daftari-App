import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart'
    show PlatformDispatcher, kDebugMode, kReleaseMode, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app.dart';
import 'core/di/service_locator.dart';
import 'core/services/logger/app_logger.dart';
import 'core/services/seasonal_icon/seasonal_icon_service.dart';
import 'core/theme/theme_controller/theme_switcher_cubit.dart';
import 'features/auth/session/presentation/cubit/auth_session_cubit.dart';
import 'features/backup/data/services/backup_background_worker.dart';
import 'features/backup/presentation/cubit/backup_cubit.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'features/security/presentation/cubit/app_lock_cubit.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> backupWorkerMain(List<String> args) =>
    runBackupBackgroundWorker(args);

Future<void> main() => runDaftariMain();

/// Bootstraps the application using [ensureBinding] (defaults to
/// [WidgetsFlutterBinding.ensureInitialized]). Development-only entrypoints
/// under `tool/` may inject an alternate binding in debug mode without pulling
/// dev dependencies into production `lib/`.
Future<void> runDaftariMain({void Function()? ensureBinding}) async {
  (ensureBinding ?? WidgetsFlutterBinding.ensureInitialized)();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await configureCrashlyticsCollection(
    setCollectionEnabled:
        FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled,
  );
  await configureDependencies();
  final backupCubit = sl<BackupCubit>();
  final seasonalIconService = sl<SeasonalIconService>();
  startDaftariApp(
    logger: sl<AppLogger>(),
    backupCubit: backupCubit,
    seasonalIconService: seasonalIconService,
    app: DaftariApp(
      router: sl<GoRouter>(),
      settingsCubit: sl<SettingsCubit>(),
      themeSwitcherCubit: sl<ThemeSwitcherCubit>(),
      appLockCubit: sl<AppLockCubit>(),
      authSessionCubit: sl<AuthSessionCubit>(),
      backupCubit: backupCubit,
      seasonalIconService: seasonalIconService,
    ),
  );
}

/// Enables Crashlytics collection strictly in release builds so debug and
/// profile builds never transmit diagnostics.
@visibleForTesting
Future<void> configureCrashlyticsCollection({
  required Future<void> Function(bool enabled) setCollectionEnabled,
  bool isReleaseMode = kReleaseMode,
}) => setCollectionEnabled(isReleaseMode);

/// blocking the first frame, and mounts [app].
@visibleForTesting
void startDaftariApp({
  required AppLogger logger,
  required BackupCubit backupCubit,
  required Widget app,
  SeasonalIconService? seasonalIconService,
  void Function(Widget) runAppCallback = runApp,
  bool isDebugMode = kDebugMode,
}) {
  FlutterError.onError = (details) {
    if (kDebugMode && isDebugMode) {
      FlutterError.presentError(details);
    }
    unawaited(logger.recordError(details.exception, fatal: true));
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode && isDebugMode) {
      debugPrint('Uncaught platform error: $error\n$stack');
    }
    unawaited(logger.recordError(error, fatal: true));
    return true;
  };

  unawaited(backupCubit.initialize());
  if (kAutoSeasonalIconEnabled) {
    unawaited(seasonalIconService?.reconcile());
  }
  runAppCallback(app);
}
