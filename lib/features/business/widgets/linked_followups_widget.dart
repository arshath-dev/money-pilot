import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../followups/providers/business_followups_provider.dart';
import '../followups/models/business_followup_model.dart';

class LinkedFollowupsWidget extends ConsumerWidget {
  final String? linkedClientId;
  final String? linkedProjectId;

  const LinkedFollowupsWidget({
    super.key,
    this.linkedClientId,
    this.linkedProjectId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (linkedClientId == null && linkedProjectId == null) {
      return const SizedBox.shrink();
    }

    final AsyncValue<List<BusinessFollowupModel>> followupsAsync;
    if (linkedProjectId != null) {
      followupsAsync = ref.watch(projectFollowupsProvider(linkedProjectId!));
    } else {
      followupsAsync = ref.watch(clientFollowupsProvider(linkedClientId!));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Follow-ups', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            Row(
              children: [
                IconButton(
                  icon: Icon(FluentIcons.add_24_regular, color: context.appColors.primary),
                  onPressed: () {
                    String query = '?';
                    if (linkedClientId != null) query += 'linkedClientId=$linkedClientId&';
                    if (linkedProjectId != null) query += 'linkedProjectId=$linkedProjectId';
                    context.push('/business/follow-ups/add$query');
                  },
                  tooltip: 'Add Follow-up',
                ),
                TextButton(
                  onPressed: () {
                    context.push('/business/follow-ups');
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        followupsAsync.when(
          skipLoadingOnReload: true,
          data: (followups) {
            if (followups.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.appColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.appColors.border),
                ),
                child: Text('No follow-ups linked.', style: TextStyle(color: context.appColors.textSecondary, fontStyle: FontStyle.italic)),
              );
            }

            final sorted = List.of(followups);
            sorted.sort((a, b) {
              if (a.isPending && !b.isPending) return -1;
              if (!a.isPending && b.isPending) return 1;
              if (a.dueDate != null && b.dueDate != null) return a.dueDate!.compareTo(b.dueDate!);
              if (a.dueDate != null) return -1;
              if (b.dueDate != null) return 1;
              return b.createdAt.compareTo(a.createdAt);
            });
            final displayList = sorted.take(3).toList();

            return Column(
              children: displayList.map((f) => _buildFollowupTile(context, f)).toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Text('Error: $err', style: TextStyle(color: context.appColors.expense)),
        ),
      ],
    );
  }

  Widget _buildFollowupTile(BuildContext context, BusinessFollowupModel followup) {
    Color statusColor;
    switch (followup.status) {
      case 'completed': statusColor = context.appColors.income; break;
      case 'missed': statusColor = context.appColors.expense; break;
      case 'cancelled': statusColor = context.appColors.textSecondary; break;
      default: statusColor = context.appColors.pending; break;
    }

    return Card(
      color: context.appColors.surface,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: context.appColors.border)),
      elevation: 0,
      child: ListTile(
        title: Text(
          followup.title, 
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: followup.isCompleted || followup.status == 'cancelled' ? TextDecoration.lineThrough : null,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Text(followup.statusLabel, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold)),
            if (followup.dueDate != null) ...[
              const SizedBox(width: 8),
              Icon(FluentIcons.calendar_16_regular, size: 12, color: followup.isOverdue ? context.appColors.expense : context.appColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                DateFormat('MMM d').format(followup.dueDate!),
                style: TextStyle(
                  color: followup.isOverdue ? context.appColors.expense : context.appColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
        trailing: const Icon(FluentIcons.chevron_right_24_regular),
        onTap: () => context.push('/business/follow-ups/${followup.id}'),
      ),
    );
  }
}
