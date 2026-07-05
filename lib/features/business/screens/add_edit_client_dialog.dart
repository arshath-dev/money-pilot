import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../data/models/client_model.dart';
import '../../../data/repositories/providers.dart';
import '../providers/clients_provider.dart';

void showAddEditClientDialog(BuildContext context, WidgetRef ref, ClientModel? clientToEdit) {
  final nameController = TextEditingController(text: clientToEdit?.name ?? '');
  final companyController = TextEditingController(text: clientToEdit?.companyName ?? '');
  final phoneController = TextEditingController(text: clientToEdit?.phone ?? '');
  final emailController = TextEditingController(text: clientToEdit?.email ?? '');
  final noteController = TextEditingController(text: clientToEdit?.note ?? '');

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: context.appColors.background,
        title: Text(clientToEdit == null ? 'Add Client' : 'Edit Client', style: TextStyle(color: context.appColors.textPrimary)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                style: TextStyle(color: context.appColors.textPrimary),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: companyController,
                decoration: const InputDecoration(labelText: 'Company Name'),
                style: TextStyle(color: context.appColors.textPrimary),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
                style: TextStyle(color: context.appColors.textPrimary),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                style: TextStyle(color: context.appColors.textPrimary),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Note'),
                style: TextStyle(color: context.appColors.textPrimary),
                maxLines: 3,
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
              if (nameController.text.trim().isEmpty) return;
              final repo = ref.read(clientRepositoryProvider);
              if (clientToEdit == null) {
                final newClient = ClientModel(
                  id: const Uuid().v4(),
                  name: nameController.text.trim(),
                  companyName: companyController.text.trim(),
                  phone: phoneController.text.trim(),
                  email: emailController.text.trim(),
                  note: noteController.text.trim(),
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );
                await repo.addClient(newClient);
              } else {
                final updated = clientToEdit.copyWith(
                  name: nameController.text.trim(),
                  companyName: companyController.text.trim(),
                  phone: phoneController.text.trim(),
                  email: emailController.text.trim(),
                  note: noteController.text.trim(),
                  updatedAt: DateTime.now(),
                );
                await repo.updateClient(updated);
              }
              ref.invalidate(clientsProvider);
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
}
