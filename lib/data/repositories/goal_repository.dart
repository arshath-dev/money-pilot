import '../models/goal_model.dart';

abstract class GoalRepository {
  Future<List<GoalModel>> getGoals();
  Future<GoalModel?> getGoalById(String id);
  Future<void> insertGoal(GoalModel goal);
  Future<void> updateGoal(GoalModel goal);
  Future<void> deleteGoal(String id);
}
