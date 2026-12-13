import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/widgets/account_settings_section.dart';

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: context.l10n.authAccountTitle,
    body: ListView(
      children: const [AccountSettingsSection(showSectionTitle: false)],
    ),
  );
}
