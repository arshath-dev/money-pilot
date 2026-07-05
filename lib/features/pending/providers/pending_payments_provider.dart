import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../../data/repositories/providers.dart';

final pendingPaymentsProvider = FutureProvider<List<PendingPaymentModel>>((ref) async {
  final repo = ref.watch(pendingPaymentRepositoryProvider);
  return repo.getPendingPayments();
});
