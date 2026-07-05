import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/goal_model.dart';
import '../../../data/repositories/providers.dart';

final goalsProvider = FutureProvider<List<GoalModel>>((ref) async {
  final repo = ref.watch(goalRepositoryProvider);
  return await repo.getGoals();
});
