import '../models/investment_model.dart';

abstract class InvestmentRepository {
  Future<List<InvestmentModel>> getInvestments();
  Future<InvestmentModel?> getInvestmentById(String id);
  Future<void> insertInvestment(InvestmentModel item);
  Future<void> updateInvestment(InvestmentModel item);
  Future<void> deleteInvestment(String id);
}
