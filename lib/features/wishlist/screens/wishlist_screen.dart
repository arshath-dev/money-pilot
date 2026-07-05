import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/wishlist_provider.dart';
import 'package:intl/intl.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(wishlistProvider);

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
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Text('No items in wishlist. Add one to save up!', style: TextStyle(color: context.appColors.textSecondary)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              final progress = item.estimatedCost > 0 
                  ? (item.savedAmount / item.estimatedCost).clamp(0.0, 1.0) 
                  : 0.0;
              final isCompleted = progress >= 1.0 || item.status == 'purchased';
              final color = isCompleted ? context.appColors.income : context.appColors.primary;
              
              return InkWell(
                onTap: () => context.push('/wishlist/${item.id}'),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.appColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.appColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(isCompleted ? Icons.check_circle : Icons.star_border, color: color),
                              const SizedBox(width: 8),
                              Text(item.itemName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: context.appColors.textPrimary)),
                            ],
                          ),
                          Text(
                            CurrencyFormatter.format(item.estimatedCost),
                            style: TextStyle(fontWeight: FontWeight.bold, color: color),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: progress,
                        backgroundColor: context.appColors.border,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Saved: ${CurrencyFormatter.format(item.savedAmount)} (${(progress * 100).toStringAsFixed(1)}%)', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                          if (item.targetDate != null)
                            Text('By: ${DateFormat.yMMMd().format(item.targetDate!)}', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => const Center(child: Text('Error loading wishlist')),
      ),
    );
  }
}
