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
    final query = _db.select(_db.goals)..where((tbl) => tbl.id.equals(id));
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
    await (_db.delete(_db.goals)..where((tbl) => tbl.id.equals(id))).go();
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

  GoalsCompanion _mapToCompanion(GoalModel g) {
    return GoalsCompanion(
      id: Value(g.id),
      name: Value(g.name),
      targetAmount: Value(g.targetAmount),
      savedAmount: Value(g.currentAmount),
      deadline: Value(g.targetDate),
      status: Value(g.status),
      createdAt: Value(g.createdAt),
      updatedAt: Value(g.updatedAt ?? DateTime.now()),
      deletedAt: Value(g.deletedAt),
      remoteId: const Value.absent(), // Or map if added to model
      deviceId: const Value.absent(),
    );
  }
}
