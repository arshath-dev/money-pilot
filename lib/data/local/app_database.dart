import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables/accounts_table.dart';
import 'tables/categories_table.dart';
import 'tables/transactions_table.dart';
import 'tables/budgets_table.dart';
import 'tables/pending_payments_table.dart';
import 'tables/goals_table.dart';
import 'tables/recurring_transactions_table.dart';
import 'tables/app_settings_table.dart';
import 'tables/goal_movements_table.dart';
import 'tables/bills_table.dart';
import 'tables/subscriptions_table.dart';
import 'tables/wishlist_table.dart';
import 'tables/investments_table.dart';
import 'tables/investment_value_history_table.dart';
import 'tables/life_areas_table.dart';
import 'tables/travels_table.dart';
import 'tables/travel_bookings_table.dart';
import 'tables/clients_table.dart';
import 'tables/projects_table.dart';
import 'tables/cash_audits_table.dart';
import 'tables/backup_logs_table.dart';
import 'tables/money_rules_table.dart';
import 'tables/secure_vault_table.dart';
import 'tables/secure_vault_metadata_table.dart';
import 'tables/notes_table.dart';
import 'tables/business_followups_table.dart';
import 'tables/exchange_rates_table.dart';
import 'tables/todos_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Accounts,
  Categories,
  Transactions,
  Budgets,
  PendingPayments,
  Goals,
  RecurringTransactions,
  AppSettingsTable,
  GoalMovements,
  Bills,
  Subscriptions,
  Wishlist,
  Investments,
  InvestmentValueHistory,
  LifeAreas,
  Travels,
  TravelBookings,
  Clients,
  Projects,
  CashAudits,
  BackupLogsTable,
  MoneyRules,
  SecureVaultItems,
  SecureVaultMetadata,
  Notes,
  BusinessFollowups,
  ExchangeRates,
  Todos,
])
class AppDatabase extends _$AppDatabase {
  // Private constructor for singleton pattern
  AppDatabase._internal() : super(_openConnection());

  // Singleton instance
  static AppDatabase? _instance;

  /// Returns the singleton database instance.
  /// This ensures only one connection is open across the entire app.
  factory AppDatabase() {
    _instance ??= AppDatabase._internal();
    return _instance!;
  }

  /// For testing: allows injecting a custom executor.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 16;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {

