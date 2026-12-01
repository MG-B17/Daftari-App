import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import '../../../../core/widgets/app_bar.dart';
import '../cubit/onboarding_cubit.dart';
import '../cubit/onboarding_state.dart';

class OnboardingAppBar extends StatelessWidget implements PreferredSizeWidget {
  const OnboardingAppBar({super.key, required this.toolbarHeight});

  factory OnboardingAppBar.forContext(BuildContext context, {Key? key}) {
    final l10n = context.l10n;
    return OnboardingAppBar(
      key: key,
      toolbarHeight: DaftariAppBar.preferredHeightOf(
        context,
        title: l10n.appTitle,
        titleStyle: _titleStyle(context),
        hasTitleIcon: true,
        actionLabels: [l10n.onboardingSkip],
      ),
    );
  }

  final double toolbarHeight;

  static TextStyle? _titleStyle(BuildContext context) =>
      context.textTheme.titleSmall?.copyWith(
        color: context.colorScheme.primary,
        fontWeight: FontWeight.bold,
      );

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DaftariAppBar(
      title: l10n.appTitle,
      titleIcon: Icons.menu_book_rounded,
      titleStyle: _titleStyle(context),
      automaticallyImplyLeading: false,
      centerTitle: false,
      backgroundColor: context.appColors.paperBackground,
      titleSpacing: AppSpacing.md,
      toolbarHeight: toolbarHeight,
      actions: [
        Padding(
          padding: EdgeInsetsDirectional.only(end: AppSpacing.sm),
          child: Center(
            child: BlocBuilder<OnboardingCubit, OnboardingState>(
              buildWhen: (previous, current) =>
                  previous.isSaving != current.isSaving ||
                  previous.isCompleted != current.isCompleted,
              builder: (context, state) => TextButton(
                key: const ValueKey('onboarding-skip'),
                onPressed: state.isSaving || state.isCompleted
                    ? null
                    : context.read<OnboardingCubit>().completeOnboarding,
                child: Text(l10n.onboardingSkip),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
