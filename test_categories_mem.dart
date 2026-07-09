import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:uuid/uuid.dart';
import 'package:finance_manager/data/local/app_database.dart';
import 'package:finance_manager/data/models/category_model.dart';
import 'package:finance_manager/data/repositories/drift_category_repository.dart';
import 'dart:io';

void main() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final repo = DriftCategoryRepository(db);

  for (int i = 0; i < 50; i++) {
    final newCategory = CategoryModel(
      id: const Uuid().v4(),
      name: 'Test Category $i',
      type: i % 2 == 0 ? 'expense' : 'income',
      icon: 'category',
      color: 0xFF00FF00,
      createdAt: DateTime.now(),
    );
    await repo.insertCategory(newCategory);
  }

  final finalCats = await repo.getCategories();
  print('Final categories count: ${finalCats.length}');
  exit(0);
}
