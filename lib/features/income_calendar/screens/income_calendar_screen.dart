import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_text.dart';
import '../providers/income_calendar_provider.dart';

class IncomeCalendarScreen extends ConsumerStatefulWidget {
  const IncomeCalendarScreen({super.key});

  @override
  ConsumerState<IncomeCalendarScreen> createState() => _IncomeCalendarScreenState();
}

class _IncomeCalendarScreenState extends ConsumerState<IncomeCalendarScreen> {
  DateTime _focusedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final entriesMapAsync = ref.watch(incomeCalendarProvider);
    final selectedDate = ref.watch(selectedIncomeCalendarDateProvider);
    final currentFilter = ref.watch(incomeCalendarFilterProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Column(
          children: [
            Text('Income Calendar', style: TextStyle(color: context.appColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Track received and expected income', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
          ],
        ),
        backgroundColor: context.appColors.surface,
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
        centerTitle: true,
      ),
      body: entriesMapAsync.when(
        skipLoadingOnReload: true,
        data: (entriesMap) {
          final allEntriesForMonth = entriesMap.entries
              .where((e) => e.key.year == _focusedDay.year && e.key.month == _focusedDay.month)
              .expand((e) => e.value)
              .toList();
          
          final selectedEntries = entriesMap[DateTime(selectedDate.year, selectedDate.month, selectedDate.day)] ?? [];

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildMonthSummary(context, allEntriesForMonth)),
              SliverToBoxAdapter(child: _buildFilterChips(context, currentFilter)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: context.appColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: context.appColors.border),
                    ),
                    child: TableCalendar<IncomeCalendarEntry>(
                      firstDay: DateTime.utc(2000, 1, 1),
                      lastDay: DateTime.utc(2100, 12, 31),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) => isSameDay(selectedDate, day),
                      onDaySelected: (selectedDay, focusedDay) {
                        ref.read(selectedIncomeCalendarDateProvider.notifier).state = selectedDay;
                        setState(() => _focusedDay = focusedDay);
                      },
                      onPageChanged: (focusedDay) {
                        setState(() => _focusedDay = focusedDay);
                      },
                      eventLoader: (day) => entriesMap[DateTime(day.year, day.month, day.day)] ?? [],
                      calendarBuilders: CalendarBuilders(
                        markerBuilder: (context, day, events) {
                          if (events.isEmpty) return const SizedBox.shrink();
                          
                          // Sort events by priority: overdue, expected, business, received
                          final sortedEvents = List<IncomeCalendarEntry>.from(events);
                          sortedEvents.sort((a, b) {
                            int priority(IncomeCalendarEntry e) {
                              if (e.type == 'overdue') return 1;
                              if (e.type == 'expected') return 2;
                              if (e.moneyAction == 'client_payment' || e.clientId != null || e.projectId != null) return 3;
                              return 4; // received
                            }
                            return priority(a).compareTo(priority(b));
                          });

                          final visibleDots = sortedEvents.take(3).toList();
                          final hiddenCount = sortedEvents.length > 3 ? sortedEvents.length - 3 : 0;

                          return Positioned(
                            bottom: 4,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ...visibleDots.map((e) => Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: _getColorForEntry(context, e),
                                    shape: BoxShape.circle,
                                  ),
                                )),
                                if (hiddenCount > 0)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 2),
                                    child: Text(
                                      '+$hiddenCount',
                                      style: TextStyle(fontSize: 8, color: context.appColors.textSecondary, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              if (selectedEntries.isEmpty)
                SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Text('No income recorded on this date.', style: TextStyle(color: context.appColors.textSecondary)),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildDetailCard(context, selectedEntries[index]),
                    childCount: selectedEntries.length,
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 48)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: context.appColors.expense))),
      ),
    );
  }

  Color _getColorForEntry(BuildContext context, IncomeCalendarEntry entry) {
    if (entry.type == 'overdue') return Colors.red;
    if (entry.type == 'expected') return Colors.orange;
    if (entry.moneyAction == 'client_payment' || entry.clientId != null || entry.projectId != null) return Colors.blue;
    return context.appColors.income; // green
  }

  Widget _buildMonthSummary(BuildContext context, List<IncomeCalendarEntry> monthEntries) {
    double received = 0;
    double expected = 0;
    double overdue = 0;
    final Set<DateTime> incomeDays = {};
    DateTime? bestDay;
    double bestDayAmount = 0;
    
    final Map<DateTime, double> dailyTotals = {};

    for (final e in monthEntries) {
      if (e.type == 'received') {
        received += e.amount;
        incomeDays.add(e.date);
        dailyTotals[e.date] = (dailyTotals[e.date] ?? 0) + e.amount;
      } else if (e.type == 'expected') {
        expected += e.amount;
      } else if (e.type == 'overdue') {
        overdue += e.amount;
      }
    }

    dailyTotals.forEach((date, amount) {
      if (amount > bestDayAmount) {
        bestDayAmount = amount;
        bestDay = date;
      }
    });

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _buildSummaryStat(context, 'Received Income', received, context.appColors.income)),
              const SizedBox(width: 16),
              Expanded(child: _buildSummaryStat(context, 'Expected Income', expected, Colors.orange)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildSummaryStat(context, 'Overdue Receivables', overdue, Colors.red)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Income Days', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('${incomeDays.length}', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (bestDay != null)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Best Income Day', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(DateFormat('MMM d').format(bestDay!), style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(width: 8),
                          AmountText(amount: bestDayAmount, style: TextStyle(color: context.appColors.income, fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryStat(BuildContext context, String title, double amount, Color amountColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
        const SizedBox(height: 4),
        AmountText(amount: amount, style: TextStyle(color: amountColor, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _buildFilterChips(BuildContext context, IncomeCalendarFilter currentFilter) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: IncomeCalendarFilter.values.map((f) {
          final isSelected = f == currentFilter;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              label: Text(
                _filterName(f),
                style: TextStyle(color: isSelected ? Colors.white : context.appColors.textPrimary),
              ),
              selected: isSelected,
              onSelected: (val) {
                ref.read(incomeCalendarFilterProvider.notifier).state = f;
              },
              backgroundColor: context.appColors.surface,
              selectedColor: context.appColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: isSelected ? context.appColors.primary : context.appColors.border),
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  String _filterName(IncomeCalendarFilter filter) {
    switch (filter) {
      case IncomeCalendarFilter.all: return 'All';
      case IncomeCalendarFilter.received: return 'Received';
      case IncomeCalendarFilter.expected: return 'Expected';
      case IncomeCalendarFilter.business: return 'Business';
      case IncomeCalendarFilter.trading: return 'Trading';
      case IncomeCalendarFilter.investment: return 'Investment';
      case IncomeCalendarFilter.travel: return 'Travel';
      case IncomeCalendarFilter.cashAdjustment: return 'Cash Adjustment';
    }
  }

  Widget _buildDetailCard(BuildContext context, IncomeCalendarEntry entry) {
    final color = _getColorForEntry(context, entry);
    String statusStr = entry.type.toUpperCase();

    return GestureDetector(
      onTap: () {
        if (entry.source == 'transaction' && entry.transactionId != null) {
          context.push('/transactions/${entry.transactionId}');
        } else if (entry.source == 'pendingPayment' && entry.pendingPaymentId != null) {
          context.push('/pending-payments/${entry.pendingPaymentId}');
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.appColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.receivedFromName != null ? '${entry.title} (${entry.receivedFromName})' : entry.title, 
                    style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          statusStr,
                          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (entry.moneyAction != null) ...[
                        const SizedBox(width: 8),
                        Text(entry.moneyAction!, style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
                      ]
                    ],
                  ),
                ],
              ),
            ),
            AmountText(
              amount: entry.amount,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
