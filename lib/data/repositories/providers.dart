import 'dart:async';

import 'package:drift/drift.dart' show TableUpdate;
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

/// Goes up by one after every write to the money data. Repository providers
/// watch it, so any screen showing data reloads after an insert, update or
/// delete anywhere in the app. Screens no longer have to remember which
/// providers to invalidate.
final dbRevisionProvider = StateNotifierProvider<DbRevisionNotifier, int>((ref) {
  return DbRevisionNotifier(ref.watch(databaseProvider));
});

class DbRevisionNotifier extends StateNotifier<int> {
  DbRevisionNotifier(AppDatabase db) : super(0) {
    _subscription = db.tableUpdates().listen(_onUpdates);
  }

  /// Writes here do not change what the money screens show.
  static const _ignoredTables = {
    'app_settings',
    'secure_vault_items',
    'secure_vault_metadata',
    'exchange_rates',
    'backup_logs',
  };

  StreamSubscription<Set<TableUpdate>>? _subscription;
  Timer? _debounce;

  void _onUpdates(Set<TableUpdate> updates) {
    if (updates.every((u) => _ignoredTables.contains(u.table))) return;
    // A save often touches several tables one after another (a transaction
    // and its account balance): reload once for the lot.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 50), () {
      if (mounted) state++;
    });
  }

  /// Reloads every screen now, for a change that is not a data write (the
  /// app's currency, which changes how every amount is shown).
  void bump() {
    _debounce?.cancel();
    if (mounted) state++;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}

/// The database, for a repository provider: also rebuilds the repository
/// (and so every provider that reads through it) after each write.
AppDatabase _watchDb(Ref ref) {
  ref.watch(dbRevisionProvider);
  return ref.watch(databaseProvider);
}

final billRepositoryProvider = Provider<BillRepository>((ref) {
  return DriftBillRepository(_watchDb(ref));
});
final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return DriftSubscriptionRepository(_watchDb(ref));
});
final pendingPaymentRepositoryProvider = Provider<PendingPaymentRepository>((ref) {
  return DriftPendingPaymentRepository(_watchDb(ref));
});
final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  return DriftWishlistRepository(_watchDb(ref));
});
final investmentRepositoryProvider = Provider<InvestmentRepository>((ref) {
  return DriftInvestmentRepository(_watchDb(ref));
});
final investmentValueHistoryRepositoryProvider = Provider<InvestmentValueHistoryRepository>((ref) {
  return DriftInvestmentValueHistoryRepository(_watchDb(ref));
});
final moneyRulesRepositoryProvider = Provider<MoneyRulesRepository>((ref) {
  return DriftMoneyRulesRepository(_watchDb(ref));
});
final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return DriftAccountRepository(_watchDb(ref));
});
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return DriftCategoryRepository(_watchDb(ref));
});
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return DriftTransactionRepository(_watchDb(ref));
});
final recurringTransactionRepositoryProvider = Provider<RecurringTransactionRepository>((ref) {
  return DriftRecurringTransactionRepository(_watchDb(ref));
});
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return DriftBudgetRepository(_watchDb(ref));
});
final lifeAreaRepositoryProvider = Provider<LifeAreaRepository>((ref) {
  return DriftLifeAreaRepository(_watchDb(ref));
});
final clientRepositoryProvider = Provider<ClientRepository>((ref) {
  return DriftClientRepository(_watchDb(ref));
});
final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return DriftProjectRepository(_watchDb(ref));
});
final cashAuditRepositoryProvider = Provider<CashAuditRepository>((ref) {
  return DriftCashAuditRepository(_watchDb(ref));
});
final travelRepositoryProvider = Provider<TravelRepository>((ref) {
  return DriftTravelRepository(_watchDb(ref));
});
final travelBookingRepositoryProvider = Provider<TravelBookingRepository>((ref) {
  return DriftTravelBookingRepository(_watchDb(ref));
});
final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return DriftGoalRepository(_watchDb(ref));
});

final seedDataStatusProvider = FutureProvider<void>((ref) async {
  final accountRepo = ref.read(accountRepositoryProvider);
  final categoryRepo = ref.read(categoryRepositoryProvider);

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

  final lifeAreaRepo = ref.read(lifeAreaRepositoryProvider);
  await lifeAreaRepo.seedDefaultLifeAreas();
});