        if (from < 2) {
          // --- New tables ---
          await m.createTable(recurringTransactions);
          await m.createTable(appSettingsTable);
          await m.createTable(goalMovements);

          // --- Sync-ready columns on accounts ---
          await m.addColumn(accounts, accounts.remoteId);
          await m.addColumn(accounts, accounts.syncStatus);
          await m.addColumn(accounts, accounts.lastSyncedAt);
          await m.addColumn(accounts, accounts.deletedAt);
          await m.addColumn(accounts, accounts.deviceId);

          // --- Sync-ready columns on categories ---
          await m.addColumn(categories, categories.remoteId);
          await m.addColumn(categories, categories.syncStatus);
          await m.addColumn(categories, categories.lastSyncedAt);
          await m.addColumn(categories, categories.deletedAt);
          await m.addColumn(categories, categories.deviceId);

          // --- Sync-ready + attachment columns on transactions ---
          await m.addColumn(transactions, transactions.localAttachmentPath);
          await m.addColumn(transactions, transactions.remoteAttachmentPath);
          await m.addColumn(transactions, transactions.attachmentUploadStatus);
          await m.addColumn(transactions, transactions.remoteId);
          await m.addColumn(transactions, transactions.syncStatus);
          await m.addColumn(transactions, transactions.lastSyncedAt);
          await m.addColumn(transactions, transactions.deletedAt);
          await m.addColumn(transactions, transactions.deviceId);

          // --- Sync-ready columns on budgets ---
          await m.addColumn(budgets, budgets.remoteId);
          await m.addColumn(budgets, budgets.syncStatus);
          await m.addColumn(budgets, budgets.lastSyncedAt);
          await m.addColumn(budgets, budgets.deletedAt);
          await m.addColumn(budgets, budgets.deviceId);

          // --- Sync-ready columns on pending_payments ---
          await m.addColumn(pendingPayments, pendingPayments.remoteId);
          await m.addColumn(pendingPayments, pendingPayments.syncStatus);
          await m.addColumn(pendingPayments, pendingPayments.lastSyncedAt);
          await m.addColumn(pendingPayments, pendingPayments.deletedAt);
          await m.addColumn(pendingPayments, pendingPayments.deviceId);

          // --- Sync-ready columns on goals ---
          await m.addColumn(goals, goals.remoteId);
          await m.addColumn(goals, goals.syncStatus);
          await m.addColumn(goals, goals.lastSyncedAt);
          await m.addColumn(goals, goals.deletedAt);
          await m.addColumn(goals, goals.deviceId);
        }
        if (from < 3) {
          // --- Phase 2: Add missing linking fields and spending nature to transactions ---
          await m.addColumn(transactions, transactions.spendingNature);
          await m.addColumn(transactions, transactions.linkedTravelBookingId);
          await m.addColumn(transactions, transactions.linkedClientId);
          await m.addColumn(transactions, transactions.linkedProjectId);
          await m.addColumn(transactions, transactions.attachmentPath);
        }
        if (from < 4) {
          // --- Phase 3: Settings & Backup ---
          await m.createTable(backupLogsTable);
          await m.addColumn(appSettingsTable, appSettingsTable.backupReminderEnabled);
          await m.addColumn(appSettingsTable, appSettingsTable.lastBackupAt);
        }
        if (from < 5) {
          // --- Phase 3: Money Rules Automation ---
          await m.createTable(moneyRules);
        }
        if (from < 6) {
          await m.addColumn(clients, clients.status);
        }
        if (from < 7) {
          await m.addColumn(pendingPayments, pendingPayments.remainingAmount);
        }
        if (from < 7) {
          // --- Removed personOrClient from transactions ---
          // Since drift doesn't support dropping columns in addColumn/createTable easily without data loss,
          // we just ignore the column in the model.
          // The old data is there but no longer mapped to TransactionModel.
        }

        if (from < 8) {
          // --- People Money fields in Transactions ---
          await m.addColumn(transactions, transactions.receivedFromName);
          await m.addColumn(transactions, transactions.receivedFromType);
        }

        if (from < 9) {
          // --- People Money Ledger fields in Transactions ---
          await m.addColumn(transactions, transactions.peopleMoneyNature);
          await m.addColumn(transactions, transactions.repaymentStatus);
          await m.addColumn(transactions, transactions.paidToName);
          await m.addColumn(transactions, transactions.paidToType);
        }
        if (from < 10) {
          // --- Phase 3 & 4: Wishlist and Subscriptions new fields ---
          await m.addColumn(wishlist, wishlist.categoryId);
          await m.addColumn(wishlist, wishlist.lifeArea);
          await m.addColumn(wishlist, wishlist.needWantType);
          await m.addColumn(wishlist, wishlist.shop);
          await m.addColumn(wishlist, wishlist.link);
          await m.addColumn(wishlist, wishlist.note);
          await m.addColumn(wishlist, wishlist.linkedTransactionId);

          await m.addColumn(subscriptions, subscriptions.categoryId);
          await m.addColumn(subscriptions, subscriptions.lifeArea);
          await m.addColumn(subscriptions, subscriptions.needWantType);
          await m.addColumn(subscriptions, subscriptions.startDate);
          await m.addColumn(subscriptions, subscriptions.cancelledDate);
        }

        if (from < 11) {
          await m.createTable(secureVaultItems);
        }
        if (from < 12) {
          await m.createTable(notes);
        }
        if (from < 13) {
          await m.createTable(businessFollowups);
        }
        if (from < 14) {
          await m.createTable(secureVaultMetadata);
        }
        if (from < 15) {
          // --- Multi-currency + goal linking ---
          await m.addColumn(transactions, transactions.linkedGoalId);
          await m.addColumn(transactions, transactions.originalCurrency);
          await m.addColumn(transactions, transactions.originalAmount);
          await m.addColumn(transactions, transactions.exchangeRate);
          await m.createTable(exchangeRates);
        }
        if (from < 16) {
          // --- To-do module ---
          await m.createTable(todos);
        }
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'finance_manager.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
