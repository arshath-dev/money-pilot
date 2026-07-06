import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/goal_model.dart';
import 'goal_repository.dart';

class DriftGoalRepository implements GoalRepository {
  final AppDatabase _db;

  DriftGoalRepository(this._db);

  @override
  Future<List<GoalModel>> getGoals() async {
    final query = _db.select(_db.goals)..where((tbl) => tbl.deletedAt.isNull());
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<GoalModel?> getGoalById(String id) async {
    final query = _db.select(_db.goals)..where((tbl) => tbl.id.equals(id) & tbl.deletedAt.isNull());
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> insertGoal(GoalModel goal) async {
    await _db.into(_db.goals).insert(_mapToCompanion(goal));
  }

  @override
  Future<void> updateGoal(GoalModel goal) async {
    await _db.update(_db.goals).replace(_mapToCompanion(goal));
  }

  @override
  Future<void> deleteGoal(String id) async {
    await (_db.update(_db.goals)..where((tbl) => tbl.id.equals(id)))
        .write(GoalsCompanion(deletedAt: Value(DateTime.now())));
  }

  GoalModel _mapToModel(Goal g) {
    return GoalModel(
      id: g.id,
      name: g.name,
      targetAmount: g.targetAmount,
      currentAmount: g.savedAmount, // mapping savedAmount to currentAmount
      targetDate: g.deadline,      // mapping deadline to targetDate
      status: g.status,
      createdAt: g.createdAt,
      updatedAt: g.updatedAt,
      deletedAt: g.deletedAt,
    );
  }

  GoalsCompanion _mapToCompanion(GoalModel model) {
    return GoalsCompanion(
      id: Value(model.id),
      name: Value(model.name),
      targetAmount: Value(model.targetAmount),
      savedAmount: Value(model.currentAmount),
      deadline: Value(model.targetDate),
      status: Value(model.status),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt ?? DateTime.now()),
      deletedAt: Value(model.deletedAt),
      remoteId: const Value.absent(), // Or map if added to model
      deviceId: const Value.absent(),
    );
  }
}
