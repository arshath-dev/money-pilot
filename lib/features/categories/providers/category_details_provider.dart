import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';

class CategoryDetailsMetrics {
  final CategoryModel category;
  final List<TransactionModel> transactions;
  final double totalAmount; // Spent if expense, earned if income

  CategoryDetailsMetrics({
    required this.category,
    required this.transactions,
    required this.totalAmount,
  });
}

final categoryDetailsProvider = FutureProvider.family<CategoryDetailsMetrics?, String>((ref, categoryId) async {
  final categoryRepo = ref.watch(categoryRepositoryProvider);
  final txRepo = ref.watch(transactionRepositoryProvider);

  final category = await categoryRepo.getCategoryById(categoryId);
  if (category == null) return null;

  final allTransactions = await txRepo.getTransactions(categoryId: categoryId);
  
  double totalAmount = 0;
  for (final t in allTransactions) {
    totalAmount += t.amount;
  }

  return CategoryDetailsMetrics(
    category: category,
    transactions: allTransactions,
    totalAmount: totalAmount,
  );
});
