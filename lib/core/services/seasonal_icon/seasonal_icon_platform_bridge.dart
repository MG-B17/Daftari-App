import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';

import 'seasonal_icon_type.dart';

/// Narrow native bridge for applying the active Android launcher icon alias.
abstract interface class SeasonalIconPlatformBridge {
  Future<void> setIcon(SeasonalIconType icon);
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
  Future<void> setIcon(SeasonalIconType icon) async {
    if (!_isAndroid()) return;
    try {
      await _channel.invokeMethod<void>(setLauncherIconMethod, {
        iconArg: icon.channelValue,
      });
    } on MissingPluginException {
      // Safe no-op in widget tests or environments without the Android handler.
    }
  }
}
