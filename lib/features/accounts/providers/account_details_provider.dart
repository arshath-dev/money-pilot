import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/account_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';

class AccountDetailsMetrics {
  final AccountModel account;
  final List<TransactionModel> transactions;
  final double totalIncome;
  final double totalExpense;
  final double transfersIn;
  final double transfersOut;

  AccountDetailsMetrics({
    required this.account,
    required this.transactions,
    required this.totalIncome,
    required this.totalExpense,
    required this.transfersIn,
    required this.transfersOut,
  });
}

final accountDetailsProvider = FutureProvider.family<AccountDetailsMetrics?, String>((ref, accountId) async {
  final accountRepo = ref.watch(accountRepositoryProvider);
  final txRepo = ref.watch(transactionRepositoryProvider);

  final account = await accountRepo.getAccountById(accountId);
  if (account == null) return null;

  final allTransactions = await txRepo.getTransactions(accountId: accountId);
  
  double totalIncome = 0;
  double totalExpense = 0;
  double transfersIn = 0;
  double transfersOut = 0;

  for (final t in allTransactions) {
    if (t.type == 'income') {
      if (t.accountId == accountId) totalIncome += t.amount;
    } else if (t.type == 'expense') {
      if (t.accountId == accountId) totalExpense += t.amount;
    } else if (t.type == 'transfer') {
      if (t.toAccountId == accountId) {
        transfersIn += t.amount;
      } else if (t.accountId == accountId && t.toAccountId != null) {
        transfersOut += t.amount;
      } else if (t.accountId == accountId) {
        // Transfer without a destination (e.g. goal contribution / investment deposit)
        // Treated as transfers out for this account
        if (t.moneyAction == 'investment_deposit' || t.moneyAction == 'goal_contribution') {
          transfersOut += t.amount;
        } else if (t.moneyAction == 'investment_withdrawal' || t.moneyAction == 'goal_withdrawal') {
          transfersIn += t.amount;
        }
      }
    }
  }

  return AccountDetailsMetrics(
    account: account,
    transactions: allTransactions,
    totalIncome: totalIncome,
    totalExpense: totalExpense,
    transfersIn: transfersIn,
    transfersOut: transfersOut,
  );
});
