import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import '../../../auth/session/presentation/cubit/auth_session_cubit.dart';
import '../../../auth/session/presentation/cubit/auth_session_state.dart';
import '../../../security/domain/entities/security_settings.dart';
import '../../../security/presentation/cubit/app_lock_cubit.dart';
import '../../../security/presentation/cubit/app_lock_state.dart';
import '../../data/services/app_version_service.dart';
import 'settings_icon_box.dart';

/// Reusable top-level Settings card that navigates to a dedicated sub-page.
class SettingsNavCard extends StatelessWidget {
  const SettingsNavCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.subtitleTextDirection,
    this.semanticsLabel,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final TextDirection? subtitleTextDirection;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppSpacing.cardRadius);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final subtitleStyle = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final subtitleText = Text(
      subtitle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: subtitleStyle,
    );

    return Semantics(
      button: true,
      label: semanticsLabel ?? '$title, $subtitle',
      child: Material(
        color: context.appColors.cardPaperSurface,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: context.colorScheme.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: AppSpacing.controlHeight),
            child: Padding(
              padding: AppSpacing.settingsOptionPadding,
              child: Row(
                children: [
                  SettingsIconBox(icon: icon),
                  SizedBox(width: AppSpacing.compact),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleMedium,
                        ),
                        SizedBox(height: AppSpacing.xxs),
                        if (subtitleTextDirection != null)
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Directionality(
                              textDirection: subtitleTextDirection!,
                              child: subtitleText,
                            ),
                          )
                        else
                          subtitleText,
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Icon(
                    isRtl
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    size: AppSpacing.iconSmall,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsAccountCard extends StatelessWidget {
  const SettingsAccountCard({super.key});

  Widget _buildCard(BuildContext context, {String? email}) {
    final l10n = context.l10n;
    final signedIn = email != null && email.isNotEmpty;
    return SettingsNavCard(
      key: const ValueKey('settings-account-card'),
      icon: signedIn
          ? Icons.verified_user_outlined
          : Icons.person_outline_rounded,
      title: l10n.authAccountTitle,
      subtitle: signedIn ? email : l10n.settingsAccountGuestSubtitle,
      subtitleTextDirection: signedIn ? TextDirection.ltr : null,
      onTap: () => context.push(AppRoutes.settingsAccount),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthSessionCubit?>();
    if (cubit == null) {
      return _buildCard(context);
    }
    return BlocBuilder<AuthSessionCubit, AuthSessionState>(
      buildWhen: (previous, current) =>
          previous.isAuthenticated != current.isAuthenticated ||
          previous.user?.email != current.user?.email,
      builder: (context, state) => _buildCard(
        context,
        email: state.isAuthenticated ? state.user?.email.trim() : null,
      ),
    );
  }
}

class SettingsSecurityCard extends StatelessWidget {
  const SettingsSecurityCard({super.key});

  String _subtitle(BuildContext context, SecuritySettings? settings) {
    final l10n = context.l10n;
    if (settings == null || !settings.isPinEnabled) {
      return l10n.settingsAppLockOff;
    }
    final timeoutLabel = switch (settings.autoLockTimeout) {
      AutoLockTimeout.immediate => l10n.securityImmediate,
      AutoLockTimeout.oneMinute => l10n.securityOneMinute,
      AutoLockTimeout.fiveMinutes => l10n.securityFiveMinutes,
    };
    return l10n.settingsAppLockOn(timeoutLabel);
  }

  Widget _buildCard(BuildContext context, SecuritySettings? settings) {
    final l10n = context.l10n;
    return SettingsNavCard(
      key: const ValueKey('settings-security-card'),
      icon: Icons.lock_outline_rounded,
      title: l10n.settingsAppLockTitle,
      subtitle: _subtitle(context, settings),
      onTap: () => context.push(AppRoutes.settingsSecurity),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AppLockCubit?>();
    if (cubit == null) {
      return _buildCard(context, null);
    }
    return BlocBuilder<AppLockCubit, AppLockState>(
      buildWhen: (previous, current) =>
          previous.settings.isPinEnabled != current.settings.isPinEnabled ||
          previous.settings.autoLockTimeout != current.settings.autoLockTimeout,
      builder: (context, state) => _buildCard(context, state.settings),
    );
  }
}

class SettingsAboutCard extends StatefulWidget {
  const SettingsAboutCard({super.key, this.versionService});

  final AppVersionService? versionService;

  @override
  State<SettingsAboutCard> createState() => _SettingsAboutCardState();
}

class _SettingsAboutCardState extends State<SettingsAboutCard> {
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
    return SettingsNavCard(
      key: const ValueKey('settings-about-card'),
      icon: Icons.info_outline_rounded,
      title: l10n.settingsAboutAndSupportTitle,
      subtitle: '${l10n.settingsVersionLabel}: ${_version.versionName}',
      onTap: () => context.push(AppRoutes.settingsAbout),
    );
  }
}
