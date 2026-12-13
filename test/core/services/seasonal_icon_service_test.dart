import 'dart:async';
import 'dart:io';

import 'package:daftariapp/app.dart';
import 'package:daftariapp/core/di/service_locator.dart';
import 'package:daftariapp/core/errors/error_handler.dart';
import 'package:daftariapp/core/routing/app_router.dart';
import 'package:daftariapp/core/services/loacl_storage/local_storage_service.dart';
import 'package:daftariapp/core/services/logger/app_logger.dart';
import 'package:daftariapp/core/services/seasonal_icon/ramadan_calendar_service.dart';
import 'package:daftariapp/core/services/seasonal_icon/seasonal_icon_platform_bridge.dart';
import 'package:daftariapp/core/services/seasonal_icon/seasonal_icon_service.dart';
import 'package:daftariapp/core/services/seasonal_icon/seasonal_icon_type.dart';
import 'package:daftariapp/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:daftariapp/main.dart' show startDaftariApp;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../dashboard_test_setup.dart';

class _FakePlatformBridge implements SeasonalIconPlatformBridge {
  final List<SeasonalIconType> appliedIcons = [];
  Object? errorToThrow;
  Completer<void>? gate;

  @override
  Future<bool> setIcon(SeasonalIconType icon) async {
    final activeGate = gate;
    if (activeGate != null && !activeGate.isCompleted) {
      await activeGate.future;
    }
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    appliedIcons.add(icon);
    return true;
  }
}

class _MockBackupCubit extends Mock implements BackupCubit {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RamadanCalendarService (Umm al-Qura 2026–2036)', () {
    test('covers at least 10 years with valid 29–30 day windows', () {
      expect(
        RamadanCalendarService.ramadanWindows.length,
        greaterThanOrEqualTo(10),
      );
      for (final window in RamadanCalendarService.ramadanWindows) {
        expect(window.durationDays, inInclusiveRange(29, 30));
      }
      expect(RamadanCalendarService.moonSightingBufferDays, 0);
    });

    test(
      'handles before Ramadan, first day, middle, last day, and day after',
      () {
        var now = DateTime(2027, 2, 7, 23, 59, 59);
        final calendar = RamadanCalendarService(now: () => now);

        // Day before Ramadan 1448 AH (2027-02-07)
        expect(calendar.isRamadan(), isFalse);

        // First day of Ramadan 1448 AH (2027-02-08 00:00:00 local)
        now = DateTime(2027, 2, 8, 0, 0, 0);
        expect(calendar.isRamadan(), isTrue);

        // Mid-Ramadan
        now = DateTime(2027, 2, 22, 12, 30);
        expect(calendar.isRamadan(), isTrue);

        // Last day of Ramadan 1448 AH (2027-03-08 23:59:59 local)
        now = DateTime(2027, 3, 8, 23, 59, 59);
        expect(calendar.isRamadan(), isTrue);

        // Day after Ramadan / Eid al-Fitr (2027-03-09 00:00:00 local)
        now = DateTime(2027, 3, 9, 0, 0, 0);
        expect(calendar.isRamadan(), isFalse);
      },
    );

    test('handles leap years and Gregorian year-boundary Ramadan windows', () {
      final calendar = RamadanCalendarService();

      // 2028 is a leap year: Ramadan 1449 ends 2028-02-25; Feb 29 is outside.
      expect(calendar.isRamadan(DateTime(2028, 1, 27)), isFalse);
      expect(calendar.isRamadan(DateTime(2028, 1, 28)), isTrue);
      expect(calendar.isRamadan(DateTime(2028, 2, 25)), isTrue);
      expect(calendar.isRamadan(DateTime(2028, 2, 26)), isFalse);
      expect(calendar.isRamadan(DateTime(2028, 2, 29)), isFalse);

      // 2030 has two Ramadans: Jan 5–Feb 3 (1451) and Dec 26–Jan 23, 2031 (1452).
      expect(calendar.isRamadan(DateTime(2030, 1, 5)), isTrue);
      expect(calendar.isRamadan(DateTime(2030, 2, 3)), isTrue);
      expect(calendar.isRamadan(DateTime(2030, 2, 4)), isFalse);
      expect(calendar.isRamadan(DateTime(2030, 7, 1)), isFalse);
      expect(calendar.isRamadan(DateTime(2030, 12, 25)), isFalse);
      expect(calendar.isRamadan(DateTime(2030, 12, 26)), isTrue);
      expect(calendar.isRamadan(DateTime(2030, 12, 31, 23, 59)), isTrue);
      expect(calendar.isRamadan(DateTime(2031, 1, 1, 0, 0)), isTrue);
      expect(calendar.isRamadan(DateTime(2031, 1, 23)), isTrue);
      expect(calendar.isRamadan(DateTime(2031, 1, 24)), isFalse);

      // 2032 leap year & 2032/2033 New Year boundary (1454 ends 2033-01-01).
      expect(calendar.isRamadan(DateTime(2032, 1, 13)), isTrue);
      expect(calendar.isRamadan(DateTime(2032, 1, 14)), isFalse);
      expect(calendar.isRamadan(DateTime(2032, 2, 29)), isFalse);
      expect(calendar.isRamadan(DateTime(2032, 12, 31)), isTrue);
      expect(calendar.isRamadan(DateTime(2033, 1, 1)), isTrue);
      expect(calendar.isRamadan(DateTime(2033, 1, 2)), isFalse);
    });

