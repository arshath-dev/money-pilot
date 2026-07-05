import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../local/app_database.dart';
import '../models/life_area_model.dart';
import 'life_area_repository.dart';

class DriftLifeAreaRepository implements LifeAreaRepository {
  final AppDatabase _db;

  DriftLifeAreaRepository(this._db);

  @override
  Future<List<LifeAreaModel>> getAllLifeAreas({bool includeDeleted = false}) async {
    final query = _db.select(_db.lifeAreas);
    if (!includeDeleted) {
      query.where((tbl) => tbl.deletedAt.isNull());
    }
    query.orderBy([(t) => OrderingTerm(expression: t.name, mode: OrderingMode.asc)]);
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<LifeAreaModel?> getLifeAreaById(String id) async {
    final query = _db.select(_db.lifeAreas)..where((tbl) => tbl.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> insertLifeArea(LifeAreaModel lifeArea) async {
    await _db.into(_db.lifeAreas).insert(_mapToCompanion(lifeArea));
  }

  @override
  Future<void> updateLifeArea(LifeAreaModel lifeArea) async {
    await _db.update(_db.lifeAreas).replace(_mapToCompanion(lifeArea));
  }

  @override
  Future<void> deleteLifeArea(String id) async {
    // Soft delete
    await (_db.update(_db.lifeAreas)..where((tbl) => tbl.id.equals(id)))
        .write(LifeAreasCompanion(deletedAt: Value(DateTime.now())));
  }

  @override
  Future<void> seedDefaultLifeAreas() async {
    final count = await _db.select(_db.lifeAreas).get().then((value) => value.length);
    if (count == 0) {
      final defaultAreas = [
        {'name': 'Personal', 'icon': 'person_regular', 'color': '#FF4B4B'},
        {'name': 'Business', 'icon': 'briefcase_regular', 'color': '#4B4BFF'},
        {'name': 'Trading', 'icon': 'data_line_regular', 'color': '#00C853'},
        {'name': 'Investment', 'icon': 'money_calculator_regular', 'color': '#6200EA'},
        {'name': 'Family', 'icon': 'people_regular', 'color': '#FF9100'},
        {'name': 'Friends', 'icon': 'drink_margarita_regular', 'color': '#F50057'},
        {'name': 'Learning', 'icon': 'book_regular', 'color': '#00B0FF'},
        {'name': 'Health', 'icon': 'heart_pulse_regular', 'color': '#D50000'},
        {'name': 'Outing', 'icon': 'vehicle_car_regular', 'color': '#FFAB00'},
        {'name': 'Bills', 'icon': 'receipt_regular', 'color': '#607D8B'},
        {'name': 'Subscriptions', 'icon': 'calendar_month_regular', 'color': '#E91E63'},
      ];

      final now = DateTime.now();
      for (var area in defaultAreas) {
        await insertLifeArea(LifeAreaModel(
          id: const Uuid().v4(),
          name: area['name']!,
          icon: area['icon']!,
          color: area['color']!,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ));
      }
    }
  }

  LifeAreaModel _mapToModel(LifeArea t) {
    return LifeAreaModel(
      id: t.id,
      name: t.name,
      icon: t.icon,
      color: t.color,
      isActive: t.isActive,
      createdAt: t.createdAt,
      updatedAt: t.updatedAt,
      deletedAt: t.deletedAt,
    );
  }

  LifeAreasCompanion _mapToCompanion(LifeAreaModel t) {
    return LifeAreasCompanion(
      id: Value(t.id),
      name: Value(t.name),
      icon: Value(t.icon),
      color: Value(t.color),
      isActive: Value(t.isActive),
      createdAt: Value(t.createdAt),
      updatedAt: Value(t.updatedAt),
      deletedAt: Value(t.deletedAt),
    );
  }
}
