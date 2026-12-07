import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../providers/business_followups_provider.dart';
import '../../providers/clients_provider.dart';
import '../../providers/projects_provider.dart';
import '../models/business_followup_model.dart';

class BusinessFollowupDetailsScreen extends ConsumerWidget {
  final String id;

  const BusinessFollowupDetailsScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followupAsync = ref.watch(businessFollowupDetailProvider(id));

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Follow-up Details', style: TextStyle(color: context.appColors.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
        actions: [
          IconButton(
            icon: Icon(FluentIcons.edit_24_regular, color: context.appColors.primary),
            onPressed: () => context.push('/business/follow-ups/edit/$id'),
          ),
        ],
      ),
      body: followupAsync.when(
        skipLoadingOnReload: true,
        data: (followup) {
          if (followup == null) {
            return Center(child: Text('Follow-up not found', style: TextStyle(color: context.appColors.textSecondary)));
          }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _buildHeader(context, followup),
              const SizedBox(height: 24),
              _buildInfoSection(context, ref, followup),
              const SizedBox(height: 32),
              _buildActionButtons(context, ref, followup),
            ],
          );
        },
        loading: () => Center(child: CircularProgressIndicator(color: context.appColors.primary)),
        error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: context.appColors.expense))),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, BusinessFollowupModel followup) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildStatusBadge(context, followup),
            const SizedBox(width: 8),
            _buildTypeBadge(context, followup),
            const SizedBox(width: 8),
            _buildPriorityBadge(context, followup),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          followup.title,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            decoration: followup.isCompleted || followup.status == 'cancelled' ? TextDecoration.lineThrough : null,
          ),
        ),
        if (followup.description != null && followup.description!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            followup.description!,
            style: TextStyle(color: context.appColors.textSecondary, fontSize: 16),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoSection(BuildContext context, WidgetRef ref, BusinessFollowupModel followup) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            context,
            FluentIcons.calendar_24_regular,
            'Due Date',
            followup.dueDate != null ? DateFormat('MMMM d, yyyy').format(followup.dueDate!) : 'Not set',
            valueColor: followup.isOverdue ? context.appColors.expense : context.appColors.textPrimary,
          ),
          const Divider(height: 32),
          _buildLinkedClientRow(context, ref, followup.linkedClientId),
          const Divider(height: 32),
          _buildLinkedProjectRow(context, ref, followup.linkedProjectId),
          const Divider(height: 32),
          _buildInfoRow(
            context,
            FluentIcons.clock_24_regular,
            'Created',
            DateFormat('MMMM d, yyyy').format(followup.createdAt),
          ),
          if (followup.completedAt != null) ...[
            const Divider(height: 32),
            _buildInfoRow(
              context,
              FluentIcons.checkmark_24_regular,
              'Completed',
              DateFormat('MMMM d, yyyy').format(followup.completedAt!),
              valueColor: context.appColors.income,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLinkedClientRow(BuildContext context, WidgetRef ref, String? clientId) {
    if (clientId == null) {
      return _buildInfoRow(context, FluentIcons.person_24_regular, 'Client', 'None linked', valueColor: context.appColors.textSecondary);
    }
    
    final clientsAsync = ref.watch(clientsProvider);
    return clientsAsync.when(
      skipLoadingOnReload: true,
      data: (clients) {
        final client = clients.where((c) => c.id == clientId).firstOrNull;
        return InkWell(
          onTap: client != null ? () => context.push('/clients/$clientId') : null,
          child: _buildInfoRow(
            context, 
            FluentIcons.person_24_regular, 
            'Client', 
            client?.name ?? 'Unknown',
            valueColor: client != null ? context.appColors.primary : context.appColors.textSecondary,
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Error loading client'),
    );
  }

  Widget _buildLinkedProjectRow(BuildContext context, WidgetRef ref, String? projectId) {
    if (projectId == null) {
      return _buildInfoRow(context, FluentIcons.briefcase_24_regular, 'Project', 'None linked', valueColor: context.appColors.textSecondary);
    }
    
    final projectsAsync = ref.watch(projectsProvider);
    return projectsAsync.when(
      skipLoadingOnReload: true,
      data: (projects) {
        final project = projects.where((p) => p.id == projectId).firstOrNull;
        return InkWell(
          onTap: project != null ? () => context.push('/projects/$projectId') : null,
          child: _buildInfoRow(
            context, 
            FluentIcons.briefcase_24_regular, 
            'Project', 
            project?.title ?? 'Unknown',
            valueColor: project != null ? context.appColors.primary : context.appColors.textSecondary,
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Error loading project'),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value, {Color? valueColor}) {
    return Row(
      children: [
        Icon(icon, color: context.appColors.textSecondary, size: 24),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: context.appColors.textSecondary, fontSize: 14)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(color: valueColor ?? context.appColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref, BusinessFollowupModel followup) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (followup.status != 'completed') ...[
          ElevatedButton.icon(
            onPressed: () async {
              await ref.read(businessFollowupServiceProvider).markCompleted(followup.id);
              if (context.mounted) context.pop();
            },
            icon: const Icon(FluentIcons.checkmark_24_filled, color: Colors.white),
            label: const Text('Mark Complete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.appColors.income,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (followup.status != 'cancelled') ...[
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(businessFollowupServiceProvider).markCancelled(followup.id);
              if (context.mounted) context.pop();
            },
            icon: Icon(FluentIcons.dismiss_24_regular, color: context.appColors.textPrimary),
            label: Text('Cancel Follow-up', style: TextStyle(color: context.appColors.textPrimary)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: context.appColors.border),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 12),
        ],
        TextButton.icon(
          onPressed: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: context.appColors.surface,
                title: Text('Archive Follow-up?', style: TextStyle(color: context.appColors.textPrimary)),
                content: Text('This will hide it from active lists but keep it in history.', style: TextStyle(color: context.appColors.textSecondary)),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel', style: TextStyle(color: context.appColors.textSecondary))),
                  TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Archive', style: TextStyle(color: Colors.red))),
                ],
              ),
            );
            if (confirm == true) {
              await ref.read(businessFollowupServiceProvider).softDeleteFollowup(followup.id);
              if (context.mounted) context.pop();
            }
          },
          icon: const Icon(FluentIcons.delete_24_regular, color: Colors.red),
          label: const Text('Delete / Archive', style: TextStyle(color: Colors.red)),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(BuildContext context, BusinessFollowupModel f) {
    Color color;
    switch (f.status) {
      case 'completed': color = context.appColors.income; break;
      case 'missed': color = context.appColors.expense; break;
      case 'cancelled': color = context.appColors.textSecondary; break;
      default: color = context.appColors.pending; break;
    }
    return _buildBadge(color, f.statusLabel);
  }

  Widget _buildTypeBadge(BuildContext context, BusinessFollowupModel f) {
    return _buildBadge(context.appColors.textPrimary, f.typeLabel, backgroundColor: context.appColors.border.withValues(alpha: 0.5));
  }

  Widget _buildPriorityBadge(BuildContext context, BusinessFollowupModel f) {
    Color color;
    switch (f.priority) {
      case 'urgent': color = context.appColors.expense; break;
      case 'high': color = Colors.orange; break;
      case 'low': color = context.appColors.textSecondary; break;
      default: color = context.appColors.primary; break;
    }
    return _buildBadge(color, f.priorityLabel);
  }

  Widget _buildBadge(Color color, String text, {Color? backgroundColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}
