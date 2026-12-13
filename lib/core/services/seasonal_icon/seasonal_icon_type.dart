/// Supported launcher icon variants managed by [SeasonalIconService].
enum SeasonalIconType {
  standard('standard'),
  ramadan('ramadan');

  const SeasonalIconType(this.channelValue);

  /// Wire identifier sent across the native Android MethodChannel.
  final String channelValue;
}
