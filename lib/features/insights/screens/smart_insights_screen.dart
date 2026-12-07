import 'package:flutter/material.dart';
import '../../../core/widgets/app_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../providers/insights_provider.dart';
import '../../../core/widgets/money_text.dart';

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
        skipLoadingOnReload: true,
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
        loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 4)),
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
                          MoneyText(insight.amount!, style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(insight.message, style: TextStyle(color: context.appColors.textSecondary, fontSize: 14, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          // Removed CTA buttons to keep the UI purely informational
        ],
      ),
    );
  }
}
