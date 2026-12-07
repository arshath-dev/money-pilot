import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';
import '../../../data/models/life_area_model.dart';
import '../../life_areas/providers/life_areas_provider.dart';
import '../../life_areas/utils/life_area_lookup.dart';

class BudgetDetailsState {
  final BudgetModel budget;
  final List<TransactionModel> matchingTransactions;
  final double totalSpent;

  BudgetDetailsState({
    required this.budget,
    required this.matchingTransactions,
    required this.totalSpent,
  });
}

final budgetDetailsProvider = FutureProvider.autoDispose.family<BudgetDetailsState, String>((ref, id) async {
  final budgetRepo = ref.watch(budgetRepositoryProvider);
  final transactionRepo = ref.watch(transactionRepositoryProvider);

  final budget = await budgetRepo.getBudgetById(id);
  if (budget == null) {
    throw Exception('Budget not found');
  }

  // Calculate start and end date for the budget month
  final startDate = DateTime(budget.year, budget.month, 1);
  final endDate = DateTime(budget.year, budget.month + 1, 1).subtract(const Duration(microseconds: 1));

  // Fetch transactions for that month and category/lifeArea
  final transactions = await transactionRepo.getTransactions(
    startDate: startDate,
    endDate: endDate,
    categoryId: budget.categoryId,
  );

  final lifeAreas = budget.lifeArea == null
      ? const <LifeAreaModel>[]
      : await ref.watch(lifeAreasProvider.future).catchError((_) => <LifeAreaModel>[]);

  final matchingTransactions = transactions.where((t) {
    // Exclude transfers and unrelated money actions
    const allowedActions = [
      'normal_expense',
      'purchase',
      'bill_payment',
      'subscription_payment',
    ];
    
    // If budget type is trading_loss or trading_charges we could include them, 
    // but the model only has categoryId and lifeArea.
    // So we match by lifeArea if it's set.
    if (budget.lifeArea != null && !sameLifeArea(lifeAreas, t.lifeArea, budget.lifeArea)) {
      return false;
    }
    
    // For now we only count normal allowed expense actions towards generic/category/life area budgets.
    return allowedActions.contains(t.moneyAction);
  }).toList();

  final totalSpent = matchingTransactions.fold(0.0, (sum, t) => sum + t.amount);

  return BudgetDetailsState(
    budget: budget,
    matchingTransactions: matchingTransactions,
    totalSpent: totalSpent,
  );
});
