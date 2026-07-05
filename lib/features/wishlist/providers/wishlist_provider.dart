import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/wishlist_model.dart';
import '../../../data/repositories/providers.dart';

final wishlistProvider = FutureProvider<List<WishlistModel>>((ref) async {
  final repo = ref.watch(wishlistRepositoryProvider);
  return await repo.getWishlists();
});
