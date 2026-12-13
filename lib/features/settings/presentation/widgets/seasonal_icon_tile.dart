import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';
import 'settings_icon_box.dart';

class SeasonalIconTile extends StatelessWidget {
  const SeasonalIconTile({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SettingsCubit, SettingsState>(
        buildWhen: (previous, current) =>
            previous.seasonalIconEnabled != current.seasonalIconEnabled,
        builder: (context, state) {
          final l10n = context.l10n;
          return Material(
            color: context.appColors.cardPaperSurface,
            child: SwitchListTile(
              key: const ValueKey('seasonal-icon-switch'),
              contentPadding: EdgeInsets.zero,
              secondary: const SettingsIconBox(
                icon: Icons.nights_stay_outlined,
              ),
              title: Text(l10n.settingsSeasonalIconTitle),
              subtitle: Text(l10n.settingsSeasonalIconDescription),
              value: state.seasonalIconEnabled,
              onChanged: (enabled) => unawaited(
                context.read<SettingsCubit>().setSeasonalIconEnabled(enabled),
              ),
            ),
          );
        },
      );
}
