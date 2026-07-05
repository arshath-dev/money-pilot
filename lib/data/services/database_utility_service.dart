import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../repositories/providers.dart';

final databaseUtilityServiceProvider = Provider<DatabaseUtilityService>((ref) {
  return DatabaseUtilityService(ref.watch(databaseProvider));
});

/// A utility service for safe, atomic database maintenance tasks.
class DatabaseUtilityService {
  final AppDatabase _db;

  DatabaseUtilityService(this._db);

  /// Resets all accounts to their opening balance and replays every transaction
  /// and goal movement to guarantee perfect balance integrity.
  Future<void> recalculateAllAccountBalances() async {
    await _db.transaction(() async {
      // 1. Fetch all accounts and reset currentBalance to openingBalance
      final accounts = await _db.select(_db.accounts).get();
      final Map<String, double> balances = {};
      
      for (final acc in accounts) {
        balances[acc.id] = acc.openingBalance;
      }

      // 2. Fetch all transactions ordered by date ASC
      final txns = await (_db.select(_db.transactions)
            ..orderBy([(t) => OrderingTerm(expression: t.date, mode: OrderingMode.asc)]))
          .get();

      // 3. Replay transactions
      for (final t in txns) {
        if (t.type == 'income') {
          if (balances.containsKey(t.accountId)) {
            balances[t.accountId] = (balances[t.accountId] ?? 0) + t.amount;
          }
        } else if (t.type == 'expense') {
          if (balances.containsKey(t.accountId)) {
            balances[t.accountId] = (balances[t.accountId] ?? 0) - t.amount;
          }
        } else if (t.type == 'transfer') {
          if (balances.containsKey(t.accountId)) {
            balances[t.accountId] = (balances[t.accountId] ?? 0) - t.amount;
          }
          if (t.toAccountId != null && balances.containsKey(t.toAccountId)) {
            balances[t.toAccountId!] = (balances[t.toAccountId!] ?? 0) + t.amount;
          }
        }
      }

      // 4. Fetch all goal movements ordered by date ASC
      final movements = await (_db.select(_db.goalMovements)
            ..orderBy([(g) => OrderingTerm(expression: g.date, mode: OrderingMode.asc)]))
          .get();

      // 5. Replay goal movements (contributions decrease account, withdrawals increase account)
      for (final m in movements) {
        if (balances.containsKey(m.accountId)) {
          if (m.type == 'contribution') {
            balances[m.accountId] = (balances[m.accountId] ?? 0) - m.amount;
          } else if (m.type == 'withdrawal') {
            balances[m.accountId] = (balances[m.accountId] ?? 0) + m.amount;
          }
        }
      }

      // 6. Save updated balances back to the database
      for (final acc in accounts) {
        final newBalance = balances[acc.id] ?? acc.openingBalance;
        if (acc.currentBalance != newBalance) {
          await _db.update(_db.accounts).replace(
                acc.copyWith(currentBalance: newBalance),
              );
        }
      }
    });
  }
}
