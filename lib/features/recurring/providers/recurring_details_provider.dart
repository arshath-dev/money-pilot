import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/recurring_transaction_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';

class RecurringDetailsState {
  final RecurringTransactionModel recurring;
  final List<TransactionModel> transactions;
  final double totalAmount;

  RecurringDetailsState({
    required this.recurring,
    required this.transactions,
    required this.totalAmount,
  });
}

final recurringDetailsProvider = FutureProvider.autoDispose.family<RecurringDetailsState, String>((ref, id) async {
  final recurringRepo = ref.watch(recurringTransactionRepositoryProvider);
  final transactionRepo = ref.watch(transactionRepositoryProvider);

  final recurring = await recurringRepo.getRecurringTransactionById(id);
  if (recurring == null) {
    throw Exception('Recurring transaction not found');
  }

  final transactions = await transactionRepo.getTransactions(linkedRecurringId: id);
  
  double totalAmount = 0;
  for (var t in transactions) {
    totalAmount += t.amount;
  }

  return RecurringDetailsState(
    recurring: recurring,
    transactions: transactions,
    totalAmount: totalAmount,
  );
});
