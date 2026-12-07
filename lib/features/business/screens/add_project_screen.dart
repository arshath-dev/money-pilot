import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

import 'package:finance_manager/core/theme/app_colors_extension.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import 'package:finance_manager/data/models/project_model.dart';
import 'package:finance_manager/features/business/providers/clients_provider.dart';
import 'package:finance_manager/data/repositories/providers.dart';
import 'package:finance_manager/features/business/providers/projects_provider.dart';
import 'package:finance_manager/features/business/providers/business_analytics_provider.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class AddProjectScreen extends ConsumerStatefulWidget {
  final String? projectId;

  const AddProjectScreen({super.key, this.projectId});

  @override
  ConsumerState<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends ConsumerState<AddProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _budgetController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedClientId;
  String _status = 'planned';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;

  final List<String> _statuses = ['planned', 'active', 'completed', 'cancelled'];

  @override
  void initState() {
    super.initState();
    if (widget.projectId != null) {
      _loadProject();
    }
  }

  Future<void> _loadProject() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(projectRepositoryProvider);
      final project = await repo.getProjectById(widget.projectId!);
      if (project != null) {
        setState(() {
          _titleController.text = project.title;
          _budgetController.text = project.budgetAmount.toString();
          _notesController.text = project.note ?? '';
          _selectedClientId = project.clientId;
          if (_statuses.contains(project.status.toLowerCase())) {
            _status = project.status.toLowerCase();
          }
          _startDate = project.startDate;
          _endDate = project.endDate;
        });
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: 'Failed to load project details.');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _budgetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final colors = context.appColors;
    final initialDate = isStart ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now());
    
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: colors.primary,
              onPrimary: Colors.white,
              surface: colors.surface,
              onSurface: colors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _saveProject() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClientId == null) {
      AppFeedback.error(context, title: 'Validation Error', message: 'Please select a client.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(projectRepositoryProvider);
      final budget = double.tryParse(_budgetController.text) ?? 0.0;
      final now = DateTime.now();

      if (widget.projectId == null) {
        // Create new project
        final newProject = ProjectModel(
          id: const Uuid().v4(),
          clientId: _selectedClientId!,
          title: _titleController.text.trim(),
          status: _status,
          startDate: _startDate,
          endDate: _endDate,
          budgetAmount: budget,
          note: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
          createdAt: now,
          updatedAt: now,
        );
        await repo.addProject(newProject);
        if (mounted) {
          AppFeedback.success(context, title: 'Project added', message: 'Project tracking has started.');
        }
      } else {
        // Update existing project
        final existingProject = await repo.getProjectById(widget.projectId!);
        if (existingProject != null) {
          final updatedProject = existingProject.copyWith(
            clientId: _selectedClientId,
            title: _titleController.text.trim(),
            status: _status,
            startDate: _startDate,
            endDate: _endDate,
            budgetAmount: budget,
            note: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
            updatedAt: now,
          );
          await repo.updateProject(updatedProject);
          if (mounted) {
            AppFeedback.success(context, title: 'Project updated', message: 'Project details were saved successfully.');
          }
        }
      }

      ref.invalidate(projectsProvider);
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
    final clientsAsync = ref.watch(clientsProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(widget.projectId == null ? 'Add Project' : 'Edit Project', style: TextStyle(color: colors.textPrimary)),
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
                    Text('Project Details', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _titleController,
                      label: 'Project Name *',
                      colors: colors,
                      validator: (value) => value == null || value.trim().isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 16),
                    clientsAsync.when(
                      skipLoadingOnReload: true,
                      data: (clients) {
                        if (clients.isEmpty) {
                          return const Text('No clients found. Please add a client first.', style: TextStyle(color: Colors.red));
                        }
                        
                        // Make sure selected ID still exists in the list
                        if (_selectedClientId != null && !clients.any((c) => c.id == _selectedClientId)) {
                          _selectedClientId = null;
                        }

                        return AppDropdownField<String>(
                          initialValue: _selectedClientId,
                          dropdownColor: colors.surface,
                          style: TextStyle(color: colors.textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Select Client *',
                            labelStyle: TextStyle(color: colors.textSecondary),
                            filled: true,
                            fillColor: colors.surface,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                          items: clients.map((c) {
                            return DropdownMenuItem(value: c.id, child: Text(c.name));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedClientId = val);
                          },
                          validator: (value) => value == null ? 'Client is required' : null,
                        );
                      },
                      loading: () => const CircularProgressIndicator(),
                      error: (_, __) => const Text('Error loading clients'),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _budgetController,
                      label: 'Budget / Quoted Amount (Optional)',
                      colors: colors,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefixText: '${CurrencyFormatter.symbol} ',
                    ),
                    const SizedBox(height: 24),
                    Text('Timeline & Status', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, true),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Start Date',
                                labelStyle: TextStyle(color: colors.textSecondary),
                                filled: true,
                                fillColor: colors.surface,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                              ),
                              child: Text(
                                _startDate == null ? 'Select' : DateFormat.yMMMd().format(_startDate!),
                                style: TextStyle(color: colors.textPrimary),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, false),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Deadline',
                                labelStyle: TextStyle(color: colors.textSecondary),
                                filled: true,
                                fillColor: colors.surface,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                              ),
                              child: Text(
                                _endDate == null ? 'Select' : DateFormat.yMMMd().format(_endDate!),
                                style: TextStyle(color: colors.textPrimary),
                              ),
                            ),
                          ),
                        ),
                      ],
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
                      items: _statuses.map((status) {
                        return DropdownMenuItem(value: status, child: Text(status.toUpperCase()));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _status = val);
                      },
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
                      onPressed: _saveProject,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(widget.projectId == null ? 'Save Project' : 'Update Project', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
    String? prefixText,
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
        prefixText: prefixText,
        prefixStyle: TextStyle(color: colors.textPrimary),
      ),
      validator: validator,
    );
  }
}
