import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/travel_model.dart';
import 'travel_repository.dart';

class DriftTravelRepository implements TravelRepository {
  final AppDatabase _db;

  DriftTravelRepository(this._db);

  @override
  Future<List<TravelModel>> getTravels() async {
    final query = _db.select(_db.travels)..where((t) => t.deletedAt.isNull());
    query.orderBy([(t) => OrderingTerm(expression: t.startDate, mode: OrderingMode.desc)]);
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<TravelModel?> getTravelById(String id) async {
    final query = _db.select(_db.travels)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> addTravel(TravelModel travel) async {
    await _db.into(_db.travels).insert(_mapToCompanion(travel));
  }

  @override
  Future<void> updateTravel(TravelModel travel) async {
    await _db.update(_db.travels).replace(_mapToCompanion(travel));
  }

  @override
  Future<void> archiveTravel(String id) async {
    final query = _db.update(_db.travels)..where((t) => t.id.equals(id));
    await query.write(TravelsCompanion(
      status: const Value('archived'),
      // Also softly delete so it doesn't show in active lists unless requested
      deletedAt: Value(DateTime.now()),
    ));
  }

  @override
  Future<void> deleteTravelIfSafe(String id) async {
    // Check for linked transactions
    final txns = await (_db.select(_db.transactions)..where((t) => t.linkedTravelId.equals(id))).get();
    if (txns.isNotEmpty) {
      await archiveTravel(id);
      return;
    }

    // Check for linked bookings
    final bookings = await (_db.select(_db.travelBookings)..where((t) => t.travelId.equals(id))).get();
    if (bookings.isNotEmpty) {
      await archiveTravel(id);
      return;
    }

    // Check for pending splits
    final pending = await (_db.select(_db.pendingPayments)..where((t) => t.linkedTravelId.equals(id))).get();
    if (pending.isNotEmpty) {
      await archiveTravel(id);
      return;
    }

    // Safe to hard delete
    await (_db.delete(_db.travels)..where((t) => t.id.equals(id))).go();
  }

  TravelModel _mapToModel(Travel t) {
    return TravelModel(
      id: t.id,
      title: t.title,
      destination: t.destination,
      tripType: t.tripType,
      startDate: t.startDate,
      endDate: t.endDate,
      budgetAmount: t.budgetAmount,
      peopleCount: t.peopleCount,
      status: t.status,
      note: t.note,
      createdAt: t.createdAt,
      updatedAt: t.updatedAt,
      deletedAt: t.deletedAt,
    );
  }

  TravelsCompanion _mapToCompanion(TravelModel t) {
    return TravelsCompanion(
      id: Value(t.id),
      title: Value(t.title),
      destination: Value(t.destination),
      tripType: Value(t.tripType),
      startDate: Value(t.startDate),
      endDate: Value(t.endDate),
      budgetAmount: Value(t.budgetAmount),
      peopleCount: Value(t.peopleCount),
      status: Value(t.status),
      note: Value(t.note),
      createdAt: Value(t.createdAt),
      updatedAt: Value(t.updatedAt),
      deletedAt: Value(t.deletedAt),
    );
  }
}
