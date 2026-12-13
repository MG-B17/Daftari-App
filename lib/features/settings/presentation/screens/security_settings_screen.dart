import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../security/presentation/widgets/security_settings_section.dart';

class SecuritySettingsScreen extends StatelessWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: context.l10n.settingsAppLockTitle,
    body: ListView(
      children: const [SecuritySettingsSection(showSectionTitle: false)],
    ),
  );
}
