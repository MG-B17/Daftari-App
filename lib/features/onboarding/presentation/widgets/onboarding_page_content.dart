import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import 'onboarding_page_data.dart';

class OnboardingPageContent extends StatelessWidget {
  const OnboardingPageContent({super.key, required this.page});

  final OnboardingPageData page;

  static const _illustrationHeightFraction = 0.34;
  static const _minIllustrationHeight = 210.0;
  static const _maxIllustrationHeight = 320.0;
  static const _baseScreenHeight = 640.0;
  static const _topSpacerFactor = 0.16;
  static const _maxTopSpacer = 120.0;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final illustrationHeight = (screenHeight * _illustrationHeightFraction)
        .clamp(_minIllustrationHeight, _maxIllustrationHeight)
        .toDouble();
    final topSpacer = ((screenHeight - _baseScreenHeight) * _topSpacerFactor)
        .clamp(0.0, _maxTopSpacer)
        .toDouble();

    return LayoutBuilder(
      builder: (context, constraints) {
        final illustrationWidth = constraints.maxWidth
            .clamp(0.0, AppSpacing.onboardingCardWidth)
            .toDouble();

        return SingleChildScrollView(
          padding: AppSpacing.introPagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (topSpacer > 0) SizedBox(height: topSpacer),
              SizedBox(
                height: illustrationHeight,
                child: Center(
                  child: SizedBox(
                    width: illustrationWidth,
                    height: illustrationHeight,
                    child: page.illustrationBuilder(context),
                  ),
                ),
              ),
              SizedBox(
                height: AppSpacing.hasCompactHeight
                    ? AppSpacing.md
                    : AppSpacing.xl,
              ),
              Semantics(
                header: true,
                child: Text(
                  page.title,
                  textAlign: TextAlign.center,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.compact),
              Text(
                page.description,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyLarge?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
