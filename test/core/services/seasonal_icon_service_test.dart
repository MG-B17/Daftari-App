import 'dart:async';
import 'dart:io';

import 'package:daftariapp/core/errors/error_handler.dart';
import 'package:daftariapp/core/services/date/date_service.dart';
import 'package:daftariapp/core/services/loacl_storage/local_storage_service.dart';
import 'package:daftariapp/core/services/logger/app_logger.dart';
import 'package:daftariapp/core/services/seasonal_icon/seasonal_icon_platform_bridge.dart';
import 'package:daftariapp/core/services/seasonal_icon/seasonal_icon_service.dart';
import 'package:daftariapp/core/services/seasonal_icon/seasonal_icon_type.dart';
import 'package:daftariapp/core/services/seasonal_icon/seasonal_icon_window.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDateService implements DateService {
  _FakeDateService(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

class _FakePlatformBridge implements SeasonalIconPlatformBridge {
  final List<SeasonalIconType> appliedIcons = [];
  Object? errorToThrow;
  Completer<void>? gate;

  @override
  Future<void> setIcon(SeasonalIconType icon) async {
    final activeGate = gate;
    if (activeGate != null && !activeGate.isCompleted) {
      await activeGate.future;
    }
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    appliedIcons.add(icon);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SeasonalIconWindow (Egypt Ramadan 2027)', () {
    const window = SeasonalIconWindow.ramadan2027Egypt;

    test('covers 29 inclusive days from 2027-02-08 through 2027-03-08', () {
      expect(window.startYear, 2027);
      expect(window.startMonth, 2);
      expect(window.startDay, 8);
      expect(window.endYear, 2027);
      expect(window.endMonth, 3);
      expect(window.endDay, 8);
      expect(window.durationDays, 29);
    });

    test('evaluates start and restore boundaries in Africa/Cairo time', () {
      // 2027-02-07 23:59:59 Africa/Cairo (UTC+2)
      expect(window.contains(DateTime.utc(2027, 2, 7, 21, 59, 59)), isFalse);
      // 2027-02-08 00:00:00 Africa/Cairo (UTC+2)
      expect(window.contains(DateTime.utc(2027, 2, 7, 22, 0, 0)), isTrue);
      // Mid-Ramadan
      expect(window.contains(DateTime.utc(2027, 2, 22, 12, 0, 0)), isTrue);
      // 2027-03-08 23:59:59 Africa/Cairo (UTC+2)
      expect(window.contains(DateTime.utc(2027, 3, 8, 21, 59, 59)), isTrue);
      // 2027-03-09 00:00:00 Africa/Cairo (UTC+2) -> restore default
      expect(window.contains(DateTime.utc(2027, 3, 8, 22, 0, 0)), isFalse);
    });

    test('computes Egypt UTC+2 winter and UTC+3 summer offsets', () {
      expect(
        SeasonalIconWindow.cairoUtcOffset(DateTime.utc(2027, 2, 8, 0, 0)),
        const Duration(hours: 2),
      );
      expect(
        SeasonalIconWindow.cairoUtcOffset(DateTime.utc(2027, 7, 1, 12, 0)),
        const Duration(hours: 3),
      );
    });
  });

  group('SeasonalIconService', () {
    late LocalStorageService storage;
    late _FakeDateService clock;
    late _FakePlatformBridge bridge;
    late List<String> loggedMessages;
    late SeasonalIconService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = LocalStorageService(await SharedPreferences.getInstance());
      clock = _FakeDateService(DateTime.utc(2027, 2, 10, 10, 0));
      bridge = _FakePlatformBridge();
      loggedMessages = [];
      service = SeasonalIconService(
        dateService: clock,
        localStorage: storage,
        platformBridge: bridge,
        errorHandler: ErrorHandler(
          AppLogger(output: loggedMessages.add, enableCrashReporting: false),
        ),
      );
    });

    test(
      'defaults to disabled and keeps standard icon during Ramadan',
      () async {
        expect(service.isEnabled, isFalse);
        expect(service.resolveIcon(), SeasonalIconType.standard);

        final result = await service.refresh();
        expect(result, SeasonalIconType.standard);
        expect(bridge.appliedIcons, [SeasonalIconType.standard]);
      },
    );

    test('enabling during Ramadan applies Ramadan icon and disabling restores standard immediately', () async {
      final enabledResult = await service.setEnabled(true);
      expect(enabledResult, SeasonalIconType.ramadan);
      expect(service.isEnabled, isTrue);
      expect(storage.seasonalIconEnabled, isTrue);
      expect(bridge.appliedIcons, [SeasonalIconType.ramadan]);

      final disabledResult = await service.setEnabled(false);
      expect(disabledResult, SeasonalIconType.standard);
      expect(service.isEnabled, isFalse);
      expect(storage.seasonalIconEnabled, isFalse);
      expect(bridge.appliedIcons, [
        SeasonalIconType.ramadan,
        SeasonalIconType.standard,
      ]);
    });

    test('persists opt-in across restarts and refreshes across Egypt date boundaries', () async {
      // Before Ramadan starts: opted in, still standard
      clock.current = DateTime.utc(2027, 2, 7, 21, 59, 59);
      await service.setEnabled(true);
      expect(bridge.appliedIcons, [SeasonalIconType.standard]);

      // Recreate service with fresh storage wrapper backed by same prefs
      final restartedStorage = LocalStorageService(
        await SharedPreferences.getInstance(),
      );
      final restartedService = SeasonalIconService(
        dateService: clock,
        localStorage: restartedStorage,
        platformBridge: bridge,
      );
      expect(restartedService.isEnabled, isTrue);

      // Enters 2027-02-08 00:00 Cairo
      clock.current = DateTime.utc(2027, 2, 7, 22, 0, 0);
      expect(await restartedService.refresh(), SeasonalIconType.ramadan);

      // Still Ramadan on 2027-03-08 23:59:59 Cairo
      clock.current = DateTime.utc(2027, 3, 8, 21, 59, 59);
      expect(await restartedService.refresh(), SeasonalIconType.ramadan);

      // Restores standard on 2027-03-09 00:00:00 Cairo
      clock.current = DateTime.utc(2027, 3, 8, 22, 0, 0);
      expect(await restartedService.refresh(), SeasonalIconType.standard);

      expect(bridge.appliedIcons, [
        SeasonalIconType.standard,
        SeasonalIconType.ramadan,
        SeasonalIconType.ramadan,
        SeasonalIconType.standard,
      ]);
    });

    test('reports platform failures without crashing refresh', () async {
      bridge.errorToThrow = PlatformException(
        code: 'SEASONAL_ICON_ERROR',
        message: 'launcher failure',
      );
      await storage.setSeasonalIconEnabled(true);

      final result = await service.refresh();
      expect(result, SeasonalIconType.ramadan);
      expect(loggedMessages, isNotEmpty);
    });

    test('serializes rapid enable and disable calls in final order', () async {
      bridge.gate = Completer<void>();

      final first = service.setEnabled(true);
      final second = service.setEnabled(false);

      bridge.gate!.complete();
      await Future.wait([first, second]);

      expect(service.isEnabled, isFalse);
      expect(bridge.appliedIcons.last, SeasonalIconType.standard);
    });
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

        await bridge.setIcon(SeasonalIconType.ramadan);
        await bridge.setIcon(SeasonalIconType.standard);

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

      await bridge.setIcon(SeasonalIconType.ramadan);
      expect(invoked, isFalse);
    });

    test('ignores MissingPluginException safely', () async {
      final bridge = MethodChannelSeasonalIconBridge(
        channel: channel,
        isAndroid: () => true,
      );

      await expectLater(bridge.setIcon(SeasonalIconType.ramadan), completes);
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
