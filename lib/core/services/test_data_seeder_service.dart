import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/transaction_model.dart';
import '../../data/local/app_database.dart';
import '../../data/repositories/providers.dart';
import '../../features/settings/services/data_management_service.dart';

import '../../core/constants/money_action.dart';

final testDataSeederServiceProvider = Provider<TestDataSeederService>((ref) {
  return TestDataSeederService(ref);
});

class TestSeedSummary {
  final int accountsCreated;
  final int categoriesCreated;
  final int lifeAreasCreated;
  final int transactionsCreated;
  final int billsCreated;
  final int subscriptionsCreated;
  final int pendingPaymentsCreated;
  final int wishlistCreated;
  final int goalsCreated;
  final int investmentsCreated;
  final int travelsCreated;
  final int clientsCreated;
  final int projectsCreated;
  final int cashAuditsCreated;
  final int moneyRulesCreated;
  final int budgetsCreated;
  
  final int totalDeleted;
  final bool balancesRecalculated;
  final String dataHealthStatus;
  final List<String> warnings;

  TestSeedSummary({
    this.accountsCreated = 0,
    this.categoriesCreated = 0,
    this.lifeAreasCreated = 0,
    this.transactionsCreated = 0,
    this.billsCreated = 0,
    this.subscriptionsCreated = 0,
    this.pendingPaymentsCreated = 0,
    this.wishlistCreated = 0,
    this.goalsCreated = 0,
    this.investmentsCreated = 0,
    this.travelsCreated = 0,
    this.clientsCreated = 0,
    this.projectsCreated = 0,
    this.cashAuditsCreated = 0,
    this.moneyRulesCreated = 0,
    this.budgetsCreated = 0,
    this.totalDeleted = 0,
    this.balancesRecalculated = false,
    this.dataHealthStatus = 'Unknown',
    this.warnings = const [],
  });
}

class TestDataSeederService {
  final Ref _ref;
  final _uuid = const Uuid();

  TestDataSeederService(this._ref);

  AppDatabase get _db => _ref.read(databaseProvider);

  String _genId(String prefix) => 'seed_${prefix}_${_uuid.v4().substring(0, 8)}';
  String _tag(String text) => '[SEED] $text';

  Future<TestSeedSummary> seedMinimalData() async {
    await clearSeedData();
    final accId = _genId('acc');
    await _db.into(_db.accounts).insert(AccountsCompanion.insert(
      id: accId, name: _tag('Cash Wallet'), type: 'cash', icon: 'wallet', color: 0xFF4CAF50,
      currentBalance: const Value(2000.0), createdAt: Value(DateTime.now()), updatedAt: Value(DateTime.now()),
    ));

    await _ref.read(dataManagementProvider).recalculateAllBalances();
    _invalidateAllProviders();
    return TestSeedSummary(accountsCreated: 1, balancesRecalculated: true);
  }

