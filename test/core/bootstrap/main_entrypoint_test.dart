import 'dart:io';

import 'package:daftariapp/core/errors/app_exception.dart';
import 'package:daftariapp/core/services/logger/app_logger.dart';
import 'package:daftariapp/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:daftariapp/main.dart' show startDaftariApp;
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
      expect(reportedErrors.single.$2, StackTrace.empty);
      expect(reportedErrors.single.$3, isTrue);
    },
  );
}
