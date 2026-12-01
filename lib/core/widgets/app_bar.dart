import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/spacing/app_spacing.dart';
import '../theme/text_theme/app_typography.dart';

class DaftariAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DaftariAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.titleIcon,
    this.titleStyle,
    this.subtitleStyle,
    this.leading,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.centerTitle,
    this.backgroundColor,
    this.foregroundColor,
    this.titleSpacing,
    this.toolbarHeight,
  });

  final String title;
  final String? subtitle;
  final IconData? titleIcon;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final Widget? leading;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final bool? centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? titleSpacing;
  final double? toolbarHeight;

  static double preferredHeightOf(
    BuildContext context, {
    required String title,
    String? subtitle,
    TextStyle? titleStyle,
    TextStyle? subtitleStyle,
    bool hasTitleIcon = false,
    List<String> actionLabels = const [],
  }) {
    final theme = Theme.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final textDirection = Directionality.of(context);
    final resolvedTitleStyle = _resolveTitleStyle(theme, titleStyle);
    final resolvedSubtitleStyle = _resolveSubtitleStyle(theme, subtitleStyle);
    final actionStyle =
        theme.textButtonTheme.style?.textStyle?.resolve({}) ??
        theme.textTheme.labelLarge ??
        AppTypography.textTheme.labelLarge!;

    return _computeToolbarHeight(
      title: title,
      subtitle: subtitle,
      titleStyle: resolvedTitleStyle,
      subtitleStyle: resolvedSubtitleStyle,
      actionStyle: actionStyle,
      textScaler: textScaler,
      textDirection: textDirection,
      hasTitleIcon: hasTitleIcon,
      actionLabels: actionLabels,
    );
  }

  static TextStyle _resolveTitleStyle(ThemeData theme, TextStyle? override) {
    final base =
        theme.appBarTheme.titleTextStyle ??
        theme.textTheme.titleLarge ??
        AppTypography.textTheme.titleLarge!;
    return override == null ? base : base.merge(override);
  }

  static TextStyle _resolveSubtitleStyle(ThemeData theme, TextStyle? override) {
    final base =
        (theme.textTheme.labelMedium ?? AppTypography.textTheme.labelMedium!)
            .copyWith(color: theme.colorScheme.onSurfaceVariant);
    return override == null ? base : base.merge(override);
  }

  static double _measureSingleLineHeight(
    String text,
    TextStyle style,
    TextScaler textScaler,
    TextDirection textDirection,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text.isEmpty ? ' ' : text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height;
  }

  static double _computeToolbarHeight({
    required String title,
    required String? subtitle,
    required TextStyle titleStyle,
    required TextStyle subtitleStyle,
    required TextStyle actionStyle,
    required TextScaler textScaler,
    required TextDirection textDirection,
    required bool hasTitleIcon,
    required List<String> actionLabels,
  }) {
    final titleHeight = _measureSingleLineHeight(
      title,
      titleStyle,
      textScaler,
      textDirection,
    );
    final iconHeight = hasTitleIcon ? AppSpacing.iconSmall : 0.0;
    var contentHeight = math.max(titleHeight, iconHeight);

    if (subtitle != null && subtitle.isNotEmpty) {
      contentHeight += _measureSingleLineHeight(
        subtitle,
        subtitleStyle,
        textScaler,
        textDirection,
      );
    }

    final verticalPadding = AppSpacing.compact;
    var height = math.max(kToolbarHeight, contentHeight + verticalPadding);
    height = math.max(height, kMinInteractiveDimension + AppSpacing.sm);

    for (final label in actionLabels) {
      final labelHeight = _measureSingleLineHeight(
        label,
        actionStyle,
        textScaler,
        textDirection,
      );
      final buttonHeight = math.max(
        kMinInteractiveDimension,
        labelHeight + AppSpacing.md,
      );
      height = math.max(height, buttonHeight + verticalPadding);
    }

    return height.ceilToDouble();
  }

  double _fallbackPreferredHeight() {
    final textScale = ui.PlatformDispatcher.instance.textScaleFactor;
    final baseTitle = AppTypography.textTheme.titleLarge!;
    final resolvedTitle = titleStyle == null
        ? baseTitle
        : baseTitle.merge(titleStyle);
    final baseSubtitle = AppTypography.textTheme.labelMedium!;
    final resolvedSubtitle = subtitleStyle == null
        ? baseSubtitle
        : baseSubtitle.merge(subtitleStyle);
    return _computeToolbarHeight(
      title: title,
      subtitle: subtitle,
      titleStyle: resolvedTitle,
      subtitleStyle: resolvedSubtitle,
      actionStyle: AppTypography.textTheme.labelLarge!,
      textScaler: TextScaler.linear(textScale),
      textDirection: TextDirection.ltr,
      hasTitleIcon: titleIcon != null,
      actionLabels: const [],
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(toolbarHeight ?? _fallbackPreferredHeight());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedTitleStyle = _resolveTitleStyle(theme, titleStyle);
    final resolvedSubtitleStyle = _resolveSubtitleStyle(theme, subtitleStyle);
    final isCentered = centerTitle ?? theme.appBarTheme.centerTitle ?? true;
    final effectiveHeight = preferredSize.height;

    final titleText = Text(
      title,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: resolvedTitleStyle,
    );

    final titleLine = titleIcon == null
        ? titleText
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                titleIcon,
                size: AppSpacing.iconSmall,
                color:
                    resolvedTitleStyle.color ??
                    foregroundColor ??
                    theme.appBarTheme.foregroundColor ??
                    theme.colorScheme.onSurface,
              ),
              SizedBox(width: AppSpacing.tight),
              Flexible(child: titleText),
            ],
          );

    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    final titleContent = hasSubtitle
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: isCentered
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              titleLine,
              Text(
                subtitle!,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: resolvedSubtitleStyle,
              ),
            ],
          )
        : titleLine;

    return AppBar(
      toolbarHeight: effectiveHeight,
      primary: true,
      automaticallyImplyLeading: automaticallyImplyLeading,
      centerTitle: centerTitle,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      titleSpacing: titleSpacing,
      leading: leading,
      actions: actions,
      title: titleContent,
    );
  }
}
