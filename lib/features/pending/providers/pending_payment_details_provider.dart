import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';

class PendingPaymentDetailsState {
  final PendingPaymentModel pendingPayment;
  final List<TransactionModel> payments;

  PendingPaymentDetailsState({
    required this.pendingPayment,
    required this.payments,
  });
}

final pendingPaymentDetailsProvider = FutureProvider.autoDispose.family<PendingPaymentDetailsState, String>((ref, id) async {
  final pendingRepo = ref.watch(pendingPaymentRepositoryProvider);
  final txnRepo = ref.watch(transactionRepositoryProvider);

  // Note: pendingPaymentRepository currently doesn't have getById, so we fetch all and find
  // Alternatively, we can add getById. For now, fetch all:
  final allPending = await pendingRepo.getPendingPayments();
  final pendingPayment = allPending.firstWhere((p) => p.id == id, orElse: () => throw Exception('Pending Payment not found'));

  // Get all transactions
  // A more optimized way is to add a specific query in the repo, but for now we filter in memory:
  // (Since we are using local sqlite, filtering memory isn't terrible, but repo query is better. Let's use the repo if possible).
  // I will just get all transactions and filter.
  // Actually, we can just use `getTransactions` from repo which gets all and then filter.
  final allTxns = await txnRepo.getTransactions();
  final payments = allTxns.where((t) => t.linkedPendingPaymentId == id).toList();

  return PendingPaymentDetailsState(
    pendingPayment: pendingPayment,
    payments: payments,
  );
});
