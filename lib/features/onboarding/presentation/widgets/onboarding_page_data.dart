import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'onboarding_customers_illustration.dart';
import 'onboarding_quick_entry_illustration.dart';
import 'onboarding_security_illustration.dart';

class OnboardingPageData {
  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.illustrationBuilder,
  });

  final String title;
  final String description;
  final WidgetBuilder illustrationBuilder;
}

List<OnboardingPageData> buildOnboardingPages(AppLocalizations l10n) => [
  OnboardingPageData(
    title: l10n.onboardingTitle1,
    description: l10n.onboardingDescription1,
    illustrationBuilder: (_) => const OnboardingQuickEntryIllustration(),
  ),
  OnboardingPageData(
    title: l10n.onboardingTitle2,
    description: l10n.onboardingDescription2,
    illustrationBuilder: (_) => const OnboardingCustomersIllustration(),
  ),
  OnboardingPageData(
    title: l10n.onboardingTitle3,
    description: l10n.onboardingDescription3,
    illustrationBuilder: (_) => const OnboardingSecurityIllustration(),
  ),
];
