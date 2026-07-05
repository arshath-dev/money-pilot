import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../bills/providers/bills_provider.dart';
import '../../subscriptions/providers/subscriptions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';

class MoneyPlanBucket {
  final String name;
  final double amount;
  final double actualPercent;
  final double targetPercent;
  final double differenceFromTarget;

  MoneyPlanBucket({
    required this.name,
    required this.amount,
    required this.actualPercent,
    required this.targetPercent,
    required this.differenceFromTarget,
  });
}

class MonthlyMoneyPlanData {
  final double confirmedIncome;
  final double expectedIncome;
  final double incomePool;

  final MoneyPlanBucket needs;
  final MoneyPlanBucket wants;
  final MoneyPlanBucket growth;
  final MoneyPlanBucket waste;
  final MoneyPlanBucket unallocated;

  final double totalAllocated;
  final double allocationPercent;
  final bool isOverAllocated;
  final String statusMessage;
  final List<String> warnings;
  final List<String> positives;

  MonthlyMoneyPlanData({
    required this.confirmedIncome,
    required this.expectedIncome,
    required this.incomePool,
    required this.needs,
    required this.wants,
    required this.growth,
    required this.waste,
    required this.unallocated,
    required this.totalAllocated,
    required this.allocationPercent,
    required this.isOverAllocated,
    required this.statusMessage,
    required this.warnings,
    required this.positives,
  });
}

