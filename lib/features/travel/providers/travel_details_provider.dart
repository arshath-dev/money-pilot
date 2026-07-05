import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/travel_model.dart';
import '../../../data/models/travel_booking_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../../data/repositories/providers.dart';

class TravelDetailsState {
  final TravelModel travel;
  final List<TravelBookingModel> bookings;
  final List<TransactionModel> transactions; // travel expenses + paid bookings
  final List<PendingPaymentModel> pendingPayments;

  TravelDetailsState({
    required this.travel,
    required this.bookings,
    required this.transactions,
    required this.pendingPayments,
  });
}

final travelDetailsProvider = FutureProvider.autoDispose.family<TravelDetailsState, String>((ref, travelId) async {
  final travelRepo = ref.watch(travelRepositoryProvider);
  final bookingRepo = ref.watch(travelBookingRepositoryProvider);
  final txnRepo = ref.watch(transactionRepositoryProvider);
  final pendingRepo = ref.watch(pendingPaymentRepositoryProvider);

  final travel = await travelRepo.getTravelById(travelId);
  if (travel == null) throw Exception('Travel not found');

  final bookings = await bookingRepo.getBookingsByTravelId(travelId);
  final txns = await txnRepo.getTransactions(linkedTravelId: travelId);
  
  // pendingRepo doesn't have a direct getByTravelId, we can filter in memory or fetch all and filter
  final allPending = await pendingRepo.getPendingPayments();
  final pending = allPending.where((p) => p.linkedTravelId == travelId).toList();

  return TravelDetailsState(
    travel: travel,
    bookings: bookings,
    transactions: txns,
    pendingPayments: pending,
  );
});
