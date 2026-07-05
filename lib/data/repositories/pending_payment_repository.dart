import '../models/pending_payment_model.dart';

abstract class PendingPaymentRepository {
  Future<List<PendingPaymentModel>> getPendingPayments();
  Future<PendingPaymentModel?> getPendingPaymentById(String id);
  Future<void> insertPendingPayment(PendingPaymentModel item);
  Future<void> updatePendingPayment(PendingPaymentModel item);
  Future<void> deletePendingPayment(String id);
}
