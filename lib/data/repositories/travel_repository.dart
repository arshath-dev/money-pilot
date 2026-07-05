import '../models/travel_model.dart';

abstract class TravelRepository {
  Future<List<TravelModel>> getTravels();
  Future<TravelModel?> getTravelById(String id);
  Future<void> addTravel(TravelModel travel);
  Future<void> updateTravel(TravelModel travel);
  Future<void> archiveTravel(String id);
  Future<void> deleteTravelIfSafe(String id);
}
