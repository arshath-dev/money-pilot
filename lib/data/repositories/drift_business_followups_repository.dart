import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../../features/business/followups/models/business_followup_model.dart';

class DriftBusinessFollowupsRepository {
  final AppDatabase _db;

  DriftBusinessFollowupsRepository(this._db);

  Stream<List<BusinessFollowupModel>> watchAllFollowups() {
    return (_db.select(_db.businessFollowups)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm(expression: t.dueDate, mode: OrderingMode.asc),
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .watch()
        .map((rows) => rows.map((r) => BusinessFollowupModel.fromData(r)).toList());
  }

  Stream<List<BusinessFollowupModel>> watchActiveFollowups() {
    return (_db.select(_db.businessFollowups)
          ..where((t) => t.deletedAt.isNull() & t.status.equals('pending'))
          ..orderBy([
            (t) => OrderingTerm(expression: t.dueDate, mode: OrderingMode.asc),
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .watch()
        .map((rows) => rows.map((r) => BusinessFollowupModel.fromData(r)).toList());
  }

  Stream<List<BusinessFollowupModel>> watchFollowupsByClient(String clientId) {
    return (_db.select(_db.businessFollowups)
          ..where((t) => t.deletedAt.isNull() & t.linkedClientId.equals(clientId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.dueDate, mode: OrderingMode.asc),
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .watch()
        .map((rows) => rows.map((r) => BusinessFollowupModel.fromData(r)).toList());
  }

  Stream<List<BusinessFollowupModel>> watchFollowupsByProject(String projectId) {
    return (_db.select(_db.businessFollowups)
          ..where((t) => t.deletedAt.isNull() & t.linkedProjectId.equals(projectId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.dueDate, mode: OrderingMode.asc),
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .watch()
        .map((rows) => rows.map((r) => BusinessFollowupModel.fromData(r)).toList());
  }

  Stream<List<BusinessFollowupModel>> watchTodayFollowups() {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59, 999);

    return (_db.select(_db.businessFollowups)
          ..where((t) => t.deletedAt.isNull() & 
                         t.status.equals('pending') & 
                         t.dueDate.isBetweenValues(startOfDay, endOfDay))
          ..orderBy([
            (t) => OrderingTerm(expression: t.priority, mode: OrderingMode.asc), // Can sort by priority if mapped
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .watch()
        .map((rows) => rows.map((r) => BusinessFollowupModel.fromData(r)).toList());
  }

  Stream<List<BusinessFollowupModel>> watchOverdueFollowups() {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);

    return (_db.select(_db.businessFollowups)
          ..where((t) => t.deletedAt.isNull() & 
                         t.status.equals('pending') & 
                         t.dueDate.isSmallerThanValue(startOfDay))
          ..orderBy([
            (t) => OrderingTerm(expression: t.dueDate, mode: OrderingMode.asc),
          ]))
        .watch()
        .map((rows) => rows.map((r) => BusinessFollowupModel.fromData(r)).toList());
  }

  Future<BusinessFollowupModel?> getFollowupById(String id) async {
    final query = _db.select(_db.businessFollowups)..where((t) => t.id.equals(id));
    final result = await query.getSingleOrNull();
    if (result != null) {
      return BusinessFollowupModel.fromData(result);
    }
    return null;
  }

  Future<void> createFollowup(BusinessFollowupModel followup) async {
    await _db.into(_db.businessFollowups).insert(followup.toCompanion());
  }

  Future<void> updateFollowup(BusinessFollowupModel followup) async {
    await _db.update(_db.businessFollowups).replace(followup.toCompanion());
  }

  Future<void> markCompleted(String id) async {
    final query = _db.update(_db.businessFollowups)..where((t) => t.id.equals(id));
    await query.write(BusinessFollowupsCompanion(
      status: const Value('completed'),
      completedAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> markCancelled(String id) async {
    final query = _db.update(_db.businessFollowups)..where((t) => t.id.equals(id));
    await query.write(BusinessFollowupsCompanion(
      status: const Value('cancelled'),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> softDeleteFollowup(String id) async {
    final query = _db.update(_db.businessFollowups)..where((t) => t.id.equals(id));
    await query.write(BusinessFollowupsCompanion(
      deletedAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
    ));
  }
}
