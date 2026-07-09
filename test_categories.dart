import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_manager/data/local/app_database.dart';
import 'package:finance_manager/data/repositories/drift_category_repository.dart';
import 'package:finance_manager/data/models/category_model.dart';
import 'package:uuid/uuid.dart';

Future<void> main() async {
  final db = AppDatabase();
  final repo = DriftCategoryRepository(db);

  final initialCats = await repo.getCategories();
  print('Initial categories count: ${initialCats.length}');

  for (int i = 0; i < 50; i++) {
    final newCategory = CategoryModel(
      id: const Uuid().v4(),
      name: 'Test Category $i',
      type: i % 2 == 0 ? 'expense' : 'income',
      icon: 'category',
      color: 0xFF00FF00,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await repo.insertCategory(newCategory);
  }

  final finalCats = await repo.getCategories();
  print('Final categories count: ${finalCats.length}');
}
