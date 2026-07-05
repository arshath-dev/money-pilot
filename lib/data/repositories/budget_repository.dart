import '../models/budget_model.dart';

abstract class BudgetRepository {
  Future<List<BudgetModel>> getBudgets({int? month, int? year});
  Future<BudgetModel?> getBudgetById(String id);
  Future<void> insertBudget(BudgetModel budget);
  Future<void> updateBudget(BudgetModel budget);
  Future<void> deleteBudget(String id);
}
