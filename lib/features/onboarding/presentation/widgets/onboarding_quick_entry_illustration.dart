import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import 'onboarding_illustration_frame.dart';

class OnboardingQuickEntryIllustration extends StatelessWidget {
  const OnboardingQuickEntryIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final appColors = context.appColors;
    final textTheme = context.textTheme;
    final quickAmounts = [
      (label: l10n.onboardingQuickAmount50, selected: false),
      (label: l10n.onboardingQuickAmount100, selected: false),
      (label: l10n.onboardingQuickAmount200, selected: true),
      (label: l10n.onboardingQuickAmount500, selected: false),
    ];

    return OnboardingIllustrationFrame(
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.compact,
          horizontal: AppSpacing.xs,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.compact,
                AppSpacing.cardInset,
                AppSpacing.compact,
                AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: appColors.cardPaperSurface,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        color: colors.primary,
                        size: AppSpacing.iconSmall,
                      ),
                      SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          l10n.onboardingQuickEntry,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          l10n.onboardingInstantPayment,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: appColors.paymentColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.radius),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: AppSpacing.authBadgeIcon,
                          color: colors.onSurfaceVariant,
                        ),
                        SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            l10n.onboardingSampleCustomer,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            l10n.onboardingSampleAmount,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: appColors.creditColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      for (var i = 0; i < quickAmounts.length; i++) ...[
                        if (i > 0) SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _QuickAmountChip(
                            label: quickAmounts[i].label,
                            selected: quickAmounts[i].selected,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.tight,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(AppSpacing.radius),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          size: AppSpacing.authBadgeIcon,
                          color: colors.onPrimary,
                        ),
                        SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            l10n.onboardingQuickSaveAction,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              top: -AppSpacing.compact,
              end: -AppSpacing.xs,
              child: OnboardingIllustrationBadge(
                label: l10n.onboardingSaved,
                icon: Icons.check_circle,
                filled: true,
              ),
            ),
            PositionedDirectional(
              bottom: -AppSpacing.compact,
              start: -AppSpacing.xs,
              child: OnboardingIllustrationBadge(
                label: l10n.onboardingSeconds,
                icon: Icons.timer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAmountChip extends StatelessWidget {
  const _QuickAmountChip({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: selected ? colors.primary : colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        border: Border.all(
          color: selected ? colors.primary : colors.outlineVariant,
        ),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: context.textTheme.labelSmall?.copyWith(
              color: selected ? colors.onPrimary : colors.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
