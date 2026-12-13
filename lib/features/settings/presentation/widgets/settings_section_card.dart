import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/spacing/app_spacing.dart';

class SettingsSectionCard extends StatelessWidget {
  const SettingsSectionCard({super.key, this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sectionTitle = title;
    final card = Container(
      width: double.infinity,
      padding: AppSpacing.settingsCardPadding,
      decoration: BoxDecoration(
        color: context.appColors.cardPaperSurface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: context.colorScheme.outline),
      ),
      child: child,
    );

    if (sectionTitle == null) return card;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppSpacing.settingsSectionTitlePadding,
          child: Text(sectionTitle, style: context.textTheme.titleMedium),
        ),
        card,
      ],
    );
  }
}
