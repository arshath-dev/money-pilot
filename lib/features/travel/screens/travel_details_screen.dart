import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../data/repositories/providers.dart';
import '../../../data/models/transaction_model.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../providers/travel_details_provider.dart';
import '../providers/travel_providers.dart';
import '../../../data/models/travel_model.dart';
import '../../../data/models/travel_booking_model.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import '../../notes/widgets/linked_notes_widget.dart';
import '../../../core/utils/currency_formatter.dart';

class TravelDetailsScreen extends ConsumerWidget {
  final String travelId;
  const TravelDetailsScreen({super.key, required this.travelId});


  Future<void> _markAsPaid(BuildContext context, WidgetRef ref, dynamic booking) async {
    if (booking.paidStatus == 'paid') return;
    
    final accounts = await ref.read(accountRepositoryProvider).getAccounts();
    if (accounts.isEmpty) return;
    
    if (!context.mounted) return;
    
    final accountId = await showDialog<String>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Select Account'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: accounts.length,
              itemBuilder: (c, i) => ListTile(
                title: Text(accounts[i].name),
                onTap: () => Navigator.pop(ctx, accounts[i].id),
              ),
            ),
          ),
        );
      },
    );
    
    if (accountId != null && context.mounted) {
      final tx = TransactionModel(
        id: const Uuid().v4(),
        title: booking.title,
        amount: booking.amount,
        type: 'expense',
        moneyAction: 'travel_expense',
        accountId: accountId,
        categoryId: 'travel', // Basic fallback
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await ref.read(travelBookingRepositoryProvider).markBookingPaid(booking, tx);
      ref.invalidate(travelDetailsProvider);
      ref.invalidate(travelsStreamProvider);
      ref.invalidate(accountsProvider);
      ref.invalidate(totalBalanceProvider);
      
      if (context.mounted) {
        AppFeedback.success(context, title: 'Booking paid', message: 'Payment was recorded successfully.');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final asyncState = ref.watch(travelDetailsProvider(travelId));

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        title: Text('Trip Details', style: TextStyle(color: colors.textPrimary)),
      ),
      body: asyncState.when(
        skipLoadingOnReload: true,
        data: (state) {
          final t = state.travel;
          final expenses = state.transactions.where((tx) => tx.type == 'expense').toList();
          final spent = expenses.fold<double>(0, (sum, tx) => sum + tx.amount);
          final remaining = t.budgetAmount - spent;

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(travelDetailsProvider(travelId));
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildHeader(context, t, spent, remaining),
                const SizedBox(height: 24),
                _buildBookingsSection(context, ref, state.bookings),
                const SizedBox(height: 24),
                _buildExpensesSection(context, expenses),
                const SizedBox(height: 24),
                LinkedNotesWidget(
                  linkedTravelId: travelId,
                  prefilledType: 'finance',
                ),
              ],
            ),
          );
        },
        loading: () => Center(child: CircularProgressIndicator(color: colors.primary)),
        error: (e, st) => Center(child: Text('Error: $e', style: TextStyle(color: colors.expense))),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showActionSheet(context);
        },
        backgroundColor: colors.primary,
        child: Icon(FluentIcons.add_24_regular, color: context.appColors.textPrimary),
      ),
    );
  }

  void _showActionSheet(BuildContext context) {
    final colors = context.appColors;
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(FluentIcons.receipt_24_regular, color: colors.primary),
                title: Text('Add Travel Expense', style: TextStyle(color: colors.textPrimary)),
                onTap: () {
                  context.pop();
                  context.push('/add-transaction?type=expense&moneyAction=travel_expense&linkedTravelId=$travelId');
                },
              ),
              ListTile(
                leading: Icon(FluentIcons.airplane_24_regular, color: colors.primary),
                title: Text('Add Booking (Flight, Hotel, etc.)', style: TextStyle(color: colors.textPrimary)),
                onTap: () {
                  context.pop();
                  context.push('/travel/booking/add/$travelId');
                },
              ),
              ListTile(
                leading: Icon(FluentIcons.arrow_download_24_regular, color: colors.primary),
                title: Text('Add Split Payment (Pending Receivable)', style: TextStyle(color: colors.textPrimary)),
                onTap: () {
                  context.pop();
                  context.push('/pending-payments/add?linkedTravelId=$travelId');
                },
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildHeader(BuildContext context, TravelModel t, double spent, double remaining) {
    final colors = context.appColors;
    final fDate = DateFormat('MMM d, yyyy');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${t.destination} • ${t.tripType.toUpperCase()} • ${t.peopleCount} People', style: TextStyle(color: colors.textSecondary)),
          const SizedBox(height: 8),
          Text('${fDate.format(t.startDate)} - ${fDate.format(t.endDate)}', style: TextStyle(color: colors.textSecondary)),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Budget', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                  Text(CurrencyFormatter.format(t.budgetAmount), style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Spent', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                  Text(CurrencyFormatter.format(spent), style: TextStyle(color: colors.expense, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: t.budgetAmount > 0 ? (spent / t.budgetAmount).clamp(0.0, 1.0) : 0,
              backgroundColor: colors.border,
              valueColor: AlwaysStoppedAnimation(spent > t.budgetAmount ? colors.expense : colors.primary),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text('${CurrencyFormatter.format(remaining)} remaining', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsSection(BuildContext context, WidgetRef ref, List<TravelBookingModel> bookings) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bookings', style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (bookings.isEmpty)
          Text('No bookings yet.', style: TextStyle(color: colors.textSecondary)),
        for (final b in bookings)
          Card(
            color: colors.surface,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              onTap: () => _markAsPaid(context, ref, b),
              title: Text(b.title, style: TextStyle(color: colors.textPrimary)),
              subtitle: Text(b.bookingType.toUpperCase(), style: TextStyle(color: colors.textSecondary, fontSize: 12)),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(CurrencyFormatter.format(b.amount), style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
                  Text(b.paidStatus, style: TextStyle(color: b.paidStatus == 'paid' ? colors.income : colors.pending, fontSize: 12)),
                ],
              ),
            ),
          )
      ],
    );
  }

  Widget _buildExpensesSection(BuildContext context, List<TransactionModel> transactions) {
    final colors = context.appColors;
    final fDate = DateFormat('MMM d');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Expenses', style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (transactions.isEmpty)
          Text('No expenses yet.', style: TextStyle(color: colors.textSecondary)),
        for (final t in transactions)
          Card(
            color: colors.surface,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(t.title ?? t.moneyAction, style: TextStyle(color: colors.textPrimary)),
              subtitle: Text(fDate.format(t.date), style: TextStyle(color: colors.textSecondary, fontSize: 12)),
              trailing: Text(CurrencyFormatter.format(t.amount), style: TextStyle(color: colors.expense, fontWeight: FontWeight.bold)),
            ),
          )
      ],
    );
  }
}
