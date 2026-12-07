import 'package:drift/drift.dart';
import '../models/transaction_model.dart';
import '../local/app_database.dart';
import 'transaction_repository.dart';

class DriftTransactionRepository implements TransactionRepository {
  final AppDatabase _db;

  DriftTransactionRepository(this._db);

  @override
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
    String? linkedGoalId,
  }) async {
    final query = _db.select(_db.transactions);
    
    query.where((tbl) => tbl.deletedAt.isNull());
    
    if (startDate != null) {
      query.where((tbl) => tbl.date.isBiggerOrEqualValue(startDate));
    }
    if (endDate != null) {
      query.where((tbl) => tbl.date.isSmallerOrEqualValue(endDate));
    }
    if (accountId != null) {
      query.where(
          (tbl) => tbl.accountId.equals(accountId) | tbl.toAccountId.equals(accountId));
    }
    if (categoryId != null) {
      query.where((tbl) => tbl.categoryId.equals(categoryId));
    }
    if (type != null) {
      query.where((tbl) => tbl.type.equals(type));
    }
    if (linkedBillId != null) {
      query.where((tbl) => tbl.linkedBillId.equals(linkedBillId));
    }
    if (linkedSubscriptionId != null) {
      query.where((tbl) => tbl.linkedSubscriptionId.equals(linkedSubscriptionId));
    }
    if (linkedRecurringId != null) {
      query.where((tbl) => tbl.linkedRecurringId.equals(linkedRecurringId));
    }
    if (linkedInvestmentId != null) {
      query.where((tbl) => tbl.linkedInvestmentId.equals(linkedInvestmentId));
    }
    if (linkedWishlistId != null) {
      query.where((tbl) => tbl.linkedWishlistId.equals(linkedWishlistId));
    }
    if (linkedTravelId != null) {
      query.where((tbl) => tbl.linkedTravelId.equals(linkedTravelId));
    }
    if (linkedGoalId != null) {
      query.where((tbl) => tbl.linkedGoalId.equals(linkedGoalId));
    }

    query.orderBy(
        [(t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc)]);

    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<TransactionModel?> getTransactionById(String id) async {
    final query = _db.select(_db.transactions)
      ..where((tbl) => tbl.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> insertTransaction(TransactionModel txn) async {
    await _db.into(_db.transactions).insert(_mapToCompanion(txn));
  }

  @override
  Future<void> updateTransaction(TransactionModel txn) async {
    await _db.update(_db.transactions).replace(_mapToCompanion(txn));
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await (_db.update(_db.transactions)..where((tbl) => tbl.id.equals(id)))
        .write(TransactionsCompanion(
          deletedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ));
  }

  @override
  Future<void> insertTransactionWithBalanceUpdate(TransactionModel txn) async {
    await _db.transaction(() async {
      await _db.into(_db.transactions).insert(_mapToCompanion(txn));
      await _applyBalanceEffect(txn.type, txn.amount, txn.accountId, txn.toAccountId);
    });
  }

  @override
  Future<void> updateTransactionWithBalanceUpdate(
      TransactionModel oldTxn, TransactionModel newTxn) async {
    await _db.transaction(() async {
      await _reverseBalanceEffect(
          oldTxn.type, oldTxn.amount, oldTxn.accountId, oldTxn.toAccountId);
      await _applyBalanceEffect(
          newTxn.type, newTxn.amount, newTxn.accountId, newTxn.toAccountId);

      // Keep linked pending payments in step with the edited amount.
      if (oldTxn.linkedPendingPaymentId != null) {
        await _adjustPendingPaid(oldTxn.linkedPendingPaymentId!, -oldTxn.amount);
      }
      if (newTxn.linkedPendingPaymentId != null) {
        await _adjustPendingPaid(newTxn.linkedPendingPaymentId!, newTxn.amount);
      }

      // Keep linked goals in step with the edited amount.
      if (oldTxn.linkedGoalId != null) {
        await _adjustGoalSaved(oldTxn.linkedGoalId!, -_goalDelta(oldTxn));
      }
      if (newTxn.linkedGoalId != null) {
        await _adjustGoalSaved(newTxn.linkedGoalId!, _goalDelta(newTxn));
      }

      await _db.update(_db.transactions).replace(_mapToCompanion(newTxn));
    });
  }

  @override
  Future<void> deleteTransactionWithBalanceUpdate(String id) async {
    await _db.transaction(() async {
      final query = _db.select(_db.transactions)
        ..where((tbl) => tbl.id.equals(id));
      final row = await query.getSingleOrNull();
      if (row == null) return;

      if (row.linkedPendingPaymentId != null) {
        await _adjustPendingPaid(row.linkedPendingPaymentId!, -row.amount);
      }
      if (row.linkedGoalId != null) {
        await _adjustGoalSaved(row.linkedGoalId!, -_goalDelta(_mapToModel(row)));
      }

      await _reverseBalanceEffect(
          row.type, row.amount, row.accountId, row.toAccountId);

      await (_db.update(_db.transactions)..where((tbl) => tbl.id.equals(id)))
          .write(TransactionsCompanion(
            deletedAt: Value(DateTime.now()),
            updatedAt: Value(DateTime.now()),
          ));
    });
  }

  @override
  Future<void> payBill(String billId, TransactionModel txn) async {
    await _db.transaction(() async {
      await _db.into(_db.transactions).insert(_mapToCompanion(txn));
      await _applyBalanceEffect(txn.type, txn.amount, txn.accountId, txn.toAccountId);
      await (_db.update(_db.bills)..where((tbl) => tbl.id.equals(billId)))
          .write(const BillsCompanion(status: Value('paid')));
    });
  }

  @override
  Future<void> renewSubscription(String subscriptionId, TransactionModel txn) async {
    await _db.transaction(() async {
      await _db.into(_db.transactions).insert(_mapToCompanion(txn));
      await _applyBalanceEffect(txn.type, txn.amount, txn.accountId, txn.toAccountId);

      final query = _db.select(_db.subscriptions)..where((tbl) => tbl.id.equals(subscriptionId));
      final sub = await query.getSingleOrNull();
      if (sub != null) {
        DateTime nextDate = sub.nextRenewalDate;
        switch (sub.billingCycle) {
          case 'weekly':
            nextDate = nextDate.add(const Duration(days: 7));
            break;
          case 'monthly':
            nextDate = DateTime(nextDate.year, nextDate.month + 1, nextDate.day);
            break;
          case 'quarterly':
            nextDate = DateTime(nextDate.year, nextDate.month + 3, nextDate.day);
            break;
          case 'yearly':
            nextDate = DateTime(nextDate.year + 1, nextDate.month, nextDate.day);
            break;
          default:
            nextDate = nextDate.add(const Duration(days: 30));
        }
        await (_db.update(_db.subscriptions)..where((tbl) => tbl.id.equals(subscriptionId)))
            .write(SubscriptionsCompanion(nextRenewalDate: Value(nextDate)));
      }
    });
  }

  @override
  Future<void> buyWishlistItem(String wishlistId, TransactionModel txn) async {
    await _db.transaction(() async {
      await _db.into(_db.transactions).insert(_mapToCompanion(txn));
      await _applyBalanceEffect(txn.type, txn.amount, txn.accountId, txn.toAccountId);
      await (_db.update(_db.wishlist)..where((tbl) => tbl.id.equals(wishlistId)))
          .write(const WishlistCompanion(status: Value('bought')));
    });
  }

  @override
  Future<void> settlePendingPayment(String pendingPaymentId, TransactionModel txn) async {
    await _db.transaction(() async {
      final query = _db.select(_db.pendingPayments)..where((tbl) => tbl.id.equals(pendingPaymentId));
      final pendingPayment = await query.getSingleOrNull();
      if (pendingPayment == null) return;

      // Calculate remaining amount
      final currentRemaining = pendingPayment.remainingAmount ?? pendingPayment.amount;
      final newRemaining = (currentRemaining - txn.amount).clamp(0.0, double.infinity);
      final newStatus = newRemaining == 0 ? 'paid' : 'partial';

      // Insert transaction with linked pending payment ID
      final updatedTxn = txn.copyWith(linkedPendingPaymentId: pendingPaymentId);
      await _db.into(_db.transactions).insert(_mapToCompanion(updatedTxn));
      await _applyBalanceEffect(updatedTxn.type, updatedTxn.amount, updatedTxn.accountId, updatedTxn.toAccountId);
      
      await (_db.update(_db.pendingPayments)..where((tbl) => tbl.id.equals(pendingPaymentId)))
          .write(PendingPaymentsCompanion(
            status: Value(newStatus),
            remainingAmount: Value(newRemaining),
          ));
    });
  }

  @override
  Future<void> payTravelBooking(String travelBookingId, TransactionModel txn) async {
    await _db.transaction(() async {
      final query = _db.select(_db.travelBookings)..where((tbl) => tbl.id.equals(travelBookingId));
      final booking = await query.getSingleOrNull();
      if (booking != null && booking.paidStatus == 'paid') return;
      
      await _db.into(_db.transactions).insert(_mapToCompanion(txn));
      await _applyBalanceEffect(txn.type, txn.amount, txn.accountId, txn.toAccountId);
      
      await (_db.update(_db.travelBookings)..where((tbl) => tbl.id.equals(travelBookingId)))
          .write(TravelBookingsCompanion(
            paidStatus: const Value('paid'), 
            linkedTransactionId: Value(txn.id)
          ));
    });
  }

  @override
  Future<void> recordGoalMovement(String goalId, TransactionModel txn, bool isContribution) async {
    await _db.transaction(() async {
      await _db.into(_db.transactions).insert(_mapToCompanion(txn));
      await _applyBalanceEffect(txn.type, txn.amount, txn.accountId, txn.toAccountId);
      
      final delta = isContribution ? txn.amount : -txn.amount;
      await _db.customStatement(
        'UPDATE goals SET saved_amount = saved_amount + ?, '
        'updated_at = ? WHERE id = ?',
        [delta, DateTime.now().millisecondsSinceEpoch ~/ 1000, goalId],
      );
    });
  }

  Future<void> _applyBalanceEffect(
      String type, double amount, String accountId, String? toAccountId) async {
    if (type == 'income') {
      await _adjustBalance(accountId, amount);
    } else if (type == 'expense') {
      await _adjustBalance(accountId, -amount);
    } else if (type == 'transfer' && toAccountId != null) {
      await _adjustBalance(accountId, -amount);
      await _adjustBalance(toAccountId, amount);
    }
  }

  Future<void> _reverseBalanceEffect(
      String type, double amount, String accountId, String? toAccountId) async {
    if (type == 'income') {
      await _adjustBalance(accountId, -amount);
    } else if (type == 'expense') {
      await _adjustBalance(accountId, amount);
    } else if (type == 'transfer' && toAccountId != null) {
      await _adjustBalance(accountId, amount);
      await _adjustBalance(toAccountId, -amount);
    }
  }

  /// Signed effect of a transaction on its goal's saved amount.
  double _goalDelta(TransactionModel t) {
    if (t.moneyAction == 'goal_contribution') return t.amount;
    if (t.moneyAction == 'goal_withdrawal') return -t.amount;
    return 0;
  }

  Future<void> _adjustGoalSaved(String goalId, double delta) async {
    if (delta == 0) return;
    await _db.customStatement(
      'UPDATE goals SET saved_amount = saved_amount + ?, '
      'updated_at = ? WHERE id = ?',
      [delta, DateTime.now().millisecondsSinceEpoch ~/ 1000, goalId],
    );
  }

  /// [paidDelta] > 0 records more money paid against the pending payment;
  /// < 0 gives it back (on delete / edit).
  Future<void> _adjustPendingPaid(String pendingId, double paidDelta) async {
    final pending = await (_db.select(_db.pendingPayments)
          ..where((tbl) => tbl.id.equals(pendingId)))
        .getSingleOrNull();
    if (pending == null) return;
    final current = pending.remainingAmount ?? pending.amount;
    final newRemaining =
        (current - paidDelta).clamp(0.0, pending.amount).toDouble();
    final String newStatus;
    if (newRemaining <= 0) {
      newStatus = 'paid';
    } else if (newRemaining >= pending.amount) {
      newStatus = 'pending';
    } else {
      newStatus = 'partial';
    }
    await (_db.update(_db.pendingPayments)
          ..where((tbl) => tbl.id.equals(pendingId)))
        .write(PendingPaymentsCompanion(
      remainingAmount: Value(newRemaining),
      status: Value(newStatus),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> _adjustBalance(String accountId, double delta) async {
    await _db.customStatement(
      'UPDATE accounts SET current_balance = current_balance + ?, '
      'updated_at = ? WHERE id = ?',
      [delta, DateTime.now().millisecondsSinceEpoch ~/ 1000, accountId],
    );
  }

  TransactionModel _mapToModel(Transaction t) {
    return TransactionModel(
      id: t.id,
      title: t.title,
      type: t.type,
      amount: t.amount,
      categoryId: t.categoryId,
      accountId: t.accountId,
      toAccountId: t.toAccountId,
      date: t.date,
      note: t.note,
      linkedClientId: t.linkedClientId,
      linkedProjectId: t.linkedProjectId,
      linkedGoalId: t.linkedGoalId,
      originalCurrency: t.originalCurrency,
      originalAmount: t.originalAmount,
      exchangeRate: t.exchangeRate,
      receivedFromName: t.receivedFromName,
      receivedFromType: t.receivedFromType,
      peopleMoneyNature: t.peopleMoneyNature,
      repaymentStatus: t.repaymentStatus,
      paidToName: t.paidToName,
      paidToType: t.paidToType,
      spendingNature: t.spendingNature,
      linkedTravelBookingId: t.linkedTravelBookingId,
      createdAt: t.createdAt,
      updatedAt: t.updatedAt,
      moneyAction: t.moneyAction,
      lifeArea: t.lifeArea,
      needWantType: t.needWantType,
      purchaseItemName: t.purchaseItemName,
      shop: t.shop,
      satisfaction: t.satisfaction,
      linkedTravelId: t.linkedTravelId,
      linkedPendingPaymentId: t.linkedPendingPaymentId,
      linkedWishlistId: t.linkedWishlistId,
      linkedBillId: t.linkedBillId,
      linkedSubscriptionId: t.linkedSubscriptionId,
      linkedInvestmentId: t.linkedInvestmentId,
      linkedRecurringId: t.linkedRecurringId,
      attachmentPath: t.attachmentPath,
      localAttachmentPath: t.localAttachmentPath,
      remoteAttachmentPath: t.remoteAttachmentPath,
      attachmentUploadStatus: t.attachmentUploadStatus,
      remoteId: t.remoteId,
      syncStatus: t.syncStatus,
      lastSyncedAt: t.lastSyncedAt,
      deletedAt: t.deletedAt,
      deviceId: t.deviceId,
    );
  }

  TransactionsCompanion _mapToCompanion(TransactionModel txn) {
    return TransactionsCompanion(
      id: Value(txn.id),
      title: Value(txn.title),
      type: Value(txn.type),
      amount: Value(txn.amount),
      categoryId: Value(txn.categoryId),
      accountId: Value(txn.accountId),
      toAccountId: Value(txn.toAccountId),
      date: Value(txn.date),
      note: Value(txn.note),
      linkedClientId: Value(txn.linkedClientId),
      linkedProjectId: Value(txn.linkedProjectId),
      linkedGoalId: Value(txn.linkedGoalId),
      originalCurrency: Value(txn.originalCurrency),
      originalAmount: Value(txn.originalAmount),
      exchangeRate: Value(txn.exchangeRate),
      receivedFromName: Value(txn.receivedFromName),
      receivedFromType: Value(txn.receivedFromType),
      peopleMoneyNature: Value(txn.peopleMoneyNature),
      repaymentStatus: Value(txn.repaymentStatus),
      paidToName: Value(txn.paidToName),
      paidToType: Value(txn.paidToType),
      spendingNature: Value(txn.spendingNature),
      linkedTravelBookingId: Value(txn.linkedTravelBookingId),
      createdAt: Value(txn.createdAt),
      updatedAt: Value(txn.updatedAt),
      moneyAction: Value(txn.moneyAction),
      lifeArea: Value(txn.lifeArea),
      needWantType: Value(txn.needWantType),
      purchaseItemName: Value(txn.purchaseItemName),
      shop: Value(txn.shop),
      satisfaction: Value(txn.satisfaction),
      linkedTravelId: Value(txn.linkedTravelId),
      linkedPendingPaymentId: Value(txn.linkedPendingPaymentId),
      linkedWishlistId: Value(txn.linkedWishlistId),
      linkedBillId: Value(txn.linkedBillId),
      linkedSubscriptionId: Value(txn.linkedSubscriptionId),
      linkedInvestmentId: Value(txn.linkedInvestmentId),
      linkedRecurringId: Value(txn.linkedRecurringId),
      attachmentPath: Value(txn.attachmentPath),
      localAttachmentPath: Value(txn.localAttachmentPath),
      remoteAttachmentPath: Value(txn.remoteAttachmentPath),
      attachmentUploadStatus: Value(txn.attachmentUploadStatus),
      remoteId: Value(txn.remoteId),
      syncStatus: Value(txn.syncStatus),
      lastSyncedAt: Value(txn.lastSyncedAt),
      deletedAt: Value(txn.deletedAt),
      deviceId: Value(txn.deviceId),
    );
  }
}
