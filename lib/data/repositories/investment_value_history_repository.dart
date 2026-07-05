import '../models/investment_value_history_model.dart';

abstract class InvestmentValueHistoryRepository {
  Future<List<InvestmentValueHistoryModel>> getHistoryForInvestment(String investmentId);
  Future<void> insertHistory(InvestmentValueHistoryModel history);
  Future<void> deleteHistory(String id);
}
