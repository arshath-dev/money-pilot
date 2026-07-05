import '../models/travel_booking_model.dart';
import '../models/transaction_model.dart';

abstract class TravelBookingRepository {
  Future<List<TravelBookingModel>> getBookingsByTravelId(String travelId);
  Future<TravelBookingModel?> getBookingById(String id);
  Future<void> addBooking(TravelBookingModel booking);
  Future<void> updateBooking(TravelBookingModel booking);
  Future<void> markBookingPaid(TravelBookingModel booking, TransactionModel transaction);
  Future<void> archiveBooking(String id);
}
