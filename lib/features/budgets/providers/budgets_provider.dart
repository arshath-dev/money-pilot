import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/repositories/providers.dart';

final budgetsProvider = FutureProvider<List<BudgetModel>>((ref) async {
  final repo = ref.watch(budgetRepositoryProvider);
  return await repo.getBudgets();
});
