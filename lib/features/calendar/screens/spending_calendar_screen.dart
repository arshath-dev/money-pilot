import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/amount_text.dart';
import '../providers/spending_calendar_provider.dart';

class SpendingCalendarScreen extends ConsumerStatefulWidget {
  const SpendingCalendarScreen({super.key});

  @override
  ConsumerState<SpendingCalendarScreen> createState() => _SpendingCalendarScreenState();
}

class _SpendingCalendarScreenState extends ConsumerState<SpendingCalendarScreen> {
  DateTime _focusedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final entriesMapAsync = ref.watch(spendingCalendarProvider);
    final selectedDate = ref.watch(selectedSpendingCalendarDateProvider);
    final currentFilter = ref.watch(spendingCalendarFilterProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Column(
          children: [
            Text('Spending Calendar', style: TextStyle(color: context.appColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Track expenses, bills, and upcoming payments', style: TextStyle(color: context.appColors.textSecondary, fontSize: 12)),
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
                    child: TableCalendar<SpendingCalendarEntry>(
                      firstDay: DateTime.utc(2000, 1, 1),
                      lastDay: DateTime.utc(2100, 12, 31),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) => isSameDay(selectedDate, day),
                      onDaySelected: (selectedDay, focusedDay) {
                        ref.read(selectedSpendingCalendarDateProvider.notifier).state = selectedDay;
                        setState(() => _focusedDay = focusedDay);
                      },
                      onPageChanged: (focusedDay) {
                        setState(() => _focusedDay = focusedDay);
                      },
                      eventLoader: (day) => entriesMap[DateTime(day.year, day.month, day.day)] ?? [],
                      calendarBuilders: CalendarBuilders(
                        markerBuilder: (context, day, events) {
                          if (events.isEmpty) return const SizedBox.shrink();
                          
                          final sortedEvents = List<SpendingCalendarEntry>.from(events);
                          sortedEvents.sort((a, b) {
                            int priority(SpendingCalendarEntry e) {
                              if (e.status == 'overdue') return 1;
                              if (e.status == 'unpaid') return 2;
                              return 3;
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
                      child: Text('No spending recorded on this date.', style: TextStyle(color: context.appColors.textSecondary)),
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

  Color _getColorForEntry(BuildContext context, SpendingCalendarEntry entry) {
    if (entry.status == 'overdue') return Colors.red;
    if (entry.status == 'unpaid') return Colors.orange;
    if (entry.type == 'bill' || entry.type == 'subscription') return Colors.amber;
    if (entry.type == 'travel_booking') return Colors.teal;
    return context.appColors.expense;
  }

  Widget _buildMonthSummary(BuildContext context, List<SpendingCalendarEntry> monthEntries) {
    double totalSpent = 0;
    double upcoming = 0;
    double overdue = 0;
    final Set<DateTime> spendingDays = {};

    for (final e in monthEntries) {
      if (e.type == 'expense' || e.status == 'paid') {
        totalSpent += e.amount;
        spendingDays.add(e.date);
      } else if (e.status == 'unpaid') {
        upcoming += e.amount;
      } else if (e.status == 'overdue') {
        overdue += e.amount;
      }
    }

    final today = DateTime.now();
    int daysPassed = (today.year == _focusedDay.year && today.month == _focusedDay.month) 
        ? today.day 
        : DateTime(_focusedDay.year, _focusedDay.month + 1, 0).day;
        
    double dailyAverage = daysPassed > 0 ? (totalSpent / daysPassed) : 0;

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
              Expanded(child: _buildSummaryStat(context, 'Total Spent', totalSpent, context.appColors.expense)),
              const SizedBox(width: 16),
              Expanded(child: _buildSummaryStat(context, 'Daily Average', dailyAverage, context.appColors.expense)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildSummaryStat(context, 'Upcoming Payments', upcoming, Colors.orange)),
              const SizedBox(width: 16),
              Expanded(child: _buildSummaryStat(context, 'Overdue', overdue, Colors.red)),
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

  Widget _buildFilterChips(BuildContext context, SpendingCalendarFilter currentFilter) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: SpendingCalendarFilter.values.map((f) {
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
                ref.read(spendingCalendarFilterProvider.notifier).state = f;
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

  String _filterName(SpendingCalendarFilter filter) {
    switch (filter) {
      case SpendingCalendarFilter.all: return 'All';
      case SpendingCalendarFilter.needs: return 'Needs';
      case SpendingCalendarFilter.wants: return 'Wants';
      case SpendingCalendarFilter.bills: return 'Bills';
      case SpendingCalendarFilter.subscriptions: return 'Subscriptions';
      case SpendingCalendarFilter.travel: return 'Travel';
    }
  }

  Widget _buildDetailCard(BuildContext context, SpendingCalendarEntry entry) {
    final color = _getColorForEntry(context, entry);
    String typeStr = entry.type.toUpperCase();

    IconData icon;
    if (entry.type == 'bill') {
      icon = FluentIcons.receipt_24_regular;
    } else if (entry.type == 'subscription') {
      icon = FluentIcons.calendar_sync_24_regular;
    } else if (entry.type == 'travel_booking') {
      icon = FluentIcons.airplane_24_regular;
    } else if (entry.type == 'pending') {
      icon = FluentIcons.clock_24_regular;
    } else {
      icon = FluentIcons.money_24_regular;
    }

    return GestureDetector(
      onTap: () {
        if (entry.type == 'expense') {
          context.push('/transactions/${entry.id}');
        } else if (entry.type == 'bill') {
          // context.push('/bills/${entry.id}');
        } else if (entry.type == 'subscription') {
          // context.push('/subscriptions/${entry.id}');
        } else if (entry.type == 'pending') {
          context.push('/pending-payments/${entry.id}');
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
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.title, style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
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
                          typeStr,
                          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (entry.status != 'paid') ...[
                        const SizedBox(width: 8),
                        Text(entry.status.toUpperCase(), style: TextStyle(color: context.appColors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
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
