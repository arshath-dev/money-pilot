import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../providers/client_details_provider.dart';

class ProjectPickerBottomSheet extends ConsumerWidget {
  final String clientId;
  final Function(String projectId) onProjectSelected;

  const ProjectPickerBottomSheet({
    super.key,
    required this.clientId,
    required this.onProjectSelected,
  });

  static Future<void> show(
    BuildContext context,
    String clientId,
    Function(String projectId) onProjectSelected,
  ) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProjectPickerBottomSheet(
        clientId: clientId,
        onProjectSelected: onProjectSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final detailsAsync = ref.watch(clientDetailsProvider(clientId));

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Project',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                IconButton(
                  icon: Icon(FluentIcons.dismiss_24_regular, color: colors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          detailsAsync.when(
            skipLoadingOnReload: true,
            data: (details) {
              if (details == null || details.projects.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(FluentIcons.briefcase_24_regular, size: 48, color: colors.textSecondary),
                      const SizedBox(height: 16),
                      Text(
                        'No project found for this client. Create a project first to record payments.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.textSecondary),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          context.push('/projects/add?clientId=$clientId');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.surface,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Create Project', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              }

              return ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.5,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: details.projects.length,
                  itemBuilder: (context, index) {
                    final project = details.projects[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(FluentIcons.briefcase_24_regular, color: colors.primary),
                      ),
                      title: Text(
                        project.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        project.status.toUpperCase(),
                        style: TextStyle(color: colors.primary, fontSize: 12),
                      ),
                      trailing: const Icon(FluentIcons.chevron_right_24_regular),
                      onTap: () {
                        Navigator.pop(context);
                        onProjectSelected(project.id);
                      },
                    );
                  },
                ),
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (err, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text('Error: $err', style: TextStyle(color: colors.expense)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
