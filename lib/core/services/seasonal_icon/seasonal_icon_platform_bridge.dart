import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';

import 'seasonal_icon_type.dart';

/// Narrow native bridge for applying the active Android launcher icon alias.
abstract interface class SeasonalIconPlatformBridge {
  /// Applies [icon] on the native platform. Returns `true` when the native
  /// alias component state was mutated, or `false` when it already matched or
  /// the platform does not support alias switching.
  Future<bool> setIcon(SeasonalIconType icon);
}

/// MethodChannel-backed [SeasonalIconPlatformBridge] targeting Android.
class MethodChannelSeasonalIconBridge implements SeasonalIconPlatformBridge {
  MethodChannelSeasonalIconBridge({
    MethodChannel? channel,
    bool Function()? isAndroid,
  }) : _channel = channel ?? const MethodChannel(channelName),
       _isAndroid = isAndroid ?? _defaultIsAndroid;

  static const channelName = 'com.mgb.daftari/seasonal_icon';
  static const setLauncherIconMethod = 'setLauncherIcon';
  static const iconArg = 'icon';

  final MethodChannel _channel;
  final bool Function() _isAndroid;

  static bool _defaultIsAndroid() =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> setIcon(SeasonalIconType icon) async {
    if (!_isAndroid()) return false;
    try {
      final changed = await _channel.invokeMethod<bool>(setLauncherIconMethod, {
        iconArg: icon.channelValue,
      });
      return changed ?? false;
    } on MissingPluginException {
      // Safe no-op in widget tests or environments without the Android handler.
      return false;
    }
  }
}
