import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/investment_model.dart';
import '../../../data/repositories/providers.dart';

final investmentsProvider = FutureProvider<List<InvestmentModel>>((ref) async {
  final repo = ref.watch(investmentRepositoryProvider);
  return await repo.getInvestments();
});