    test('falls back to false (default icon) for dates outside the table', () {
      final calendar = RamadanCalendarService();

      // Before table starts (2025 Ramadan)
      expect(calendar.isRamadan(DateTime(2025, 3, 15)), isFalse);
      // After table ends (2037 Ramadan ~ Oct 2037)
      expect(calendar.isRamadan(DateTime(2037, 10, 15)), isFalse);
      expect(calendar.isRamadan(DateTime(2050, 1, 1)), isFalse);
    });

    test('supports configurable moon-sighting buffer days', () {
      final buffered = RamadanCalendarService(bufferDays: 1);

      expect(buffered.isRamadan(DateTime(2027, 2, 6)), isFalse);
      expect(buffered.isRamadan(DateTime(2027, 2, 7)), isTrue);
      expect(buffered.isRamadan(DateTime(2027, 3, 9)), isTrue);
      expect(buffered.isRamadan(DateTime(2027, 3, 10)), isFalse);
    });
  });

  group('SeasonalIconService', () {
    late LocalStorageService storage;
    late SharedPreferences prefs;
    late DateTime currentNow;
    late _FakePlatformBridge bridge;
    late List<String> loggedMessages;
    late SeasonalIconService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      storage = LocalStorageService(prefs);
      currentNow = DateTime(2027, 2, 10, 10, 0);
      bridge = _FakePlatformBridge();
      loggedMessages = [];
      service = SeasonalIconService(
        calendar: RamadanCalendarService(now: () => currentNow),
        localStorage: storage,
        platformBridge: bridge,
        errorHandler: ErrorHandler(
          AppLogger(output: loggedMessages.add, enableCrashReporting: false),
        ),
      );
    });

    test(
      'derives icon strictly from local date without any user toggle',
      () async {
        // During Ramadan -> ramadan
        expect(service.resolveIcon(), SeasonalIconType.ramadan);
        expect(await service.reconcile(), SeasonalIconType.ramadan);
        expect(bridge.appliedIcons, [SeasonalIconType.ramadan]);

        // Day after Ramadan -> standard
        currentNow = DateTime(2027, 3, 9, 0, 0);
        expect(service.resolveIcon(), SeasonalIconType.standard);
        expect(await service.reconcile(), SeasonalIconType.standard);
        expect(bridge.appliedIcons, [
          SeasonalIconType.ramadan,
          SeasonalIconType.standard,
        ]);
      },
    );

    test(
      'avoids redundant native calls when reconciled state matches',
      () async {
        // Cold start during Ramadan -> 1 native call
        await service.reconcile();
        expect(bridge.appliedIcons, [SeasonalIconType.ramadan]);

        // Repeated resumes still inside Ramadan -> 0 additional native calls
        currentNow = DateTime(2027, 2, 15, 9, 0);
        await service.reconcile();
        currentNow = DateTime(2027, 3, 8, 23, 59);
        await service.reconcile();
        expect(bridge.appliedIcons, [SeasonalIconType.ramadan]);

        // Crossing out of Ramadan -> 1 native call to restore standard
        currentNow = DateTime(2027, 3, 9, 0, 1);
        await service.reconcile();
        expect(bridge.appliedIcons, [
          SeasonalIconType.ramadan,
          SeasonalIconType.standard,
        ]);

        // Repeated resumes outside Ramadan -> 0 additional native calls
        currentNow = DateTime(2027, 6, 1, 12, 0);
        await service.reconcile();
        expect(bridge.appliedIcons, [
          SeasonalIconType.ramadan,
          SeasonalIconType.standard,
        ]);
      },
    );

    test('logs platform failures silently and retries on next reconcile', () async {
      bridge.errorToThrow = PlatformException(
        code: 'SEASONAL_ICON_ERROR',
        message: 'missing alias',
      );

      final firstResult = await service.reconcile();
      expect(firstResult, SeasonalIconType.ramadan);
      expect(bridge.appliedIcons, isEmpty);
      expect(loggedMessages, isNotEmpty);

      // Clear error -> subsequent resume retries because prior reconcile failed
      bridge.errorToThrow = null;
      final retryResult = await service.reconcile();
      expect(retryResult, SeasonalIconType.ramadan);
      expect(bridge.appliedIcons, [SeasonalIconType.ramadan]);
    });

    test(
      'deletes legacy seasonalIconEnabled=true key on startup and ignores it',
      () async {
        SharedPreferences.setMockInitialValues({
          LocalStorageService.legacySeasonalIconEnabledKey: true,
        });
        final legacyPrefs = await SharedPreferences.getInstance();
        final legacyStorage = LocalStorageService(legacyPrefs);
        expect(
          legacyPrefs.containsKey(
            LocalStorageService.legacySeasonalIconEnabledKey,
          ),
          isTrue,
        );

        // Outside Ramadan: legacy true must be ignored AND deleted on startup.
        final outsideService = SeasonalIconService(
          calendar: RamadanCalendarService(now: () => DateTime(2027, 6, 1)),
          localStorage: legacyStorage,
          platformBridge: bridge,
        );

        expect(outsideService.resolveIcon(), SeasonalIconType.standard);
        expect(await outsideService.reconcile(), SeasonalIconType.standard);
        expect(
          legacyPrefs.containsKey(
            LocalStorageService.legacySeasonalIconEnabledKey,
          ),
          isFalse,
        );
        expect(bridge.appliedIcons, [SeasonalIconType.standard]);
      },
    );

    test('deletes legacy seasonalIconEnabled=false key on startup and applies Ramadan icon during Ramadan', () async {
      SharedPreferences.setMockInitialValues({
        LocalStorageService.legacySeasonalIconEnabledKey: false,
      });
      final legacyPrefs = await SharedPreferences.getInstance();
      final legacyStorage = LocalStorageService(legacyPrefs);
      expect(
        legacyPrefs.containsKey(
          LocalStorageService.legacySeasonalIconEnabledKey,
        ),
        isTrue,
      );

      // Inside Ramadan: legacy false must be ignored AND deleted on startup.
      final insideService = SeasonalIconService(
        calendar: RamadanCalendarService(now: () => DateTime(2027, 2, 10)),
        localStorage: legacyStorage,
        platformBridge: bridge,
      );

      expect(insideService.resolveIcon(), SeasonalIconType.ramadan);
      expect(await insideService.reconcile(), SeasonalIconType.ramadan);
      expect(
        legacyPrefs.containsKey(
          LocalStorageService.legacySeasonalIconEnabledKey,
        ),
        isFalse,
      );
      expect(bridge.appliedIcons, [SeasonalIconType.ramadan]);
    });

    test('falls back to standard icon for date outside lookup table', () async {
      currentNow = DateTime(2040, 1, 1);
      expect(service.resolveIcon(), SeasonalIconType.standard);
      expect(await service.reconcile(), SeasonalIconType.standard);
      expect(bridge.appliedIcons, [SeasonalIconType.standard]);
    });
  });

  group('Lifecycle reconciliation', () {
    setUp(setupDashboardTests);
    tearDown(() => sl.reset());

    testWidgets(
      'reconciles on cold start, skips redundant resume calls, and flips on boundary resume',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'localeCode': 'en',
          'onboardingCompleted': true,
          LocalStorageService.legacySeasonalIconEnabledKey: false,
        });
        final prefs = await SharedPreferences.getInstance();
        final storage = LocalStorageService(prefs);
        var currentNow = DateTime(2027, 2, 8, 10, 0);
        final bridge = _FakePlatformBridge();
        final seasonalIconService = SeasonalIconService(
          calendar: RamadanCalendarService(now: () => currentNow),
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
          app: DaftariApp(
            router: router,
            seasonalIconService: seasonalIconService,
          ),
          runAppCallback: (widget) => mountedApp = widget,
        );
        await tester.pumpWidget(mountedApp!);
        await tester.pumpAndSettle();

        // Cold start applied Ramadan icon and deleted legacy preference key.
        expect(bridge.appliedIcons, [SeasonalIconType.ramadan]);
        expect(
          prefs.containsKey(LocalStorageService.legacySeasonalIconEnabledKey),
          isFalse,
        );

        // Resume on the same season -> no redundant native call.
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(bridge.appliedIcons, [SeasonalIconType.ramadan]);

        // Advance past Ramadan end date (2027-03-09 local) and resume -> flips back.
        currentNow = DateTime(2027, 3, 9, 0, 5);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(bridge.appliedIcons, [
          SeasonalIconType.ramadan,
          SeasonalIconType.standard,
        ]);

        await tester.pumpWidget(const SizedBox());
        router.dispose();
      },
    );
  });

  group('MethodChannelSeasonalIconBridge', () {
    const channel = MethodChannel(MethodChannelSeasonalIconBridge.channelName);

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test(
      'invokes Android channel with expected method and icon argument',
      () async {
        final calls = <MethodCall>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              calls.add(call);
              return true;
            });

        final bridge = MethodChannelSeasonalIconBridge(
          channel: channel,
          isAndroid: () => true,
        );

        expect(await bridge.setIcon(SeasonalIconType.ramadan), isTrue);
        expect(await bridge.setIcon(SeasonalIconType.standard), isTrue);

        expect(calls, hasLength(2));
        expect(
          calls[0].method,
          MethodChannelSeasonalIconBridge.setLauncherIconMethod,
        );
        expect(calls[0].arguments, {'icon': 'ramadan'});
        expect(calls[1].arguments, {'icon': 'standard'});
      },
    );

    test('is a no-op on non-Android platforms', () async {
      var invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) async {
            invoked = true;
            return true;
          });

      final bridge = MethodChannelSeasonalIconBridge(
        channel: channel,
        isAndroid: () => false,
      );

      expect(await bridge.setIcon(SeasonalIconType.ramadan), isFalse);
      expect(invoked, isFalse);
    });

    test('ignores MissingPluginException safely', () async {
      final bridge = MethodChannelSeasonalIconBridge(
        channel: channel,
        isAndroid: () => true,
      );

      expect(await bridge.setIcon(SeasonalIconType.ramadan), isFalse);
    });
  });

  group('AndroidManifest launcher aliases', () {
    test('keeps auth-callback on MainActivity and defines exactly one enabled launcher alias', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();

      final mainActivityMatch = RegExp(
        r'<activity\b[\s\S]*?android:name="\.MainActivity"[\s\S]*?</activity>',
      ).firstMatch(manifest);
      expect(mainActivityMatch, isNotNull);
      final mainActivityBlock = mainActivityMatch!.group(0)!;
      expect(mainActivityBlock, contains('android:host="auth-callback"'));
      expect(
        mainActivityBlock,
        isNot(contains('android.intent.category.LAUNCHER')),
      );

      final standardAliasMatch = RegExp(
        r'<activity-alias\b[\s\S]*?android:name="\.StandardLauncherAlias"[\s\S]*?</activity-alias>',
      ).firstMatch(manifest);
      expect(standardAliasMatch, isNotNull);
      expect(
        standardAliasMatch!.group(0)!,
        allOf(
          contains('android:enabled="true"'),
          contains('android:exported="true"'),
          contains('android:targetActivity=".MainActivity"'),
          contains('android:icon="@mipmap/ic_launcher"'),
          contains('android.intent.action.MAIN'),
          contains('android.intent.category.LAUNCHER'),
        ),
      );

      final ramadanAliasMatch = RegExp(
        r'<activity-alias\b[\s\S]*?android:name="\.RamadanLauncherAlias"[\s\S]*?</activity-alias>',
      ).firstMatch(manifest);
      expect(ramadanAliasMatch, isNotNull);
      expect(
        ramadanAliasMatch!.group(0)!,
        allOf(
          contains('android:enabled="false"'),
          contains('android:exported="true"'),
          contains('android:targetActivity=".MainActivity"'),
          contains('android:icon="@mipmap/ic_launcher_ramadan"'),
          contains('android.intent.action.MAIN'),
          contains('android.intent.category.LAUNCHER'),
        ),
      );
    });
  });
}
