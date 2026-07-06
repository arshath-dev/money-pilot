import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/wishlist_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';

class WishlistDetailsState {
  final WishlistModel wishlist;
  final List<TransactionModel> transactions;

  WishlistDetailsState({
    required this.wishlist,
    required this.transactions,
  });
}

final wishlistDetailsProvider = FutureProvider.autoDispose.family<WishlistDetailsState, String>((ref, id) async {
  final wishlistRepo = ref.watch(wishlistRepositoryProvider);
  final transactionRepo = ref.watch(transactionRepositoryProvider);

  final wishlist = await wishlistRepo.getWishlistById(id);
  if (wishlist == null) {
    throw Exception('Wishlist item not found');
  }

  final transactions = await transactionRepo.getTransactions(linkedWishlistId: id);

  return WishlistDetailsState(
    wishlist: wishlist,
    transactions: transactions,
  );
});
