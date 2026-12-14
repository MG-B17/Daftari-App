import 'dart:async';

import '../../errors/error_handler.dart';
import '../loacl_storage/local_storage_service.dart';
import 'ramadan_calendar_service.dart';
import 'seasonal_icon_platform_bridge.dart';
import 'seasonal_icon_type.dart';

/// Compile-time flag controlling automatic Ramadan launcher icon switching on
/// cold start and app resume. Disabled for v1 to avoid OEM launcher shortcut
/// loss and mid-session process kills when toggling activity-aliases.
const bool kAutoSeasonalIconEnabled = false;

/// Automatically reconciles the Android launcher icon alias from the local
/// calendar date via [RamadanCalendarService].
///
/// The launcher icon is never controlled by a user setting. Any legacy stored
/// preference key from earlier versions is removed on the first reconcile.
class SeasonalIconService {
  SeasonalIconService({
    required this._calendar,
    required this._platformBridge,
    this._localStorage,
    this._errorHandler,
  });

  final RamadanCalendarService _calendar;
  final SeasonalIconPlatformBridge _platformBridge;
  final LocalStorageService? _localStorage;
  final ErrorHandler? _errorHandler;

  Future<void> _serialQueue = Future<void>.value();
  SeasonalIconType? _reconciledIcon;
  bool _legacyKeyCleaned = false;

  /// Pure date-only decision returning the launcher icon that should be active.
  SeasonalIconType resolveIcon({DateTime? now}) => _calendar.isRamadan(now)
      ? SeasonalIconType.ramadan
      : SeasonalIconType.standard;

  /// Reconciles the native launcher icon with the current local date.
  ///
  /// On cold start (before [_reconciledIcon] is known), calls the native bridge
  /// once so the Android handler checks the actual `PackageManager` alias state
  /// and mutates components only if needed. On subsequent app resumes within
  /// the same process, skips calling the native bridge whenever the desired
  /// icon already matches [_reconciledIcon].
  ///
  /// Errors are silently routed through [ErrorHandler] / `AppLogger` and never
  /// throw so startup and lifecycle transitions stay uninterrupted.
  Future<SeasonalIconType> reconcile() => _enqueue(() async {
    await _cleanLegacyPreferenceOnce();
    final target = resolveIcon();
    if (_reconciledIcon == target) {
      return target;
    }
    final succeeded = await _applyIconSafely(target);
    if (succeeded) {
      _reconciledIcon = target;
    }
    return target;
  });

  Future<void> _cleanLegacyPreferenceOnce() async {
    if (_legacyKeyCleaned) return;
    _legacyKeyCleaned = true;
    final storage = _localStorage;
    if (storage == null) return;
    try {
      await storage.removeLegacySeasonalIconPreference();
    } catch (error) {
      await _errorHandler?.handle(error);
    }
  }

  Future<bool> _applyIconSafely(SeasonalIconType target) async {
    try {
      await _platformBridge.setIcon(target);
      return true;
    } catch (error) {
      await _errorHandler?.handle(error);
      return false;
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
