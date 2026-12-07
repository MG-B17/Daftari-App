import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';

class AppVersionInfo extends Equatable {
  const AppVersionInfo({required this.versionName, this.buildNumber});

  static const fallback = AppVersionInfo(versionName: AppConstants.appVersion);

  final String versionName;
  final String? buildNumber;

  String get displayVersion {
    final normalizedBuild = buildNumber?.trim();
    if (normalizedBuild == null || normalizedBuild.isEmpty) {
      return versionName;
    }
    return '$versionName ($normalizedBuild)';
  }

  @override
  List<Object?> get props => [versionName, buildNumber];
}

class AppVersionService {
  AppVersionService({MethodChannel? channel, AppVersionInfo? fallback})
    : _channel = channel ?? const MethodChannel(channelName),
      _fallback = fallback ?? AppVersionInfo.fallback;

  static const channelName = 'com.mgb.daftari/app_info';
  static const getAppVersionMethod = 'getAppVersion';

  final MethodChannel _channel;
  final AppVersionInfo _fallback;
  AppVersionInfo? _cached;
  Future<AppVersionInfo>? _inFlight;

  AppVersionInfo get current => _cached ?? _fallback;

  Future<AppVersionInfo> load() {
    final cached = _cached;
    if (cached != null) return Future.value(cached);
    return _inFlight ??= _fetch();
  }

  Future<AppVersionInfo> _fetch() async {
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>(
        getAppVersionMethod,
      );
      final parsed = _parse(raw);
      if (parsed != null) {
        _cached = parsed;
        return parsed;
      }
      return _fallback;
    } on MissingPluginException {
      return _fallback;
    } on PlatformException {
      return _fallback;
    } catch (_) {
      return _fallback;
    } finally {
      _inFlight = null;
    }
  }

  AppVersionInfo? _parse(Map<String, Object?>? raw) {
    if (raw == null) return null;
    final versionName = raw['versionName']?.toString().trim() ?? '';
    if (versionName.isEmpty) return null;
    final rawBuild = raw['buildNumber']?.toString().trim();
    final buildNumber = rawBuild != null && rawBuild.isNotEmpty
        ? rawBuild
        : null;
    return AppVersionInfo(versionName: versionName, buildNumber: buildNumber);
  }
}
