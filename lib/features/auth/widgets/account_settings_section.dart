import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/services/external_links/external_link_feedback.dart';
import '../../../core/theme/spacing/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_confirmation_dialog.dart';
import '../../../core/widgets/daftari_loading.dart';
import '../../settings/presentation/widgets/settings_icon_box.dart';
import '../../settings/presentation/widgets/settings_section_card.dart';
import '../session/domain/entities/auth_user.dart';
import '../session/presentation/cubit/auth_session_cubit.dart';
import '../session/presentation/cubit/auth_session_state.dart';
import 'auth_feedback_mapper.dart';

class AccountSettingsSection extends StatelessWidget {
  const AccountSettingsSection({super.key, this.showSectionTitle = true});

  final bool showSectionTitle;

  Future<void> _signOut(BuildContext context) async {
    final cubit = context.read<AuthSessionCubit?>();
    if (cubit != null && cubit.state.busy) return;
    final l10n = context.l10n;
    final confirmed = await AppConfirmationDialog.show(
      context,
      title: l10n.authAccountSignOut,
      message: l10n.authAccountSignOutMessage,
      confirmLabel: l10n.authAccountSignOut,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<AuthSessionCubit?>()?.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthSessionCubit?>();
    if (cubit == null) {
      return _AccountSectionBody(
        user: null,
        busy: false,
        hasPendingDeletion: false,
        showSectionTitle: showSectionTitle,
        onSignOut: () => _signOut(context),
      );
    }
    return AuthFlowListener(
      navigateOnVerifyEmail: false,
      popOnAuthenticated: false,
      child: BlocBuilder<AuthSessionCubit, AuthSessionState>(
        builder: (context, state) => _AccountSectionBody(
          user: state.isAuthenticated ? state.user : null,
          busy: state.busy,
          hasPendingDeletion: state.hasPendingAccountDeletion,
          showSectionTitle: showSectionTitle,
          onSignOut: () => _signOut(context),
        ),
      ),
    );
  }
}

class _AccountSectionBody extends StatelessWidget {
  const _AccountSectionBody({
    required this.user,
    required this.busy,
    required this.hasPendingDeletion,
    required this.showSectionTitle,
    required this.onSignOut,
  });

