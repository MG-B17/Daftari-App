import 'dart:async';

import '../../errors/error_handler.dart';
import '../date/date_service.dart';
import '../loacl_storage/local_storage_service.dart';
import 'seasonal_icon_platform_bridge.dart';
import 'seasonal_icon_type.dart';
import 'seasonal_icon_window.dart';

/// Owns the seasonal launcher icon preference and decides whether the standard
/// or Ramadan launcher icon should be active based on [DateService].
class SeasonalIconService {
  SeasonalIconService({
    required this._dateService,
    required this._localStorage,
    required this._platformBridge,
    this._window = SeasonalIconWindow.ramadan2027Egypt,
    this._errorHandler,
  });

  final DateService _dateService;
  final LocalStorageService _localStorage;
  final SeasonalIconPlatformBridge _platformBridge;
  final SeasonalIconWindow _window;
  final ErrorHandler? _errorHandler;

  Future<void> _serialQueue = Future<void>.value();

  /// Whether the user has opted into the seasonal app icon. Defaults to `false`.
  bool get isEnabled => _localStorage.seasonalIconEnabled;

  /// Pure decision returning the launcher icon that should be active.
  SeasonalIconType resolveIcon({bool? enabled, DateTime? now}) {
    final isOptedIn = enabled ?? _readEnabledSafely();
    if (!isOptedIn) return SeasonalIconType.standard;
    final current = now ?? _dateService.now();
    return _window.contains(current)
        ? SeasonalIconType.ramadan
        : SeasonalIconType.standard;
  }

  /// Refreshes the native launcher icon from persisted consent and current date.
  ///
  /// Safe to call on launch and foreground resume; errors are reported without
  /// throwing so startup and lifecycle transitions stay uninterrupted.
  Future<SeasonalIconType> refresh() => _enqueue(() async {
    final target = resolveIcon();
    await _applyIconSafely(target);
    return target;
  });

  /// Persists the seasonal icon opt-in preference and refreshes the launcher
  /// icon immediately. Turning the preference off restores the standard icon.
  Future<SeasonalIconType> setEnabled(bool enabled) async {
    await _localStorage.setSeasonalIconEnabled(enabled);
    return refresh();
  }

  bool _readEnabledSafely() {
    try {
      return _localStorage.seasonalIconEnabled;
    } catch (error) {
      unawaited(_errorHandler?.handle(error));
      return false;
    }
  }

  Future<void> _applyIconSafely(SeasonalIconType target) async {
    try {
      await _platformBridge.setIcon(target);
    } catch (error) {
      await _errorHandler?.handle(error);
    }
  }

  Future<T> _enqueue<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _serialQueue = _serialQueue.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }
}
