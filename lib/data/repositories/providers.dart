import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/app_database.dart';
import 'account_repository.dart';
import 'drift_account_repository.dart';
import 'category_repository.dart';
import 'drift_category_repository.dart';
import 'transaction_repository.dart';
import 'drift_transaction_repository.dart';
import 'recurring_transaction_repository.dart';
import 'drift_recurring_transaction_repository.dart';
import 'budget_repository.dart';
import 'drift_budget_repository.dart';
import 'life_area_repository.dart';
import 'drift_life_area_repository.dart';
import 'client_repository.dart';
import 'drift_client_repository.dart';
import 'project_repository.dart';
import 'drift_project_repository.dart';
import 'cash_audit_repository.dart';
import 'drift_cash_audit_repository.dart';
import 'travel_repository.dart';
import 'drift_travel_repository.dart';
import 'travel_booking_repository.dart';
import 'drift_travel_booking_repository.dart';
import '../seed/default_seed_data.dart';

import 'bill_repository.dart';
import 'drift_bill_repository.dart';
import 'subscription_repository.dart';
import 'drift_subscription_repository.dart';
import 'pending_payment_repository.dart';
import 'drift_pending_payment_repository.dart';
import 'wishlist_repository.dart';
import 'drift_wishlist_repository.dart';
import 'goal_repository.dart';
import 'drift_goal_repository.dart';
import 'investment_repository.dart';
import 'drift_investment_repository.dart';
import 'investment_value_history_repository.dart';
import 'drift_investment_value_history_repository.dart';
import 'money_rules_repository.dart';
import 'drift_money_rules_repository.dart';

/// Singleton database instance
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase(); 
});

final billRepositoryProvider = Provider<BillRepository>((ref) {
  return DriftBillRepository(ref.watch(databaseProvider));
});
final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return DriftSubscriptionRepository(ref.watch(databaseProvider));
});
final pendingPaymentRepositoryProvider = Provider<PendingPaymentRepository>((ref) {
  return DriftPendingPaymentRepository(ref.watch(databaseProvider));
});
final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  return DriftWishlistRepository(ref.watch(databaseProvider));
});
final investmentRepositoryProvider = Provider<InvestmentRepository>((ref) {
  return DriftInvestmentRepository(ref.watch(databaseProvider));
});
final investmentValueHistoryRepositoryProvider = Provider<InvestmentValueHistoryRepository>((ref) {
  return DriftInvestmentValueHistoryRepository(ref.watch(databaseProvider));
});
final moneyRulesRepositoryProvider = Provider<MoneyRulesRepository>((ref) {
  return DriftMoneyRulesRepository(ref.watch(databaseProvider));
});
final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return DriftAccountRepository(ref.watch(databaseProvider));
});
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return DriftCategoryRepository(ref.watch(databaseProvider));
});
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return DriftTransactionRepository(ref.watch(databaseProvider));
});
final recurringTransactionRepositoryProvider = Provider<RecurringTransactionRepository>((ref) {
  return DriftRecurringTransactionRepository(ref.watch(databaseProvider));
});
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return DriftBudgetRepository(ref.watch(databaseProvider));
});
final lifeAreaRepositoryProvider = Provider<LifeAreaRepository>((ref) {
  return DriftLifeAreaRepository(ref.watch(databaseProvider));
});
final clientRepositoryProvider = Provider<ClientRepository>((ref) {
  return DriftClientRepository(ref.watch(databaseProvider));
});
final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return DriftProjectRepository(ref.watch(databaseProvider));
});
final cashAuditRepositoryProvider = Provider<CashAuditRepository>((ref) {
  return DriftCashAuditRepository(ref.watch(databaseProvider));
});
final travelRepositoryProvider = Provider<TravelRepository>((ref) {
  return DriftTravelRepository(ref.watch(databaseProvider));
});
final travelBookingRepositoryProvider = Provider<TravelBookingRepository>((ref) {
  return DriftTravelBookingRepository(ref.watch(databaseProvider));
});
final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return DriftGoalRepository(ref.watch(databaseProvider));
});

final seedDataStatusProvider = FutureProvider<void>((ref) async {
  final accountRepo = ref.watch(accountRepositoryProvider);
  final categoryRepo = ref.watch(categoryRepositoryProvider);

  final existingAccounts = await accountRepo.getAccounts();
  if (existingAccounts.isEmpty) {
    for (final acc in DefaultSeedData.defaultAccounts) {
      await accountRepo.insertAccount(acc);
    }
  }

  final existingCategories = await categoryRepo.getCategories();
  if (existingCategories.isEmpty) {
    for (final cat in DefaultSeedData.defaultCategories) {
      await categoryRepo.insertCategory(cat);
    }
  }

  final lifeAreaRepo = ref.watch(lifeAreaRepositoryProvider);
  await lifeAreaRepo.seedDefaultLifeAreas();
});
