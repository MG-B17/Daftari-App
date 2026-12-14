import 'dart:async';
import 'dart:io';

import 'package:daftariapp/core/errors/app_exception.dart';
import 'package:daftariapp/core/services/logger/app_logger.dart';
import 'package:daftariapp/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:daftariapp/main.dart'
    show configureCrashlyticsCollection, startDaftariApp;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockBackupCubit extends Mock implements BackupCubit {}

void main() {
  test('production lib/ does not import debug-only inspection packages', () {
    final libFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in libFiles) {
      final contents = file.readAsStringSync();
      expect(
        contents.contains('package:device_preview/'),
        isFalse,
        reason: '${file.path} must not import device_preview',
      );
      expect(
        contents.contains('package:marionette_flutter/'),
        isFalse,
        reason: '${file.path} must not import marionette_flutter',
      );
    }
  });

  test(
    'startDaftariApp forwards uncaught errors sanitized without raw messages',
    () async {
      final backupCubit = _MockBackupCubit();
      when(backupCubit.initialize).thenAnswer((_) async {});

      final reportedErrors = <(UnexpectedException, StackTrace, bool)>[];
      final logTags = <String>[];
      final logger = AppLogger(
        output: logTags.add,
        enableCrashReporting: true,
        crashReporter: (error, stack, {required fatal}) async {
          reportedErrors.add((error, stack, fatal));
        },
      );

      final previousFlutterOnError = FlutterError.onError;
      final previousPlatformOnError = PlatformDispatcher.instance.onError;
      addTearDown(() {
        FlutterError.onError = previousFlutterOnError;
        PlatformDispatcher.instance.onError = previousPlatformOnError;
      });

      Widget? mountedWidget;
      startDaftariApp(
        logger: logger,
        backupCubit: backupCubit,
        app: const SizedBox.shrink(),
        runAppCallback: (widget) => mountedWidget = widget,
      );

      expect(mountedWidget, isA<SizedBox>());

      final handled = PlatformDispatcher.instance.onError!(
        Exception('sensitive customer 01012345678 amount 9999'),
        StackTrace.current,
      );
      await Future<void>.delayed(Duration.zero);

      expect(handled, isTrue);
      expect(logTags, ['unexpected_error']);
      expect(reportedErrors, hasLength(1));
      expect(reportedErrors.single.$1, const UnexpectedException());
      expect(reportedErrors.single.$2, AppLogger.sanitizedPlaceholderStack);
      expect(reportedErrors.single.$3, isTrue);
    },
  );

  test('startDaftariApp prints nothing to console in non-debug path while still forwarding sanitized errors', () async {
    final backupCubit = _MockBackupCubit();
    when(backupCubit.initialize).thenAnswer((_) async {});

    final reportedErrors = <(UnexpectedException, StackTrace, bool)>[];
    final logTags = <String>[];
    final logger = AppLogger(
      output: logTags.add,
      enableCrashReporting: true,
      crashReporter: (error, stack, {required fatal}) async {
        reportedErrors.add((error, stack, fatal));
      },
    );

    final consoleLines = <String>[];
    final previousDebugPrint = debugPrint;
    final previousPresentError = FlutterError.presentError;
    final previousFlutterOnError = FlutterError.onError;
    final previousPlatformOnError = PlatformDispatcher.instance.onError;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) consoleLines.add(message);
    };
    FlutterError.presentError = (details) {
      consoleLines.add(details.exceptionAsString());
    };
    addTearDown(() {
      debugPrint = previousDebugPrint;
      FlutterError.presentError = previousPresentError;
      FlutterError.onError = previousFlutterOnError;
      PlatformDispatcher.instance.onError = previousPlatformOnError;
    });

    await runZoned(
      () async {
        startDaftariApp(
          logger: logger,
          backupCubit: backupCubit,
          app: const SizedBox.shrink(),
          runAppCallback: (_) {},
          isDebugMode: false,
        );

        final handled = PlatformDispatcher.instance.onError!(
          Exception('sensitive customer 01012345678 amount 9999'),
          StackTrace.current,
        );
        FlutterError.onError!(
          FlutterErrorDetails(
            exception: Exception('sensitive customer 01099999999 amount 500'),
            stack: StackTrace.current,
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(handled, isTrue);
      },
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => consoleLines.add(line),
      ),
    );

    expect(consoleLines, isEmpty);
    expect(logTags, ['unexpected_error', 'unexpected_error']);
    expect(reportedErrors, hasLength(2));
    for (final (error, stack, fatal) in reportedErrors) {
      expect(error, const UnexpectedException());
      expect(stack, AppLogger.sanitizedPlaceholderStack);
      expect(fatal, isTrue);
    }
  });

  test(
    'configureCrashlyticsCollection enables collection only in release mode',
    () async {
      final recorded = <bool>[];
      await configureCrashlyticsCollection(
        setCollectionEnabled: (enabled) async => recorded.add(enabled),
      );
      await configureCrashlyticsCollection(
        setCollectionEnabled: (enabled) async => recorded.add(enabled),
        isReleaseMode: false,
      );
      await configureCrashlyticsCollection(
        setCollectionEnabled: (enabled) async => recorded.add(enabled),
        isReleaseMode: true,
      );
      expect(recorded, [false, false, true]);
    },
  );

  test('AndroidManifest disables firebase_crashlytics_collection_enabled by default', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(
      manifest,
      contains('android:name="firebase_crashlytics_collection_enabled"'),
    );
    expect(
      RegExp(
        r'android:name="firebase_crashlytics_collection_enabled"\s+android:value="false"',
      ).hasMatch(manifest),
      isTrue,
    );
  });
}
