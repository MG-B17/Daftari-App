import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import 'settings_icon_box.dart';

class InfoSectionCard extends StatelessWidget {
  const InfoSectionCard({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.bullets = const [],
    this.child,
    this.iconBackgroundColor,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? body;
  final List<String> bullets;
  final Widget? child;
  final Color? iconBackgroundColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final secondaryTextStyle = context.textTheme.bodyMedium?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
      height: 1.5,
    );

    return Container(
      width: double.infinity,
      padding: AppSpacing.authCardPadding,
      decoration: BoxDecoration(
        color: context.appColors.cardPaperSurface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: context.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SettingsIconBox(
                icon: icon,
                backgroundColor: iconBackgroundColor,
                iconColor: iconColor,
              ),
              SizedBox(width: AppSpacing.compact),
              Expanded(
                child: Text(title, style: context.textTheme.titleMedium),
              ),
            ],
          ),
          if (body != null) ...[
            SizedBox(height: AppSpacing.compact),
            Text(body!, style: secondaryTextStyle),
          ],
          if (bullets.isNotEmpty) ...[
            SizedBox(height: AppSpacing.compact),
            for (var i = 0; i < bullets.length; i++) ...[
              if (i > 0) SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      top: AppSpacing.sm,
                      end: AppSpacing.sm,
                    ),
                    child: Container(
                      width: AppSpacing.tight,
                      height: AppSpacing.tight,
                      decoration: BoxDecoration(
                        color: context.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(child: Text(bullets[i], style: secondaryTextStyle)),
                ],
              ),
            ],
          ],
          if (child != null) ...[SizedBox(height: AppSpacing.compact), child!],
        ],
      ),
    );
  }
}
