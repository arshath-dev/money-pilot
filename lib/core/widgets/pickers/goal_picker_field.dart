import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/goals/providers/goals_provider.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';
import '../app_ui.dart';

class GoalPickerField extends ConsumerWidget {
  final String? selectedGoalId;
  final ValueChanged<String?> onChanged;

  const GoalPickerField({super.key, this.selectedGoalId, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(goalsProvider);
    final colors = context.appColors;

    return goalsAsync.when(
      skipLoadingOnReload: true,
      data: (goals) {
        final selectedGoal = goals.where((a) => a.id == selectedGoalId).firstOrNull;

        return AppSelectField(
          label: 'Goal',
          icon: FluentIcons.flag_24_regular,
          value: selectedGoal?.name,
          placeholder: 'Choose goal',
          onTap: () async {
            final items = goals
                .map(
                  (a) => SearchablePickerItem<String>(
                    value: a.id,
                    label: a.name,
                    leading: Icon(FluentIcons.flag_24_regular, color: colors.primary),
                  ),
                )
                .toList();

            final selected = await SearchablePicker.show<String>(
              context: context,
              title: 'Select Goal',
              items: items,
              initialValue: selectedGoalId,
            );

            if (selected != null) {
              onChanged(selected);
            }
          },
        );
      },
      loading: () => const SkeletonBox(height: 66, radius: 16),
      error: (_, __) => const Text('Error loading goals'),
    );
  }
}
