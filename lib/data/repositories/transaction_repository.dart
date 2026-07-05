import '../models/transaction_model.dart';

abstract class TransactionRepository {
  Future<List<TransactionModel>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? accountId,
    String? categoryId,
    String? type,
    String? linkedBillId,
    String? linkedSubscriptionId,
    String? linkedRecurringId,
    String? linkedInvestmentId,
    String? linkedWishlistId,
    String? linkedTravelId,
  });
  Future<TransactionModel?> getTransactionById(String id);
  Future<void> insertTransaction(TransactionModel transaction);
  Future<void> updateTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(String id);

  /// Atomically inserts a transaction and updates the account balance.
  /// Income increases account, expense decreases, transfer moves between accounts.
  Future<void> insertTransactionWithBalanceUpdate(TransactionModel transaction);

  /// Atomically reverses old transaction effect, applies new effect, and updates the row.
  Future<void> updateTransactionWithBalanceUpdate(
      TransactionModel oldTransaction, TransactionModel newTransaction);

  Future<void> deleteTransactionWithBalanceUpdate(String id);

  // ---------------------------------------------------------------------------
  // Advanced Lifecycle Atomic Workflows
  // ---------------------------------------------------------------------------

  /// Atomically marks a bill as paid (or creates a payment record), inserts a transaction, and updates balance.
  Future<void> payBill(String billId, TransactionModel transaction);

  /// Atomically renews a subscription (updates nextRenewalDate), inserts a transaction, and updates balance.
  Future<void> renewSubscription(String subscriptionId, TransactionModel transaction);

  /// Atomically marks a wishlist item as bought, inserts a transaction, and updates balance.
  Future<void> buyWishlistItem(String wishlistId, TransactionModel transaction);

  /// Atomically marks a pending payment as paid, inserts a transaction, and updates balance.
  Future<void> settlePendingPayment(String pendingPaymentId, TransactionModel transaction);

  /// Atomically marks a travel booking as paid, inserts a transaction, and updates balance.
  Future<void> payTravelBooking(String travelBookingId, TransactionModel transaction);

  /// Atomically updates a goal's current amount, inserts a transaction, and updates balance.
  Future<void> recordGoalMovement(String goalId, TransactionModel transaction, bool isContribution);
}
