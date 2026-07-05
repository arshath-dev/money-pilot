import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/investment_details_provider.dart';
import 'package:intl/intl.dart';

class InvestmentDetailsScreen extends ConsumerWidget {
  final String investmentId;
  const InvestmentDetailsScreen({super.key, required this.investmentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(investmentDetailsProvider(investmentId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Investment Details'),
      ),
      body: detailsAsync.when(
        data: (details) {
          if (details == null) return const Center(child: Text('Investment not found'));
          final inv = details.investment;
          final history = details.history;
          
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(inv.name, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                      Text(inv.type.toUpperCase(), style: TextStyle(color: context.appColors.textSecondary)),
                      const SizedBox(height: 16),
                      Text(
                        CurrencyFormatter.format(inv.currentValue),
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(color: context.appColors.primary, fontWeight: FontWeight.bold),
                      ),
                      Text('Current Value', style: TextStyle(color: context.appColors.textSecondary)),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverToBoxAdapter(
                  child: Text('Value History', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                ),
              ),
              history.isEmpty 
                ? SliverToBoxAdapter(child: Center(child: Text('No history found', style: TextStyle(color: context.appColors.textSecondary))))
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final h = history[index];
                        return ListTile(
                          title: Text(CurrencyFormatter.format(h.value), style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(DateFormat('MMM dd, yyyy').format(h.date)),
                          trailing: h.note != null ? const Icon(Icons.note) : null,
                        );
                      },
                      childCount: history.length,
                    ),
                  ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => const Center(child: Text('Error loading details')),
      ),
    );
  }
}
