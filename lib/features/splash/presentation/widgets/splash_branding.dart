import 'package:flutter/material.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/seasonal_icon/seasonal_icon_service.dart';
import '../../../../core/services/seasonal_icon/seasonal_icon_type.dart';
import '../../../../core/theme/spacing/app_spacing.dart';

class SplashBranding extends StatelessWidget {
  const SplashBranding({super.key, this.iconType});

  static const standardAssetPath = 'assets/icons/daftari-app-icon.png';
  static const ramadanAssetPath = 'assets/icons/ramadan-app-icon.png';

  final SeasonalIconType? iconType;

  SeasonalIconType _resolveIconType() {
    if (iconType != null) return iconType!;
    if (sl.isRegistered<SeasonalIconService>()) {
      return sl<SeasonalIconService>().resolveIcon();
    }
    return SeasonalIconType.standard;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final logoSize = AppSpacing.splashLogoSize;
    final borderRadius = BorderRadius.circular(AppSpacing.pillRadius);
    final assetPath = _resolveIconType() == SeasonalIconType.ramadan
        ? ramadanAssetPath
        : standardAssetPath;

    return SingleChildScrollView(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: l10n.appTitle,
            image: true,
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: borderRadius,
              child: Container(
                width: logoSize,
                height: logoSize,
                color: context.appColors.brand,
                alignment: Alignment.center,
                child: Image.asset(
                  assetPath,
                  width: logoSize,
                  height: logoSize,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: context.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            l10n.splashTagline,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyLarge?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
