import '../local/app_database.dart';

/// What every account's balance should be: its opening balance plus each
/// saved transaction, moved exactly the way the transaction repository
/// moves balances when one is added, edited or deleted.
///
/// - Income adds to its account; an expense takes from it.
/// - A transfer moves money only when it goes to another account. Goal
///   and investment moves have no destination: the money stays in the
///   account (net worth is the sum of account balances).
/// - Deleted transactions count for nothing; deleting one already
///   reversed its effect.
Map<String, double> expectedAccountBalances(Iterable<Account> accounts, Iterable<Transaction> transactions) {
  final balances = {for (final a in accounts) a.id: a.openingBalance};
  void move(String? accountId, double by) {
    if (accountId != null && balances.containsKey(accountId)) {
      balances[accountId] = balances[accountId]! + by;
    }
  }

  for (final t in transactions) {
    if (t.deletedAt != null) continue;
    switch (t.type) {
      case 'income':
        move(t.accountId, t.amount);
      case 'expense':
        move(t.accountId, -t.amount);
      case 'transfer':
        if (t.toAccountId != null) {
          move(t.accountId, -t.amount);
          move(t.toAccountId, t.amount);
        }
    }
  }
  return balances;
}
