import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/routing/app_routes.dart';
import '../../../../../core/theme/spacing/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/app_confirmation_dialog.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../../core/widgets/daftari_loading.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import '../../../../backup/presentation/widgets/backup_account_card.dart';
import '../../../widgets/auth_card.dart';
import '../../../widgets/auth_note.dart';
import '../../../widgets/auth_password_field.dart';
import '../../domain/entities/account_deletion_entities.dart';
import '../cubit/delete_account_cubit.dart';
import '../cubit/delete_account_state.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _passwordController = TextEditingController();
  bool _hasPoppedOnComplete = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onPasswordChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<DeleteAccountCubit?>();
      if (cubit != null && cubit.state.phase == DeleteAccountPhase.loading) {
        unawaited(cubit.load());
      }
    });
  }

  void _onPasswordChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordChanged);
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _confirmAndSubmit(
    BuildContext context,
    DeleteAccountState state,
  ) async {
    final cubit = context.read<DeleteAccountCubit?>();
    if (cubit == null || !state.canSubmit(_passwordController.text)) return;

    final l10n = context.l10n;
    final confirmMessage = switch (state.requiresLocalChoice
        ? state.selectedChoice
        : AccountDeletionLocalChoice.none) {
      AccountDeletionLocalChoice.keepOfflineCopy =>
        l10n.deleteAccountConfirmKeepMessage,
      AccountDeletionLocalChoice.eraseLocalLedger =>
        l10n.deleteAccountConfirmEraseMessage,
      _ => l10n.deleteAccountConfirmCloudOnlyMessage,
    };

    final confirmed = await AppConfirmationDialog.show(
      context,
      title: l10n.deleteAccountConfirmTitle,
      message: confirmMessage,
      confirmLabel: l10n.deleteAccountActionButton,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    await cubit.submitDeletion(password: _passwordController.text);
  }

  void _handleCompleted(BuildContext context) {
    if (_hasPoppedOnComplete || !mounted) return;
    _hasPoppedOnComplete = true;
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(AppRoutes.settings);
      }
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<DeleteAccountCubit?>();
    if (cubit == null) {
      return AppScaffold(
        title: l10n.deleteAccountTitle,
        body: AuthNote(
          icon: Icons.person_off_outlined,
          message: l10n.deleteAccountUnavailableMessage,
        ),
      );
    }

    return BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
      listenWhen: (previous, current) =>
          previous.phase != current.phase &&
          current.phase == DeleteAccountPhase.completed,
      listener: (context, _) => _handleCompleted(context),
      builder: (context, state) => AppScaffold(
        title: l10n.deleteAccountTitle,
        body: _buildBody(context, cubit, state),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    DeleteAccountCubit cubit,
    DeleteAccountState state,
  ) {
    final l10n = context.l10n;
    switch (state.phase) {
      case DeleteAccountPhase.loading:
        return const Center(child: DaftariLoading());

      case DeleteAccountPhase.completed:
        return const SizedBox.shrink();

      case DeleteAccountPhase.unavailable:
        return ListView(
          children: [
            AuthNote(
              icon: Icons.person_off_outlined,
              message: state.error == DeleteAccountError.unconfigured
                  ? l10n.authErrorUnconfigured
                  : l10n.deleteAccountUnavailableMessage,
            ),
          ],
        );

      case DeleteAccountPhase.error:
        return ListView(
          children: [
            AuthNote(
              icon: Icons.error_outline_rounded,
              message: _errorMessage(l10n, state.error),
            ),
            SizedBox(height: AppSpacing.md),
            AppButton(
              label: l10n.retry,
              fullWidth: true,
              onPressed: () => unawaited(cubit.load()),
            ),
          ],
        );

      case DeleteAccountPhase.pendingRecovery:
        return _buildPendingRecoveryBody(context, cubit, state);

      case DeleteAccountPhase.ready:
      case DeleteAccountPhase.submitting:
        return _buildReadyBody(context, cubit, state);
    }
  }

  Widget _buildReadyBody(
    BuildContext context,
    DeleteAccountCubit cubit,
    DeleteAccountState state,
  ) {
    final l10n = context.l10n;
    final deletionContext = state.context;
    final user = deletionContext?.user;
    final password = _passwordController.text;

    return ListView(
      children: [
        BackupAccountCard(shopName: user?.shopName, email: user?.email),
        SizedBox(height: AppSpacing.md),
        _InfoEffectsCard(
          key: const ValueKey('delete-account-cloud-effects-card'),
          icon: Icons.cloud_off_rounded,
          iconColor: context.appColors.creditColor,
          title: l10n.deleteAccountCloudEffectTitle,
          bullets: [
            l10n.deleteAccountCloudBackupsEffect,
            l10n.deleteAccountUnsyncedEffect,
          ],
        ),
        SizedBox(height: AppSpacing.md),
        _InfoEffectsCard(
          key: const ValueKey('delete-account-other-data-card'),
          icon: Icons.devices_other_rounded,
          iconColor: context.colorScheme.primary,
          title: l10n.deleteAccountOtherDataTitle,
          bullets: [
            l10n.deleteAccountOtherDevicesEffect,
            l10n.deleteAccountSharedStatementsEffect,
          ],
        ),
        SizedBox(height: AppSpacing.md),
        if (state.requiresLocalChoice) ...[
          _LocalChoiceSection(state: state, onSelect: cubit.selectLocalChoice),
          SizedBox(height: AppSpacing.md),
        ] else ...[
          AuthNote(
            key: const ValueKey('delete-account-local-untouched-note'),
            icon: Icons.info_outline_rounded,
            message: l10n.deleteAccountLocalLedgerUntouchedNotice,
          ),
          SizedBox(height: AppSpacing.md),
        ],
        AuthCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthPasswordField(
                key: const ValueKey('delete-account-password-field'),
                label: l10n.deleteAccountPasswordSectionTitle,
                hintText: l10n.deleteAccountPasswordHint,
                controller: _passwordController,
                isRequired: true,
                enabled: !state.isBusy,
                textInputAction: TextInputAction.done,
              ),
              if (state.error != DeleteAccountError.none) ...[
                SizedBox(height: AppSpacing.sm),
                _ErrorBanner(
                  key: const ValueKey('delete-account-error-banner'),
                  message: _errorMessage(l10n, state.error),
                ),
              ],
              SizedBox(height: AppSpacing.md),
              AppButton(
                key: const ValueKey('delete-account-submit-button'),
                label: l10n.deleteAccountActionButton,
                variant: AppButtonVariant.danger,
                icon: Icons.delete_forever_outlined,
                fullWidth: true,
                isLoading: state.phase == DeleteAccountPhase.submitting,
                onPressed: state.canSubmit(password)
                    ? () => unawaited(_confirmAndSubmit(context, state))
                    : null,
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.xl),
      ],
    );
  }

  Widget _buildPendingRecoveryBody(
    BuildContext context,
    DeleteAccountCubit cubit,
    DeleteAccountState state,
  ) {
    final l10n = context.l10n;
    final pending = state.context?.pendingDeletion;
    final recordedChoice = pending?.localChoice ?? state.selectedChoice;
    final isExpired =
        state.retryReason == AccountDeletionRetryReason.confirmationExpired;
    final needsPassword =
        state.retryReason == AccountDeletionRetryReason.invalidPassword ||
        state.retryReason == AccountDeletionRetryReason.sessionExpired;
    final choiceLabel = switch (recordedChoice) {
      AccountDeletionLocalChoice.keepOfflineCopy =>
        l10n.deleteAccountKeepOptionTitle,
      AccountDeletionLocalChoice.eraseLocalLedger =>
        l10n.deleteAccountEraseOptionTitle,
      _ => l10n.deleteAccountLocalLedgerUntouchedNotice,
    };

    return ListView(
      children: [
        if (pending != null) ...[
          BackupAccountCard(
            shopName: state.context?.user?.shopName,
            email: pending.email,
          ),
          SizedBox(height: AppSpacing.md),
        ],
        Container(
          key: const ValueKey('delete-account-pending-recovery-card'),
          width: double.infinity,
          padding: AppSpacing.authCardPadding,
          decoration: BoxDecoration(
            color: context.appColors.creditSurface,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(
              color: context.appColors.creditColor,
              width: AppSpacing.selectedStroke,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: context.appColors.creditColor,
                    size: AppSpacing.iconMedium,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.deleteAccountPendingTitle,
                      style: context.textTheme.titleMedium?.copyWith(
                        color: context.appColors.creditColor,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                l10n.deleteAccountPendingMessage,
                style: context.textTheme.bodyMedium,
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                l10n.deleteAccountPendingRecordedChoice(choiceLabel),
                key: const ValueKey('delete-account-recorded-choice-label'),
                style: context.textTheme.labelLarge,
              ),
              if (needsPassword) ...[
                SizedBox(height: AppSpacing.md),
                AuthPasswordField(
                  key: const ValueKey('delete-account-recovery-password-field'),
                  label: l10n.deleteAccountPasswordSectionTitle,
                  hintText: l10n.deleteAccountPasswordHint,
                  controller: _passwordController,
                  isRequired: true,
                  enabled: !state.isBusy,
                  textInputAction: TextInputAction.done,
                ),
              ],
              if (state.error != DeleteAccountError.none) ...[
                SizedBox(height: AppSpacing.sm),
                _ErrorBanner(
                  key: const ValueKey('delete-account-error-banner'),
                  message: _errorMessage(l10n, state.error),
                ),
              ],
              SizedBox(height: AppSpacing.md),
              AppButton(
                key: const ValueKey('delete-account-retry-button'),
                label: l10n.deleteAccountPendingRetryButton,
                variant: AppButtonVariant.danger,
                icon: Icons.refresh_rounded,
                fullWidth: true,
                isLoading: state.phase == DeleteAccountPhase.submitting,
                onPressed:
                    state.isBusy ||
                        isExpired ||
                        (needsPassword && _passwordController.text.isEmpty)
                    ? null
                    : () => unawaited(
                        cubit.retryPending(
                          password: _passwordController.text.isEmpty
                              ? null
                              : _passwordController.text,
                        ),
                      ),
              ),
              SizedBox(height: AppSpacing.sm),
              AppButton(
                key: const ValueKey('delete-account-cancel-pending-button'),
                label: l10n.deleteAccountPendingCancelButton,
                variant: AppButtonVariant.outlined,
                fullWidth: true,
                isLoading: state.isCancellingPending,
                onPressed: state.isBusy
                    ? null
                    : () => unawaited(cubit.cancelPending()),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.xl),
      ],
    );
  }

  static String _errorMessage(
    AppLocalizations l10n,
    DeleteAccountError error,
  ) => switch (error) {
    DeleteAccountError.invalidPassword =>
      l10n.deleteAccountErrorInvalidPassword,
    DeleteAccountError.busy => l10n.deleteAccountErrorBusy,
    DeleteAccountError.network => l10n.deleteAccountErrorUnconfirmed,
    DeleteAccountError.auth => l10n.authErrorAuth,
    DeleteAccountError.confirmationExpired =>
      l10n.deleteAccountErrorConfirmationExpired,
    DeleteAccountError.unconfigured => l10n.authErrorUnconfigured,
    DeleteAccountError.none ||
    DeleteAccountError.generic => l10n.authErrorGeneric,
  };
}

class _InfoEffectsCard extends StatelessWidget {
  const _InfoEffectsCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.bullets,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final List<String> bullets;

  @override
  Widget build(BuildContext context) => AuthCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: AppSpacing.iconMedium),
            SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(title, style: context.textTheme.titleMedium)),
          ],
        ),
        SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < bullets.length; i++) ...[
          if (i > 0) SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '• ',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              Expanded(
                child: Text(
                  bullets[i],
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}

class _LocalChoiceSection extends StatelessWidget {
  const _LocalChoiceSection({required this.state, required this.onSelect});

  final DeleteAccountState state;
  final ValueChanged<AccountDeletionLocalChoice> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final deletionContext = state.context;
    return AuthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.deleteAccountLocalChoiceTitle,
            style: context.textTheme.titleMedium,
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            l10n.deleteAccountLocalChoiceHint,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          if (deletionContext != null &&
              deletionContext.hasLocalLedgerData) ...[
            SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Text(
                  l10n.restoreCustomersCount(deletionContext.customerCount),
                  style: context.textTheme.labelMedium,
                ),
                Text(
                  l10n.restoreTransactionsCount(
                    deletionContext.transactionCount,
                  ),
                  style: context.textTheme.labelMedium,
                ),
                if (deletionContext.pendingChangesCount > 0)
                  Text(
                    l10n.backupPendingChanges(
                      deletionContext.pendingChangesCount,
                    ),
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.appColors.creditColor,
                    ),
                  ),
              ],
            ),
          ],
          SizedBox(height: AppSpacing.md),
          _ChoiceOptionCard(
            key: const ValueKey('delete-account-choice-keep'),
            title: l10n.deleteAccountKeepOptionTitle,
            subtitle: l10n.deleteAccountKeepOptionSubtitle,
            selected:
                state.selectedChoice ==
                AccountDeletionLocalChoice.keepOfflineCopy,
            destructive: false,
            enabled: !state.isBusy,
            onTap: () => onSelect(AccountDeletionLocalChoice.keepOfflineCopy),
          ),
          SizedBox(height: AppSpacing.sm),
          _ChoiceOptionCard(
            key: const ValueKey('delete-account-choice-erase'),
            title: l10n.deleteAccountEraseOptionTitle,
            subtitle: l10n.deleteAccountEraseOptionSubtitle,
            selected:
                state.selectedChoice ==
                AccountDeletionLocalChoice.eraseLocalLedger,
            destructive: true,
            enabled: !state.isBusy,
            onTap: () => onSelect(AccountDeletionLocalChoice.eraseLocalLedger),
          ),
          if (deletionContext?.hasAppLockEnabled == true) ...[
            SizedBox(height: AppSpacing.md),
            AuthNote(
              key: const ValueKey('delete-account-app-lock-note'),
              icon: Icons.lock_outline_rounded,
              message: l10n.deleteAccountAppLockPreservedNote,
            ),
          ],
        ],
      ),
    );
  }
}

