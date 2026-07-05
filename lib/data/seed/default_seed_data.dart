import '../models/account_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

/// Default seed data with deterministic IDs.
/// Uses fixed IDs so re-runs never create duplicates.
class DefaultSeedData {
  // ---- Account IDs ----
  static const cashAccountId = 'seed-account-cash';
  static const bankAccountId = 'seed-account-bank';
  static const upiAccountId = 'seed-account-upi';

  // ---- Income Category IDs ----
  static const catClientPayment = 'seed-cat-client-payment';
  static const catSalary = 'seed-cat-salary';
  static const catBusinessIncome = 'seed-cat-business-income';
  static const catTradingProfit = 'seed-cat-trading-profit';
  static const catFreelance = 'seed-cat-freelance';
  static const catRefund = 'seed-cat-refund';
  static const catOtherIncome = 'seed-cat-other-income';

  // ---- Expense Category IDs ----
  static const catFood = 'seed-cat-food';
  static const catTravel = 'seed-cat-travel';
  static const catFuel = 'seed-cat-fuel';
  static const catBusiness = 'seed-cat-business';
  static const catSoftwareTools = 'seed-cat-software-tools';
  static const catSubscriptions = 'seed-cat-subscriptions';
  static const catShopping = 'seed-cat-shopping';
  static const catLearning = 'seed-cat-learning';
  static const catHealth = 'seed-cat-health';
  static const catEntertainment = 'seed-cat-entertainment';
  static const catEmiLoan = 'seed-cat-emi-loan';
  static const catOtherExpense = 'seed-cat-other-expense';

  static List<AccountModel> get defaultAccounts {
    final now = DateTime.now();
    return [
      AccountModel(id: cashAccountId, name: 'Cash', type: 'cash', openingBalance: 1200, currentBalance: 1200, icon: 'money', color: 0xFF10B981, createdAt: now, updatedAt: now),
      AccountModel(id: bankAccountId, name: 'Bank', type: 'bank', openingBalance: 15000, currentBalance: 15000, icon: 'bank', color: 0xFF3B82F6, createdAt: now, updatedAt: now),
      AccountModel(id: upiAccountId, name: 'UPI Wallet', type: 'wallet', openingBalance: 2250, currentBalance: 2250, icon: 'wallet', color: 0xFF8B5CF6, createdAt: now, updatedAt: now),
    ];
  }

  static List<CategoryModel> get defaultCategories {
    final now = DateTime.now();
    return [
      // Income categories
      CategoryModel(id: catClientPayment, name: 'Client Payment', type: 'income', icon: 'briefcase', color: 0xFF10B981, isDefault: true, createdAt: now),
      CategoryModel(id: catSalary, name: 'Salary', type: 'income', icon: 'money', color: 0xFF059669, isDefault: true, createdAt: now),
      CategoryModel(id: catBusinessIncome, name: 'Business Income', type: 'income', icon: 'building', color: 0xFF0D9488, isDefault: true, createdAt: now),
      CategoryModel(id: catTradingProfit, name: 'Trading Profit', type: 'income', icon: 'trending_up', color: 0xFF10B981, isDefault: true, createdAt: now),
      CategoryModel(id: catFreelance, name: 'Freelance Work', type: 'income', icon: 'laptop', color: 0xFF34D399, isDefault: true, createdAt: now),
      CategoryModel(id: catRefund, name: 'Refund', type: 'income', icon: 'refresh', color: 0xFF6EE7B7, isDefault: true, createdAt: now),
      CategoryModel(id: catOtherIncome, name: 'Other Income', type: 'income', icon: 'add_circle', color: 0xFF10B981, isDefault: true, createdAt: now),
      // Expense categories
      CategoryModel(id: catFood, name: 'Food', type: 'expense', icon: 'food', color: 0xFFEF4444, isDefault: true, createdAt: now),
      CategoryModel(id: catTravel, name: 'Travel', type: 'expense', icon: 'car', color: 0xFFF59E0B, isDefault: true, createdAt: now),
      CategoryModel(id: catFuel, name: 'Fuel', type: 'expense', icon: 'gas', color: 0xFFF97316, isDefault: true, createdAt: now),
      CategoryModel(id: catBusiness, name: 'Business', type: 'expense', icon: 'briefcase', color: 0xFF6366F1, isDefault: true, createdAt: now),
      CategoryModel(id: catSoftwareTools, name: 'Software Tools', type: 'expense', icon: 'code', color: 0xFF8B5CF6, isDefault: true, createdAt: now),
      CategoryModel(id: catSubscriptions, name: 'Subscriptions', type: 'expense', icon: 'play', color: 0xFFEC4899, isDefault: true, createdAt: now),
      CategoryModel(id: catShopping, name: 'Shopping', type: 'expense', icon: 'shopping', color: 0xFF14B8A6, isDefault: true, createdAt: now),
      CategoryModel(id: catLearning, name: 'Learning', type: 'expense', icon: 'book', color: 0xFF3B82F6, isDefault: true, createdAt: now),
      CategoryModel(id: catHealth, name: 'Health', type: 'expense', icon: 'heart', color: 0xFFEF4444, isDefault: true, createdAt: now),
      CategoryModel(id: catEntertainment, name: 'Entertainment', type: 'expense', icon: 'movie', color: 0xFFA855F7, isDefault: true, createdAt: now),
      CategoryModel(id: catEmiLoan, name: 'EMI / Loan', type: 'expense', icon: 'bank', color: 0xFFDC2626, isDefault: true, createdAt: now),
      CategoryModel(id: catOtherExpense, name: 'Other', type: 'expense', icon: 'more', color: 0xFF6B7280, isDefault: true, createdAt: now),
    ];
  }

  /// Sample transactions for first-launch demo.
  static List<TransactionModel> getSampleTransactions() {
    final now = DateTime.now();
    return [
      TransactionModel(id: 'seed-txn-1', type: 'income', amount: 10000, categoryId: catClientPayment, accountId: bankAccountId, date: now.subtract(const Duration(days: 2)), note: 'Website project', createdAt: now, updatedAt: now),
      TransactionModel(id: 'seed-txn-2', type: 'income', amount: 5000, categoryId: catBusinessIncome, accountId: bankAccountId, date: now.subtract(const Duration(days: 5)), note: 'Monthly retainer', createdAt: now, updatedAt: now),
      TransactionModel(id: 'seed-txn-3', type: 'income', amount: 500, categoryId: catRefund, accountId: upiAccountId, date: now.subtract(const Duration(days: 1)), note: 'App refund', createdAt: now, updatedAt: now),
      TransactionModel(id: 'seed-txn-4', type: 'expense', amount: 250, categoryId: catFood, accountId: cashAccountId, date: now, note: 'Lunch', createdAt: now, updatedAt: now),
      TransactionModel(id: 'seed-txn-5', type: 'expense', amount: 120, categoryId: catTravel, accountId: upiAccountId, date: now, note: 'Auto fare', createdAt: now, updatedAt: now),
      TransactionModel(id: 'seed-txn-6', type: 'expense', amount: 799, categoryId: catSoftwareTools, accountId: bankAccountId, date: now.subtract(const Duration(days: 3)), note: 'Figma subscription', createdAt: now, updatedAt: now),
      TransactionModel(id: 'seed-txn-7', type: 'expense', amount: 1000, categoryId: catLearning, accountId: bankAccountId, date: now.subtract(const Duration(days: 4)), note: 'Online course', createdAt: now, updatedAt: now),
    ];
  }
}
