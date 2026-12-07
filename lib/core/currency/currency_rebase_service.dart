import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/app_database.dart';
import '../../data/repositories/providers.dart';

final currencyRebaseServiceProvider = Provider<CurrencyRebaseService>((ref) {
  return CurrencyRebaseService(ref.watch(databaseProvider));
});

/// Changes the app's currency. Every saved amount is multiplied by one
/// exchange rate, so balances, budgets, bills, goals and totals keep adding
/// up. Transactions keep the amount and currency they were entered in and
/// are shown in it; only their converted amount (used for totals) changes.
class CurrencyRebaseService {
  CurrencyRebaseService(this._db);

  final AppDatabase _db;

  static const _settingsId = 'default_settings';

  /// Every money column outside transactions, by table (SQL names).
  static const _moneyColumns = <String, List<String>>{
    'accounts': ['opening_balance', 'current_balance'],
    'budgets': ['limit_amount'],
    'pending_payments': ['amount', 'remaining_amount'],
    'goals': ['target_amount', 'saved_amount'],
    'goal_movements': ['amount'],
    'recurring_transactions': ['amount'],
    'bills': ['amount'],
    'subscriptions': ['amount'],
    'wishlist': ['estimated_cost', 'saved_amount'],
    'investments': ['amount_invested', 'current_value'],
    'investment_value_history': ['value'],
    'travels': ['budget_amount'],
    'travel_bookings': ['amount'],
    'projects': ['budget_amount'],
    'cash_audits': ['expected_cash', 'actual_cash', 'difference'],
  };

  /// Converts everything from [from] to [to] at [rate] (1 [from] = [rate]
  /// [to]) and saves [to] as the app's currency. All or nothing: on any
  /// error no amount changes.
  Future<void> rebase({required String from, required String to, required double rate}) async {
    from = from.toUpperCase();
    to = to.toUpperCase();
    if (from == to) return;
    if (!rate.isFinite || rate <= 0) {
      throw ArgumentError.value(rate, 'rate', 'must be a positive number');
    }

    final tables = {for (final t in _db.allTables) t.actualTableName: t};

    await _db.transaction(() async {
      for (final entry in _moneyColumns.entries) {
        final table = tables[entry.key];
        if (table == null) throw StateError('Missing table ${entry.key}');
        // NULL stays NULL (for example an unset remaining amount).
        final sets = entry.value.map((c) => '$c = $c * ?1').join(', ');
        await _db.customUpdate(
          'UPDATE ${entry.key} SET $sets',
          variables: [Variable.withReal(rate)],
          updates: {table},
          updateKind: UpdateKind.update,
        );
      }

      // Transactions entered in [to] go back to exactly what was typed,
      // with no drift from converting there and back. Their accounts move
      // by the same small difference, so balances still add up.
      final balanceFix = <String, double>{};
      void shift(String accountId, double by) => balanceFix[accountId] = (balanceFix[accountId] ?? 0) + by;
      final returning = await (_db.select(_db.transactions)
            ..where((t) => t.originalCurrency.upper().equals(to) & t.originalAmount.isNotNull() & t.deletedAt.isNull()))
          .get();
      for (final t in returning) {
        final diff = t.originalAmount! - t.amount * rate;
        if (diff.abs() < 1e-9) continue;
        switch (t.type) {
          case 'income':
            shift(t.accountId, diff);
          case 'expense':
            shift(t.accountId, -diff);
          case 'transfer':
            // Only a transfer to another account moved any money.
            if (t.toAccountId != null) {
              shift(t.accountId, -diff);
              shift(t.toAccountId!, diff);
            }
        }
      }

      // Remember what was entered the first time it is converted, then
      // convert the amount. SQLite reads the old row values on the
      // right-hand side of every assignment.
      await _db.customUpdate(
        'UPDATE transactions SET '
        'original_currency = COALESCE(original_currency, ?1), '
        'original_amount = COALESCE(original_amount, amount), '
        'exchange_rate = CASE WHEN UPPER(original_currency) = ?3 AND original_amount IS NOT NULL '
        'THEN 1.0 ELSE COALESCE(exchange_rate, 1.0) * ?2 END, '
        'amount = CASE WHEN UPPER(original_currency) = ?3 AND original_amount IS NOT NULL '
        'THEN original_amount ELSE amount * ?2 END',
        variables: [Variable.withString(from), Variable.withReal(rate), Variable.withString(to)],
        updates: {_db.transactions},
        updateKind: UpdateKind.update,
      );

      for (final fix in balanceFix.entries) {
        await _db.customUpdate(
          'UPDATE accounts SET current_balance = current_balance + ?1 WHERE id = ?2',
          variables: [Variable.withReal(fix.value), Variable.withString(fix.key)],
          updates: {_db.accounts},
          updateKind: UpdateKind.update,
        );
      }

      final changed = await (_db.update(_db.appSettingsTable)..where((s) => s.id.equals(_settingsId)))
          .write(AppSettingsTableCompanion(currencyCode: Value(to), updatedAt: Value(DateTime.now())));
      if (changed == 0) {
        await _db.into(_db.appSettingsTable).insert(
              AppSettingsTableCompanion(id: const Value(_settingsId), currencyCode: Value(to)),
            );
      }
    });
  }
}
