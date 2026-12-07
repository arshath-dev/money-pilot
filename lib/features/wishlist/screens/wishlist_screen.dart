import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/wishlist_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import 'package:intl/intl.dart';

class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});

  @override
  ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  String _searchQuery = '';
  String _activeFilter = 'All';

  final List<String> _filters = [
    'All', 'Planned', 'High Priority', 'Affordable', 'Need', 'Want', 'Growth', 'Bought', 'Cancelled'
  ];

  @override
  Widget build(BuildContext context) {
    final wishlistAsync = ref.watch(wishlistProvider);
    final availableBalanceAsync = ref.watch(availableBalanceProvider);

    final availableBalance = availableBalanceAsync.value ?? 0.0;

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Wishlist', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: context.appColors.surface,
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: context.appColors.primary),
            onPressed: () => context.push('/wishlist/add'),
          ),
        ],
      ),
      body: wishlistAsync.when(
        skipLoadingOnReload: true,
        data: (items) {
          final now = DateTime.now();
          final currentMonth = now.month;
          final currentYear = now.year;

          double totalPlannedCost = 0;
          int highPriorityCount = 0;
          int boughtThisMonth = 0;

          for (final item in items) {
            if (item.deletedAt != null) continue;
            
            final status = item.status.toLowerCase();
            if (status == 'planned' || status == 'saving' || status == 'planning') {
              totalPlannedCost += item.estimatedCost;
            }
            if (item.priority.toLowerCase() == 'high' || item.priority.toLowerCase() == 'urgent') {
              if (status != 'bought' && status != 'purchased' && status != 'cancelled') {
                highPriorityCount++;
              }
            }
            if (status == 'bought' || status == 'purchased') {
              final date = item.updatedAt ?? item.createdAt;
              if (date.month == currentMonth && date.year == currentYear) {
                boughtThisMonth++;
              }
            }
          }

          var filteredItems = items.where((item) {
            if (item.deletedAt != null) return false;
            if (_searchQuery.isNotEmpty) {
              if (!item.itemName.toLowerCase().contains(_searchQuery.toLowerCase())) {
                return false;
              }
            }
            final status = item.status.toLowerCase();
            final priority = item.priority.toLowerCase();
            final type = item.needWantType?.toLowerCase();

            switch (_activeFilter) {
              case 'Planned':
                return status == 'planned' || status == 'saving' || status == 'planning';
              case 'High Priority':
                return priority == 'high' || priority == 'urgent';
              case 'Affordable':
                return (status == 'planned' || status == 'saving' || status == 'planning') && (item.estimatedCost <= availableBalance);
              case 'Need':
                return type == 'need';
              case 'Want':
                return type == 'want';
              case 'Growth':
                return type == 'growth';
              case 'Bought':
                return status == 'bought' || status == 'purchased';
              case 'Cancelled':
                return status == 'cancelled';
              default:
                return true;
            }
          }).toList();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildSummaryCard(
                              context, 
                              'Planned Cost', 
                              CurrencyFormatter.format(totalPlannedCost),
                              Icons.account_balance_wallet,
                              context.appColors.primary
                            )
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSummaryCard(
                              context, 
                              'High Priority', 
                              highPriorityCount.toString(),
                              Icons.priority_high,
                              context.appColors.expense
                            )
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSummaryCard(
                              context, 
                              'Bought (Month)', 
                              boughtThisMonth.toString(),
                              Icons.shopping_bag,
                              context.appColors.income
                            )
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Search wishlist...',
                          prefixIcon: const Icon(Icons.search, color: Colors.grey),
                          filled: true,
                          fillColor: context.appColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (value) => setState(() => _searchQuery = value),
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _filters.map((filter) {
                            final isSelected = _activeFilter == filter;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(filter),
                                selected: isSelected,
                                onSelected: (selected) {
                                  if (selected) setState(() => _activeFilter = filter);
                                },
                                backgroundColor: context.appColors.surface,
                                selectedColor: context.appColors.primary.withValues(alpha: 0.2),
                                labelStyle: TextStyle(
                                  color: isSelected ? context.appColors.primary : context.appColors.textSecondary,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (filteredItems.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Text('No items match your criteria.', style: TextStyle(color: context.appColors.textSecondary)),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = filteredItems[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildWishlistCard(context, item, availableBalance),
                        );
                      },
                      childCount: filteredItems.length,
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => const Center(child: Text('Error loading wishlist')),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            title, 
            style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          )
        ],
      ),
    );
  }

  Widget _buildWishlistCard(BuildContext context, item, double availableBalance) {
    final status = item.status.toLowerCase();
    final isBought = status == 'bought' || status == 'purchased';
    final isCancelled = status == 'cancelled';
    final isAffordable = !isBought && !isCancelled && item.estimatedCost <= availableBalance;

    Color badgeColor = context.appColors.primary;
    if (isBought) badgeColor = context.appColors.income;
    if (isCancelled) badgeColor = context.appColors.textSecondary;

    return InkWell(
      onTap: () => context.push('/wishlist/${item.id}'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.appColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: isAffordable ? Border.all(color: context.appColors.primary.withValues(alpha: 0.5), width: 1.5) : Border.all(color: context.appColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(isBought ? Icons.check_circle : (isCancelled ? Icons.cancel : Icons.star_border), color: badgeColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.itemName, 
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600, 
                            color: isCancelled ? context.appColors.textSecondary : context.appColors.textPrimary,
                            decoration: isCancelled ? TextDecoration.lineThrough : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  CurrencyFormatter.format(item.estimatedCost),
                  style: TextStyle(fontWeight: FontWeight.bold, color: isCancelled ? context.appColors.textSecondary : context.appColors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (item.priority.isNotEmpty)
                  _buildChip(context, item.priority.toUpperCase(), _getPriorityColor(context, item.priority)),
                if (item.needWantType != null)
                  _buildChip(context, item.needWantType!.toUpperCase(), context.appColors.textSecondary),
                if (item.shop != null && item.shop!.isNotEmpty)
                  _buildChip(context, item.shop!, context.appColors.primary),
                if (isAffordable)
                  _buildChip(context, 'AFFORDABLE', context.appColors.income),
                if (isBought)
                  _buildChip(context, 'BOUGHT', context.appColors.income),
                if (isCancelled)
                  _buildChip(context, 'CANCELLED', context.appColors.textSecondary),
              ],
            ),
            if (item.targetDate != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(FluentIcons.calendar_16_regular, size: 16, color: context.appColors.textSecondary),
                  const SizedBox(width: 4),
                  Text('By: ${DateFormat.yMMMd().format(item.targetDate!)}', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                ],
              ),
            ]
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(BuildContext context, String priority) {
    switch (priority.toLowerCase()) {
      case 'urgent':
      case 'high': return context.appColors.expense;
      case 'medium': return Colors.orange;
      case 'low': return context.appColors.primary;
      default: return context.appColors.textSecondary;
    }
  }

  Widget _buildChip(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
