import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
import '../../../data/models/travel_booking_model.dart';

enum SpendingCalendarFilter {
  all,
  needs,
  wants,
  bills,
  subscriptions,
  travel,
}

final spendingCalendarFilterProvider = StateProvider<SpendingCalendarFilter>((ref) => SpendingCalendarFilter.all);
final selectedSpendingCalendarDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

class SpendingCalendarEntry {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String type; // 'expense', 'bill', 'subscription', 'pending', 'travel_booking'
  final String status; // 'paid', 'unpaid', 'overdue'
  final String? categoryType; // 'need', 'want'
  
  SpendingCalendarEntry({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.status,
    this.categoryType,
  });
}

final spendingCalendarProvider = FutureProvider<Map<DateTime, List<SpendingCalendarEntry>>>((ref) async {
  final transactionRepo = ref.watch(transactionRepositoryProvider);
  final billRepo = ref.watch(billRepositoryProvider);
  final subRepo = ref.watch(subscriptionRepositoryProvider);
  final pendingRepo = ref.watch(pendingPaymentRepositoryProvider);
  final travelRepo = ref.watch(travelRepositoryProvider);
  final travelBookingRepo = ref.watch(travelBookingRepositoryProvider);
  
  final transactions = await transactionRepo.getTransactions();
  final bills = await billRepo.getBills();
  final subscriptions = await subRepo.getSubscriptions();
  final pendingPayments = await pendingRepo.getPendingPayments();
  
  final travels = await travelRepo.getTravels();
  final List<TravelBookingModel> travelBookings = [];
  for (final t in travels) {
    travelBookings.addAll(await travelBookingRepo.getBookingsByTravelId(t.id));
  }

  final filter = ref.watch(spendingCalendarFilterProvider);
  
  final List<SpendingCalendarEntry> allEntries = [];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  for (final t in transactions) {
    if (t.type == 'expense') {
      allEntries.add(SpendingCalendarEntry(
        id: t.id,
        title: t.title ?? 'Expense',
        amount: t.amount,
        date: DateTime(t.date.year, t.date.month, t.date.day),
        type: 'expense',
        status: 'paid',
        categoryType: t.needWantType,
      ));
    }
  }

  for (final b in bills) {
    final dueDate = DateTime(b.dueDate.year, b.dueDate.month, b.dueDate.day);
    allEntries.add(SpendingCalendarEntry(
      id: b.id,
      title: b.name,
      amount: b.amount,
      date: dueDate,
      type: 'bill',
      status: b.status == 'paid' ? 'paid' : (dueDate.isBefore(today) ? 'overdue' : 'unpaid'),
    ));
  }

  for (final s in subscriptions) {
    final nextDate = DateTime(s.nextRenewalDate.year, s.nextRenewalDate.month, s.nextRenewalDate.day);
    allEntries.add(SpendingCalendarEntry(
      id: s.id,
      title: s.name,
      amount: s.amount,
      date: nextDate,
      type: 'subscription',
      status: s.status == 'active' ? 'unpaid' : s.status,
    ));
  }

  for (final p in pendingPayments) {
    if (p.type == 'payable') {
      final dueDate = DateTime(p.dueDate.year, p.dueDate.month, p.dueDate.day);
      allEntries.add(SpendingCalendarEntry(
        id: p.id,
        title: p.note ?? 'Payable',
        amount: p.amount,
        date: dueDate,
        type: 'pending',
        status: p.status == 'paid' ? 'paid' : (dueDate.isBefore(today) ? 'overdue' : 'unpaid'),
      ));
    }
  }

  for (final tb in travelBookings) {
    final bDate = DateTime(tb.bookingDate.year, tb.bookingDate.month, tb.bookingDate.day);
    allEntries.add(SpendingCalendarEntry(
      id: tb.id,
      title: tb.title,
      amount: tb.amount,
      date: bDate,
      type: 'travel_booking',
      status: tb.paidStatus,
    ));
  }

  final filteredEntries = allEntries.where((e) {
    switch (filter) {
      case SpendingCalendarFilter.all:
        return true;
      case SpendingCalendarFilter.needs:
        return e.type == 'expense' && e.categoryType == 'need';
      case SpendingCalendarFilter.wants:
        return e.type == 'expense' && e.categoryType == 'want';
      case SpendingCalendarFilter.bills:
        return e.type == 'bill';
      case SpendingCalendarFilter.subscriptions:
        return e.type == 'subscription';
      case SpendingCalendarFilter.travel:
        return e.type == 'travel_booking';
    }
  }).toList();

  final Map<DateTime, List<SpendingCalendarEntry>> grouped = {};
  for (final entry in filteredEntries) {
    if (!grouped.containsKey(entry.date)) {
      grouped[entry.date] = [];
    }
    grouped[entry.date]!.add(entry);
  }

  return grouped;
});
