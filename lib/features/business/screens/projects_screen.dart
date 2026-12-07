import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../providers/projects_dashboard_provider.dart';
import '../../../core/utils/currency_formatter.dart';

enum ProjectFilter { all, active, planned, completed, cancelled, hasPending, profitable, loss }

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  String _searchQuery = '';
  ProjectFilter _filter = ProjectFilter.all;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final dashboardAsync = ref.watch(projectsDashboardProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Projects', style: TextStyle(fontWeight: FontWeight.w600, color: colors.textPrimary)),
            Text('Track income, expenses, profit, pending', style: TextStyle(fontSize: 12, color: colors.textSecondary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(FluentIcons.add_24_regular),
            onPressed: () => context.push('/projects/add'),
          ),
        ],
      ),
      body: dashboardAsync.when(
        skipLoadingOnReload: true,
        data: (data) {
          // Apply filters
          List<ProjectDashboardItem> filtered = data.items.where((item) {
            final p = item.project;
            
            // Search
            if (_searchQuery.isNotEmpty) {
              if (!p.title.toLowerCase().contains(_searchQuery.toLowerCase())) {
                return false;
              }
            }
            
            // Filter
            switch (_filter) {
              case ProjectFilter.all:
                if (p.status == 'cancelled') return false; // Hide cancelled by default
                break;
              case ProjectFilter.active:
                if (p.status != 'active') return false;
                break;
              case ProjectFilter.planned:
                if (p.status != 'planned') return false;
                break;
              case ProjectFilter.completed:
                if (p.status != 'completed') return false;
                break;
              case ProjectFilter.cancelled:
                if (p.status != 'cancelled') return false;
                break;
              case ProjectFilter.hasPending:
                if (item.pendingReceivable <= 0) return false;
                break;
              case ProjectFilter.profitable:
                if (item.profit <= 0) return false;
                break;
              case ProjectFilter.loss:
                if (item.profit >= 0) return false;
                break;
            }
            
            return true;
          }).toList();

          return CustomScrollView(
            slivers: [
              // Summary Cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _buildSummaryCard(context, 'Active', '${data.activeProjects}', FluentIcons.briefcase_24_regular)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildSummaryCard(context, 'Net Profit', CurrencyFormatter.format(data.netProfit), FluentIcons.arrow_up_24_regular, color: data.netProfit >= 0 ? colors.income : colors.expense)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildSummaryCard(context, 'Revenue', CurrencyFormatter.format(data.totalRevenue), FluentIcons.money_24_regular, color: colors.primary)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildSummaryCard(context, 'Pending', CurrencyFormatter.format(data.totalPendingPayments), FluentIcons.clock_24_regular, color: Colors.orange)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Search & Filter
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: 'Search projects...',
                          prefixIcon: const Icon(FluentIcons.search_24_regular),
                          filled: true,
                          fillColor: colors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ProjectFilter.values.map((f) {
                            final label = {
                              ProjectFilter.all: 'All',
                              ProjectFilter.active: 'Active',
                              ProjectFilter.planned: 'Planned',
                              ProjectFilter.completed: 'Completed',
                              ProjectFilter.cancelled: 'Cancelled',
                              ProjectFilter.hasPending: 'Has Pending',
                              ProjectFilter.profitable: 'Profitable',
                              ProjectFilter.loss: 'Loss',
                            }[f]!;
                            final isSelected = _filter == f;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(label),
                                selected: isSelected,
                                onSelected: (val) => setState(() => _filter = f),
                                selectedColor: colors.primary.withValues(alpha: 0.2),
                                checkmarkColor: colors.primary,
                                // The theme's selected label is white, made for a solid
                                // chip; on this light tint it must be dark to be read.
                                labelStyle: TextStyle(
                                  color: isSelected ? colors.primaryDark : colors.textPrimary,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              // Project List
              if (filtered.isEmpty)
                SliverFillRemaining(
                  child: Center(child: Text('No projects match your filters.', style: TextStyle(color: colors.textSecondary))),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildProjectCard(context, filtered[index]),
                    childCount: filtered.length,
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: colors.expense))),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, String value, IconData icon, {Color? color}) {
    final colors = context.appColors;
    final iconColor = color ?? colors.textSecondary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: TextStyle(color: colors.textSecondary, fontSize: 12))),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildProjectCard(BuildContext context, ProjectDashboardItem item) {
    final colors = context.appColors;
    final p = item.project;
    final clientName = item.client?.name ?? 'Unknown Client';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/projects/${p.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      p.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  _buildStatusBadge(context, p.status),
                  PopupMenuButton<String>(
                    icon: Icon(FluentIcons.more_vertical_24_regular, color: colors.textSecondary),
                    onSelected: (val) {
                      if (val == 'edit') {
                        context.push('/projects/edit/${p.id}');
                      } else if (val == 'view') {
                        context.push('/projects/${p.id}');
                      } else if (val == 'payment') {
                        context.push('/add-transaction?type=income&moneyAction=client_payment&linkedClientId=${p.clientId}&linkedProjectId=${p.id}&lifeArea=Business');
                      } else if (val == 'expense') {
                        context.push('/add-transaction?type=expense&moneyAction=project_expense&linkedClientId=${p.clientId}&linkedProjectId=${p.id}&lifeArea=Business');
                      } else if (val == 'receivable') {
                        context.push('/pending-payments/add?type=receivable&linkedClientId=${p.clientId}&linkedProjectId=${p.id}');
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'view', child: Text('View Details')),
                      const PopupMenuItem(value: 'edit', child: Text('Edit Project')),
                      const PopupMenuItem(value: 'payment', child: Text('Record Payment')),
                      const PopupMenuItem(value: 'expense', child: Text('Add Expense')),
                      const PopupMenuItem(value: 'receivable', child: Text('Add Pending Payment')),
                    ],
                  ),
                ],
              ),
              Text('Client: $clientName', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
              const SizedBox(height: 16),
              
              if (p.budgetAmount > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Text('Quoted / Budget: ', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                      Text(CurrencyFormatter.format(p.budgetAmount), style: TextStyle(color: colors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildMetricData(context, 'Received', CurrencyFormatter.format(item.totalReceived), colors.income),
                  _buildMetricData(context, 'Expenses', CurrencyFormatter.format(item.totalExpenses), colors.expense),
                  _buildMetricData(context, 'Profit', CurrencyFormatter.format(item.profit), item.profit >= 0 ? colors.income : colors.expense),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (item.pendingReceivable > 0)
                    Text('Pending: ${CurrencyFormatter.format(item.pendingReceivable)}', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 13))
                  else
                    const SizedBox(),
                    
                  if (p.endDate != null)
                    Text('Due: ${DateFormat.yMMMd().format(p.endDate!)}', style: TextStyle(color: colors.textSecondary, fontSize: 11)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    final colors = context.appColors;
    Color bg = colors.surface;
    Color fg = colors.textSecondary;
    
    if (status == 'active') {
      bg = colors.primary.withValues(alpha: 0.1);
      fg = colors.primary;
    } else if (status == 'completed') {
      bg = colors.income.withValues(alpha: 0.1);
      fg = colors.income;
    } else if (status == 'cancelled') {
      bg = colors.expense.withValues(alpha: 0.1);
      fg = colors.expense;
    } else if (status == 'planned') {
      bg = Colors.orange.withValues(alpha: 0.1);
      fg = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildMetricData(BuildContext context, String label, String value, Color valueColor) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: colors.textSecondary, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: valueColor, fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
