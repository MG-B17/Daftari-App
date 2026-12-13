import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/services/external_links/external_link_feedback.dart';
import '../../../core/services/external_links/external_link_service.dart';
import '../../../core/theme/spacing/app_spacing.dart';

class AuthPrivacyConsentLine extends StatefulWidget {
  const AuthPrivacyConsentLine({
    super.key,
    required this.isSignUp,
    this.linkService,
  });

  final bool isSignUp;
  final ExternalLinkService? linkService;

  @override
  State<AuthPrivacyConsentLine> createState() => _AuthPrivacyConsentLineState();
}

class _AuthPrivacyConsentLineState extends State<AuthPrivacyConsentLine> {
  late final TapGestureRecognizer _privacyTapRecognizer;

  @override
  void initState() {
    super.initState();
    _privacyTapRecognizer = TapGestureRecognizer()..onTap = _openPrivacyPolicy;
  }

  @override
  void dispose() {
    _privacyTapRecognizer.dispose();
    super.dispose();
  }

  void _openPrivacyPolicy() {
    unawaited(
      openPrivacyPolicyWithFeedback(context, service: widget.linkService),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prefix = widget.isSignUp
        ? l10n.authSignUpPrivacyPrefix
        : l10n.authSignInPrivacyPrefix;
    final linkLabel = l10n.authPrivacyPolicyLink;
    final baseStyle = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
      height: 1.5,
    );
    final linkStyle = baseStyle?.copyWith(
      color: context.colorScheme.primary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: context.colorScheme.primary,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: AppSpacing.controlHeight),
      child: Center(
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xs),
          child: Text.rich(
            TextSpan(
              text: prefix,
              style: baseStyle,
              children: [
                TextSpan(
                  text: linkLabel,
                  style: linkStyle,
                  recognizer: _privacyTapRecognizer,
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
