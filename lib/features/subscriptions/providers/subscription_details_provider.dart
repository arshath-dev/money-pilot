import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/subscription_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';

class SubscriptionDetailsState {
  final SubscriptionModel subscription;
  final List<TransactionModel> transactions;
  final double lifetimeSpend;

  SubscriptionDetailsState({
    required this.subscription,
    required this.transactions,
    required this.lifetimeSpend,
  });
}

final subscriptionDetailsProvider = FutureProvider.autoDispose.family<SubscriptionDetailsState, String>((ref, subId) async {
  final subRepo = ref.watch(subscriptionRepositoryProvider);
  final transactionRepo = ref.watch(transactionRepositoryProvider);

  final sub = await subRepo.getSubscriptionById(subId);
  if (sub == null) {
    throw Exception('Subscription not found');
  }

  final transactions = await transactionRepo.getTransactions(linkedSubscriptionId: subId);
  
  double lifetimeSpend = 0;
  for (var t in transactions) {
    lifetimeSpend += t.amount;
  }

  return SubscriptionDetailsState(
    subscription: sub,
    transactions: transactions,
    lifetimeSpend: lifetimeSpend,
  );
});
