import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import 'onboarding_illustration_frame.dart';

class OnboardingCustomersIllustration extends StatelessWidget {
  const OnboardingCustomersIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final appColors = context.appColors;

    return OnboardingIllustrationFrame(
      child: Container(
        padding: EdgeInsetsDirectional.all(AppSpacing.compact),
        decoration: BoxDecoration(
          color: appColors.cardPaperSurface,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.tight,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: _SummaryMetric(
                        label: l10n.onboardingSummaryCreditLabel,
                        value: l10n.onboardingSummaryCreditAmount,
                        valueColor: appColors.creditColor,
                      ),
                    ),
                    VerticalDivider(
                      width: AppSpacing.sm,
                      thickness: AppSpacing.hairline,
                      color: colors.outlineVariant,
                    ),
                    Expanded(
                      child: _SummaryMetric(
                        label: l10n.onboardingSummaryPaidLabel,
                        value: l10n.onboardingSummaryPaidAmount,
                        valueColor: appColors.paymentColor,
                      ),
                    ),
                    VerticalDivider(
                      width: AppSpacing.sm,
                      thickness: AppSpacing.hairline,
                      color: colors.outlineVariant,
                    ),
                    Expanded(
                      child: _SummaryMetric(
                        label: l10n.onboardingSummaryRemainingLabel,
                        value: l10n.onboardingSummaryRemainingAmount,
                        valueColor: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            _DemoCustomerRow(
              initial: l10n.onboardingDemoCustomer1Initial,
              name: l10n.onboardingDemoCustomer1Name,
              balanceLabel: l10n.onboardingDemoCustomer1Balance,
              avatarBackground: appColors.creditSurface,
              avatarForeground: appColors.creditColor,
              isPaid: false,
            ),
            Divider(height: AppSpacing.compact, color: colors.outlineVariant),
            _DemoCustomerRow(
              initial: l10n.onboardingDemoCustomer2Initial,
              name: l10n.onboardingDemoCustomer2Name,
              balanceLabel: l10n.onboardingDemoCustomer2Status,
              avatarBackground: appColors.paymentSurface,
              avatarForeground: appColors.paymentColor,
              isPaid: true,
            ),
            Divider(height: AppSpacing.compact, color: colors.outlineVariant),
            _DemoCustomerRow(
              initial: l10n.onboardingDemoCustomer3Initial,
              name: l10n.onboardingDemoCustomer3Name,
              balanceLabel: l10n.onboardingDemoCustomer3Balance,
              avatarBackground: appColors.customersAccentSurface,
              avatarForeground: colors.primary,
              isPaid: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: textTheme.labelSmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xxs),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: textTheme.labelSmall?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _DemoCustomerRow extends StatelessWidget {
  const _DemoCustomerRow({
    required this.initial,
    required this.name,
    required this.balanceLabel,
    required this.avatarBackground,
    required this.avatarForeground,
    required this.isPaid,
  });

  final String initial;
  final String name;
  final String balanceLabel;
  final Color avatarBackground;
  final Color avatarForeground;
  final bool isPaid;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final textTheme = context.textTheme;
    final statusColor = isPaid ? appColors.paymentColor : appColors.creditColor;
    final statusSurface = isPaid
        ? appColors.paymentSurface
        : appColors.creditSurface;

    return Row(
      children: [
        Container(
          width: AppSpacing.pinBadgeSize,
          height: AppSpacing.pinBadgeSize,
          decoration: BoxDecoration(
            color: avatarBackground,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            initial,
            maxLines: 1,
            style: textTheme.labelSmall?.copyWith(
              color: avatarForeground,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: context.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(width: AppSpacing.xs),
        Container(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: statusSurface,
            borderRadius: BorderRadius.circular(AppSpacing.largeRadius),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isPaid) ...[
                Icon(
                  Icons.check_rounded,
                  size: AppSpacing.badgeIcon,
                  color: statusColor,
                ),
                SizedBox(width: AppSpacing.xxs),
              ],
              Text(
                balanceLabel,
                maxLines: 1,
                style: textTheme.labelSmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
