import 'package:daftariapp/main.dart' as app;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:marionette_flutter/marionette_flutter.dart';

/// Explicit debug-only entrypoint for Marionette UI inspection runs
/// (`flutter run -t tool/main_marionette.dart`).
Future<void> main() => app.runDaftariMain(
  ensureBinding: kDebugMode
      ? MarionetteBinding.ensureInitialized
      : WidgetsFlutterBinding.ensureInitialized,
);