class _ChoiceOptionCard extends StatelessWidget {
  const _ChoiceOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.destructive,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final bool destructive;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accentColor = destructive
        ? context.appColors.creditColor
        : context.colorScheme.primary;
    final fillColor = selected
        ? (destructive
              ? context.appColors.creditSurface
              : context.colorScheme.primaryContainer.withValues(alpha: 0.4))
        : context.colorScheme.surface;
    final borderColor = selected ? accentColor : context.colorScheme.outline;

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: fillColor,
        borderRadius: AppSpacing.settingsOptionRadius,
        child: InkWell(
          borderRadius: AppSpacing.settingsOptionRadius,
          onTap: enabled ? onTap : null,
          child: Container(
            width: double.infinity,
            padding: AppSpacing.settingsOptionPadding,
            decoration: BoxDecoration(
              borderRadius: AppSpacing.settingsOptionRadius,
              border: Border.all(
                color: borderColor,
                width: selected
                    ? AppSpacing.selectedStroke
                    : AppSpacing.hairline,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: AppSpacing.xxs),
                  child: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: AppSpacing.settingsRadioSize,
                    color: selected
                        ? accentColor
                        : context.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: selected && destructive ? accentColor : null,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        subtitle,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: AppSpacing.authNotePadding,
    decoration: BoxDecoration(
      color: context.appColors.creditSurface,
      borderRadius: AppSpacing.settingsOptionRadius,
      border: Border.all(color: context.appColors.creditColor),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.error_outline_rounded,
          color: context.appColors.creditColor,
          size: AppSpacing.iconSmall,
        ),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            message,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.appColors.creditColor,
            ),
          ),
        ),
      ],
    ),
  );
}
