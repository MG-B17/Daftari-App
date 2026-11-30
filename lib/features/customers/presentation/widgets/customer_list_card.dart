import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import '../../../../core/utils/money_utils.dart';
import '../../domain/entities/customer_entity.dart';

class CustomerListCard extends StatelessWidget {
  const CustomerListCard({required this.customer, this.onTap, super.key});

  final CustomerEntity customer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final owes = customer.balancePiasters > 0;
    final formattedBalance = MoneyUtils.formatPiasters(
      customer.balancePiasters,
      locale: Localizations.localeOf(context).languageCode,
    );
    final statusLabel = owes
        ? context.l10n.customersOwes
        : context.l10n.customersSettled;
    final balanceStyle = context.textTheme.titleSmall?.copyWith(
      color: owes ? context.colorScheme.error : context.appColors.paymentColor,
    );

    final avatar = CircleAvatar(
      radius: AppSpacing.customersAvatarRadius,
      backgroundColor: context.appColors.customersAccentSurface,
      child: Text(customer.name.characters.first),
    );
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(customer.name, style: context.textTheme.titleSmall),
        Text(customer.phone ?? '', textDirection: TextDirection.ltr),
      ],
    );
    final balanceText = Text(formattedBalance, style: balanceStyle);
    final statusText = Text(statusLabel);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: AppSpacing.borderRadius,
        onTap:
            onTap ??
            () => context.pushNamed(
              AppRoutes.customerDetailsName,
              pathParameters: {'id': customer.id},
            ),
        child: Padding(
          padding: AppSpacing.customersCardPadding,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final trailingWidth = math.max(
                _measureSingleLineWidth(
                  context,
                  formattedBalance,
                  style: balanceStyle,
                ),
                _measureSingleLineWidth(context, statusLabel),
              );
              final inlineMinWidth =
                  AppSpacing.customersAvatarRadius * 2 +
                  AppSpacing.compact +
                  AppSpacing.xxl * 2 +
                  AppSpacing.sm +
                  trailingWidth;
              if (inlineMinWidth <= constraints.maxWidth) {
                return Row(
                  children: [
                    avatar,
                    SizedBox(width: AppSpacing.compact),
                    Expanded(child: identity),
                    SizedBox(width: AppSpacing.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [balanceText, statusText],
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      avatar,
                      SizedBox(width: AppSpacing.compact),
                      Expanded(child: identity),
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [balanceText, statusText],
                  ),
                ],
              );
            },
          ),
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
