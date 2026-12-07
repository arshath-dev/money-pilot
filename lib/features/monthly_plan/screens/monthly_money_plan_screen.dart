import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_text.dart';
import '../providers/monthly_money_plan_provider.dart';

class MonthlyMoneyPlanScreen extends ConsumerWidget {
  const MonthlyMoneyPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(monthlyMoneyPlanProvider);
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('Monthly Money Plan', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: colors.surface,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      body: planAsync.when(
        skipLoadingOnReload: true,
        data: (plan) => _buildBody(context, plan, colors),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: colors.expense))),
      ),
    );
  }

  Widget _buildBody(BuildContext context, MonthlyMoneyPlanData plan, AppColorsExtension colors) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildIncomePoolCard(plan, colors),
          const SizedBox(height: 24),
          _buildSegmentedBar(plan, colors),
          const SizedBox(height: 24),
          _buildWarnings(plan, colors),
          const SizedBox(height: 24),
          _buildAllocationGrid(plan, colors),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildIncomePoolCard(MonthlyMoneyPlanData plan, AppColorsExtension colors) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: plan.isOverAllocated ? colors.expense : colors.border),
      ),
      child: Column(
        children: [
          Text(
            'TOTAL INCOME POOL',
            style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),
          AmountText(
            amount: plan.incomePool,
            style: TextStyle(color: colors.income, fontSize: 36, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  Text('Confirmed', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                  AmountText(amount: plan.confirmedIncome, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600)),
                ],
              ),
              Container(width: 1, height: 30, color: colors.border),
              Column(
                children: [
                  Text('Expected', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                  AmountText(amount: plan.expectedIncome, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            plan.statusMessage,
            style: TextStyle(color: plan.isOverAllocated ? colors.expense : colors.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedBar(MonthlyMoneyPlanData plan, AppColorsExtension colors) {
    if (plan.incomePool <= 0) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ALLOCATION OVERVIEW',
          style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 16,
            child: Row(
              children: [
                _buildSegment(plan.needs.actualPercent, Colors.blue),
                _buildSegment(plan.wants.actualPercent, Colors.purple),
                _buildSegment(plan.growth.actualPercent, colors.primary),
                _buildSegment(plan.waste.actualPercent, colors.expense),
                _buildSegment(plan.unallocated.actualPercent > 0 ? plan.unallocated.actualPercent : 0, Colors.grey.shade800),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${plan.allocationPercent.toStringAsFixed(1)}% Allocated', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
            Text('${plan.unallocated.actualPercent.toStringAsFixed(1)}% Free', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
          ],
        ),
      ],
    );
  }

  Widget _buildSegment(double percent, Color color) {
    if (percent <= 0) return const SizedBox.shrink();
    return Expanded(
      flex: (percent * 10).toInt(),
      child: Container(color: color),
    );
  }

  Widget _buildWarnings(MonthlyMoneyPlanData plan, AppColorsExtension colors) {
    final List<Widget> items = [];

    for (final warning in plan.warnings) {
      items.add(_buildInsightTile(warning, colors.expense, Icons.warning_amber_rounded, colors));
      items.add(const SizedBox(height: 8));
    }
    for (final pos in plan.positives) {
      items.add(_buildInsightTile(pos, colors.income, Icons.check_circle_outline, colors));
      items.add(const SizedBox(height: 8));
    }

    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items,
    );
  }

  Widget _buildInsightTile(String message, Color color, IconData icon, AppColorsExtension colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: TextStyle(color: colors.textPrimary, fontSize: 13))),
        ],
      ),
    );
  }

  Widget _buildAllocationGrid(MonthlyMoneyPlanData plan, AppColorsExtension colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DETAILED BREAKDOWN',
          style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        const SizedBox(height: 12),
        _buildBucketCard(plan.needs, Colors.blue, colors),
        const SizedBox(height: 12),
        _buildBucketCard(plan.wants, Colors.purple, colors),
        const SizedBox(height: 12),
        _buildBucketCard(plan.growth, colors.primary, colors),
        const SizedBox(height: 12),
        _buildBucketCard(plan.waste, colors.expense, colors),
        const SizedBox(height: 12),
        _buildBucketCard(plan.unallocated, Colors.grey.shade400, colors, isUnallocated: true),
      ],
    );
  }

  Widget _buildBucketCard(MoneyPlanBucket bucket, Color color, AppColorsExtension colors, {bool isUnallocated = false}) {
    final diff = bucket.differenceFromTarget;
    Color diffColor = colors.textSecondary;
    String diffText = '';

    if (!isUnallocated) {
      if (diff > 0) {
        diffColor = colors.expense;
        diffText = '+${diff.toStringAsFixed(1)}% over target';
      } else if (diff < 0) {
        diffColor = colors.income;
        diffText = '${diff.toStringAsFixed(1)}% under target';
      } else {
        diffText = 'On target';
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  bucket.name,
                  style: TextStyle(color: colors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              AmountText(
                amount: bucket.amount,
                style: TextStyle(color: colors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Actual: ${bucket.actualPercent.toStringAsFixed(1)}%',
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
              Text(
                'Target: ${bucket.targetPercent.toStringAsFixed(0)}%',
                style: TextStyle(color: colors.textSecondary),
              ),
            ],
          ),
          if (!isUnallocated) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                diffText,
                style: TextStyle(color: diffColor, fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ),
          ]
        ],
      ),
    );
  }
}
