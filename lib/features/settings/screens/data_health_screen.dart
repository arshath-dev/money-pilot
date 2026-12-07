import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/data_health_service.dart';
import '../providers/data_health_provider.dart';
import '../services/data_management_service.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../transactions/providers/transactions_provider.dart';

class DataHealthScreen extends ConsumerWidget {
  const DataHealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthState = ref.watch(dataHealthProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Health'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(dataHealthProvider.notifier).refresh(),
          ),
        ],
      ),
      body: healthState.when(
        skipLoadingOnReload: true,
        data: (items) {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return _buildHealthCard(context, ref, items[index]);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text('Error loading health checks:\n$err', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.read(dataHealthProvider.notifier).refresh(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHealthCard(BuildContext context, WidgetRef ref, DataHealthItem item) {
    Color statusColor;
    IconData statusIcon;

    switch (item.status) {
      case DataHealthStatus.healthy:
        statusColor = context.colors.primary;
        statusIcon = Icons.check_circle;
        break;
      case DataHealthStatus.warning:
        statusColor = context.colors.pending;
        statusIcon = Icons.warning_amber_rounded;
        break;
      case DataHealthStatus.danger:
        statusColor = context.colors.expense;
        statusIcon = Icons.error_outline;
        break;
      case DataHealthStatus.unknown:
        statusColor = context.colors.textDisabled;
        statusIcon = Icons.help_outline;
    }

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.colors.textPrimary,
                  ),
                ),
              ),
              if (item.issueCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${item.issueCount} Issues',
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.description,
            style: TextStyle(
              color: context.colors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          if (item.actionType != null) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            _buildAction(context, ref, item.actionType!),
          ],
        ],
      ),
    );
  }

  Widget _buildAction(BuildContext context, WidgetRef ref, DataHealthActionType actionType) {
    switch (actionType) {
      case DataHealthActionType.recalculateBalances:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () async {
              try {
                // Show loading snackbar
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Recalculating balances...')),
                );
                
                // Perform the action via the service
                await ref.read(dataManagementProvider).recalculateAllBalances();
                
                // Invalidate providers so UI updates
                ref.invalidate(accountsProvider);
                ref.invalidate(totalBalanceProvider);
                ref.invalidate(transactionsProvider);
                
                // Refresh health status
                await ref.read(dataHealthProvider.notifier).refresh();
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Balances recalculated successfully!')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to recalculate: $e')),
                  );
                }
              }
            },
            icon: const Icon(Icons.calculate, color: Colors.white),
            label: const Text('Recalculate Balances', style: TextStyle(color: Colors.white)),
          ),
        );
      case DataHealthActionType.openBackup:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              context.push('/settings/backup');
            },
            icon: const Icon(Icons.backup, color: Colors.white),
            label: const Text('Open Backup / Restore', style: TextStyle(color: Colors.white)),
          ),
        );
      case DataHealthActionType.reviewIssues:
        return SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Issue review is currently view-only. Check transactions to fix manually.')),
              );
            },
            icon: Icon(Icons.search, color: context.colors.primary),
            label: Text('Review Details', style: TextStyle(color: context.colors.primary)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: context.colors.primary),
            ),
          ),
        );
    }
  }
}
