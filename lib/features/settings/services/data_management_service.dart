import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../data/local/app_database.dart';

final dataManagementProvider = Provider((ref) => DataManagementService());

class DataManagementService {
  Future<AppDatabase> get _db async => AppDatabase();

  Future<String> exportToJson() async {
    final db = await _db;
    
    final Map<String, dynamic> exportData = {
      'Accounts': (await db.select(db.accounts).get()).map((e) => e.toJson()).toList(),
      'Categories': (await db.select(db.categories).get()).map((e) => e.toJson()).toList(),
      'Transactions': (await db.select(db.transactions).get()).map((e) => e.toJson()).toList(),
      'Budgets': (await db.select(db.budgets).get()).map((e) => e.toJson()).toList(),
      'PendingPayments': (await db.select(db.pendingPayments).get()).map((e) => e.toJson()).toList(),
      'Goals': (await db.select(db.goals).get()).map((e) => e.toJson()).toList(),
      'RecurringTransactions': (await db.select(db.recurringTransactions).get()).map((e) => e.toJson()).toList(),
      'AppSettingsTable': (await db.select(db.appSettingsTable).get()).map((e) {
        final json = e.toJson();
        json['pinHash'] = null;
        json['pinSalt'] = null;
        json['appLockEnabled'] = false;
        return json;
      }).toList(),
      'GoalMovements': (await db.select(db.goalMovements).get()).map((e) => e.toJson()).toList(),
      'Bills': (await db.select(db.bills).get()).map((e) => e.toJson()).toList(),
      'Subscriptions': (await db.select(db.subscriptions).get()).map((e) => e.toJson()).toList(),
      'Wishlist': (await db.select(db.wishlist).get()).map((e) => e.toJson()).toList(),
      'Investments': (await db.select(db.investments).get()).map((e) => e.toJson()).toList(),
      'InvestmentValueHistory': (await db.select(db.investmentValueHistory).get()).map((e) => e.toJson()).toList(),
      'LifeAreas': (await db.select(db.lifeAreas).get()).map((e) => e.toJson()).toList(),
      'Travels': (await db.select(db.travels).get()).map((e) => e.toJson()).toList(),
      'TravelBookings': (await db.select(db.travelBookings).get()).map((e) => e.toJson()).toList(),
      'Clients': (await db.select(db.clients).get()).map((e) => e.toJson()).toList(),
      'Projects': (await db.select(db.projects).get()).map((e) => e.toJson()).toList(),
      'CashAudits': (await db.select(db.cashAudits).get()).map((e) => e.toJson()).toList(),
      'Todos': (await db.select(db.todos).get()).map((e) => e.toJson()).toList(),
    };

    final jsonStr = jsonEncode(exportData);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/moneypilot_backup.json');
    await file.writeAsString(jsonStr);
    
    // Log backup event
    await db.into(db.backupLogsTable).insert(
      BackupLogsTableCompanion.insert(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'json_export',
        status: 'success',
        filePath: Value(file.path),
        note: const Value('Automated full backup'),
      ),
    );
    
    return file.path;
  }

