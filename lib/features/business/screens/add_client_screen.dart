import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:finance_manager/core/theme/app_colors_extension.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import 'package:finance_manager/data/models/client_model.dart';
import 'package:finance_manager/data/repositories/providers.dart';
import 'package:finance_manager/features/business/providers/clients_provider.dart';
import 'package:finance_manager/features/business/providers/business_analytics_provider.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class AddClientScreen extends ConsumerStatefulWidget {
  final String? clientId;

  const AddClientScreen({super.key, this.clientId});

  @override
  ConsumerState<AddClientScreen> createState() => _AddClientScreenState();
}

class _AddClientScreenState extends ConsumerState<AddClientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _companyController = TextEditingController();
  final _notesController = TextEditingController();

  String _status = 'active';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.clientId != null) {
      _loadClient();
    }
  }

  Future<void> _loadClient() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(clientRepositoryProvider);
      final client = await repo.getClientById(widget.clientId!);
      if (client != null) {
        setState(() {
          _nameController.text = client.name;
          _phoneController.text = client.phone ?? '';
          _emailController.text = client.email ?? '';
          _companyController.text = client.companyName ?? '';
          _notesController.text = client.note ?? '';
          _status = client.status;
        });
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: 'Failed to load client details.');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveClient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(clientRepositoryProvider);
      final now = DateTime.now();

      if (widget.clientId == null) {
        // Create new client
        final newClient = ClientModel(
          id: const Uuid().v4(),
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
          email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
          companyName: _companyController.text.trim().isEmpty ? null : _companyController.text.trim(),
          status: _status,
          note: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
          createdAt: now,
          updatedAt: now,
        );
        await repo.addClient(newClient);
        if (mounted) {
          AppFeedback.success(context, title: 'Client added', message: 'Client profile was created successfully.');
        }
      } else {
        // Update existing client
        final existingClient = await repo.getClientById(widget.clientId!);
        if (existingClient != null) {
          final updatedClient = existingClient.copyWith(
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
            email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
            companyName: _companyController.text.trim().isEmpty ? null : _companyController.text.trim(),
            status: _status,
            note: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
            updatedAt: now,
          );
          await repo.updateClient(updatedClient);
          if (mounted) {
            AppFeedback.success(context, title: 'Client updated', message: 'Client details were saved successfully.');
          }
        }
      }

      ref.invalidate(clientsProvider);
      ref.invalidate(businessAnalyticsProvider);

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(widget.clientId == null ? 'Add Client' : 'Edit Client', style: TextStyle(color: colors.textPrimary)),
        backgroundColor: colors.surface,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Client Details', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _nameController,
                      label: 'Client Name *',
                      colors: colors,
                      validator: (value) => value == null || value.trim().isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _companyController,
                      label: 'Business/Company Name (Optional)',
                      colors: colors,
                    ),
                    const SizedBox(height: 16),
                    AppDropdownField<String>(
                      initialValue: _status,
                      dropdownColor: colors.surface,
                      style: TextStyle(color: colors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Status',
                        labelStyle: TextStyle(color: colors.textSecondary),
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'active', child: Text('Active')),
                        DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                        DropdownMenuItem(value: 'archived', child: Text('Archived')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _status = value);
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    Text('Contact Information', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _phoneController,
                      label: 'Phone (Optional)',
                      colors: colors,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _emailController,
                      label: 'Email (Optional)',
                      colors: colors,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 24),
                    Text('Additional Info', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _notesController,
                      label: 'Notes (Optional)',
                      colors: colors,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 48),

                    ElevatedButton(
                      onPressed: _saveClient,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(widget.clientId == null ? 'Save Client' : 'Update Client', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required AppColorsExtension colors,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: colors.textPrimary),
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: colors.textSecondary),
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
      validator: validator,
    );
  }
}
