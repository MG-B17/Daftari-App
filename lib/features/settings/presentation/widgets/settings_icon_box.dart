import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/spacing/app_spacing.dart';

class SettingsIconBox extends StatelessWidget {
  const SettingsIconBox({
    super.key,
    required this.icon,
    this.backgroundColor,
    this.iconColor,
  });

  final IconData icon;
  final Color? backgroundColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => Container(
    width: AppSpacing.settingsIconBox,
    height: AppSpacing.settingsIconBox,
    decoration: BoxDecoration(
      color: backgroundColor ?? context.colorScheme.primaryContainer,
      borderRadius: AppSpacing.settingsOptionRadius,
    ),
    child: Icon(
      icon,
      size: AppSpacing.iconMedium,
      color: iconColor ?? context.colorScheme.onPrimaryContainer,
    ),
  );
}
