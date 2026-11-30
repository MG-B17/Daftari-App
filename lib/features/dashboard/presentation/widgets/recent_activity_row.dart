import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/string_extensions.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import '../../../../core/utils/app_date_utils.dart';
import '../../domain/entities/recent_activity_entity.dart';

class RecentActivityRow extends StatelessWidget {
  const RecentActivityRow({
    super.key,
    required this.activity,
    required this.onTap,
  });

  final RecentActivityEntity activity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final color = activity.isCredit
        ? context.appColors.creditColor
        : context.appColors.paymentColor;
    final formattedAmount = context.formatMoney(activity.amountPiasters);
    final formattedDate = l10n
        .dashboardActivityDate(
          AppDateUtils.relativeDay(activity.transactionDate, locale: locale),
          AppDateUtils.formatTime(activity.transactionDate, locale: locale),
        )
        .toWesternDigits;
    final badgeLabel = activity.isCredit
        ? l10n.transactionCreditBadge
        : l10n.transactionPaymentBadge;
    final trimmedNote = activity.note?.trim();
    final hasNote = trimmedNote != null && trimmedNote.isNotEmpty;

    final defaultStyle = DefaultTextStyle.of(context).style;
    final nameStyle = defaultStyle.merge(context.textTheme.titleSmall);
    final amountStyle = defaultStyle.merge(
      context.textTheme.titleMedium?.copyWith(color: color),
    );
    final dateStyle = defaultStyle.merge(
      context.textTheme.bodySmall?.copyWith(
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
    final badgeStyle = defaultStyle.merge(
      context.textTheme.labelMedium?.copyWith(color: color),
    );
    final noteStyle = defaultStyle.merge(
      context.textTheme.bodySmall?.copyWith(
        color: context.colorScheme.onSurfaceVariant,
      ),
    );

    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final scaleFactor = textScaler.scale(14) / 14;
    final minStartWidth = 88.0 * scaleFactor.clamp(1.0, 1.5);
    final horizontalGap = AppSpacing.sm;

    final badge = Container(
      key: ValueKey('recent-activity-badge-${activity.id}'),
      padding: AppSpacing.badgePadding,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      ),
      child: Text(badgeLabel, maxLines: 1, softWrap: false, style: badgeStyle),
    );

    final amountText = Text(
      formattedAmount,
      key: ValueKey('recent-activity-amount-${activity.id}'),
      maxLines: 1,
      softWrap: false,
      style: amountStyle,
    );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: AppSpacing.dashboardCardPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: AppSpacing.dashboardActivityIconBox,
              height: AppSpacing.dashboardActivityIconBox,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .16),
                shape: BoxShape.circle,
              ),
              child: Icon(
                activity.isCredit ? Icons.arrow_downward : Icons.check,
                size: AppSpacing.iconSmall,
                color: color,
              ),
            ),
            SizedBox(width: AppSpacing.compact),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxWidth = constraints.maxWidth;
                  final nameWidth = _measureLineWidth(
                    text: activity.customerName,
                    style: nameStyle,
                    textDirection: textDirection,
                    textScaler: textScaler,
                  );
                  final amountWidth = _measureLineWidth(
                    text: formattedAmount,
                    style: amountStyle,
                    textDirection: textDirection,
                    textScaler: textScaler,
                  );
                  final dateWidth = _measureLineWidth(
                    text: formattedDate,
                    style: dateStyle,
                    textDirection: textDirection,
                    textScaler: textScaler,
                  );
                  final badgeWidth =
                      _measureLineWidth(
                        text: badgeLabel,
                        style: badgeStyle,
                        textDirection: textDirection,
                        textScaler: textScaler,
                      ) +
                      AppSpacing.badgePadding.horizontal;

                  final inlineHeader =
                      amountWidth +
                          horizontalGap +
                          math.min(nameWidth, minStartWidth) <=
                      maxWidth;
                  final inlineMeta =
                      badgeWidth +
                          horizontalGap +
                          math.min(dateWidth, minStartWidth) <=
                      maxWidth;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (inlineHeader)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              child: Text(
                                activity.customerName,
                                key: ValueKey(
                                  'recent-activity-customer-${activity.id}',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: nameStyle,
                              ),
                            ),
                            SizedBox(width: horizontalGap),
                            amountText,
                          ],
                        )
                      else ...[
                        Text(
                          activity.customerName,
                          key: ValueKey(
                            'recent-activity-customer-${activity.id}',
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: nameStyle,
                        ),
                        SizedBox(height: AppSpacing.xxs),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerEnd,
                            child: amountText,
                          ),
                        ),
                      ],
                      SizedBox(height: AppSpacing.xs),
                      if (inlineMeta)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                formattedDate,
                                key: ValueKey(
                                  'recent-activity-date-${activity.id}',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: dateStyle,
                              ),
                            ),
                            SizedBox(width: horizontalGap),
                            badge,
                          ],
                        )
                      else ...[
                        Text(
                          formattedDate,
                          key: ValueKey('recent-activity-date-${activity.id}'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: dateStyle,
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerEnd,
                            child: badge,
                          ),
                        ),
                      ],
                      if (hasNote) ...[
                        SizedBox(height: AppSpacing.xs),
                        Text(
                          trimmedNote,
                          key: ValueKey('recent-activity-note-${activity.id}'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: noteStyle,
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static double _measureLineWidth({
    required String text,
    required TextStyle style,
    required TextDirection textDirection,
    required TextScaler textScaler,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}
