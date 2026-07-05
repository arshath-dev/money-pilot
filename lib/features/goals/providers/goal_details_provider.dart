import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/goal_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';

class GoalDetailsState {
  final GoalModel goal;
  final List<TransactionModel> transactions; // Transactions contributing to this goal (e.g. transfers to goal account)

  GoalDetailsState({
    required this.goal,
    required this.transactions,
  });
}

final goalDetailsProvider = FutureProvider.family<GoalDetailsState, String>((ref, goalId) async {
  final goalRepo = ref.watch(goalRepositoryProvider);
  

  final goal = await goalRepo.getGoalById(goalId);
  if (goal == null) throw Exception('Goal not found');

  final transactions = <TransactionModel>[]; // To be implemented in backend

  return GoalDetailsState(
    goal: goal,
    transactions: transactions,
  );
});
