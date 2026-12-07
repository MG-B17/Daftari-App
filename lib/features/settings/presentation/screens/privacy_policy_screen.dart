import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/info_section_card.dart';
import '../widgets/support_email_actions.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({
    super.key,
    this.launchExternalUrl = launchUrl,
    this.copyToClipboard,
  });

  final ExternalUrlLauncher launchExternalUrl;
  final ClipboardWriter? copyToClipboard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final copyCallback = copyToClipboard;

    return AppScaffold(
      title: l10n.privacyPolicyTitle,
      body: ListView(
        children: [
          Container(
            key: const ValueKey('privacy-policy-meta-banner'),
            width: double.infinity,
            padding: AppSpacing.authNotePadding,
            decoration: BoxDecoration(
              color: context.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: AppSpacing.authNoteIcon,
                  color: context.colorScheme.onPrimaryContainer,
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.privacyPolicyMeta(AppConstants.privacyPolicyVersion),
                    style: context.textTheme.labelLarge?.copyWith(
                      color: context.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('privacy-overview-card'),
            icon: Icons.cloud_off_rounded,
            title: l10n.privacyPolicyOverviewTitle,
            body: l10n.privacyPolicyOverviewBody,
          ),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('privacy-local-data-card'),
            icon: Icons.book_outlined,
            title: l10n.privacyPolicyLocalDataTitle,
            bullets: [
              l10n.privacyPolicyLocalDataBullet1,
              l10n.privacyPolicyLocalDataBullet2,
              l10n.privacyPolicyLocalDataBullet3,
            ],
          ),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('privacy-cloud-card'),
            icon: Icons.cloud_done_outlined,
            title: l10n.privacyPolicyCloudTitle,
            bullets: [
              l10n.privacyPolicyCloudBullet1,
              l10n.privacyPolicyCloudBullet2,
              l10n.privacyPolicyCloudBullet3,
            ],
          ),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('privacy-sharing-card'),
            icon: Icons.share_outlined,
            title: l10n.privacyPolicySharingTitle,
            body: l10n.privacyPolicySharingBody,
          ),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('privacy-crashlytics-card'),
            icon: Icons.bug_report_outlined,
            title: l10n.privacyPolicyCrashlyticsTitle,
            body: l10n.privacyPolicyCrashlyticsBody,
          ),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('privacy-shorebird-card'),
            icon: Icons.system_update_outlined,
            title: l10n.privacyPolicyShorebirdTitle,
            body: l10n.privacyPolicyShorebirdBody,
          ),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('privacy-retention-card'),
            icon: Icons.schedule_outlined,
            title: l10n.privacyPolicyRetentionTitle,
            bullets: [
              l10n.privacyPolicyRetentionBullet1,
              l10n.privacyPolicyRetentionBullet2,
              l10n.privacyPolicyRetentionBullet3,
              l10n.privacyPolicyRetentionBullet4,
            ],
          ),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('privacy-deletion-card'),
            icon: Icons.delete_outline_rounded,
            iconBackgroundColor: context.appColors.creditSurface,
            iconColor: context.appColors.creditColor,
            title: l10n.privacyPolicyDeletionTitle,
            bullets: [
              l10n.privacyPolicyDeletionBullet1,
              l10n.privacyPolicyDeletionBullet2,
              l10n.privacyPolicyDeletionBullet3,
            ],
          ),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('privacy-contact-card'),
            icon: Icons.mail_outline_rounded,
            title: l10n.privacyPolicyContactTitle,
            body: l10n.privacyPolicyContactBody(AppConstants.supportEmail),
            child: copyCallback == null
                ? SupportEmailActions(
                    subject: l10n.privacyPolicyDeletionEmailSubject,
                    emailKey: const ValueKey('privacy-support-email'),
                    sendButtonKey: const ValueKey('privacy-send-email-button'),
                    copyButtonKey: const ValueKey('privacy-copy-email-button'),
                    launchExternalUrl: launchExternalUrl,
                  )
                : SupportEmailActions(
                    subject: l10n.privacyPolicyDeletionEmailSubject,
                    emailKey: const ValueKey('privacy-support-email'),
                    sendButtonKey: const ValueKey('privacy-send-email-button'),
                    copyButtonKey: const ValueKey('privacy-copy-email-button'),
                    launchExternalUrl: launchExternalUrl,
                    copyToClipboard: copyCallback,
                  ),
          ),
          SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
