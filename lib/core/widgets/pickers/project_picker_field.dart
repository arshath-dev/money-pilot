import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/business/providers/projects_provider.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';
import '../app_ui.dart';

class ProjectPickerField extends ConsumerWidget {
  final String? selectedProjectId;
  final String? clientId; // Optional filter
  final ValueChanged<String?> onChanged;

  const ProjectPickerField({super.key, this.selectedProjectId, this.clientId, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(projectsProvider);
    final colors = context.appColors;

    return projectsAsync.when(
      skipLoadingOnReload: true,
      data: (allProjects) {
        final projects = clientId != null ? allProjects.where((p) => p.clientId == clientId).toList() : allProjects;

        final selectedProject = projects.where((a) => a.id == selectedProjectId).firstOrNull;

        return AppSelectField(
          label: 'Project',
          icon: FluentIcons.briefcase_24_regular,
          value: selectedProject?.title,
          placeholder: 'Choose project',
          onTap: () async {
            final items = projects
                .map(
                  (a) => SearchablePickerItem<String>(
                    value: a.id,
                    label: a.title,
                    leading: Icon(FluentIcons.briefcase_24_regular, color: colors.primary),
                  ),
                )
                .toList();

            final selected = await SearchablePicker.show<String>(
              context: context,
              title: 'Select Project',
              items: items,
              initialValue: selectedProjectId,
            );

            if (selected != null) {
              onChanged(selected);
            }
          },
        );
      },
      loading: () => const SkeletonBox(height: 66, radius: 16),
      error: (_, __) => const Text('Error loading projects'),
    );
  }
}
