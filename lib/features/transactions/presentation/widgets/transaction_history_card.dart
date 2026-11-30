import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import '../../../../core/utils/app_date_utils.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../../core/widgets/app_confirmation_dialog.dart';
import '../../../../core/widgets/daftari_loading.dart';
import '../../domain/entities/transaction_entity.dart';
import '../cubit/customer_transactions_cubit.dart';

class TransactionHistoryCard extends StatelessWidget {
  const TransactionHistoryCard({
    super.key,
    required this.entry,
    required this.balance,
    required this.deleting,
    this.isDeletingEntry = false,
  });

  final TransactionEntity entry;
  final String balance;
  final bool deleting;
  final bool isDeletingEntry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final credit = entry.type == TransactionType.credit;
    final color = credit
        ? context.appColors.creditColor
        : context.appColors.paymentColor;
    final badgeLabel = credit
        ? l10n.transactionCreditBadge
        : l10n.transactionPaymentBadge;
    final amountText =
        '${credit ? '-' : '+'}${MoneyUtils.formatPiasters(entry.amountPiasters, locale: locale)}';
    final timeText = AppDateUtils.formatTime(
      entry.transactionDate,
      locale: locale,
    );
    final balanceText = '${l10n.transactionBalance}: $balance';
    final hasNote = entry.note != null && entry.note!.isNotEmpty;

    final badgeStyle =
        context.textTheme.labelMedium?.copyWith(color: color) ??
        TextStyle(color: color);
    final amountStyle =
        context.textTheme.labelLarge?.copyWith(color: color) ??
        TextStyle(color: color);
    final metaColor = context.colorScheme.onSurfaceVariant;
    final metaStyle = context.textTheme.bodySmall?.copyWith(color: metaColor);

    final badge = Container(
      key: ValueKey('transaction-badge-${entry.id}'),
      padding: AppSpacing.badgePadding,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      ),
      child: Text(badgeLabel, style: badgeStyle),
    );

    final amountWidget = Text(
      amountText,
      key: ValueKey('transaction-amount-${entry.id}'),
      textAlign: TextAlign.end,
      style: amountStyle,
    );

    final actionSize = math.max(
      kMinInteractiveDimension,
      AppSpacing.controlHeight,
    );

    final trailingSlot = SizedBox.square(
      key: ValueKey('transaction-trailing-${entry.id}'),
      dimension: actionSize,
      child: isDeletingEntry
          ? const Center(child: DaftariLoading.inline())
          : PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              enabled: !deleting,
              onSelected: (action) async {
                if (action == 'edit') {
                  context.pushNamed(
                    AppRoutes.transactionEditName,
                    pathParameters: {'id': entry.id},
                  );
                } else {
                  final cubit = context.read<CustomerTransactionsCubit>();
                  final confirmed = await AppConfirmationDialog.show(
                    context,
                    title: l10n.transactionDeleteAction,
                    message: l10n.transactionDeleteMessage,
                    confirmLabel: l10n.transactionDeleteAction,
                    isDestructive: true,
                  );
                  if (confirmed && context.mounted) {
                    await cubit.delete(entry.id);
                  }
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Text(l10n.transactionEditAction),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(l10n.transactionDeleteAction),
                ),
              ],
            ),
    );

    final timeGroup = Row(
      key: ValueKey('transaction-time-${entry.id}'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.access_time, size: AppSpacing.iconSmall, color: metaColor),
        SizedBox(width: AppSpacing.xs),
        Flexible(child: Text(timeText, style: metaStyle)),
      ],
    );

    return Card(
      child: Padding(
        padding: AppSpacing.customersCardPadding,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final badgeWidth =
                _measureSingleLineWidth(
                  context,
                  badgeLabel,
                  style: badgeStyle,
                ) +
                AppSpacing.badgePadding.horizontal;
            final amountWidth = _measureSingleLineWidth(
              context,
              amountText,
              style: amountStyle,
            );
            final headerFitsInline =
                badgeWidth +
                    AppSpacing.sm +
                    amountWidth +
                    AppSpacing.xs +
                    actionSize <=
                constraints.maxWidth;
            final secondLineInset =
                amountWidth + AppSpacing.xs + actionSize <= constraints.maxWidth
                ? actionSize + AppSpacing.xs
                : 0.0;

            final timeWidth =
                AppSpacing.iconSmall +
                AppSpacing.xs +
                _measureSingleLineWidth(context, timeText, style: metaStyle);
            final balanceWidth = _measureSingleLineWidth(
              context,
              balanceText,
              style: metaStyle,
            );
            final metaFitsInline =
                timeWidth + AppSpacing.sm + balanceWidth <=
                constraints.maxWidth;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (headerFitsInline)
                  Row(
                    children: [
                      badge,
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: amountWidget,
                        ),
                      ),
                      SizedBox(width: AppSpacing.xs),
                      trailingSlot,
                    ],
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: badge,
                        ),
                      ),
                      SizedBox(width: AppSpacing.xs),
                      trailingSlot,
                    ],
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Padding(
                    padding: EdgeInsetsDirectional.only(end: secondLineInset),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: amountWidget,
                    ),
                  ),
                ],
                if (hasNote) ...[
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    entry.note!,
                    key: ValueKey('transaction-note-${entry.id}'),
                    textAlign: TextAlign.start,
                    style: context.textTheme.bodyMedium,
                  ),
                ],
                SizedBox(height: AppSpacing.sm),
                if (metaFitsInline)
                  Row(
                    children: [
                      timeGroup,
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          balanceText,
                          key: ValueKey('transaction-balance-${entry.id}'),
                          textAlign: TextAlign.end,
                          style: metaStyle,
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: timeGroup,
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        balanceText,
                        key: ValueKey('transaction-balance-${entry.id}'),
                        textAlign: TextAlign.start,
                        style: metaStyle,
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

double _measureSingleLineWidth(
  BuildContext context,
  String text, {
  TextStyle? style,
}) {
  if (text.isEmpty) return 0;
  final resolvedStyle = DefaultTextStyle.of(context).style.merge(style);
  final painter = TextPainter(
    text: TextSpan(text: text, style: resolvedStyle),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width.ceilToDouble();
  painter.dispose();
  return width;
}
