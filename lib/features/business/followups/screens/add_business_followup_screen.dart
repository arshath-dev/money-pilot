import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../../../data/models/project_model.dart';
import '../models/business_followup_model.dart';
import '../providers/business_followups_provider.dart';
import '../../providers/clients_provider.dart';
import '../../providers/projects_provider.dart';
import '../../../../core/widgets/app_dropdown_field.dart';

class AddBusinessFollowupScreen extends ConsumerStatefulWidget {
  final String? id;
  final String? prefillClientId;
  final String? prefillProjectId;

  const AddBusinessFollowupScreen({
    super.key,
    this.id,
    this.prefillClientId,
    this.prefillProjectId,
  });

  @override
  ConsumerState<AddBusinessFollowupScreen> createState() => _AddBusinessFollowupScreenState();
}

class _AddBusinessFollowupScreenState extends ConsumerState<AddBusinessFollowupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String _type = 'call';
  String _priority = 'medium';
  String _status = 'pending';
  DateTime? _dueDate;
  String? _selectedClientId;
  String? _selectedProjectId;

  bool _isInit = false;
  BusinessFollowupModel? _editingFollowup;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      _isInit = true;
      if (widget.id != null) {
        _loadFollowup(widget.id!);
      } else {
        _selectedClientId = widget.prefillClientId;
        _selectedProjectId = widget.prefillProjectId;
        // If project ID is provided, enforce its client ID
        if (_selectedProjectId != null) {
          final projectsAsync = ref.read(projectsProvider);
          if (projectsAsync.value != null) {
            final proj = projectsAsync.value!.where((p) => p.id == _selectedProjectId).firstOrNull;
            if (proj != null) {
              _selectedClientId = proj.clientId;
            }
          }
        }
      }
    }
  }

  Future<void> _loadFollowup(String id) async {
    final followup = await ref.read(businessFollowupDetailProvider(id).future);
    if (followup != null && mounted) {
      setState(() {
        _editingFollowup = followup;
        _titleController.text = followup.title;
        _descController.text = followup.description ?? '';
        _type = followup.type;
        _priority = followup.priority;
        _status = followup.status;
        _dueDate = followup.dueDate;
        _selectedClientId = followup.linkedClientId;
        _selectedProjectId = followup.linkedProjectId;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _selectDueDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  void _onProjectSelected(String? projectId, List<ProjectModel> allProjects) {
    setState(() {
      _selectedProjectId = projectId;
      if (projectId != null) {
        final proj = allProjects.where((p) => p.id == projectId).firstOrNull;
        if (proj != null) {
          _selectedClientId = proj.clientId;
        }
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final model = BusinessFollowupModel(
      id: _editingFollowup?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
      type: _type,
      priority: _priority,
      status: _status,
      dueDate: _dueDate,
      linkedClientId: _selectedClientId,
      linkedProjectId: _selectedProjectId,
      createdAt: _editingFollowup?.createdAt ?? now,
      updatedAt: now,
      completedAt: _status == 'completed' && _editingFollowup?.status != 'completed' 
          ? now 
          : (_status != 'completed' ? null : _editingFollowup?.completedAt),
      deletedAt: _editingFollowup?.deletedAt,
    );

    final service = ref.read(businessFollowupServiceProvider);
    if (_editingFollowup != null) {
      await service.updateFollowup(model);
    } else {
      await service.createFollowup(model);
    }

    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsProvider);
    final projectsAsync = ref.watch(projectsProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text(widget.id == null ? 'Add Follow-up' : 'Edit Follow-up', style: TextStyle(color: context.appColors.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
      ),
      body: widget.id != null && _editingFollowup == null
          ? Center(child: CircularProgressIndicator(color: context.appColors.primary))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: 'Title',
                      hintText: 'E.g. Call client about payment',
                      prefixIcon: const Icon(FluentIcons.text_font_24_regular),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Title is required' : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _descController,
                    decoration: InputDecoration(
                      labelText: 'Description (Optional)',
                      hintText: 'Any extra details',
                      prefixIcon: const Icon(FluentIcons.text_description_24_regular),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  
                  // Due Date
                  InkWell(
                    onTap: () => _selectDueDate(context),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: context.appColors.border),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(FluentIcons.calendar_24_regular, color: context.appColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Due Date', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(
                                  _dueDate != null ? DateFormat('MMM d, yyyy').format(_dueDate!) : 'Optional',
                                  style: TextStyle(color: context.appColors.textPrimary, fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                          if (_dueDate != null)
                            IconButton(
                              icon: Icon(FluentIcons.dismiss_24_regular, color: context.appColors.textSecondary),
                              onPressed: () => setState(() => _dueDate = null),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Project Dropdown
                  projectsAsync.when(
                    skipLoadingOnReload: true,
                    data: (projects) {
                      return AppDropdownField<String?>(
                        value: _selectedProjectId,
                        decoration: InputDecoration(
                          labelText: 'Linked Project (Optional)',
                          prefixIcon: Icon(FluentIcons.briefcase_24_regular, color: context.appColors.primary),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.appColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.appColors.border)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.appColors.primary)),
                        ),
                        dropdownColor: context.appColors.surface,
                        isExpanded: true,
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text('No Project', style: TextStyle(color: context.appColors.textPrimary)),
                          ),
                          ...projects.map((p) => DropdownMenuItem(
                                value: p.id,
                                child: Text(p.title, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.appColors.textPrimary)),
                              )),
                        ],
                        onChanged: (v) => _onProjectSelected(v, projects),
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (_, __) => const Text('Error loading projects'),
                  ),
                  const SizedBox(height: 20),

                  // Client Dropdown
                  clientsAsync.when(
                    skipLoadingOnReload: true,
                    data: (clients) {
                      return AppDropdownField<String?>(
                        value: _selectedClientId,
                        decoration: InputDecoration(
                          labelText: 'Linked Client (Optional)',
                          prefixIcon: Icon(FluentIcons.person_24_regular, color: context.appColors.primary),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.appColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.appColors.border)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.appColors.primary)),
                        ),
                        dropdownColor: context.appColors.surface,
                        isExpanded: true,
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text('No Client', style: TextStyle(color: context.appColors.textPrimary)),
                          ),
                          ...clients.map((c) => DropdownMenuItem(
                                value: c.id,
                                child: Text(c.name, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.appColors.textPrimary)),
                              )),
                        ],
                        onChanged: (v) => setState(() => _selectedClientId = v),
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (_, __) => const Text('Error loading clients'),
                  ),
                  const SizedBox(height: 20),

                  // Row for Type & Priority
                  Row(
                    children: [
                      Expanded(
                        child: AppDropdownField<String>(
                          value: _type,
                          decoration: InputDecoration(
                            labelText: 'Type',
                            prefixIcon: Icon(FluentIcons.tag_24_regular, color: context.appColors.primary),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.appColors.border)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.appColors.border)),
                          ),
                          dropdownColor: context.appColors.surface,
                          isExpanded: true,
                          items: ['call', 'message', 'payment', 'meeting', 'proposal', 'requirement', 'delivery', 'support', 'other']
                              .map((t) => DropdownMenuItem(value: t, child: Text(t.substring(0,1).toUpperCase() + t.substring(1), overflow: TextOverflow.ellipsis, style: TextStyle(color: context.appColors.textPrimary))))
                              .toList(),
                          onChanged: (v) => setState(() => _type = v!),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppDropdownField<String>(
                          value: _priority,
                          decoration: InputDecoration(
                            labelText: 'Priority',
                            prefixIcon: Icon(FluentIcons.flag_24_regular, color: context.appColors.primary),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.appColors.border)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.appColors.border)),
                          ),
                          dropdownColor: context.appColors.surface,
                          isExpanded: true,
                          items: ['low', 'medium', 'high', 'urgent']
                              .map((p) => DropdownMenuItem(value: p, child: Text(p.substring(0,1).toUpperCase() + p.substring(1), overflow: TextOverflow.ellipsis, style: TextStyle(color: context.appColors.textPrimary))))
                              .toList(),
                          onChanged: (v) => setState(() => _priority = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Status
                  AppDropdownField<String>(
                    value: _status,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      prefixIcon: Icon(FluentIcons.status_24_regular, color: context.appColors.primary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.appColors.border)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.appColors.border)),
                    ),
                    dropdownColor: context.appColors.surface,
                    isExpanded: true,
                    items: ['pending', 'completed', 'missed', 'cancelled']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s.substring(0,1).toUpperCase() + s.substring(1), style: TextStyle(color: context.appColors.textPrimary))))
                        .toList(),
                    onChanged: (v) => setState(() => _status = v!),
                  ),
                  const SizedBox(height: 32),

                  ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.appColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Save Follow-up', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text('Cancel', style: TextStyle(color: context.appColors.textSecondary, fontSize: 16)),
                  ),
                ],
              ),
            ),
    );
  }
}
