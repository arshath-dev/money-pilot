import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../bills/providers/bills_provider.dart';
import '../../subscriptions/providers/subscriptions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';

enum CommandCenterActionType {
  billDue,
  subscriptionDue,
  pendingReceivable,
  pendingPayable,
  expectedIncome,
  businessFollowUp,
  cashAuditReminder,
  travelBudgetAlert,
  overspendingWarning,
}

enum CommandCenterUrgency {
  overdue,
  today,
  tomorrow,
  upcoming,
  warning,
  info,
}

class CommandCenterActionItem {
  final String id;
  final String title;
  final String description;
  final double? amount;
  final DateTime dueDate;
  final CommandCenterActionType type;
  final CommandCenterUrgency urgency;
  final String? route;
  final Map<String, String>? routeParams;

  CommandCenterActionItem({
    required this.id,
    required this.title,
    required this.description,
    this.amount,
    required this.dueDate,
    required this.type,
    required this.urgency,
    this.route,
    this.routeParams,
  });
}

final commandCenterActionItemsProvider = FutureProvider<List<CommandCenterActionItem>>((ref) async {
  final items = <CommandCenterActionItem>[];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  final nextWeek = today.add(const Duration(days: 7));

  CommandCenterUrgency determineUrgency(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    if (d.isBefore(today)) return CommandCenterUrgency.overdue;
    if (d.isAtSameMomentAs(today)) return CommandCenterUrgency.today;
    if (d.isAtSameMomentAs(tomorrow)) return CommandCenterUrgency.tomorrow;
    return CommandCenterUrgency.upcoming;
  }

  // 1. Bills
  try {
    final bills = await ref.watch(billsProvider.future);
    for (final bill in bills) {
      if (bill.status != 'paid') {
        final d = DateTime(bill.dueDate.year, bill.dueDate.month, bill.dueDate.day);
        if (d.isBefore(nextWeek) || d.isAtSameMomentAs(nextWeek) || d.isBefore(today)) {
          items.add(CommandCenterActionItem(
            id: 'bill_${bill.id}',
            title: 'Bill: ${bill.name}',
            description: 'Due ${d.isBefore(today) ? 'Overdue' : 'Soon'}',
            amount: bill.amount,
            dueDate: bill.dueDate,
            type: CommandCenterActionType.billDue,
            urgency: determineUrgency(bill.dueDate),
            route: '/bills/bill/${bill.id}',
          ));
        }
      }
    }
  } catch (_) {}

  // 2. Subscriptions
  try {
    final subs = await ref.watch(subscriptionsProvider.future);
    for (final sub in subs) {
      if (sub.status == 'active') {
        final d = DateTime(sub.nextRenewalDate.year, sub.nextRenewalDate.month, sub.nextRenewalDate.day);
        if (d.isBefore(nextWeek) || d.isAtSameMomentAs(nextWeek) || d.isBefore(today)) {
          items.add(CommandCenterActionItem(
            id: 'sub_${sub.id}',
            title: 'Subscription: ${sub.name}',
            description: 'Renews ${d.isBefore(today) ? 'Overdue' : 'Soon'}',
            amount: sub.amount,
            dueDate: sub.nextRenewalDate,
            type: CommandCenterActionType.subscriptionDue,
            urgency: determineUrgency(sub.nextRenewalDate),
            route: '/subscriptions/subscription/${sub.id}',
          ));
        }
      }
    }
  } catch (_) {}

  // 3. Pending Payments (Receivables & Payables)
  try {
    final pending = await ref.watch(pendingPaymentsProvider.future);
    for (final p in pending) {
      if (p.status != 'paid') {
        final d = DateTime(p.dueDate.year, p.dueDate.month, p.dueDate.day);
        if (d.isBefore(nextWeek) || d.isAtSameMomentAs(nextWeek) || d.isBefore(today)) {
          final isReceivable = p.type == 'receivable';
          items.add(CommandCenterActionItem(
            id: 'pending_${p.id}',
            title: isReceivable ? 'Expected Income' : 'Pending Payable',
            description: '${p.personOrClient} - ${d.isBefore(today) ? 'Overdue' : 'Soon'}',
            amount: p.amount,
            dueDate: p.dueDate,
            type: isReceivable ? CommandCenterActionType.expectedIncome : CommandCenterActionType.pendingPayable,
            urgency: determineUrgency(p.dueDate),
            route: '/pending/pending_payment/${p.id}',
          ));
        }
      }
    }
  } catch (_) {}

  // Sorting
  // 1. Overdue, 2. Today, 3. Tomorrow, 4. Upcoming (within 7 days)
  items.sort((a, b) {
    if (a.urgency.index != b.urgency.index) {
      return a.urgency.index.compareTo(b.urgency.index);
    }
    return a.dueDate.compareTo(b.dueDate);
  });

  return items;
});