  final AuthUser? user;
  final bool busy;
  final bool hasPendingDeletion;
  final bool showSectionTitle;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final email = user?.email.trim();
    final signedIn = email != null && email.isNotEmpty;
    final shopName = user?.shopName?.trim();
    final emailVerified = user?.emailVerified ?? false;
    return SettingsSectionCard(
      title: showSectionTitle ? l10n.authAccountTitle : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsIconBox(
                icon: signedIn
                    ? Icons.verified_user_outlined
                    : Icons.person_outline_rounded,
              ),
              SizedBox(width: AppSpacing.compact),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          signedIn
                              ? l10n.authAccountLinkedTitle
                              : l10n.authAccountSignedOutTitle,
                          style: context.textTheme.titleMedium,
                        ),
                        if (signedIn)
                          Container(
                            padding: AppSpacing.badgePadding,
                            decoration: BoxDecoration(
                              color: emailVerified
                                  ? context.appColors.paymentSurface
                                  : context.appColors.creditSurface,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.pillRadius,
                              ),
                            ),
                            child: Text(
                              emailVerified
                                  ? l10n.authAccountVerified
                                  : l10n.authAccountEmailUnverified,
                              style: context.textTheme.labelMedium?.copyWith(
                                color: emailVerified
                                    ? context.appColors.paymentColor
                                    : context.appColors.creditColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xxs),
                    Text(
                      signedIn
                          ? l10n.authAccountLinkedTo(email)
                          : l10n.authAccountSignedOutDescription,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (signedIn &&
                        shopName != null &&
                        shopName.isNotEmpty) ...[
                      SizedBox(height: AppSpacing.xxs),
                      Text(shopName, style: context.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          if (signedIn) ...[
            Material(
              type: MaterialType.transparency,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                enabled: !busy,
                leading: const SettingsIconBox(icon: Icons.logout_rounded),
                title: Text(l10n.authAccountSignOut),
                subtitle: Text(l10n.authAccountLocalOnly),
                trailing: busy
                    ? const DaftariLoading.inline()
                    : Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.chevron_left_rounded
                            : Icons.chevron_right_rounded,
                        size: AppSpacing.iconSmall,
                      ),
                onTap: busy ? null : onSignOut,
              ),
            ),
            Divider(height: AppSpacing.md),
            Material(
              type: MaterialType.transparency,
              child: ListTile(
                key: const ValueKey('settings-delete-account-tile'),
                contentPadding: EdgeInsets.zero,
                enabled: !busy,
                leading: SettingsIconBox(
                  icon: Icons.delete_forever_outlined,
                  backgroundColor: context.appColors.creditSurface,
                  iconColor: context.appColors.creditColor,
                ),
                title: Text(
                  l10n.authAccountDeleteAction,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: context.appColors.creditColor,
                  ),
                ),
                subtitle: Text(
                  hasPendingDeletion
                      ? l10n.authAccountDeletePendingSubtitle
                      : l10n.authAccountDeleteSubtitle,
                ),
                trailing: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  size: AppSpacing.iconSmall,
                  color: context.appColors.creditColor,
                ),
                onTap: busy
                    ? null
                    : () => context.push(AppRoutes.authDeleteAccount),
              ),
            ),
            Divider(height: AppSpacing.md),
            Material(
              type: MaterialType.transparency,
              child: ListTile(
                key: const ValueKey('settings-web-delete-account-tile'),
                contentPadding: EdgeInsets.zero,
                enabled: !busy,
                leading: const SettingsIconBox(icon: Icons.open_in_new_rounded),
                title: Text(l10n.settingsRequestDeletionOnWeb),
                subtitle: Text(l10n.settingsRequestDeletionOnWebSubtitle),
                trailing: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  size: AppSpacing.iconSmall,
                  color: context.colorScheme.onSurfaceVariant,
                ),
                onTap: busy
                    ? null
                    : () => unawaited(openAccountDeletionWithFeedback(context)),
              ),
            ),
          ] else ...[
            if (hasPendingDeletion) ...[
              Material(
                type: MaterialType.transparency,
                child: ListTile(
                  key: const ValueKey('settings-delete-account-recovery-tile'),
                  contentPadding: EdgeInsets.zero,
                  enabled: !busy,
                  leading: SettingsIconBox(
                    icon: Icons.delete_forever_outlined,
                    backgroundColor: context.appColors.creditSurface,
                    iconColor: context.appColors.creditColor,
                  ),
                  title: Text(
                    l10n.deleteAccountPendingTitle,
                    style: context.textTheme.titleMedium?.copyWith(
                      color: context.appColors.creditColor,
                    ),
                  ),
                  subtitle: Text(l10n.authAccountDeletePendingSubtitle),
                  trailing: Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    size: AppSpacing.iconSmall,
                    color: context.appColors.creditColor,
                  ),
                  onTap: busy
                      ? null
                      : () => context.push(AppRoutes.authDeleteAccount),
                ),
              ),
              SizedBox(height: AppSpacing.sm),
            ],
            AppButton(
              label: l10n.authAccountSignIn,
              fullWidth: true,
              onPressed: busy ? null : () => context.push(AppRoutes.authLogin),
            ),
            SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.authAccountCreate,
              variant: AppButtonVariant.secondary,
              fullWidth: true,
              onPressed: busy
                  ? null
                  : () => context.push(AppRoutes.authRegister),
            ),
            Divider(height: AppSpacing.lg),
            Material(
              type: MaterialType.transparency,
              child: ListTile(
                key: const ValueKey('settings-guest-delete-account-tile'),
                contentPadding: EdgeInsets.zero,
                enabled: !busy,
                leading: SettingsIconBox(
                  icon: Icons.delete_forever_outlined,
                  backgroundColor: context.appColors.creditSurface,
                  iconColor: context.appColors.creditColor,
                ),
                title: Text(
                  l10n.authAccountDeleteAction,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: context.appColors.creditColor,
                  ),
                ),
                subtitle: Text(l10n.settingsRequestDeletionOnWeb),
                trailing: Icon(
                  Icons.open_in_new_rounded,
                  size: AppSpacing.iconSmall,
                  color: context.appColors.creditColor,
                ),
                onTap: busy
                    ? null
                    : () => unawaited(openAccountDeletionWithFeedback(context)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
