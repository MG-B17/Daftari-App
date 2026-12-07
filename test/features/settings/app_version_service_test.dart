import 'package:daftariapp/core/constants/app_constants.dart';
import 'package:daftariapp/features/settings/data/services/app_version_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(AppVersionService.channelName);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'reads installed versionName and buildNumber and caches result',
    () async {
      var calls = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            expect(call.method, AppVersionService.getAppVersionMethod);
            calls++;
            return <String, Object?>{
              'versionName': '2.4.1',
              'buildNumber': '42',
            };
          });

      final service = AppVersionService(channel: channel);
      expect(service.current, AppVersionInfo.fallback);

      final first = await service.load();
      final second = await service.load();

      expect(
        first,
        const AppVersionInfo(versionName: '2.4.1', buildNumber: '42'),
      );
      expect(first.displayVersion, '2.4.1 (42)');
      expect(second, first);
      expect(service.current, first);
      expect(calls, 1);
    },
  );

  test('displayVersion omits parentheses when buildNumber is empty', () {
    const info = AppVersionInfo(versionName: '1.2.3', buildNumber: '  ');
    expect(info.displayVersion, '1.2.3');
  });

  test(
    'falls back to AppConstants.appVersion when plugin is missing',
    () async {
      final service = AppVersionService(channel: channel);
      final result = await service.load();

      expect(result.versionName, AppConstants.appVersion);
      expect(result.buildNumber, isNull);
      expect(result.displayVersion, AppConstants.appVersion);
    },
  );

  test('falls back when platform throws PlatformException', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
          throw PlatformException(code: 'APP_INFO_ERROR', message: 'failed');
        });

    final service = AppVersionService(channel: channel);
    final result = await service.load();

    expect(result, AppVersionInfo.fallback);
  });

  test('falls back when versionName is blank', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
          return <String, Object?>{'versionName': '   ', 'buildNumber': '7'};
        });

    final service = AppVersionService(channel: channel);
    final result = await service.load();

    expect(result, AppVersionInfo.fallback);
  });
}
