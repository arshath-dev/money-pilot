import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/category_model.dart';
import 'category_repository.dart';

class DriftCategoryRepository implements CategoryRepository {
  final AppDatabase _db;

  DriftCategoryRepository(this._db);

  @override
  Future<List<CategoryModel>> getCategories() async {
    final query = _db.select(_db.categories)
      ..where((tbl) => tbl.deletedAt.isNull());
    final categories = await query.get();
    return categories.map(_mapToModel).toList();
  }

  @override
  Future<CategoryModel?> getCategoryById(String id) async {
    final query = _db.select(_db.categories)..where((tbl) => tbl.id.equals(id));
    final category = await query.getSingleOrNull();
    if (category == null) return null;
    return _mapToModel(category);
  }

  @override
  Future<void> insertCategory(CategoryModel category) async {
    await _db.into(_db.categories).insertOnConflictUpdate(_mapToCompanion(category));
  }

  @override
  Future<void> updateCategory(CategoryModel category) async {
    await _db.update(_db.categories).replace(_mapToCompanion(category));
  }

  @override
  Future<void> deleteCategory(String id) async {
    await (_db.delete(_db.categories)..where((tbl) => tbl.id.equals(id))).go();
  }

  CategoryModel _mapToModel(Category c) {
    return CategoryModel(
      id: c.id,
      name: c.name,
      type: c.type,
      icon: c.icon,
      color: c.color,
      isDefault: c.isDefault,
      createdAt: c.createdAt,
      deletedAt: c.deletedAt,
    );
  }

  CategoriesCompanion _mapToCompanion(CategoryModel c) {
    return CategoriesCompanion(
      id: Value(c.id),
      name: Value(c.name),
      type: Value(c.type),
      icon: Value(c.icon),
      color: Value(c.color),
      isDefault: Value(c.isDefault),
      createdAt: Value(c.createdAt),
      deletedAt: Value(c.deletedAt),
    );
  }
}
