import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/bill_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';

class BillDetailsState {
  final BillModel bill;
  final List<TransactionModel> transactions;
  final double totalPaid;

  BillDetailsState({
    required this.bill,
    required this.transactions,
    required this.totalPaid,
  });
}

final billDetailsProvider = FutureProvider.autoDispose.family<BillDetailsState, String>((ref, billId) async {
  final billRepo = ref.watch(billRepositoryProvider);
  final transactionRepo = ref.watch(transactionRepositoryProvider);

  final bill = await billRepo.getBillById(billId);
  if (bill == null) {
    throw Exception('Bill not found');
  }

  final transactions = await transactionRepo.getTransactions(linkedBillId: billId);
  
  double totalPaid = 0;
  for (var t in transactions) {
    totalPaid += t.amount;
  }

  return BillDetailsState(
    bill: bill,
    transactions: transactions,
    totalPaid: totalPaid,
  );
});