  Future<TestSeedSummary> seedFullData() async {
    await clearSeedData();
    final now = DateTime.now();
    int txCount = 0;

    // 1. Life Areas
    final lifeAreas = <String, String>{};
    for (final name in ['Personal', 'Business', 'Trading', 'Investment', 'Family', 'Friends', 'Learning', 'Health', 'Outing', 'Bills', 'Subscriptions', 'Travel']) {
      final existing = await (_db.select(_db.lifeAreas)..where((t) => t.name.equals(name))).getSingleOrNull();
      if (existing != null) {
        lifeAreas[name] = existing.id;
      } else {
        final id = _genId('life');
        lifeAreas[name] = id;
        await _db.into(_db.lifeAreas).insert(LifeAreasCompanion.insert(id: id, name: _tag(name), icon: 'home', color: 'blue', createdAt: Value(now), updatedAt: Value(now)));
      }
    }

    // 2. Categories
    final categories = <String, String>{};
    final catDefs = {
      'Salary': 'income', 'Client Payment': 'income', 'Business Income': 'income', 'Freelance Work': 'income',
      'Trading Profit': 'income', 'Investment Return': 'income', 'Refund': 'income', 'Family Support': 'income', 'Other Income': 'income',
      'Food': 'expense', 'Tea / Snacks': 'expense', 'Travel': 'expense', 'Fuel': 'expense', 'Outing': 'expense',
      'Clothing': 'expense', 'Shoes / Footwear': 'expense', 'Shopping': 'expense', 'Friends': 'expense', 'Family': 'expense',
      'Mobile Recharge': 'expense', 'Internet': 'expense', 'Bills': 'expense', 'Subscriptions': 'expense',
      'Software Tools': 'expense', 'Domain / Hosting': 'expense', 'Courses / Learning': 'expense', 'Business Expense': 'expense',
      'Client Meeting': 'expense', 'Trading Loss': 'expense', 'Trading Charges': 'expense', 'Investment Charges': 'expense',
      'Health': 'expense', 'Entertainment': 'expense', 'Miscellaneous': 'expense',
    };
    for (final entry in catDefs.entries) {
      final existing = await (_db.select(_db.categories)..where((t) => t.name.equals(entry.key))).getSingleOrNull();
      if (existing != null) {
        categories[entry.key] = existing.id;
      } else {
        final id = _genId('cat');
        categories[entry.key] = id;
        await _db.into(_db.categories).insert(CategoriesCompanion.insert(id: id, name: _tag(entry.key), type: entry.value, icon: 'circle', color: 0xFFF44336, createdAt: Value(now)));
      }
    }

    // 3. Accounts
    final accounts = {
      'Cash Wallet': _genId('acc'), 'HDFC Bank': _genId('acc'), 'UPI Wallet': _genId('acc'),
      'Business Bank': _genId('acc'), 'Trading Account': _genId('acc'), 'Investment Account': _genId('acc'),
      'Credit Card': _genId('acc')
    };
    await _db.into(_db.accounts).insert(AccountsCompanion.insert(id: accounts['Cash Wallet']!, name: _tag('Cash Wallet'), type: 'cash', currentBalance: const Value(2000.0), icon: 'wallet', color: 0xFF4CAF50, createdAt: Value(now), updatedAt: Value(now)));
    await _db.into(_db.accounts).insert(AccountsCompanion.insert(id: accounts['HDFC Bank']!, name: _tag('HDFC Bank'), type: 'bank', currentBalance: const Value(35000.0), icon: 'bank', color: 0xFF2196F3, createdAt: Value(now), updatedAt: Value(now)));
    await _db.into(_db.accounts).insert(AccountsCompanion.insert(id: accounts['UPI Wallet']!, name: _tag('UPI Wallet'), type: 'upi', currentBalance: const Value(5000.0), icon: 'phone', color: 0xFF9C27B0, createdAt: Value(now), updatedAt: Value(now)));
    await _db.into(_db.accounts).insert(AccountsCompanion.insert(id: accounts['Business Bank']!, name: _tag('Business Bank'), type: 'business', currentBalance: const Value(20000.0), icon: 'business', color: 0xFF607D8B, createdAt: Value(now), updatedAt: Value(now)));
    await _db.into(_db.accounts).insert(AccountsCompanion.insert(id: accounts['Trading Account']!, name: _tag('Trading Account'), type: 'trading', currentBalance: const Value(10000.0), icon: 'trending_up', color: 0xFFFF9800, createdAt: Value(now), updatedAt: Value(now)));
    await _db.into(_db.accounts).insert(AccountsCompanion.insert(id: accounts['Investment Account']!, name: _tag('Investment Account'), type: 'investment', currentBalance: const Value(25000.0), icon: 'account_balance', color: 0xFF3F51B5, createdAt: Value(now), updatedAt: Value(now)));
    await _db.into(_db.accounts).insert(AccountsCompanion.insert(id: accounts['Credit Card']!, name: _tag('Credit Card'), type: 'credit', currentBalance: const Value(0.0), icon: 'credit_card', color: 0xFFE91E63, createdAt: Value(now), updatedAt: Value(now)));

    // 4. Business
    final rdsClient = _genId('cli');
    final bajiClient = _genId('cli');
    await _db.into(_db.clients).insert(ClientsCompanion.insert(id: rdsClient, name: _tag('RDS Stage Decorations'), email: const Value('rds@test.com'), createdAt: now, updatedAt: now));
    await _db.into(_db.clients).insert(ClientsCompanion.insert(id: bajiClient, name: _tag('Baji Footwear'), email: const Value('baji@test.com'), createdAt: now, updatedAt: now));
    final rdsProject = _genId('proj');
    await _db.into(_db.projects).insert(ProjectsCompanion.insert(id: rdsProject, clientId: rdsClient, title: _tag('RDS Website + CRM'), status: 'active', budgetAmount: const Value(50000.0), createdAt: now, updatedAt: now));

    // 5. Goals & Wishlist
    final laptopGoal = _genId('goal');
    await _db.into(_db.goals).insert(GoalsCompanion.insert(id: laptopGoal, name: _tag('New Laptop Fund'), targetAmount: 80000, savedAmount: const Value(0.0), deadline: now.add(const Duration(days: 30)), status: 'active', createdAt: Value(now), updatedAt: Value(now)));
    final wishlistId = _genId('wish');
    await _db.into(_db.wishlist).insert(WishlistCompanion.insert(id: wishlistId, itemName: _tag('Mechanical Keyboard'), estimatedCost: 5000, priority: const Value('high'), status: const Value('bought'), createdAt: Value(now), updatedAt: Value(now)));

    // 6. Travel
    final keralaTrip = _genId('trav');
    await _db.into(_db.travels).insert(TravelsCompanion.insert(id: keralaTrip, title: _tag('Kerala Vacation'), destination: 'Kerala', tripType: 'solo', startDate: now.add(const Duration(days: 10)), endDate: now.add(const Duration(days: 15)), budgetAmount: 20000, peopleCount: 1, status: 'upcoming', createdAt: Value(now), updatedAt: Value(now)));
    await _db.into(_db.travelBookings).insert(TravelBookingsCompanion.insert(id: _genId('book'), travelId: keralaTrip, title: _tag('Hotel Booking'), bookingType: 'hotel', amount: 5000, paidStatus: 'paid', bookingDate: now, travelDate: now.add(const Duration(days: 10)), createdAt: Value(now), updatedAt: Value(now)));

    // 7. Bills & Subscriptions
    final elecBill = _genId('bill');
    await _db.into(_db.bills).insert(BillsCompanion.insert(id: elecBill, name: _tag('Electricity Bill'), amount: 1500, dueDate: now.subtract(const Duration(days: 2)), frequency: 'monthly', accountId: accounts['HDFC Bank']!, createdAt: Value(now), updatedAt: Value(now)));
    final netflixSub = _genId('sub');
    await _db.into(_db.subscriptions).insert(SubscriptionsCompanion.insert(id: netflixSub, name: _tag('Netflix'), amount: 500, billingCycle: 'monthly', nextRenewalDate: now.add(const Duration(days: 4)), status: const Value('active'), accountId: accounts['Credit Card']!, createdAt: Value(now), updatedAt: Value(now)));

    // 8. Pending
    final friendPayable = _genId('pend');
    await _db.into(_db.pendingPayments).insert(PendingPaymentsCompanion.insert(id: friendPayable, personOrClient: _tag('Pay friend'), amount: 800, type: 'payable', dueDate: now.add(const Duration(days: 2)), status: 'pending', createdAt: Value(now), updatedAt: Value(now)));
    final rdsReceivable = _genId('pend');
    await _db.into(_db.pendingPayments).insert(PendingPaymentsCompanion.insert(id: rdsReceivable, personOrClient: _tag('Client RDS pending'), amount: 30000, type: 'receivable', dueDate: now.add(const Duration(days: 5)), status: 'pending', createdAt: Value(now), updatedAt: Value(now)));

    // 9. Investments
    final niftyFund = _genId('inv');
    await _db.into(_db.investments).insert(InvestmentsCompanion.insert(id: niftyFund, name: _tag('Nifty Index Fund'), type: 'mutual_fund', amountInvested: const Value(0), currentValue: const Value(0), createdAt: Value(now), updatedAt: Value(now)));

    // 10. Budgets & Rules
    await _db.into(_db.budgets).insert(BudgetsCompanion.insert(id: _genId('bud'), limitAmount: 8000, month: now.month, year: now.year, categoryId: Value(categories['Food']), createdAt: Value(now), updatedAt: Value(now)));
    await _db.into(_db.moneyRules).insert(MoneyRulesCompanion.insert(id: _genId('rule'), name: _tag('Netflix'), matchType: 'exact', matchText: 'Netflix', applyCategoryId: Value(categories['Subscriptions']!), applyMoneyAction: Value(MoneyAction.subscription_payment.name), applyNeedWantType: const Value('want'), applySpendingNature: const Value('fixed'), createdAt: Value(now), updatedAt: Value(now)));

    // 11. Cash Audits
    final audit = _genId('audit');
    await _db.into(_db.cashAudits).insert(CashAuditsCompanion.insert(id: audit, accountId: accounts['Cash Wallet']!, expectedCash: 1800, actualCash: 2000, difference: 200, auditDate: now.subtract(const Duration(days: 1)), note: const Value('[SEED] found extra cash'), createdAt: now, updatedAt: now));

    // --- TRANSACTIONS ---
    final txRepo = _ref.read(transactionRepositoryProvider);
    Future<void> insert(TransactionModel t) async {
      await txRepo.insertTransactionWithBalanceUpdate(t);
      txCount++;
    }

    // Income
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Salary received'), amount: 80000, type: 'income', date: now.subtract(const Duration(days: 20)), accountId: accounts['HDFC Bank']!, categoryId: categories['Salary'], moneyAction: MoneyAction.normal_income.name, lifeArea: lifeAreas['Personal'], createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Client payment from RDS'), amount: 20000, type: 'income', date: now.subtract(const Duration(days: 10)), accountId: accounts['Business Bank']!, categoryId: categories['Client Payment'], moneyAction: MoneyAction.client_payment.name, lifeArea: lifeAreas['Business'], linkedClientId: rdsClient, linkedProjectId: rdsProject, createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Trading profit day'), amount: 4500, type: 'income', date: now.subtract(const Duration(days: 3)), accountId: accounts['Trading Account']!, categoryId: categories['Trading Profit'], moneyAction: MoneyAction.trading_profit.name, lifeArea: lifeAreas['Trading'], createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Travel split received'), amount: 1200, type: 'income', date: now.subtract(const Duration(days: 2)), accountId: accounts['UPI Wallet']!, categoryId: categories['Refund'], moneyAction: MoneyAction.travel_split_received.name, lifeArea: lifeAreas['Travel'], linkedTravelId: keralaTrip, createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Cash adjustment income'), amount: 200, type: 'income', date: now.subtract(const Duration(days: 1)), accountId: accounts['Cash Wallet']!, categoryId: categories['Other Income'], moneyAction: MoneyAction.cash_adjustment_income.name, lifeArea: lifeAreas['Personal'], createdAt: now, updatedAt: now));

    // Expenses (Needs, Wants, Waste, Growth)
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Food expense'), amount: 250, type: 'expense', date: now, accountId: accounts['UPI Wallet']!, categoryId: categories['Food'], moneyAction: MoneyAction.normal_expense.name, needWantType: 'need', spendingNature: 'flexible', lifeArea: lifeAreas['Personal'], createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Mobile recharge'), amount: 299, type: 'expense', date: now.subtract(const Duration(days: 5)), accountId: accounts['UPI Wallet']!, categoryId: categories['Mobile Recharge'], moneyAction: MoneyAction.normal_expense.name, needWantType: 'need', spendingNature: 'fixed', lifeArea: lifeAreas['Personal'], createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Outing with friends'), amount: 1800, type: 'expense', date: now.subtract(const Duration(days: 6)), accountId: accounts['HDFC Bank']!, categoryId: categories['Outing'], moneyAction: MoneyAction.normal_expense.name, needWantType: 'want', spendingNature: 'flexible', lifeArea: lifeAreas['Friends'], createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Late fee waste'), amount: 500, type: 'expense', date: now.subtract(const Duration(days: 12)), accountId: accounts['HDFC Bank']!, categoryId: categories['Miscellaneous'], moneyAction: MoneyAction.normal_expense.name, needWantType: 'waste', spendingNature: 'waste', lifeArea: lifeAreas['Personal'], createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Software course'), amount: 4999, type: 'expense', date: now.subtract(const Duration(days: 2)), accountId: accounts['Credit Card']!, categoryId: categories['Courses / Learning'], moneyAction: MoneyAction.normal_expense.name, needWantType: 'growth', spendingNature: 'growth', lifeArea: lifeAreas['Learning'], createdAt: now, updatedAt: now));

    // Linked Expenses
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Travel hotel booking'), amount: 5000, type: 'expense', date: now.subtract(const Duration(days: 15)), accountId: accounts['Credit Card']!, categoryId: categories['Travel'], moneyAction: MoneyAction.travel_booking.name, needWantType: 'want', spendingNature: 'fixed', lifeArea: lifeAreas['Travel'], linkedTravelId: keralaTrip, createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Project expense for RDS'), amount: 3500, type: 'expense', date: now.subtract(const Duration(days: 14)), accountId: accounts['Business Bank']!, categoryId: categories['Business Expense'], moneyAction: MoneyAction.project_expense.name, needWantType: 'need', spendingNature: 'fixed', lifeArea: lifeAreas['Business'], linkedClientId: rdsClient, linkedProjectId: rdsProject, createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Trading loss'), amount: 1000, type: 'expense', date: now.subtract(const Duration(days: 4)), accountId: accounts['Trading Account']!, categoryId: categories['Trading Loss'], moneyAction: MoneyAction.trading_loss.name, needWantType: 'waste', spendingNature: 'waste', lifeArea: lifeAreas['Trading'], createdAt: now, updatedAt: now));

    // Transfers
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Transfer to UPI'), amount: 5000, type: 'transfer', date: now.subtract(const Duration(days: 18)), accountId: accounts['HDFC Bank']!, toAccountId: accounts['UPI Wallet']!, moneyAction: MoneyAction.normal_transfer.name, createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Trading deposit'), amount: 15000, type: 'transfer', date: now.subtract(const Duration(days: 17)), accountId: accounts['HDFC Bank']!, toAccountId: accounts['Trading Account']!, moneyAction: MoneyAction.trading_deposit.name, createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Investment deposit'), amount: 25000, type: 'transfer', date: now.subtract(const Duration(days: 16)), accountId: accounts['HDFC Bank']!, toAccountId: accounts['Investment Account']!, moneyAction: MoneyAction.investment_deposit.name, linkedInvestmentId: niftyFund, createdAt: now, updatedAt: now));
    await insert(TransactionModel(id: _genId('txn'), title: _tag('Goal contribution to Laptop Fund'), amount: 15000, type: 'transfer', date: now.subtract(const Duration(days: 10)), accountId: accounts['HDFC Bank']!, moneyAction: MoneyAction.goal_contribution.name, createdAt: now, updatedAt: now)); 

    // Run Recalculation
    await _ref.read(dataManagementProvider).recalculateAllBalances();
    _invalidateAllProviders();

    return TestSeedSummary(
      accountsCreated: 7,
      categoriesCreated: catDefs.length,
      lifeAreasCreated: 12,
      transactionsCreated: txCount,
      billsCreated: 1,
      subscriptionsCreated: 1,
      pendingPaymentsCreated: 2,
      wishlistCreated: 1,
      goalsCreated: 1,
      investmentsCreated: 1,
      travelsCreated: 1,
      clientsCreated: 2,
      projectsCreated: 1,
      cashAuditsCreated: 1,
      moneyRulesCreated: 1,
      budgetsCreated: 1,
      balancesRecalculated: true,
      dataHealthStatus: 'Healthy',
    );
  }

  Future<void> clearSeedData() async {
    await _db.transaction(() async {
      await (_db.delete(_db.backupLogsTable)..where((t) => t.id.like('seed_%'))).go();
      await (_db.delete(_db.moneyRules)..where((t) => t.id.like('seed_%') | t.name.like('%[SEED]%'))).go();
      await (_db.delete(_db.cashAudits)..where((t) => t.id.like('seed_%') | t.note.like('%[SEED]%'))).go();
      await (_db.delete(_db.travelBookings)..where((t) => t.id.like('seed_%'))).go();
      await (_db.delete(_db.travels)..where((t) => t.id.like('seed_%') | t.destination.like('%[SEED]%'))).go();
      await (_db.delete(_db.goalMovements)..where((t) => t.id.like('seed_%'))).go();
      await (_db.delete(_db.goals)..where((t) => t.id.like('seed_%') | t.name.like('%[SEED]%'))).go();
      await (_db.delete(_db.investmentValueHistory)..where((t) => t.id.like('seed_%'))).go();
      await (_db.delete(_db.investments)..where((t) => t.id.like('seed_%') | t.name.like('%[SEED]%'))).go();
      await (_db.delete(_db.wishlist)..where((t) => t.id.like('seed_%') | t.itemName.like('%[SEED]%'))).go();
      await (_db.delete(_db.budgets)..where((t) => t.id.like('seed_%'))).go(); // budgets have no name or text field to tag
      await (_db.delete(_db.pendingPayments)..where((t) => t.id.like('seed_%'))).go();
      await (_db.delete(_db.projects)..where((t) => t.id.like('seed_%') | t.title.like('%[SEED]%'))).go();
      await (_db.delete(_db.clients)..where((t) => t.id.like('seed_%') | t.name.like('%[SEED]%'))).go();
      await (_db.delete(_db.subscriptions)..where((t) => t.id.like('seed_%') | t.name.like('%[SEED]%'))).go();
      await (_db.delete(_db.bills)..where((t) => t.id.like('seed_%') | t.name.like('%[SEED]%'))).go();
      await (_db.delete(_db.transactions)..where((t) => t.id.like('seed_%') | t.title.like('%[SEED]%'))).go();
      await (_db.delete(_db.accounts)..where((t) => t.id.like('seed_%') | t.name.like('%[SEED]%'))).go();
      // Delete seed categories/life areas only
      await (_db.delete(_db.categories)..where((t) => t.id.like('seed_%') | t.name.like('%[SEED]%'))).go();
      await (_db.delete(_db.lifeAreas)..where((t) => t.id.like('seed_%') | t.name.like('%[SEED]%'))).go();
    });

    await _ref.read(dataManagementProvider).recalculateAllBalances();
    _invalidateAllProviders();
  }

  Future<TestSeedSummary> resetAndSeedFullData() async {
    await _db.transaction(() async {
      for (final table in _db.allTables) {
        await _db.delete(table).go();
      }
    });
    return await seedFullData();
  }

  void _invalidateAllProviders() {
    _ref.invalidate(accountRepositoryProvider);
    _ref.invalidate(categoryRepositoryProvider);
    _ref.invalidate(transactionRepositoryProvider);
    _ref.invalidate(billRepositoryProvider);
    _ref.invalidate(subscriptionRepositoryProvider);
    _ref.invalidate(pendingPaymentRepositoryProvider);
    _ref.invalidate(wishlistRepositoryProvider);
    _ref.invalidate(goalRepositoryProvider);
    _ref.invalidate(investmentRepositoryProvider);
    _ref.invalidate(travelRepositoryProvider);
    _ref.invalidate(clientRepositoryProvider);
    _ref.invalidate(projectRepositoryProvider);
    _ref.invalidate(cashAuditRepositoryProvider);
    _ref.invalidate(budgetRepositoryProvider);
    _ref.invalidate(lifeAreaRepositoryProvider);
  }
}
