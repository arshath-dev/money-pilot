import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/wishlist_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';
import '../providers/wishlist_details_provider.dart';
import '../providers/wishlist_provider.dart';
import '../../../core/widgets/transaction_card.dart';
import '../../transactions/providers/transactions_display_provider.dart';
import '../../categories/providers/categories_provider.dart';
import '../../notes/widgets/linked_notes_widget.dart';


class WishlistDetailsScreen extends ConsumerWidget {
  final String wishlistId;

  const WishlistDetailsScreen({
    super.key,
    required this.wishlistId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(wishlistDetailsProvider(wishlistId));

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Wishlist Details', style: TextStyle(color: context.appColors.textPrimary)),
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
        actions: [
          stateAsync.whenOrNull(
            data: (state) => IconButton(
              icon: Icon(Icons.edit, color: context.appColors.primary),
              onPressed: () {
                if (state.wishlist.deletedAt != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cannot edit an archived wishlist item.')),
                  );
                  return;
                }
                _showEditDialog(context, state.wishlist);
              },
            ),
          ) ?? const SizedBox.shrink(),
          stateAsync.whenOrNull(
            data: (state) {
              if (state.wishlist.deletedAt != null) {
                return const SizedBox.shrink(); // Hide delete button if already archived
              }
              return IconButton(
                icon: Icon(Icons.delete_outline, color: context.appColors.expense),
                onPressed: () {
                  _confirmDelete(context, ref, state.wishlist, state.transactions.isNotEmpty);
                },
              );
            },
          ) ?? const SizedBox.shrink(),
        ],
      ),
      body: stateAsync.when(
        skipLoadingOnReload: true,
        loading: () => Center(child: CircularProgressIndicator(color: context.appColors.primary)),
        error: (error, stack) => Center(
          child: Text('Error: $error', style: TextStyle(color: context.appColors.expense)),
        ),
        data: (state) => _buildContent(context, state, ref),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WishlistDetailsState state, WidgetRef ref) {
    final isBought = state.wishlist.status.toLowerCase() == 'bought' || state.wishlist.status.toLowerCase() == 'purchased';
    final isCancelled = state.wishlist.status.toLowerCase() == 'cancelled';
    final isActive = !isBought && !isCancelled && state.wishlist.deletedAt == null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, state.wishlist),
          const SizedBox(height: 32),
          _buildMetricsGrid(context, state.wishlist),
          const SizedBox(height: 32),
          
