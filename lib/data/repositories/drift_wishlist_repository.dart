import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/wishlist_model.dart';
import 'wishlist_repository.dart';

class DriftWishlistRepository implements WishlistRepository {
  final AppDatabase _db;

  DriftWishlistRepository(this._db);

  @override
  Future<List<WishlistModel>> getWishlists() async {
    final query = _db.select(_db.wishlist)..where((tbl) => tbl.deletedAt.isNull());
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<WishlistModel?> getWishlistById(String id) async {
    final query = _db.select(_db.wishlist)..where((tbl) => tbl.id.equals(id) & tbl.deletedAt.isNull());
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> insertWishlist(WishlistModel item) async {
    await _db.into(_db.wishlist).insert(_mapToCompanion(item));
  }

  @override
  Future<void> updateWishlist(WishlistModel item) async {
    await _db.update(_db.wishlist).replace(_mapToCompanion(item));
  }

  @override
  Future<void> deleteWishlist(String id) async {
    await (_db.update(_db.wishlist)..where((tbl) => tbl.id.equals(id)))
        .write(WishlistCompanion(deletedAt: Value(DateTime.now())));
  }

  WishlistModel _mapToModel(WishlistData data) {
    String status = data.status;
    if (status == 'planning') status = 'planned';
    if (status == 'purchased') status = 'bought';

    return WishlistModel(
      id: data.id,
      itemName: data.itemName,
      estimatedCost: data.estimatedCost,
      savedAmount: data.savedAmount,
      targetDate: data.targetDate,
      status: status,
      priority: data.priority,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
      categoryId: data.categoryId,
      lifeArea: data.lifeArea,
      needWantType: data.needWantType,
      shop: data.shop,
      link: data.link,
      note: data.note,
      linkedTransactionId: data.linkedTransactionId,
    );
  }

  WishlistCompanion _mapToCompanion(WishlistModel model) {
    return WishlistCompanion(
      id: Value(model.id),
      itemName: Value(model.itemName),
      estimatedCost: Value(model.estimatedCost),
      savedAmount: Value(model.savedAmount),
      targetDate: Value(model.targetDate),
      status: Value(model.status),
      priority: Value(model.priority),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt ?? DateTime.now()),
      deletedAt: Value(model.deletedAt),
      categoryId: Value(model.categoryId),
      lifeArea: Value(model.lifeArea),
      needWantType: Value(model.needWantType),
      shop: Value(model.shop),
      link: Value(model.link),
      note: Value(model.note),
      linkedTransactionId: Value(model.linkedTransactionId),
      remoteId: const Value.absent(),
      deviceId: const Value.absent(),
    );
  }
}