final monthlyMoneyPlanProvider = FutureProvider<MonthlyMoneyPlanData>((ref) async {
  final txns = await ref.watch(transactionsProvider.future);
  final bills = await ref.watch(billsProvider.future);
  final subs = await ref.watch(subscriptionsProvider.future);
  final pending = await ref.watch(pendingPaymentsProvider.future);

  final now = DateTime.now();

  // Targets (default for now)
  const double needsTarget = 50.0;
  const double wantsTarget = 20.0;
  const double growthTarget = 20.0;
  const double wasteTarget = 5.0;
  const double bufferTarget = 5.0;

  double confirmedIncome = 0;
  double needsAmount = 0;
  double wantsAmount = 0;
  double growthAmount = 0;
  double wasteAmount = 0;

  final incomeActions = [
    'normal_income',
    'client_payment',
    'trading_profit',
    'investment_return',
    'travel_refund',
    'travel_split_received',
    'cash_adjustment_income'
  ];

  // Process this month's transactions
  for (final t in txns) {
    if (t.date.year == now.year && t.date.month == now.month) {
      if (incomeActions.contains(t.moneyAction)) {
        confirmedIncome += t.amount;
      } else {
        // Allocate expenses and intentional transfers
        final nwt = t.needWantType?.toLowerCase();
        
        if (nwt == 'growth' || t.moneyAction == 'goal_contribution' || t.moneyAction == 'investment_deposit') {
          growthAmount += t.amount;
        } else if (nwt == 'want') {
          wantsAmount += t.amount;
        } else if (nwt == 'waste') {
          wasteAmount += t.amount;
        } else if (nwt == 'need' || t.moneyAction == 'bill_payment' || t.moneyAction == 'subscription_payment') {
          needsAmount += t.amount;
        } else {
          // If it's a normal expense with no type, we could default to Need or keep it out.
          // The prompt said: "Default bills/subscriptions to Need only if no needWantType exists."
          // But what about other expenses? We'll default standard unclassified expenses to Wants to be safe, or just Needs.
          // The prompt said: "Unallocated: Income Pool - Needs - Wants - Waste - Growth".
          // So if we don't classify an expense, it just stays in Unallocated. But that means money is spent but unallocated!
          // We will count general uncategorized expenses as Needs to reflect money spent.
          if (t.type == 'expense' && !['normal_transfer', 'trading_withdrawal'].contains(t.moneyAction)) {
             // Fallback to Needs to ensure it's tracked as an outflow.
             needsAmount += t.amount;
          }
        }
      }
    }
  }

  // Expected Income (Pending Receivables due this month)
  double expectedIncome = 0;
  for (final p in pending) {
    if (p.type == 'receivable' && p.status != 'paid' && p.status != 'settled') {
      if ((p.dueDate.year == now.year && p.dueDate.month == now.month) || p.dueDate.isBefore(now)) {
        expectedIncome += p.amount;
      }
    }
  }

  // Add Upcoming Bills and Subscriptions to Needs (since they are obligated this month)
  for (final b in bills) {
    if (b.status != 'paid' && ((b.dueDate.year == now.year && b.dueDate.month == now.month) || b.dueDate.isBefore(now))) {
      needsAmount += b.amount;
    }
  }
  for (final s in subs) {
    if (s.status == 'active' && ((s.nextRenewalDate.year == now.year && s.nextRenewalDate.month == now.month) || s.nextRenewalDate.isBefore(now))) {
      needsAmount += s.amount;
    }
  }

  final incomePool = confirmedIncome + expectedIncome;
  final totalAllocated = needsAmount + wantsAmount + growthAmount + wasteAmount;
  final unallocatedAmount = incomePool - totalAllocated;

  // Calculate percentages safely
  double calculatePercent(double amount) {
    if (incomePool <= 0) return 0;
    return (amount / incomePool) * 100;
  }

  final needsPercent = calculatePercent(needsAmount);
  final wantsPercent = calculatePercent(wantsAmount);
  final growthPercent = calculatePercent(growthAmount);
  final wastePercent = calculatePercent(wasteAmount);
  final unallocatedPercent = calculatePercent(unallocatedAmount);
  final totalPercent = calculatePercent(totalAllocated);

  final isOverAllocated = unallocatedAmount < 0;

  List<String> warnings = [];
  List<String> positives = [];

  if (wastePercent > wasteTarget) {
    warnings.add('Waste is above target by ${(wastePercent - wasteTarget).toStringAsFixed(1)}%.');
  } else {
    positives.add('Waste spending is under control.');
  }

  if (wantsPercent > wantsTarget) {
    warnings.add('Wants are above target. You are spending more on lifestyle than planned.');
  }

  if (growthPercent < growthTarget && incomePool > 0) {
    warnings.add('Growth allocation is below target. Try to invest or save more.');
  } else if (growthPercent >= growthTarget && incomePool > 0) {
    positives.add('Growth allocation is healthy.');
  }

  if (needsPercent > needsTarget + 10) { // +10 buffer before warning
    warnings.add('Needs are high, monthly flexibility is low.');
  }

  if (isOverAllocated) {
    warnings.add('You are over-allocated this month.');
  } else if (unallocatedAmount > 0) {
    positives.add('You still have free money left this month.');
  }

  String statusMessage = isOverAllocated 
    ? 'You have exceeded your income pool.' 
    : 'You are living within your means.';

  return MonthlyMoneyPlanData(
    confirmedIncome: confirmedIncome,
    expectedIncome: expectedIncome,
    incomePool: incomePool,
    needs: MoneyPlanBucket(
      name: 'Needs',
      amount: needsAmount,
      actualPercent: needsPercent,
      targetPercent: needsTarget,
      differenceFromTarget: needsPercent - needsTarget,
    ),
    wants: MoneyPlanBucket(
      name: 'Wants',
      amount: wantsAmount,
      actualPercent: wantsPercent,
      targetPercent: wantsTarget,
      differenceFromTarget: wantsPercent - wantsTarget,
    ),
    growth: MoneyPlanBucket(
      name: 'Growth',
      amount: growthAmount,
      actualPercent: growthPercent,
      targetPercent: growthTarget,
      differenceFromTarget: growthPercent - growthTarget,
    ),
    waste: MoneyPlanBucket(
      name: 'Waste',
      amount: wasteAmount,
      actualPercent: wastePercent,
      targetPercent: wasteTarget,
      differenceFromTarget: wastePercent - wasteTarget,
    ),
    unallocated: MoneyPlanBucket(
      name: 'Unallocated',
      amount: unallocatedAmount,
      actualPercent: unallocatedPercent,
      targetPercent: bufferTarget,
      differenceFromTarget: unallocatedPercent - bufferTarget,
    ),
    totalAllocated: totalAllocated,
    allocationPercent: totalPercent,
    isOverAllocated: isOverAllocated,
    statusMessage: statusMessage,
    warnings: warnings,
    positives: positives,
  );
});
