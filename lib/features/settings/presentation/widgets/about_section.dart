import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import '../../data/services/app_version_service.dart';
import 'settings_icon_box.dart';
import 'settings_section_card.dart';

class AboutSection extends StatefulWidget {
  const AboutSection({super.key, this.versionService});

  final AppVersionService? versionService;

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection> {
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
    final chevron = Directionality.of(context) == TextDirection.rtl
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded;

    return SettingsSectionCard(
      title: l10n.settingsAboutTitle,
      child: Material(
        color: context.appColors.cardPaperSurface,
        child: Column(
          children: [
            ListTile(
              key: const ValueKey('settings-about-tile'),
              contentPadding: EdgeInsets.zero,
              leading: const SettingsIconBox(icon: Icons.info_outline_rounded),
              title: Text(l10n.settingsAboutAppTitle),
              subtitle: Text(
                '${l10n.settingsVersionLabel}: ${_version.versionName} (${l10n.settingsVersionStable})',
              ),
              trailing: Icon(
                chevron,
                size: AppSpacing.iconSmall,
                color: context.colorScheme.onSurfaceVariant,
              ),
              onTap: () => context.push(AppRoutes.settingsAbout),
            ),
            Divider(height: AppSpacing.md),
            ListTile(
              key: const ValueKey('settings-privacy-policy-tile'),
              contentPadding: EdgeInsets.zero,
              leading: const SettingsIconBox(icon: Icons.privacy_tip_outlined),
              title: Text(l10n.settingsPrivacyPolicyTitle),
              subtitle: Text(l10n.settingsPrivacyPolicySubtitle),
              trailing: Icon(
                chevron,
                size: AppSpacing.iconSmall,
                color: context.colorScheme.onSurfaceVariant,
              ),
              onTap: () => context.push(AppRoutes.settingsPrivacyPolicy),
            ),
          ],
        ),
      ),
    );
  }
}
