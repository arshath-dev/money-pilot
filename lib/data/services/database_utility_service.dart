import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../local/app_database.dart';
import '../repositories/providers.dart';
import 'account_balance_rules.dart';

final databaseUtilityServiceProvider = Provider<DatabaseUtilityService>((ref) {
  return DatabaseUtilityService(ref.watch(databaseProvider));
});

/// A utility service for safe, atomic database maintenance tasks.
class DatabaseUtilityService {
  final AppDatabase _db;

  DatabaseUtilityService(this._db);

  /// Sets every account's balance to its opening balance plus its saved
  /// transactions (see [expectedAccountBalances]).
  ///
  /// Goal movements are not replayed: goal contributions and withdrawals
  /// are saved as transactions, so replaying the old goal movement rows
  /// counted that money twice.
  Future<void> recalculateAllAccountBalances() async {
    await _db.transaction(() async {
      final accounts = await _db.select(_db.accounts).get();
      final transactions = await _db.select(_db.transactions).get();
      final balances = expectedAccountBalances(accounts, transactions);
      for (final acc in accounts) {
        final newBalance = balances[acc.id] ?? acc.openingBalance;
        if (acc.currentBalance != newBalance) {
          await _db.update(_db.accounts).replace(acc.copyWith(currentBalance: newBalance));
        }
      }
    });
  }
}
