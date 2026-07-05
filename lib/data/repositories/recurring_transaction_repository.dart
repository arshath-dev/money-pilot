import '../models/recurring_transaction_model.dart';

abstract class RecurringTransactionRepository {
  Future<List<RecurringTransactionModel>> getRecurringTransactions({String? status});
  Future<RecurringTransactionModel?> getRecurringTransactionById(String id);
  Future<void> insertRecurringTransaction(RecurringTransactionModel recurring);
  Future<void> updateRecurringTransaction(RecurringTransactionModel recurring);
  Future<void> deleteRecurringTransaction(String id);
}
