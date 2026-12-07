import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../providers/clients_dashboard_provider.dart';
import '../../../core/utils/currency_formatter.dart';

enum ClientFilter { all, active, inactive, archived, hasPending, topPaying }

class ClientsScreen extends ConsumerStatefulWidget {
  const ClientsScreen({super.key});

  @override
  ConsumerState<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends ConsumerState<ClientsScreen> {
  String _searchQuery = '';
  ClientFilter _filter = ClientFilter.all;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final dashboardAsync = ref.watch(clientsDashboardProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Clients', style: TextStyle(fontWeight: FontWeight.w600, color: colors.textPrimary)),
            Text('Track client money, projects, payments', style: TextStyle(fontSize: 12, color: colors.textSecondary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(FluentIcons.add_24_regular),
            onPressed: () => context.push('/clients/add'),
          ),
        ],
      ),
      body: dashboardAsync.when(
        skipLoadingOnReload: true,
        data: (data) {
          // Apply filters
          List<ClientDashboardItem> filtered = data.items.where((item) {
            final c = item.client;
            
            // Search
            if (_searchQuery.isNotEmpty) {
              if (!c.name.toLowerCase().contains(_searchQuery.toLowerCase()) && 
                  !(c.companyName?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)) {
                return false;
              }
            }
            
            // Filter
            switch (_filter) {
              case ClientFilter.all:
                if (c.status == 'archived') return false; // Hide archived by default
                break;
              case ClientFilter.active:
                if (c.status != 'active') return false;
                break;
              case ClientFilter.inactive:
                if (c.status != 'inactive') return false;
                break;
              case ClientFilter.archived:
                if (c.status != 'archived') return false;
                break;
              case ClientFilter.hasPending:
                if (item.pendingReceivable <= 0) return false;
                break;
              case ClientFilter.topPaying:
                if (c.status == 'archived') return false;
                break; // Handled by sort later
            }
            
            return true;
          }).toList();

          if (_filter == ClientFilter.topPaying) {
            filtered.sort((a, b) => b.totalReceived.compareTo(a.totalReceived));
          }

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
                          Expanded(child: _buildSummaryCard(context, 'Total Clients', '${data.totalClients}', FluentIcons.people_24_regular)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildSummaryCard(context, 'Active', '${data.activeClients}', FluentIcons.person_available_24_regular)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildSummaryCard(context, 'Total Revenue', CurrencyFormatter.format(data.totalClientRevenue), FluentIcons.money_24_regular, color: colors.primary)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildSummaryCard(context, 'Pending', CurrencyFormatter.format(data.totalPendingReceivables), FluentIcons.clock_24_regular, color: Colors.orange)),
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
                          hintText: 'Search clients...',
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
                          children: ClientFilter.values.map((f) {
                            final label = {
                              ClientFilter.all: 'All',
                              ClientFilter.active: 'Active',
                              ClientFilter.inactive: 'Inactive',
                              ClientFilter.archived: 'Archived',
                              ClientFilter.hasPending: 'Has Pending',
                              ClientFilter.topPaying: 'Top Paying',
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

              // Client List
              if (filtered.isEmpty)
                SliverFillRemaining(
                  child: Center(child: Text('No clients match your filters.', style: TextStyle(color: colors.textSecondary))),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildClientCard(context, filtered[index]),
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

  Widget _buildClientCard(BuildContext context, ClientDashboardItem item) {
    final colors = context.appColors;
    final c = item.client;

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
        onTap: () => context.push('/clients/${c.id}'),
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
                      c.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  _buildStatusBadge(context, c.status),
                  PopupMenuButton<String>(
                    icon: Icon(FluentIcons.more_vertical_24_regular, color: colors.textSecondary),
                    onSelected: (val) {
                      if (val == 'edit') {
                        context.push('/clients/edit/${c.id}');
                      } else if (val == 'view') {
                        context.push('/clients/${c.id}');
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'view', child: Text('View Details')),
                      const PopupMenuItem(value: 'edit', child: Text('Edit Client')),
                    ],
                  ),
                ],
              ),
              if (c.companyName != null && c.companyName!.isNotEmpty)
                Text(c.companyName!, style: TextStyle(color: colors.textSecondary, fontSize: 13)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildMetricData(context, 'Received', CurrencyFormatter.format(item.totalReceived), colors.primary),
                  _buildMetricData(context, 'Pending', CurrencyFormatter.format(item.pendingReceivable), Colors.orange),
                  _buildMetricData(context, 'Projects', '${item.projectCount}', colors.textPrimary),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (item.lastActivityDate != null)
                    Text('Last activity: ${_formatTimeAgo(item.lastActivityDate!)}', style: TextStyle(color: colors.textSecondary, fontSize: 11)),
                  if (item.lastPaymentDate != null)
                    Text('Last payment: ${_formatTimeAgo(item.lastPaymentDate!)}', style: TextStyle(color: colors.textSecondary, fontSize: 11)),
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
    } else if (status == 'archived') {
      bg = colors.expense.withValues(alpha: 0.1);
      fg = colors.expense;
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

  String _formatTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 365) return '${(diff.inDays / 365).floor()}y ago';
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()}mo ago';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}
