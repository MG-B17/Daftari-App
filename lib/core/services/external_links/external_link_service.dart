import 'package:fpdart/fpdart.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/app_links.dart';
import '../../errors/app_exception.dart';
import '../../errors/app_failure.dart';

class ExternalLinkService {
  const ExternalLinkService();

  static Uri get privacyPolicyUri => Uri.parse(AppLinks.privacyPolicy);
  static Uri get accountDeletionUri => Uri.parse(AppLinks.accountDeletion);

  static Uri buildSupportEmailUri({required String subject}) => Uri(
    scheme: 'mailto',
    path: AppLinks.supportEmail,
    queryParameters: {'subject': subject},
  );

  Future<Either<AppFailure, Unit>> openPrivacyPolicy() =>
      _launchExternal(privacyPolicyUri);

  Future<Either<AppFailure, Unit>> openAccountDeletionPage() =>
      _launchExternal(accountDeletionUri);

  Future<Either<AppFailure, Unit>> sendSupportEmail({
    required String subject,
  }) => _launchExternal(buildSupportEmailUri(subject: subject));

  Future<Either<AppFailure, Unit>> _launchExternal(Uri uri) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        return const Left(AppFailure(AppErrorCode.unexpected));
      }
      return const Right(unit);
    } catch (_) {
      return const Left(AppFailure(AppErrorCode.unexpected));
    }
  }
}
