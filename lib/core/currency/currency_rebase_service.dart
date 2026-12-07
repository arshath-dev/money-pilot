import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/app_database.dart';
import '../../data/repositories/providers.dart';

final currencyRebaseServiceProvider = Provider<CurrencyRebaseService>((ref) {
  return CurrencyRebaseService(ref.watch(databaseProvider));
});

/// Changes the app's currency. Every saved amount is multiplied by one
/// exchange rate, so balances, budgets, bills, goals and totals keep adding
/// up. Transactions also keep the amount and currency they were entered in,
/// to show next to the converted amount.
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

      // Transactions: remember what was entered the first time it is
      // converted, then convert the amount. SQLite reads the old row values
      // on the right-hand side of every assignment.
      await _db.customUpdate(
        'UPDATE transactions SET '
        'original_currency = COALESCE(original_currency, ?1), '
        'original_amount = COALESCE(original_amount, amount), '
        'exchange_rate = COALESCE(exchange_rate, 1.0) * ?2, '
        'amount = amount * ?2',
        variables: [Variable.withString(from), Variable.withReal(rate)],
        updates: {_db.transactions},
        updateKind: UpdateKind.update,
      );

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
