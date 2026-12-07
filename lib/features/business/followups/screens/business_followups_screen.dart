import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../providers/business_followups_provider.dart';
import '../models/business_followup_model.dart';
import '../../providers/clients_provider.dart';
import '../../providers/projects_provider.dart';

// Filter state provider
final followupFilterProvider = StateProvider<String>((ref) => 'All');

class BusinessFollowupsScreen extends ConsumerWidget {
  const BusinessFollowupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followupsAsync = ref.watch(businessFollowupsProvider);
    final filter = ref.watch(followupFilterProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Business Follow-ups', style: TextStyle(color: context.appColors.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/business/follow-ups/add'),
        backgroundColor: context.appColors.primary,
        icon: const Icon(FluentIcons.add_24_filled, color: Colors.white),
        label: const Text('Add Follow-up', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: followupsAsync.when(
        skipLoadingOnReload: true,
        data: (allFollowups) {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          
          final dueToday = allFollowups.where((f) => f.isDueToday).length;
          final overdue = allFollowups.where((f) => f.isOverdue).length;
          final upcoming = allFollowups.where((f) => f.isPending && f.dueDate != null && f.dueDate!.isAfter(today)).length;
          final completedThisMonth = allFollowups.where((f) => 
            f.isCompleted && f.completedAt != null && 
            f.completedAt!.year == now.year && f.completedAt!.month == now.month).length;

          // Apply filters
          List<BusinessFollowupModel> filteredList = allFollowups;
          if (filter == 'Today') {
            filteredList = allFollowups.where((f) => f.isDueToday).toList();
          } else if (filter == 'Overdue') {
            filteredList = allFollowups.where((f) => f.isOverdue).toList();
          } else if (filter == 'Upcoming') {
            filteredList = allFollowups.where((f) => f.isPending && f.dueDate != null && f.dueDate!.isAfter(today)).toList();
          } else if (filter == 'Payment' || filter == 'Meeting' || filter == 'Call') {
            filteredList = allFollowups.where((f) => f.type.toLowerCase() == filter.toLowerCase()).toList();
          } else if (filter == 'High Priority') {
            filteredList = allFollowups.where((f) => f.priority == 'high' || f.priority == 'urgent').toList();
          } else if (filter == 'Completed') {
            filteredList = allFollowups.where((f) => f.isCompleted).toList();
          } else if (filter == 'Cancelled') {
            filteredList = allFollowups.where((f) => f.status == 'cancelled').toList();
          }

          // Sort logically
          filteredList.sort((a, b) {
            if (a.isPending && !b.isPending) return -1;
            if (!a.isPending && b.isPending) return 1;
            
            if (a.dueDate != null && b.dueDate != null) {
              return a.dueDate!.compareTo(b.dueDate!);
            }
            if (a.dueDate != null) return -1;
            if (b.dueDate != null) return 1;
            
            return b.createdAt.compareTo(a.createdAt);
          });

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Text(
                    'Track client calls, payments, meetings, and project reminders.',
                    style: TextStyle(color: context.appColors.textSecondary, fontSize: 16),
                  ),
                ),
              ),
              
              // Summary Cards
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      _buildSummaryCard(context, 'Due Today', dueToday.toString(), context.appColors.primary),
                      const SizedBox(width: 12),
                      _buildSummaryCard(context, 'Overdue', overdue.toString(), context.appColors.expense),
                      const SizedBox(width: 12),
                      _buildSummaryCard(context, 'Upcoming', upcoming.toString(), context.appColors.income),
                      const SizedBox(width: 12),
                      _buildSummaryCard(context, 'Completed', completedThisMonth.toString(), context.appColors.textSecondary),
                    ],
                  ),
                ),
              ),

              // Filter chips
              SliverToBoxAdapter(
                child: Container(
                  height: 50,
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      'All', 'Today', 'Overdue', 'Upcoming', 'Payment', 'Meeting', 'Call', 'High Priority', 'Completed', 'Cancelled'
                    ].map((f) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(f, style: TextStyle(color: filter == f ? context.appColors.background : context.appColors.textPrimary)),
                        selected: filter == f,
                        selectedColor: context.appColors.textPrimary,
                        backgroundColor: context.appColors.surface,
                        onSelected: (_) => ref.read(followupFilterProvider.notifier).state = f,
                      ),
                    )).toList(),
                  ),
                ),
              ),

              if (filteredList.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Text('No follow-ups found.', style: TextStyle(color: context.appColors.textSecondary)),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final followup = filteredList[index];
                        return _buildFollowupCard(context, ref, followup);
                      },
                      childCount: filteredList.length,
                    ),
                  ),
                ),
                
              const SliverToBoxAdapter(child: SizedBox(height: 100)), // Bottom padding for FAB
            ],
          );
        },
        loading: () => Center(child: CircularProgressIndicator(color: context.appColors.primary)),
        error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: context.appColors.expense))),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, String count, Color color) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 8),
          Text(count, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildFollowupCard(BuildContext context, WidgetRef ref, BusinessFollowupModel followup) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: context.appColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/business/follow-ups/${followup.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      followup.title,
                      style: TextStyle(
                        color: context.appColors.textPrimary, 
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        decoration: followup.isCompleted || followup.status == 'cancelled' ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  _buildStatusBadge(context, followup),
                ],
              ),
              if (followup.description != null && followup.description!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  followup.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.appColors.textSecondary, fontSize: 13),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildTypeBadge(context, followup),
                  const SizedBox(width: 8),
                  _buildPriorityBadge(context, followup),
                ],
              ),
              const SizedBox(height: 12),
              
              // Context row (Client/Project/Date)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.appColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    if (followup.dueDate != null) ...[
                      Row(
                        children: [
                          Icon(FluentIcons.calendar_20_regular, size: 16, color: followup.isOverdue ? context.appColors.expense : context.appColors.textSecondary),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('MMM d, yyyy').format(followup.dueDate!),
                            style: TextStyle(
                              color: followup.isOverdue ? context.appColors.expense : context.appColors.textSecondary,
                              fontWeight: followup.isOverdue ? FontWeight.bold : FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                          if (followup.isDueToday)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text('(Today)', style: TextStyle(color: context.appColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      children: [
                        Icon(FluentIcons.person_20_regular, size: 16, color: context.appColors.textSecondary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: followup.linkedClientId != null
                              ? Consumer(builder: (context, ref, child) {
                                  final clientsAsync = ref.watch(clientsProvider);
                                  return clientsAsync.when(
                                    skipLoadingOnReload: true,
                                    data: (clients) {
                                      final c = clients.where((e) => e.id == followup.linkedClientId).firstOrNull;
                                      return Text(c?.name ?? 'Unknown Client', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12));
                                    },
                                    loading: () => const SizedBox.shrink(),
                                    error: (_, __) => const SizedBox.shrink(),
                                  );
                                })
                              : Text('No client linked', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12, fontStyle: FontStyle.italic)),
                        ),
                      ],
                    ),
                    if (followup.linkedProjectId != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(FluentIcons.briefcase_20_regular, size: 16, color: context.appColors.textSecondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Consumer(builder: (context, ref, child) {
                              final projectsAsync = ref.watch(projectsProvider);
                              return projectsAsync.when(
                                skipLoadingOnReload: true,
                                data: (projects) {
                                  final p = projects.where((e) => e.id == followup.linkedProjectId).firstOrNull;
                                  return Text(p?.title ?? 'Unknown Project', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12));
                                },
                                loading: () => const SizedBox.shrink(),
                                error: (_, __) => const SizedBox.shrink(),
                              );
                            }),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        f.statusLabel,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildPriorityBadge(BuildContext context, BusinessFollowupModel f) {
    Color color;
    switch (f.priority) {
      case 'urgent': color = context.appColors.expense; break;
      case 'high': color = Colors.orange; break;
      case 'low': color = context.appColors.textSecondary; break;
      default: color = context.appColors.primary; break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(FluentIcons.flag_16_filled, size: 12, color: color),
          const SizedBox(width: 4),
          Text(f.priorityLabel, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTypeBadge(BuildContext context, BusinessFollowupModel f) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.appColors.border.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(f.typeLabel, style: TextStyle(color: context.appColors.textPrimary, fontSize: 10)),
    );
  }
}
