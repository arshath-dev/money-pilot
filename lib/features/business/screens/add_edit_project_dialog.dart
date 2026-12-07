import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../data/models/project_model.dart';
import '../../../data/repositories/providers.dart';
import '../providers/projects_provider.dart';
import '../providers/clients_provider.dart';
import '../../../core/widgets/app_dropdown_field.dart';

void showAddEditProjectDialog(BuildContext context, WidgetRef ref, ProjectModel? projectToEdit) {
  final titleController = TextEditingController(text: projectToEdit?.title ?? '');
  final descController = TextEditingController(text: projectToEdit?.note ?? '');
  final budgetController = TextEditingController(text: projectToEdit?.budgetAmount.toString() ?? '');
  String? selectedClientId = projectToEdit?.clientId;
  String selectedStatus = projectToEdit?.status ?? 'active';

  showDialog(
    context: context,
    builder: (context) {
      return Consumer(
        builder: (context, dialogRef, child) {
          final clientsAsync = dialogRef.watch(clientsProvider);
          
          return AlertDialog(
            backgroundColor: context.appColors.background,
            title: Text(projectToEdit == null ? 'Add Project' : 'Edit Project', style: TextStyle(color: context.appColors.textPrimary)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                    style: TextStyle(color: context.appColors.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    style: TextStyle(color: context.appColors.textPrimary),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: budgetController,
                    decoration: const InputDecoration(labelText: 'Budget Amount'),
                    style: TextStyle(color: context.appColors.textPrimary),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 12),
                  clientsAsync.when(
                    skipLoadingOnReload: true,
                    data: (clients) {
                      return AppDropdownField<String>(
                        initialValue: selectedClientId,
                        decoration: const InputDecoration(labelText: 'Client (Optional)'),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('None')),
                          ...clients.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
                        ],
                        onChanged: (val) => selectedClientId = val,
                        dropdownColor: context.appColors.surface,
                        style: TextStyle(color: context.appColors.textPrimary),
                      );
                    },
                    loading: () => const LinearProgressIndicator(),
                    error: (_, __) => const Text('Error loading clients'),
                  ),
                  const SizedBox(height: 12),
                  AppDropdownField<String>(
                    initialValue: selectedStatus,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(value: 'active', child: Text('Active')),
                      DropdownMenuItem(value: 'completed', child: Text('Completed')),
                      DropdownMenuItem(value: 'on-hold', child: Text('On Hold')),
                    ],
                    onChanged: (val) => selectedStatus = val ?? 'active',
                    dropdownColor: context.appColors.surface,
                    style: TextStyle(color: context.appColors.textPrimary),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: TextStyle(color: context.appColors.textSecondary)),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (titleController.text.trim().isEmpty || selectedClientId == null) return;
                  final budget = double.tryParse(budgetController.text) ?? 0.0;
                  
                  final repo = ref.read(projectRepositoryProvider);
                  if (projectToEdit == null) {
                    final newProject = ProjectModel(
                      id: const Uuid().v4(),
                      title: titleController.text.trim(),
                      note: descController.text.trim(),
                      budgetAmount: budget,
                      clientId: selectedClientId!,
                      status: selectedStatus,
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                    );
                    await repo.addProject(newProject);
                  } else {
                    final updated = projectToEdit.copyWith(
                      title: titleController.text.trim(),
                      note: descController.text.trim(),
                      budgetAmount: budget,
                      clientId: selectedClientId!,
                      status: selectedStatus,
                      updatedAt: DateTime.now(),
                    );
                    await repo.updateProject(updated);
                  }
                  ref.invalidate(projectsProvider);
                  if (context.mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.appColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );
}
