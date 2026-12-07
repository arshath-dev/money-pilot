import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../../bills/providers/bills_provider.dart';
import '../../subscriptions/providers/subscriptions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';
import '../../travel/providers/travel_providers.dart';
import '../../business/followups/providers/business_followups_provider.dart';
import '../../todo/models/todo_item.dart';
import '../../todo/providers/todo_provider.dart';

class TodayActionItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;

  /// Money involved (a bill's amount, what is still owed), if any.
  final double? amount;

  /// Money coming in (someone owes you) rather than going out.
  final bool moneyIn;

  /// Past its date: shown with an OVERDUE pill and listed first.
  final bool overdue;

  TodayActionItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
    this.amount,
    this.moneyIn = false,
    this.overdue = false,
  });
}

/// "due today", "due tomorrow", "due in 2 days".
String _dueIn(DateTime due, DateTime now, {String verb = 'due'}) {
  final days = DateTime(due.year, due.month, due.day).difference(DateTime(now.year, now.month, now.day)).inDays;
  if (days <= 0) return '$verb today';
  if (days == 1) return '$verb tomorrow';
  return '$verb in $days days';
}

final todayActionProvider = FutureProvider.autoDispose<List<TodayActionItem>>((ref) async {
  final items = <TodayActionItem>[];
  final now = DateTime.now();
  final in3Days = now.add(const Duration(days: 3));
  
  try {
    final bills = await ref.watch(billsProvider.future);
    for (var b in bills) {
      if (b.status == 'paid') continue;
      if (b.dueDate.isBefore(in3Days)) {
        items.add(TodayActionItem(
          id: 'bill_${b.id}',
          title: b.name,
          subtitle: b.dueDate.isBefore(now) ? 'Bill' : 'Bill · ${_dueIn(b.dueDate, now)}',
          icon: FluentIcons.receipt_24_regular,
          color: Colors.orange,
          route: '/bills',
          amount: b.amount,
          overdue: b.dueDate.isBefore(now),
        ));
      }
    }
  } catch (_) {}

  try {
    final subs = await ref.watch(subscriptionsProvider.future);
    for (var s in subs) {
      if (s.status == 'cancelled') continue;
      if (s.nextRenewalDate.isBefore(in3Days)) {
        items.add(TodayActionItem(
          id: 'sub_${s.id}',
          title: s.name,
          subtitle: 'Subscription · ${_dueIn(s.nextRenewalDate, now, verb: 'renews')}',
          icon: FluentIcons.arrow_sync_24_regular,
          color: Colors.blue,
          route: '/subscriptions',
          amount: s.amount,
        ));
      }
    }
  } catch (_) {}

  try {
    final pendings = await ref.watch(pendingPaymentsProvider.future);
    for (var p in pendings) {
      if (p.status == 'paid') continue;
      if (p.dueDate.isBefore(in3Days)) {
        items.add(TodayActionItem(
          id: 'pending_${p.id}',
          title: '${p.type == 'payable' ? 'Pay' : 'Collect from'} ${p.personOrClient}',
          subtitle: p.dueDate.isBefore(now)
              ? (p.type == 'payable' ? 'You owe' : 'Owed to you')
              : '${p.type == 'payable' ? 'You owe' : 'Owed to you'} · ${_dueIn(p.dueDate, now)}',
          icon: FluentIcons.clock_24_regular,
          color: p.type == 'payable' ? Colors.red : Colors.green,
          route: '/pending-payments',
          amount: p.remainingAmount ?? p.amount,
          moneyIn: p.type != 'payable',
          overdue: p.dueDate.isBefore(now),
        ));
      }
    }
  } catch (_) {}

  try {
    final travels = await ref.watch(travelsStreamProvider.future);
    for (var t in travels) {
      if (t.status == 'completed' || t.status == 'cancelled') continue;
      if (t.startDate.isBefore(in3Days) && t.endDate.isAfter(now)) {
        items.add(TodayActionItem(
          id: 'travel_${t.id}',
          title: t.destination,
          subtitle: t.startDate.isBefore(now) ? 'Trip · ongoing' : 'Trip · ${_dueIn(t.startDate, now, verb: 'starts')}',
          icon: FluentIcons.airplane_24_regular,
          color: Colors.purple,
          route: '/travel',
        ));
      }
    }
  } catch (_) {}

  try {
    final overdueFollowups = await ref.watch(overdueBusinessFollowupsProvider.future);
    final todayFollowups = await ref.watch(todayBusinessFollowupsProvider.future);
    
    final addedFollowupIds = <String>{};

    for (var f in overdueFollowups) {
      if (addedFollowupIds.contains(f.id)) continue;
      addedFollowupIds.add(f.id);
      items.add(TodayActionItem(
        id: 'followup_${f.id}',
        title: f.title,
        subtitle: 'Follow-up · ${f.typeLabel}',
        icon: FluentIcons.person_clock_24_regular,
        color: Colors.red,
        route: '/business/follow-ups/${f.id}',
        overdue: true,
      ));
    }
    for (var f in todayFollowups) {
      if (addedFollowupIds.contains(f.id)) continue;
      addedFollowupIds.add(f.id);
      items.add(TodayActionItem(
        id: 'followup_${f.id}',
        title: f.title,
        subtitle: 'Follow-up today · ${f.typeLabel}',
        icon: FluentIcons.person_clock_24_regular,
        color: Colors.orange,
        route: '/business/follow-ups/${f.id}',
      ));
    }
  } catch (_) {}

  try {
    // Open to-do tasks that are overdue or due today, most urgent first.
    final tasks = (await ref.watch(todosProvider.future))
        .where((t) => !t.isDone && (t.isOverdue || t.isDueToday))
        .toList()
      ..sort((a, b) => TodoPriority.rank(b.priority).compareTo(TodoPriority.rank(a.priority)));
    for (final t in tasks) {
      items.add(TodayActionItem(
        id: 'todo_${t.id}',
        title: t.title,
        subtitle: [
          'Task',
          if (t.priority != TodoPriority.none) '${TodoPriority.labels[t.priority]} priority',
          if (!t.isOverdue) 'due today',
        ].join(' · '),
        icon: FluentIcons.task_list_square_ltr_24_regular,
        color: Colors.indigo,
        route: '/todo/${t.id}',
        overdue: t.isOverdue,
      ));
    }
  } catch (_) {}

  // Overdue first; otherwise keep the order above (stable sort).
  final overdueFirst = [...items.where((i) => i.overdue), ...items.where((i) => !i.overdue)];
  return overdueFirst;
});