          if (isActive) ...[
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await context.push('/add-transaction?type=expense&moneyAction=purchase&linkedWishlistId=${state.wishlist.id}&amount=${state.wishlist.estimatedCost}&title=${Uri.encodeComponent(state.wishlist.itemName)}');
                      ref.invalidate(wishlistDetailsProvider(wishlistId));
                      ref.invalidate(wishlistProvider);
                    },
                    icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                    label: const Text('Mark Bought', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.appColors.income,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _markCancelled(context, ref, state.wishlist),
                    icon: const Icon(Icons.cancel_outlined, color: Colors.white),
                    label: const Text('Cancel Item', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.appColors.expense,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
          
          _buildDetailsList(context, state.wishlist, ref),
          const SizedBox(height: 32),
          LinkedNotesWidget(
            linkedWishlistId: wishlistId,
            prefilledType: 'finance',
          ),
          if (state.transactions.isNotEmpty) ...[
            const SizedBox(height: 32),
            _buildTransactionsList(context, ref, state.transactions),
          ],
        ],
      ),
    );
  }

  void _markCancelled(BuildContext context, WidgetRef ref, WishlistModel wishlist) async {
    final repo = ref.read(wishlistRepositoryProvider);
    await repo.updateWishlist(wishlist.copyWith(status: 'cancelled', updatedAt: DateTime.now()));
    ref.invalidate(wishlistDetailsProvider(wishlist.id));
    ref.invalidate(wishlistProvider);
  }

  Widget _buildHeader(BuildContext context, WishlistModel wishlist) {
    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.appColors.surface,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: context.appColors.primary.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              Icons.star_rounded,
              size: 48,
              color: context.appColors.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            wishlist.itemName,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: context.appColors.textPrimary,
              decoration: wishlist.status.toLowerCase() == 'cancelled' ? TextDecoration.lineThrough : null,
            ),
          ),
          const SizedBox(height: 8),
          if (wishlist.deletedAt != null)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: context.appColors.expense.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'ARCHIVED',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: context.appColors.expense,
                ),
              ),
            ),
          Text(
            wishlist.status.toUpperCase(),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _getStatusColor(context, wishlist.status),
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case 'planned':
      case 'saving':
      case 'planning':
        return context.appColors.primary;
      case 'bought':
      case 'purchased':
        return context.appColors.income;
      case 'cancelled':
        return context.appColors.expense;
      default:
        return context.appColors.textSecondary;
    }
  }

  Widget _buildMetricsGrid(BuildContext context, WishlistModel wishlist) {
    return _buildMetricCard(
      context,
      'Estimated Cost',
      CurrencyFormatter.format(wishlist.estimatedCost),
      context.appColors.textPrimary,
    );
  }

  Widget _buildMetricCard(BuildContext context, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: context.appColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsList(BuildContext context, WishlistModel wishlist, WidgetRef ref) {
    String categoryName = 'None';
    if (wishlist.categoryId != null) {
      final cats = ref.watch(categoriesProvider).value ?? [];
      final match = cats.where((c) => c.id == wishlist.categoryId).firstOrNull;
      if (match != null) categoryName = match.name;
    }

    return Container(
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildDetailRow(context, 'Priority', wishlist.priority.toUpperCase()),
          const Divider(height: 16),
          if (wishlist.needWantType != null) ...[
            _buildDetailRow(context, 'Type', wishlist.needWantType!.toUpperCase()),
            const Divider(height: 16),
          ],
          _buildDetailRow(context, 'Category', categoryName),
          const Divider(height: 16),
          if (wishlist.shop != null) ...[
            _buildDetailRow(context, 'Shop', wishlist.shop!),
            const Divider(height: 16),
          ],
          if (wishlist.link != null) ...[
            _buildDetailRow(context, 'Link', wishlist.link!),
            const Divider(height: 16),
          ],
          if (wishlist.note != null) ...[
            _buildDetailRow(context, 'Note', wishlist.note!),
            const Divider(height: 16),
          ],
          _buildDetailRow(
            context, 
            'Target Date', 
            wishlist.targetDate != null ? DateFormatter.formatTransactionDate(wishlist.targetDate!) : 'Not set',
          ),
          const Divider(height: 16),
          _buildDetailRow(context, 'Created', DateFormatter.formatTransactionDate(wishlist.createdAt)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(
              color: context.appColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsList(BuildContext context, WidgetRef ref, List<TransactionModel> transactions) {
    final displayDataAsync = ref.watch(transactionsDisplayProvider(transactions));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Related Transactions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: context.appColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        displayDataAsync.when(
          skipLoadingOnReload: true,
          data: (displayData) => ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayData.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final data = displayData[index];
              return TransactionCard(
                data: data,
                onTap: () {
                  context.push('/transactions/${data.id}');
                },
              );
            },
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => const Center(child: Text('Error loading transactions')),
        ),
      ],
    );
  }

  void _showEditDialog(BuildContext context, WishlistModel wishlist) {
    context.push('/wishlist/edit/${wishlist.id}');
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, WishlistModel wishlist, bool hasTransactions) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.appColors.surface,
        title: Text(hasTransactions ? 'Archive Item?' : 'Delete Item?', style: TextStyle(color: context.appColors.textPrimary)),
        content: Text(
          hasTransactions
              ? 'This wishlist item has linked transactions (e.g., it was bought). To preserve financial records, it will be archived instead of permanently deleted.'
              : 'Are you sure you want to permanently delete this wishlist item?',
          style: TextStyle(color: context.appColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text('Cancel', style: TextStyle(color: context.appColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: context.appColors.expense,
            ),
            onPressed: () async {
              final repo = ref.read(wishlistRepositoryProvider);
              if (hasTransactions) {
                // Archive
                await repo.updateWishlist(wishlist.copyWith(
                  deletedAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ));
              } else {
                // Delete
                await repo.deleteWishlist(wishlist.id);
              }
              ref.invalidate(wishlistProvider);
              
              if (context.mounted) {
                context.pop(); // close dialog
                context.pop(); // go back
              }
            },
            child: Text(hasTransactions ? 'Archive' : 'Delete', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