  Future<void> importFromJson(String filePath) async {
    final db = await _db;
    final file = File(filePath);
    if (!await file.exists()) throw Exception('Backup file not found');

    final jsonStr = await file.readAsString();
    final Map<String, dynamic> json = jsonDecode(jsonStr);

    await db.transaction(() async {
      if (json['Accounts'] != null) {
        for (var item in json['Accounts']) {
          await db.into(db.accounts).insert(Account.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['Categories'] != null) {
        for (var item in json['Categories']) {
          await db.into(db.categories).insert(Category.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['Transactions'] != null) {
        for (var item in json['Transactions']) {
          await db.into(db.transactions).insert(Transaction.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['Budgets'] != null) {
        for (var item in json['Budgets']) {
          await db.into(db.budgets).insert(Budget.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['PendingPayments'] != null) {
        for (var item in json['PendingPayments']) {
          await db.into(db.pendingPayments).insert(PendingPayment.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['Goals'] != null) {
        for (var item in json['Goals']) {
          await db.into(db.goals).insert(Goal.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['RecurringTransactions'] != null) {
        for (var item in json['RecurringTransactions']) {
          await db.into(db.recurringTransactions).insert(RecurringTransaction.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['AppSettingsTable'] != null) {
        for (var item in json['AppSettingsTable']) {
          await db.into(db.appSettingsTable).insert(AppSettingsTableData.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['GoalMovements'] != null) {
        for (var item in json['GoalMovements']) {
          await db.into(db.goalMovements).insert(GoalMovement.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['Bills'] != null) {
        for (var item in json['Bills']) {
          await db.into(db.bills).insert(Bill.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['Subscriptions'] != null) {
        for (var item in json['Subscriptions']) {
          await db.into(db.subscriptions).insert(Subscription.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['Wishlist'] != null) {
        for (var item in json['Wishlist']) {
          await db.into(db.wishlist).insert(WishlistData.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['Investments'] != null) {
        for (var item in json['Investments']) {
          await db.into(db.investments).insert(Investment.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['InvestmentValueHistory'] != null) {
        for (var item in json['InvestmentValueHistory']) {
          await db.into(db.investmentValueHistory).insert(InvestmentValueHistoryData.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['LifeAreas'] != null) {
        for (var item in json['LifeAreas']) {
          await db.into(db.lifeAreas).insert(LifeArea.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['Travels'] != null) {
        for (var item in json['Travels']) {
          await db.into(db.travels).insert(Travel.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['TravelBookings'] != null) {
        for (var item in json['TravelBookings']) {
          await db.into(db.travelBookings).insert(TravelBooking.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['Clients'] != null) {
        for (var item in json['Clients']) {
          await db.into(db.clients).insert(Client.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['Projects'] != null) {
        for (var item in json['Projects']) {
          await db.into(db.projects).insert(Project.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['CashAudits'] != null) {
        for (var item in json['CashAudits']) {
          await db.into(db.cashAudits).insert(CashAudit.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      if (json['Todos'] != null) {
        for (var item in json['Todos']) {
          await db.into(db.todos).insert(Todo.fromJson(item), mode: InsertMode.insertOrReplace);
        }
      }
      
      // Log restore event
      await db.into(db.backupLogsTable).insert(
        BackupLogsTableCompanion.insert(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          type: 'json_import',
          status: 'success',
          filePath: Value(filePath),
          note: const Value('Restored from backup'),
        ),
      );
    });
  }

  /// Recalculates all balances safely. Can be called publicly without passing the database.
  Future<void> recalculateAllBalances() async {
    final db = await _db;
    await db.transaction(() async {
      await _recalculateAllBalances(db);
    });
  }

  Future<void> _recalculateAllBalances(AppDatabase db) async {
    final accounts = await db.select(db.accounts).get();
    for (final account in accounts) {
      double calcBalance = account.openingBalance;
      
      final txnsOut = await (db.select(db.transactions)..where((t) => t.accountId.equals(account.id))).get();
      for (final t in txnsOut) {
        if (t.type == 'income') {
          calcBalance += t.amount;
        } else if (t.type == 'expense') {
          calcBalance -= t.amount;
        } else if (t.type == 'transfer') {
          calcBalance -= t.amount;
        }
      }
      
      final txnsIn = await (db.select(db.transactions)..where((t) => t.toAccountId.equals(account.id))).get();
      for (final t in txnsIn) {
        if (t.type == 'transfer') {
          calcBalance += t.amount;
        }
      }
      
      await db.update(db.accounts).replace(account.copyWith(currentBalance: calcBalance));
    }
  }

  Future<void> clearTransactions({bool clearCashAudits = false, bool clearRecurring = false}) async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.transactions).go();
      
      if (clearCashAudits) {
        await db.delete(db.cashAudits).go();
      }
      if (clearRecurring) {
        await db.delete(db.recurringTransactions).go();
      }

      // Reset all account balances to openingBalance
      final accounts = await db.select(db.accounts).get();
      for (final account in accounts) {
        await db.update(db.accounts).replace(account.copyWith(currentBalance: account.openingBalance));
      }
    });
  }

  Future<void> clearAccountsAndLinkedData() async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.accounts).go();
      await db.delete(db.transactions).go();
      await db.delete(db.pendingPayments).go();
      await db.delete(db.bills).go();
      await db.delete(db.subscriptions).go();
      await db.delete(db.goalMovements).go();
      await db.delete(db.cashAudits).go();
      // Keep other models but transactions are gone
    });
  }

  Future<void> clearCategories() async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.categories).go();
      // Unlink from transactions
      await (db.update(db.transactions)).write(const TransactionsCompanion(categoryId: Value(null)));
    });
  }

  Future<void> clearLifeAreas() async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.lifeAreas).go();
      await (db.update(db.transactions)).write(const TransactionsCompanion(lifeArea: Value(null)));
    });
  }

  Future<void> clearBills({bool removeLinkedTransactions = false}) async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.bills).go();
      if (removeLinkedTransactions) {
        await (db.delete(db.transactions)..where((t) => t.linkedBillId.isNotNull())).go();
        await _recalculateAllBalances(db);
      } else {
        await (db.update(db.transactions)).write(const TransactionsCompanion(linkedBillId: Value(null)));
      }
    });
  }

  Future<void> clearSubscriptions({bool removeLinkedTransactions = false}) async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.subscriptions).go();
      if (removeLinkedTransactions) {
        await (db.delete(db.transactions)..where((t) => t.linkedSubscriptionId.isNotNull())).go();
        await _recalculateAllBalances(db);
      } else {
        await (db.update(db.transactions)).write(const TransactionsCompanion(linkedSubscriptionId: Value(null)));
      }
    });
  }

  Future<void> clearPendingPayments() async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.pendingPayments).go();
      await (db.update(db.transactions)).write(const TransactionsCompanion(linkedPendingPaymentId: Value(null)));
    });
  }

  Future<void> clearWishlist({bool removePurchaseTransactions = false}) async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.wishlist).go();
      if (removePurchaseTransactions) {
        await (db.delete(db.transactions)..where((t) => t.linkedWishlistId.isNotNull())).go();
        await _recalculateAllBalances(db);
      } else {
        await (db.update(db.transactions)).write(const TransactionsCompanion(linkedWishlistId: Value(null)));
      }
    });
  }

  Future<void> clearPurchaseLog() async {
    final db = await _db;
    await db.transaction(() async {
      await (db.delete(db.transactions)..where((t) => t.moneyAction.equals('purchase'))).go();
      await _recalculateAllBalances(db);
    });
  }

  Future<void> clearGoals({bool removeLinkedTransactions = false}) async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.goals).go();
      await db.delete(db.goalMovements).go();
      if (removeLinkedTransactions) {
        await (db.delete(db.transactions)..where((t) => t.moneyAction.equals('goal_contribution') | t.moneyAction.equals('goal_withdrawal'))).go();
        await _recalculateAllBalances(db);
      }
    });
  }

  Future<void> clearBudgets() async {
    final db = await _db;
    await db.delete(db.budgets).go();
  }

  Future<void> clearInvestments({bool removeLinkedTransactions = false}) async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.investments).go();
      await db.delete(db.investmentValueHistory).go();
      if (removeLinkedTransactions) {
        await (db.delete(db.transactions)..where((t) => t.linkedInvestmentId.isNotNull())).go();
        await _recalculateAllBalances(db);
      } else {
        await (db.update(db.transactions)).write(const TransactionsCompanion(linkedInvestmentId: Value(null)));
      }
    });
  }

  Future<void> clearTravel({bool removeLinkedTransactions = false}) async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.travels).go();
      await db.delete(db.travelBookings).go();
      if (removeLinkedTransactions) {
        await (db.delete(db.transactions)..where((t) => t.linkedTravelId.isNotNull() | t.linkedTravelBookingId.isNotNull())).go();
        await _recalculateAllBalances(db);
      } else {
        await (db.update(db.transactions)).write(const TransactionsCompanion(linkedTravelId: Value(null), linkedTravelBookingId: Value(null)));
      }
    });
  }

  Future<void> clearBusinessData({bool removeLinkedTransactions = false}) async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.clients).go();
      await db.delete(db.projects).go();
      
      if (removeLinkedTransactions) {
        await (db.delete(db.transactions)..where((t) => 
          t.lifeArea.equals('Business') | 
          t.linkedClientId.isNotNull() | 
          t.linkedProjectId.isNotNull() | 
          t.moneyAction.equals('client_payment') | 
          t.moneyAction.equals('business_expense') | 
          t.moneyAction.equals('project_expense')
        )).go();
        await _recalculateAllBalances(db);
      } else {
        await (db.update(db.transactions)).write(const TransactionsCompanion(linkedClientId: Value(null), linkedProjectId: Value(null)));
      }
    });
  }

  Future<void> clearCashAudits() async {
    final db = await _db;
    await db.delete(db.cashAudits).go();
  }

  Future<void> clearBackupLogs() async {
    final db = await _db;
    await db.delete(db.backupLogsTable).go();
  }

  Future<void> clearAppSettings() async {
    final db = await _db;
    await db.delete(db.appSettingsTable).go();
    await _reseedAppSettings(db);
  }

  Future<void> fullReset() async {
    final db = await _db;
    await db.transaction(() async {
      await db.delete(db.accounts).go();
      await db.delete(db.categories).go();
      await db.delete(db.transactions).go();
      await db.delete(db.budgets).go();
      await db.delete(db.pendingPayments).go();
      await db.delete(db.goals).go();
      await db.delete(db.recurringTransactions).go();
      await db.delete(db.appSettingsTable).go();
      await db.delete(db.goalMovements).go();
      await db.delete(db.bills).go();
      await db.delete(db.subscriptions).go();
      await db.delete(db.wishlist).go();
      await db.delete(db.investments).go();
      await db.delete(db.investmentValueHistory).go();
      await db.delete(db.lifeAreas).go();
      await db.delete(db.travels).go();
      await db.delete(db.travelBookings).go();
      await db.delete(db.clients).go();
      await db.delete(db.projects).go();
      await db.delete(db.cashAudits).go();
      await db.delete(db.todos).go();
      await db.delete(db.backupLogsTable).go();

      await _reseedAppSettings(db);
      await _reseedLifeAreas(db);
      await _reseedCategories(db);
    });
  }

  Future<void> _reseedAppSettings(AppDatabase db) async {
    await db.into(db.appSettingsTable).insert(
      AppSettingsTableCompanion.insert(
        id: 'default',
        themeMode: const Value('system'),
        currencyCode: const Value('INR'),
        privacyModeEnabled: const Value(false),
        appLockEnabled: const Value(false),
        pinHash: const Value(null),
        pinSalt: const Value(null),
      ),
      mode: InsertMode.insertOrReplace,
    );
  }

  Future<void> _reseedLifeAreas(AppDatabase db) async {
    final defaultAreas = [
      'Personal', 'Business', 'Trading', 'Investment', 'Family', 
      'Friends', 'Learning', 'Health', 'Outing', 'Bills', 'Subscriptions', 'Travel'
    ];
    for (final area in defaultAreas) {
      await db.into(db.lifeAreas).insert(
        LifeAreasCompanion.insert(
          id: area.toLowerCase(),
          name: area,
          icon: 'Icons.category',
          color: '#1FA756',
        ),
        mode: InsertMode.insertOrReplace,
      );
    }
  }

  Future<void> _reseedCategories(AppDatabase db) async {
    final incomeCats = [
      'Salary', 'Client Payment', 'Business Income', 'Freelance Work', 
      'Trading Profit', 'Investment Return', 'Refund', 'Family Support', 'Other Income'
    ];
    final expenseCats = [
      'Food', 'Tea / Snacks', 'Travel', 'Fuel', 'Outing', 'Clothing', 'Shoes / Footwear',
      'Shopping', 'Friends', 'Family', 'Mobile Recharge', 'Internet', 'Bills', 'Subscriptions',
      'Software Tools', 'Domain / Hosting', 'Courses / Learning', 'Business Expense',
      'Client Meeting', 'Trading Loss', 'Trading Charges', 'Investment Charges', 'Health',
      'Entertainment', 'Miscellaneous'
    ];

    for (final c in incomeCats) {
      await db.into(db.categories).insert(
        CategoriesCompanion.insert(
          id: 'inc_${c.toLowerCase().replaceAll(' ', '_')}',
          name: c,
          type: 'income',
          color: 0xFF1FA756,
          icon: 'Icons.attach_money',
        ),
        mode: InsertMode.insertOrReplace,
      );
    }
    
    for (final c in expenseCats) {
      await db.into(db.categories).insert(
        CategoriesCompanion.insert(
          id: 'exp_${c.toLowerCase().replaceAll(' ', '_').replaceAll('/', '')}',
          name: c,
          type: 'expense',
          color: 0xFFEF4444,
          icon: 'Icons.shopping_cart',
        ),
        mode: InsertMode.insertOrReplace,
      );
    }
  }
}
