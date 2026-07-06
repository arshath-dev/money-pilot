import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/insights_provider.dart';

class SmartInsightsScreen extends ConsumerWidget {
  const SmartInsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(insightsProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Smart Insights', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: context.appColors.surface,
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
      ),
      body: insightsAsync.when(
        data: (insights) {
          if (insights.isEmpty) {
            return Center(child: Text('No insights available.', style: TextStyle(color: context.appColors.textSecondary)));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: insights.length,
            itemBuilder: (context, index) {
              final insight = insights[index];
              return _buildInsightCard(context, insight);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: context.appColors.expense))),
      ),
    );
  }

  Widget _buildInsightCard(BuildContext context, InsightCardData insight) {
    Color getSeverityColor() {
      switch (insight.severity) {
        case InsightSeverity.good:
          return context.appColors.income;
        case InsightSeverity.warning:
          return Colors.orange;
        case InsightSeverity.danger:
          return context.appColors.expense;
        case InsightSeverity.neutral:
          return context.appColors.primary; // Or a subtle blue-gray if defined
      }
    }

    final color = getSeverityColor();

    return Container(
      key: ValueKey(insight.id),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        // Left accent border effect
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(-2, 0), // left border glow hint
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(insight.icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Text(insight.title, style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16))),
                        if (insight.amount != null)
                          Text(CurrencyFormatter.format(insight.amount!), style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(insight.message, style: TextStyle(color: context.appColors.textSecondary, fontSize: 14, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          if (insight.actionLabel != null && insight.actionRoute != null && insight.actionRoute!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.push(insight.actionRoute!);
                },
                icon: const Icon(FluentIcons.arrow_right_20_regular, size: 16, color: Colors.white),
                label: Text(insight.actionLabel!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  minimumSize: Size.zero,
                  elevation: 0,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
