import 'package:daftariapp/core/config/app_links.dart';
import 'package:daftariapp/core/errors/app_exception.dart';
import 'package:daftariapp/core/errors/app_failure.dart';
import 'package:daftariapp/core/services/external_links/external_link_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _FakeUrlLauncherPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {
  final calls = <({String url, LaunchOptions options})>[];
  bool resultToReturn = true;
  Object? errorToThrow;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    calls.add((url: url, options: options));
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return resultToReturn;
  }
}

void main() {
  late UrlLauncherPlatform originalPlatform;
  late _FakeUrlLauncherPlatform fakePlatform;
  const service = ExternalLinkService();

  setUp(() {
    originalPlatform = UrlLauncherPlatform.instance;
    fakePlatform = _FakeUrlLauncherPlatform();
    UrlLauncherPlatform.instance = fakePlatform;
  });

  tearDown(() {
    UrlLauncherPlatform.instance = originalPlatform;
  });

  test('openPrivacyPolicy launches exact URL externally', () async {
    final result = await service.openPrivacyPolicy();

    expect(result, const Right<AppFailure, Unit>(unit));
    expect(fakePlatform.calls, hasLength(1));
    expect(
      fakePlatform.calls.single.url,
      'https://daftari-privacy.vercel.app/',
    );
    expect(fakePlatform.calls.single.url, AppLinks.privacyPolicy);
    expect(
      fakePlatform.calls.single.options.mode,
      PreferredLaunchMode.externalApplication,
    );
  });

  test('openAccountDeletionPage launches exact URL externally', () async {
    final result = await service.openAccountDeletionPage();

    expect(result, const Right<AppFailure, Unit>(unit));
    expect(fakePlatform.calls, hasLength(1));
    expect(
      fakePlatform.calls.single.url,
      'https://daftari-privacy.vercel.app/delete-account',
    );
    expect(fakePlatform.calls.single.url, AppLinks.accountDeletion);
    expect(fakePlatform.calls.single.url, isNot(contains('#')));
    expect(
      fakePlatform.calls.single.options.mode,
      PreferredLaunchMode.externalApplication,
    );
  });

  test('sendSupportEmail launches encoded mailto URI externally', () async {
    final result = await service.sendSupportEmail(subject: 'Daftari support');

    expect(result, const Right<AppFailure, Unit>(unit));
    expect(fakePlatform.calls, hasLength(1));
    expect(
      fakePlatform.calls.single.url,
      Uri(
        scheme: 'mailto',
        path: AppLinks.supportEmail,
        queryParameters: {'subject': 'Daftari support'},
      ).toString(),
    );
    expect(
      fakePlatform.calls.single.options.mode,
      PreferredLaunchMode.externalApplication,
    );
  });

  test('returns Left failure when launcher returns false', () async {
    fakePlatform.resultToReturn = false;

    final result = await service.openPrivacyPolicy();

    expect(
      result,
      const Left<AppFailure, Unit>(AppFailure(AppErrorCode.unexpected)),
    );
  });

  test('returns Left failure when launcher throws PlatformException', () async {
    fakePlatform.errorToThrow = PlatformException(code: 'ACTIVITY_NOT_FOUND');

    final result = await service.sendSupportEmail(subject: 'دعم تطبيق دفتري');

    expect(
      result,
      const Left<AppFailure, Unit>(AppFailure(AppErrorCode.unexpected)),
    );
  });
}
