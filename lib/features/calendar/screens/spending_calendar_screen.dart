import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../data/repositories/providers.dart';
import '../../../data/models/transaction_model.dart';
import '../../../core/utils/currency_formatter.dart';

final calendarTransactionsProvider = FutureProvider<List<TransactionModel>>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final all = await repo.getTransactions();
  return all.where((t) => t.type == 'expense').toList();
});

class SpendingCalendarScreen extends ConsumerStatefulWidget {
  const SpendingCalendarScreen({super.key});

  @override
  ConsumerState<SpendingCalendarScreen> createState() => _SpendingCalendarScreenState();
}

class _SpendingCalendarScreenState extends ConsumerState<SpendingCalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  List<TransactionModel> _getEventsForDay(List<TransactionModel> transactions, DateTime day) {
    return transactions.where((t) => 
      t.date.year == day.year && 
      t.date.month == day.month && 
      t.date.day == day.day
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    final txAsync = ref.watch(calendarTransactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spending Calendar'),
      ),
      body: txAsync.when(
        data: (transactions) {
          final selectedEvents = _selectedDay == null 
              ? <TransactionModel>[] 
              : _getEventsForDay(transactions, _selectedDay!);

          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2000, 1, 1),
                lastDay: DateTime.utc(2100, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                eventLoader: (day) => _getEventsForDay(transactions, day),
                calendarStyle: CalendarStyle(
                  markerDecoration: BoxDecoration(
                    color: context.appColors.expense,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: selectedEvents.length,
                  itemBuilder: (context, index) {
                    final tx = selectedEvents[index];
                    return ListTile(
                      title: Text(tx.title ?? 'No Title'),
                      subtitle: Text(tx.note ?? ''),
                      trailing: Text(
                        CurrencyFormatter.format(tx.amount),
                        style: TextStyle(color: context.appColors.expense, fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
