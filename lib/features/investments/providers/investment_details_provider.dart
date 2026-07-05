import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/investment_model.dart';
import '../../../data/models/investment_value_history_model.dart';
import '../../../data/repositories/providers.dart';

class InvestmentDetails {
  final InvestmentModel investment;
  final List<InvestmentValueHistoryModel> history;
  
  InvestmentDetails({required this.investment, required this.history});
}

final investmentDetailsProvider = FutureProvider.family<InvestmentDetails?, String>((ref, id) async {
  final invRepo = ref.watch(investmentRepositoryProvider);
  final histRepo = ref.watch(investmentValueHistoryRepositoryProvider);
  
  final inv = await invRepo.getInvestmentById(id);
  if (inv == null) return null;
  
  final history = await histRepo.getHistoryForInvestment(id);
  
  return InvestmentDetails(investment: inv, history: history);
});
