import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/gradients/app_gradients.dart';
import '../../../../core/theme/spacing/app_spacing.dart';

class OnboardingIllustrationFrame extends StatelessWidget {
  const OnboardingIllustrationFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return ExcludeSemantics(
      child: MediaQuery.withClampedTextScaling(
        minScaleFactor: 1,
        maxScaleFactor: 1.2,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final frameWidth = constraints.hasBoundedWidth
                ? constraints.maxWidth
                : AppSpacing.onboardingCardWidth;
            final frameHeight = constraints.hasBoundedHeight
                ? constraints.maxHeight
                : AppSpacing.onboardingCardHeight;
            final canvasWidth = (frameWidth - AppSpacing.md * 2)
                .clamp(248.0, 320.0)
                .toDouble();
            return Container(
              width: frameWidth,
              height: frameHeight,
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.largeRadius),
                border: Border.all(color: colors.outlineVariant),
                gradient: AppGradients.onboardingCard(context),
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(width: canvasWidth, child: child),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class OnboardingIllustrationBadge extends StatelessWidget {
  const OnboardingIllustrationBadge({
    super.key,
    required this.label,
    required this.icon,
    this.filled = false,
    this.iconColor,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final resolvedIconColor =
        iconColor ??
        (filled ? colors.onPrimary : context.appColors.warningColor);
    return Container(
      padding: AppSpacing.badgePadding,
      decoration: BoxDecoration(
        color: filled ? colors.primary : colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.largeRadius),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: [AppSpacing.badgeShadow],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSpacing.badgeIcon, color: resolvedIconColor),
          SizedBox(width: AppSpacing.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.labelSmall?.copyWith(
              color: filled ? colors.onPrimary : colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
