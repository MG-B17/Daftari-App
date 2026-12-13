import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/app_links.dart';
import '../../di/service_locator.dart';
import '../../extensions/context_extensions.dart';
import 'external_link_service.dart';

typedef ExternalClipboardWriter = Future<void> Function(String text);

Future<void> _defaultCopyToClipboard(String text) =>
    Clipboard.setData(ClipboardData(text: text));

ExternalLinkService resolveExternalLinkService([
  ExternalLinkService? override,
]) =>
    override ??
    (sl.isRegistered<ExternalLinkService>()
        ? sl<ExternalLinkService>()
        : const ExternalLinkService());

Future<void> openPrivacyPolicyWithFeedback(
  BuildContext context, {
  ExternalLinkService? service,
  ExternalClipboardWriter copyToClipboard = _defaultCopyToClipboard,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;
  final result = await resolveExternalLinkService(service).openPrivacyPolicy();
  if (result.isRight() || !context.mounted || messenger == null) return;
  _showCopyFallbackSnackBar(
    messenger: messenger,
    message: l10n.externalLinkOpenError,
    actionLabel: l10n.copyLinkAction,
    copiedMessage: l10n.linkCopied,
    textToCopy: AppLinks.privacyPolicy,
    copyToClipboard: copyToClipboard,
  );
}

Future<void> openAccountDeletionWithFeedback(
  BuildContext context, {
  ExternalLinkService? service,
  ExternalClipboardWriter copyToClipboard = _defaultCopyToClipboard,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;
  final result = await resolveExternalLinkService(service)
      .openAccountDeletionPage();
  if (result.isRight() || !context.mounted || messenger == null) return;
  _showCopyFallbackSnackBar(
    messenger: messenger,
    message: l10n.externalLinkOpenError,
    actionLabel: l10n.copyLinkAction,
    copiedMessage: l10n.linkCopied,
    textToCopy: AppLinks.accountDeletion,
    copyToClipboard: copyToClipboard,
  );
}

Future<void> sendSupportEmailWithFeedback(
  BuildContext context, {
  ExternalLinkService? service,
  ExternalClipboardWriter copyToClipboard = _defaultCopyToClipboard,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;
  final result = await resolveExternalLinkService(service)
      .sendSupportEmail(subject: l10n.supportEmailSubject);
  if (result.isRight() || !context.mounted || messenger == null) return;
  _showCopyFallbackSnackBar(
    messenger: messenger,
    message: l10n.aboutEmailLaunchError(AppLinks.supportEmail),
    actionLabel: l10n.aboutCopyEmailAction,
    copiedMessage: l10n.aboutEmailCopied,
    textToCopy: AppLinks.supportEmail,
    copyToClipboard: copyToClipboard,
  );
}

void _showCopyFallbackSnackBar({
  required ScaffoldMessengerState messenger,
  required String message,
  required String actionLabel,
  required String copiedMessage,
  required String textToCopy,
  required ExternalClipboardWriter copyToClipboard,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: actionLabel,
          onPressed: () {
            unawaited(
              copyToClipboard(textToCopy).then((_) {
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
