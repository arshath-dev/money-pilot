import '../models/wishlist_model.dart';

abstract class WishlistRepository {
  Future<List<WishlistModel>> getWishlists();
  Future<WishlistModel?> getWishlistById(String id);
  Future<void> insertWishlist(WishlistModel item);
  Future<void> updateWishlist(WishlistModel item);
  Future<void> deleteWishlist(String id);
}
