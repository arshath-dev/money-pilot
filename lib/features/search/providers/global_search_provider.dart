import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../../../data/repositories/providers.dart';
import '../models/search_result_model.dart';
import '../../transactions/models/money_action_config.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');
final searchFilterProvider = StateProvider<String>((ref) => 'All');

final globalSearchProvider = FutureProvider.autoDispose<List<SearchResult>>((ref) async {
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  final filter = ref.watch(searchFilterProvider);
  // Search again after a save, so results never show deleted or stale rows.
  ref.watch(dbRevisionProvider);
  
  if (query.isEmpty) return [];

  final txnRepo = ref.read(transactionRepositoryProvider);
  final accountRepo = ref.read(accountRepositoryProvider);
  final categoryRepo = ref.read(categoryRepositoryProvider);
  final billRepo = ref.read(billRepositoryProvider);
  final subRepo = ref.read(subscriptionRepositoryProvider);
  final pendingRepo = ref.read(pendingPaymentRepositoryProvider);
  final clientRepo = ref.read(clientRepositoryProvider);
  final projectRepo = ref.read(projectRepositoryProvider);
  final travelRepo = ref.read(travelRepositoryProvider);
  final investRepo = ref.read(investmentRepositoryProvider);
  final goalRepo = ref.read(goalRepositoryProvider);

  // Define async fetchers
  Future<List<SearchResult>> fetchTransactions() async {
    if (filter != 'All' && filter != 'Transactions' && filter != 'People Money') return [];
    final results = <SearchResult>[];
    try {
      final txns = await txnRepo.getTransactions();
      for (var t in txns) {
        bool matches = false;
        if (t.title?.toLowerCase().contains(query) == true) matches = true;
        if (t.note?.toLowerCase().contains(query) == true) matches = true;
        if (t.amount.toString().contains(query)) matches = true;
        if (t.receivedFromName?.toLowerCase().contains(query) == true) matches = true;
        if (t.paidToName?.toLowerCase().contains(query) == true) matches = true;
        
        final actionConfig = MoneyActionConfig.getActionById(t.moneyAction);
        if (actionConfig != null && actionConfig.title.toLowerCase().contains(query)) matches = true;

        if (matches) {
          final isPeople = t.peopleMoneyNature != null;
          final groupName = isPeople ? 'People Money' : 'Transactions';
          
          if (filter == 'All' || filter == groupName) {
            String sub = 'Transaction';
            if (isPeople) {
              final name = t.receivedFromName ?? t.paidToName ?? 'Sender not added';
              sub = 'People Money • $name';
            } else {
              sub = actionConfig?.title ?? 'Transaction';
            }

            results.add(SearchResult(
              id: t.id,
              title: t.title ?? 'Transaction',
              subtitle: sub,
              amount: t.amount,
              date: t.date,
              icon: isPeople ? FluentIcons.people_24_regular : (actionConfig?.icon ?? FluentIcons.money_24_regular),
              group: groupName,
              route: '/transactions/${t.id}',
              color: t.type == 'income' ? Colors.green : Colors.red,
            ));
          }
        }
      }
    } catch (_) {}
    return results;
  }

  Future<List<SearchResult>> fetchPending() async {
    if (filter != 'All' && filter != 'Pending') return [];
    final results = <SearchResult>[];
    try {
      final pendings = await pendingRepo.getPendingPayments();
      for (var p in pendings) {
        if (p.personOrClient.toLowerCase().contains(query) || (p.note?.toLowerCase().contains(query) == true)) {
          results.add(SearchResult(
            id: p.id,
            title: p.personOrClient,
            subtitle: '${p.type == 'payable' ? 'To Pay' : 'To Receive'} • ${p.note ?? 'Pending'}',
            amount: p.amount,
            date: p.dueDate,
            icon: FluentIcons.clock_24_regular,
            group: 'Pending',
            route: '/pending-payments/${p.id}',
            color: p.type == 'payable' ? Colors.red : Colors.green,
          ));
        }
      }
    } catch (_) {}
    return results;
  }

  Future<List<SearchResult>> fetchClients() async {
    if (filter != 'All' && filter != 'Clients') return [];
    final results = <SearchResult>[];
    try {
      final clients = await clientRepo.getClients();
      for (var c in clients) {
        if (c.name.toLowerCase().contains(query) || (c.companyName?.toLowerCase().contains(query) == true)) {
          results.add(SearchResult(
            id: c.id,
            title: c.name,
            subtitle: c.companyName ?? 'No company',
            icon: FluentIcons.building_24_regular,
            group: 'Clients',
            route: '/clients/${c.id}',
          ));
        }
      }
    } catch (_) {}
    return results;
  }

  Future<List<SearchResult>> fetchProjects() async {
    if (filter != 'All' && filter != 'Projects') return [];
    final results = <SearchResult>[];
    try {
      final projects = await projectRepo.getProjects();
      for (var p in projects) {
        if (p.title.toLowerCase().contains(query)) {
          results.add(SearchResult(
            id: p.id,
            title: p.title,
            subtitle: 'Project',
            icon: FluentIcons.briefcase_24_regular,
            group: 'Projects',
            route: '/projects/${p.id}',
          ));
        }
      }
    } catch (_) {}
    return results;
  }

  Future<List<SearchResult>> fetchTravel() async {
    if (filter != 'All' && filter != 'Travel') return [];
    final results = <SearchResult>[];
    try {
      final travels = await travelRepo.getTravels();
      for (var t in travels) {
        if (t.destination.toLowerCase().contains(query)) {
          results.add(SearchResult(
            id: t.id,
            title: t.destination,
            subtitle: 'Travel',
            date: t.startDate,
            icon: FluentIcons.airplane_24_regular,
            group: 'Travel',
            route: '/travel/${t.id}',
          ));
        }
      }
    } catch (_) {}
    return results;
  }

  Future<List<SearchResult>> fetchBills() async {
    if (filter != 'All' && filter != 'Bills') return [];
    final results = <SearchResult>[];
    try {
      final bills = await billRepo.getBills();
      for (var b in bills) {
        if (b.name.toLowerCase().contains(query)) {
          results.add(SearchResult(
            id: b.id,
            title: b.name,
            subtitle: 'Bill',
            amount: b.amount,
            icon: FluentIcons.receipt_24_regular,
            group: 'Bills',
            route: '/bills/${b.id}',
          ));
        }
      }
    } catch (_) {}
    return results;
  }

  Future<List<SearchResult>> fetchSubscriptions() async {
    if (filter != 'All' && filter != 'Subscriptions') return [];
    final results = <SearchResult>[];
    try {
      final subs = await subRepo.getSubscriptions();
      for (var s in subs) {
        if (s.name.toLowerCase().contains(query)) {
          results.add(SearchResult(
            id: s.id,
            title: s.name,
            subtitle: 'Subscription',
            amount: s.amount,
            icon: FluentIcons.calendar_reply_24_regular,
            group: 'Subscriptions',
            route: '/subscriptions/${s.id}',
          ));
        }
      }
    } catch (_) {}
    return results;
  }

  Future<List<SearchResult>> fetchAccounts() async {
    if (filter != 'All' && filter != 'Accounts') return [];
    final results = <SearchResult>[];
    try {
      final accounts = await accountRepo.getAccounts();
      for (var a in accounts) {
        if (a.name.toLowerCase().contains(query)) {
          results.add(SearchResult(
            id: a.id,
            title: a.name,
            subtitle: 'Account',
            amount: a.currentBalance,
            icon: FluentIcons.wallet_24_regular,
            group: 'Accounts',
            route: '/accounts/${a.id}',
          ));
        }
      }
    } catch (_) {}
    return results;
  }

  Future<List<SearchResult>> fetchGoals() async {
    if (filter != 'All' && filter != 'Goals') return [];
    final results = <SearchResult>[];
    try {
      final goals = await goalRepo.getGoals();
      for (var g in goals) {
        if (g.name.toLowerCase().contains(query)) {
          results.add(SearchResult(
            id: g.id,
            title: g.name,
            subtitle: 'Goal',
            amount: g.targetAmount,
            icon: FluentIcons.target_24_regular,
            group: 'Goals',
            route: '/goals/${g.id}',
          ));
        }
      }
    } catch (_) {}
    return results;
  }

  Future<List<SearchResult>> fetchInvestments() async {
    if (filter != 'All' && filter != 'Investments') return [];
    final results = <SearchResult>[];
    try {
      final investments = await investRepo.getInvestments();
      for (var i in investments) {
        if (i.name.toLowerCase().contains(query)) {
          results.add(SearchResult(
            id: i.id,
            title: i.name,
            subtitle: 'Investment',
            amount: i.amountInvested,
            icon: FluentIcons.arrow_trending_lines_24_regular,
            group: 'Investments',
            route: '/investments/${i.id}',
          ));
        }
      }
    } catch (_) {}
    return results;
  }

  Future<List<SearchResult>> fetchCategories() async {
    if (filter != 'All' && filter != 'Categories') return [];
    final results = <SearchResult>[];
    try {
      final categories = await categoryRepo.getCategories();
      for (var c in categories) {
        if (c.name.toLowerCase().contains(query)) {
          results.add(SearchResult(
            id: c.id,
            title: c.name,
            subtitle: 'Category',
            icon: FluentIcons.apps_24_regular,
            group: 'Categories',
            route: '/categories',
          ));
        }
      }
    } catch (_) {}
    return results;
  }

  // Execute concurrently
  final allResults = await Future.wait([
    fetchTransactions(),
    fetchPending(),
    fetchClients(),
    fetchProjects(),
    fetchTravel(),
    fetchBills(),
    fetchSubscriptions(),
    fetchAccounts(),
    fetchGoals(),
    fetchInvestments(),
    fetchCategories(),
  ]);

  final combined = allResults.expand((x) => x).toList();

  // Deduplicate by ID & Group just in case
  final uniqueMap = <String, SearchResult>{};
  for (var r in combined) {
    uniqueMap['${r.group}_${r.id}'] = r;
  }
  
  return uniqueMap.values.toList();
});
