import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../../bills/providers/bills_provider.dart';
import '../../subscriptions/providers/subscriptions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';
import '../../travel/providers/travel_providers.dart';
import '../../business/followups/providers/business_followups_provider.dart';

class TodayActionItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;
  
  TodayActionItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });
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
          title: 'Bill: ${b.name}',
          subtitle: b.dueDate.isBefore(now) ? 'Overdue!' : 'Due soon',
          icon: FluentIcons.receipt_24_regular,
          color: Colors.orange,
          route: '/bills',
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
          title: 'Sub: ${s.name}',
          subtitle: 'Renews soon',
          icon: FluentIcons.arrow_sync_24_regular,
          color: Colors.blue,
          route: '/subscriptions',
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
          title: '${p.type == 'payable' ? 'Pay' : 'Receive from'} ${p.personOrClient}',
          subtitle: p.dueDate.isBefore(now) ? 'Overdue!' : 'Due soon',
          icon: FluentIcons.clock_24_regular,
          color: p.type == 'payable' ? Colors.red : Colors.green,
          route: '/pending-payments',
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
          title: 'Travel: ${t.destination}',
          subtitle: t.startDate.isBefore(now) ? 'Ongoing' : 'Starts soon',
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
        title: 'Overdue: ${f.title}',
        subtitle: f.typeLabel,
        icon: FluentIcons.person_clock_24_regular,
        color: Colors.red,
        route: '/business/follow-ups/${f.id}',
      ));
    }
    for (var f in todayFollowups) {
      if (addedFollowupIds.contains(f.id)) continue;
      addedFollowupIds.add(f.id);
      items.add(TodayActionItem(
        id: 'followup_${f.id}',
        title: 'Today: ${f.title}',
        subtitle: f.typeLabel,
        icon: FluentIcons.person_clock_24_regular,
        color: Colors.orange,
        route: '/business/follow-ups/${f.id}',
      ));
    }
  } catch (_) {}

  return items;
});
