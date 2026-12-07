import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';

typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);
typedef ClipboardWriter = Future<void> Function(String text);

Future<void> _defaultCopyToClipboard(String text) =>
    Clipboard.setData(ClipboardData(text: text));

class SupportEmailActions extends StatelessWidget {
  const SupportEmailActions({
    super.key,
    required this.subject,
    this.emailKey,
    this.sendButtonKey,
    this.copyButtonKey,
    this.launchExternalUrl = launchUrl,
    this.copyToClipboard = _defaultCopyToClipboard,
  });

  final String subject;
  final Key? emailKey;
  final Key? sendButtonKey;
  final Key? copyButtonKey;
  final ExternalUrlLauncher launchExternalUrl;
  final ClipboardWriter copyToClipboard;

  Uri _buildMailtoUri() => Uri(
    scheme: 'mailto',
    path: AppConstants.supportEmail,
    query: 'subject=${Uri.encodeComponent(subject)}',
  );

  Future<void> _copyEmail(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final copiedMessage = context.l10n.aboutEmailCopied;
    await copyToClipboard(AppConstants.supportEmail);
    if (!context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(copiedMessage)));
  }

  Future<void> _sendEmail(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final errorMessage = l10n.aboutEmailLaunchError(AppConstants.supportEmail);
    final copyLabel = l10n.aboutCopyEmailAction;
    final copiedMessage = l10n.aboutEmailCopied;
    var launched = false;
    try {
      launched = await launchExternalUrl(_buildMailtoUri());
    } catch (_) {
      launched = false;
    }
    if (launched || !context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          action: SnackBarAction(
            label: copyLabel,
            onPressed: () {
              unawaited(
                copyToClipboard(AppConstants.supportEmail).then((_) {
                  messenger
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(copiedMessage)));
                }),
              );
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: double.infinity,
          padding: AppSpacing.settingsOptionPadding,
          decoration: BoxDecoration(
            color: context.colorScheme.primaryContainer.withValues(alpha: 0.45),
            borderRadius: AppSpacing.settingsOptionRadius,
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(
              AppConstants.supportEmail,
              key: emailKey,
              textAlign: TextAlign.center,
              style: context.textTheme.titleSmall?.copyWith(
                color: context.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.compact),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppButton(
              key: sendButtonKey,
              label: l10n.aboutEmailAction,
              icon: Icons.mail_outline_rounded,
              onPressed: () => unawaited(_sendEmail(context)),
            ),
            AppButton(
              key: copyButtonKey,
              label: l10n.aboutCopyEmailAction,
              variant: AppButtonVariant.outlined,
              icon: Icons.copy_rounded,
              onPressed: () => unawaited(_copyEmail(context)),
            ),
          ],
        ),
      ],
    );
  }
}
