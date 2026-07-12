import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';
import '../models/parsed_transaction_draft.dart';

// Import providers to invalidate
import '../../dashboard/providers/dashboard_provider.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../bills/providers/bills_provider.dart';
import '../../subscriptions/providers/subscriptions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';
import '../../goals/providers/goals_provider.dart';
import '../../investments/providers/investments_provider.dart';
import '../../calendar/providers/spending_calendar_provider.dart';
import '../../forecast/providers/forecast_provider.dart';
import '../../analytics/providers/analytics_provider.dart';
import '../../business/providers/business_analytics_provider.dart';
import '../../business/providers/clients_provider.dart';
import '../../business/providers/projects_provider.dart';
import '../../cash_audit/providers/cash_audits_provider.dart';
import '../../people_money/providers/people_money_provider.dart';

final transactionSaveServiceProvider = Provider((ref) => TransactionSaveService(ref));

class TransactionSaveService {
  final Ref ref;
  TransactionSaveService(this.ref);

  Future<void> saveDraft(ParsedTransactionDraft draft) async {
    final txnRepo = ref.read(transactionRepositoryProvider);
    
    final newTxn = TransactionModel(
      id: const Uuid().v4(),
      type: draft.type,
      moneyAction: draft.moneyAction,
      amount: draft.amount,
      accountId: draft.accountId!,
      toAccountId: draft.toAccountId,
      categoryId: draft.categoryId,
      title: draft.title,
      note: draft.note,
      date: draft.date,
      lifeArea: draft.lifeArea,
      needWantType: draft.needWantType,
      spendingNature: draft.spendingNature,
      receivedFromName: draft.receivedFromName,
      receivedFromType: draft.receivedFromType,
      paidToName: draft.paidToName,
      paidToType: draft.paidToType,
      peopleMoneyNature: draft.peopleMoneyNature,
      repaymentStatus: draft.repaymentStatus,
      linkedClientId: draft.linkedClientId,
      linkedProjectId: draft.linkedProjectId,
      linkedTravelId: draft.linkedTravelId,
      linkedSubscriptionId: draft.linkedSubscriptionId,
      linkedBillId: draft.linkedBillId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await txnRepo.insertTransactionWithBalanceUpdate(newTxn);
    _invalidateProviders();
  }

  void _invalidateProviders() {
    ref.invalidate(accountsProvider);
    ref.invalidate(totalBalanceProvider);
    ref.invalidate(availableBalanceProvider);
    ref.invalidate(currentMonthSummaryProvider);
    ref.invalidate(recentTransactionsProvider);
    ref.invalidate(todaysSpendingProvider);
    ref.invalidate(transactionsProvider);
    ref.invalidate(billsProvider);
    ref.invalidate(subscriptionsProvider);
    ref.invalidate(pendingPaymentsProvider);
    ref.invalidate(wishlistProvider);
    ref.invalidate(goalsProvider);
    ref.invalidate(investmentsProvider);
    ref.invalidate(spendingCalendarProvider);
    ref.invalidate(forecastProvider);
    ref.invalidate(analyticsProvider);
    ref.invalidate(businessAnalyticsProvider);
    ref.invalidate(clientsProvider);
    ref.invalidate(projectsProvider);
    ref.invalidate(cashAuditsProvider);
    try {
      ref.invalidate(peopleLedgerProvider);
      ref.invalidate(peopleMoneySummaryProvider);
    } catch (_) {}
  }
}
