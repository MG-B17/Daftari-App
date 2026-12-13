import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/external_links/external_link_feedback.dart';
import '../../../../core/services/external_links/external_link_service.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../data/services/app_version_service.dart';
import '../widgets/info_section_card.dart';
import '../widgets/settings_icon_box.dart';
import '../widgets/support_email_actions.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({
    super.key,
    this.versionService,
    this.linkService,
    this.launchExternalUrl = launchUrl,
    this.copyToClipboard,
  });

  final AppVersionService? versionService;
  final ExternalLinkService? linkService;
  final ExternalUrlLauncher launchExternalUrl;
  final ClipboardWriter? copyToClipboard;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final AppVersionService _versionService;
  late AppVersionInfo _version;

  @override
  void initState() {
    super.initState();
    _versionService =
        widget.versionService ??
        (sl.isRegistered<AppVersionService>()
            ? sl<AppVersionService>()
            : AppVersionService());
    _version = _versionService.current;
    unawaited(_loadVersion());
  }

  Future<void> _loadVersion() async {
    final loaded = await _versionService.load();
    if (!mounted || loaded == _version) return;
    setState(() => _version = loaded);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final copyToClipboard = widget.copyToClipboard;

    final chevron = Directionality.of(context) == TextDirection.rtl
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded;

    return AppScaffold(
      title: l10n.settingsAboutAndSupportTitle,
      body: ListView(
        children: [
          _AboutBrandCard(version: _version),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('about-purpose-card'),
            icon: Icons.menu_book_outlined,
            title: l10n.aboutPurposeTitle,
            body: l10n.aboutPurposeBody,
          ),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('about-details-card'),
            icon: Icons.info_outline_rounded,
            title: l10n.aboutDetailsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AboutDetailRow(
                  label: l10n.aboutInstalledVersion,
                  value: _version.displayVersion,
                  valueKey: const ValueKey('about-installed-version'),
                  forceLtrValue: true,
                ),
                Divider(height: AppSpacing.md),
                _AboutDetailRow(
                  label: l10n.aboutChannelLabel,
                  value: l10n.settingsVersionStable,
                  valueKey: const ValueKey('about-release-channel'),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('about-support-card'),
            icon: Icons.support_agent_outlined,
            title: l10n.aboutSupportTitle,
            body: l10n.aboutSupportDescription,
            child: copyToClipboard == null
                ? SupportEmailActions(
                    subject: l10n.aboutEmailSubject,
                    emailKey: const ValueKey('about-support-email'),
                    sendButtonKey: const ValueKey('about-send-email-button'),
                    copyButtonKey: const ValueKey('about-copy-email-button'),
                    launchExternalUrl: widget.launchExternalUrl,
                  )
                : SupportEmailActions(
                    subject: l10n.aboutEmailSubject,
                    emailKey: const ValueKey('about-support-email'),
                    sendButtonKey: const ValueKey('about-send-email-button'),
                    copyButtonKey: const ValueKey('about-copy-email-button'),
                    launchExternalUrl: widget.launchExternalUrl,
                    copyToClipboard: copyToClipboard,
                  ),
          ),
          SizedBox(height: AppSpacing.md),
          InfoSectionCard(
            key: const ValueKey('about-legal-card'),
            icon: Icons.privacy_tip_outlined,
            title: l10n.aboutLegalTitle,
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  ListTile(
                    key: const ValueKey('about-privacy-policy-tile'),
                    contentPadding: EdgeInsets.zero,
                    leading: const SettingsIconBox(icon: Icons.shield_outlined),
                    title: Text(l10n.settingsPrivacyPolicyTitle),
                    subtitle: Text(l10n.settingsPrivacyPolicySubtitle),
                    trailing: Icon(
                      Icons.open_in_new_rounded,
                      size: AppSpacing.iconSmall,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                    onTap: () => unawaited(
                      copyToClipboard == null
                          ? openPrivacyPolicyWithFeedback(
                              context,
                              service: widget.linkService,
                            )
                          : openPrivacyPolicyWithFeedback(
                              context,
                              service: widget.linkService,
                              copyToClipboard: copyToClipboard,
                            ),
                    ),
                  ),
                  Divider(height: AppSpacing.md),
                  ListTile(
                    key: const ValueKey('settings-licenses-tile'),
                    contentPadding: EdgeInsets.zero,
                    leading: const SettingsIconBox(
                      icon: Icons.description_outlined,
                    ),
                    title: Text(l10n.settingsOpenSourceLicensesTitle),
                    subtitle: Text(l10n.settingsOpenSourceLicensesSubtitle),
                    trailing: Icon(
                      chevron,
                      size: AppSpacing.iconSmall,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: l10n.appTitle,
                      applicationVersion: _version.versionName,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _AboutDetailRow extends StatelessWidget {
  const _AboutDetailRow({
    required this.label,
    required this.value,
    required this.valueKey,
    this.forceLtrValue = false,
  });

  final String label;
  final String value;
  final Key valueKey;
  final bool forceLtrValue;

  @override
  Widget build(BuildContext context) {
    final valueText = Text(
      value,
      key: valueKey,
      style: context.textTheme.labelMedium?.copyWith(
        color: context.colorScheme.onPrimaryContainer,
      ),
    );
    final badge = Container(
      padding: AppSpacing.badgePadding,
      decoration: BoxDecoration(
        color: context.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      ),
      child: forceLtrValue
          ? Directionality(textDirection: TextDirection.ltr, child: valueText)
          : valueText,
    );

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          label,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        badge,
      ],
    );
  }
}

class _AboutBrandCard extends StatelessWidget {
  const _AboutBrandCard({required this.version});

  final AppVersionInfo version;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      key: const ValueKey('about-brand-card'),
      width: double.infinity,
      padding: AppSpacing.authCardPadding,
      decoration: BoxDecoration(
        color: context.appColors.cardPaperSurface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: context.colorScheme.outline),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.largeRadius),
            child: Container(
              width: AppSpacing.authHeroSize,
              height: AppSpacing.authHeroSize,
              color: context.appColors.brand,
              alignment: Alignment.center,
              child: Image.asset(
                'assets/icons/daftari-app-icon.png',
                width: AppSpacing.authHeroSize,
                height: AppSpacing.authHeroSize,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.compact),
          Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            l10n.splashTagline,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: AppSpacing.compact),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Container(
              padding: AppSpacing.badgePadding,
              decoration: BoxDecoration(
                color: context.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
              ),
              child: Text(
                'v${version.versionName} • ${AppConstants.supportEmail}',
                textAlign: TextAlign.center,
                style: context.textTheme.labelMedium?.copyWith(
                  color: context.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
