import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import 'onboarding_illustration_frame.dart';

class OnboardingSecurityIllustration extends StatelessWidget {
  const OnboardingSecurityIllustration({super.key});

  static const _pinDotCount = 4;
  static const _filledPinDots = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final appColors = context.appColors;
    final textTheme = context.textTheme;

    return OnboardingIllustrationFrame(
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          top: AppSpacing.compact,
          bottom: AppSpacing.xs,
          start: AppSpacing.xs,
          end: AppSpacing.xs,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.compact,
                AppSpacing.lg,
                AppSpacing.compact,
                AppSpacing.compact,
              ),
              decoration: BoxDecoration(
                color: appColors.cardPaperSurface,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: AppSpacing.controlHeight,
                        height: AppSpacing.controlHeight,
                        decoration: BoxDecoration(
                          color: appColors.lockAccentSurface,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radius,
                          ),
                          border: Border.all(
                            color: colors.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.shield_rounded,
                              size: AppSpacing.lg + AppSpacing.xs,
                              color: colors.primary,
                            ),
                            Icon(
                              Icons.lock_rounded,
                              size: AppSpacing.badgeIcon,
                              color: colors.onPrimary,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: AppSpacing.compact),
                      Container(
                        width: AppSpacing.settingsBadgeSize,
                        height: AppSpacing.settingsBadgeSize,
                        decoration: BoxDecoration(
                          color: appColors.lockKeySurface,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.outlineVariant),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.fingerprint_rounded,
                          size: AppSpacing.icon,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.onboardingSecurityTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pinDotCount, (index) {
                      final filled = index < _filledPinDots;
                      return Container(
                        width: AppSpacing.indicatorDot,
                        height: AppSpacing.indicatorDot,
                        margin: EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: filled
                              ? colors.primary
                              : appColors.lockKeySurface,
                          border: Border.all(
                            color: filled
                                ? colors.primary
                                : colors.outlineVariant,
                          ),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: AppSpacing.compact),
                  CustomPaint(
                    painter: _DashedRoundedRectPainter(
                      color: colors.outline,
                      radius: AppSpacing.radius,
                      strokeWidth: AppSpacing.hairline,
                    ),
                    child: Padding(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.compact,
                        vertical: AppSpacing.tight,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_upload_outlined,
                            size: AppSpacing.authBadgeIcon,
                            color: colors.onSurfaceVariant,
                          ),
                          SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              l10n.onboardingOptionalCloudBackup,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              top: -AppSpacing.compact,
              end: -AppSpacing.xs,
              child: OnboardingIllustrationBadge(
                label: l10n.onboardingOfflineBadge,
                icon: Icons.cloud_off_rounded,
                filled: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashLength = 5.0;
    const gapLength = 4.0;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashLength, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRoundedRectPainter oldDelegate) =>
      color != oldDelegate.color ||
      radius != oldDelegate.radius ||
      strokeWidth != oldDelegate.strokeWidth;
}
