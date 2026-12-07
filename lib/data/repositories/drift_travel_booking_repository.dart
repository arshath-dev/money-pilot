import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/text_utils.dart';
import '../models/travel_booking_model.dart';
import '../models/transaction_model.dart';
import 'travel_booking_repository.dart';

class DriftTravelBookingRepository implements TravelBookingRepository {
  final AppDatabase _db;

  DriftTravelBookingRepository(this._db);

  @override
  Future<List<TravelBookingModel>> getBookingsByTravelId(String travelId) async {
    final query = _db.select(_db.travelBookings)
      ..where((t) => t.travelId.equals(travelId) & t.deletedAt.isNull());
    query.orderBy([(t) => OrderingTerm(expression: t.bookingDate, mode: OrderingMode.desc)]);
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<TravelBookingModel?> getBookingById(String id) async {
    final query = _db.select(_db.travelBookings)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> addBooking(TravelBookingModel booking) async {
    await _db.into(_db.travelBookings).insert(_mapToCompanion(booking));
  }

  @override
  Future<void> updateBooking(TravelBookingModel booking) async {
    await _db.update(_db.travelBookings).replace(_mapToCompanion(booking));
  }

  @override
  Future<void> archiveBooking(String id) async {
    final query = _db.update(_db.travelBookings)..where((t) => t.id.equals(id));
    await query.write(TravelBookingsCompanion(
      deletedAt: Value(DateTime.now()),
    ));
  }

  @override
  Future<void> markBookingPaid(TravelBookingModel booking, TransactionModel transaction) async {
    // Prevent duplicate transactions
    if (booking.linkedTransactionId != null) {
      return; // Already paid
    }

    final entry = transaction.entryFor(CurrencyFormatter.currencyCode);
    await _db.transaction(() async {
      // 1. Insert transaction
      await _db.into(_db.transactions).insert(
        TransactionsCompanion(
          id: Value(transaction.id),
          originalCurrency: Value(entry.currency),
          originalAmount: Value(entry.amount),
          exchangeRate: Value(entry.rate),
          title: Value(tidyText(transaction.title)),
          type: Value(transaction.type),
          amount: Value(transaction.amount),
          categoryId: Value(transaction.categoryId),
          accountId: Value(transaction.accountId),
          toAccountId: Value(transaction.toAccountId),
          date: Value(transaction.date),
          note: Value(tidyText(transaction.note)),
          linkedClientId: Value(transaction.linkedClientId),
          linkedProjectId: Value(transaction.linkedProjectId),
          spendingNature: Value(transaction.spendingNature),
          linkedTravelBookingId: Value(transaction.linkedTravelBookingId),
          attachmentPath: Value(transaction.attachmentPath),
          moneyAction: Value(transaction.moneyAction),
          lifeArea: Value(transaction.lifeArea),
          linkedTravelId: Value(transaction.linkedTravelId),
          createdAt: Value(transaction.createdAt),
          updatedAt: Value(transaction.updatedAt),
        )
      );

      // 2. Adjust account balance
      double delta = 0;
      if (transaction.type == 'expense') {
        delta = -transaction.amount;
      } else if (transaction.type == 'income') {
        delta = transaction.amount;
      }
      if (delta != 0) {
        await _db.customStatement(
          'UPDATE accounts SET current_balance = current_balance + ?, '
          'updated_at = ? WHERE id = ?',
          [delta, DateTime.now().millisecondsSinceEpoch ~/ 1000, transaction.accountId],
        );
      }

      // 3. Update the booking
      final updatedBooking = booking.copyWith(
        paidStatus: 'paid',
        accountId: transaction.accountId,
        linkedTransactionId: transaction.id,
        updatedAt: DateTime.now(),
      );
      await _db.update(_db.travelBookings).replace(_mapToCompanion(updatedBooking));
    });
  }

  TravelBookingModel _mapToModel(TravelBooking t) {
    return TravelBookingModel(
      id: t.id,
      travelId: t.travelId,
      title: t.title,
      bookingType: t.bookingType,
      amount: t.amount,
      bookingDate: t.bookingDate,
      travelDate: t.travelDate,
      paidStatus: t.paidStatus,
      accountId: t.accountId,
      linkedTransactionId: t.linkedTransactionId,
      attachmentPath: t.attachmentPath,
      note: t.note,
      createdAt: t.createdAt,
      updatedAt: t.updatedAt,
      deletedAt: t.deletedAt,
    );
  }

  TravelBookingsCompanion _mapToCompanion(TravelBookingModel t) {
    return TravelBookingsCompanion(
      id: Value(t.id),
      travelId: Value(t.travelId),
      title: Value(t.title),
      bookingType: Value(t.bookingType),
      amount: Value(t.amount),
      bookingDate: Value(t.bookingDate),
      travelDate: Value(t.travelDate),
      paidStatus: Value(t.paidStatus),
      accountId: Value(t.accountId),
      linkedTransactionId: Value(t.linkedTransactionId),
      attachmentPath: Value(t.attachmentPath),
      note: Value(t.note),
      createdAt: Value(t.createdAt),
      updatedAt: Value(t.updatedAt),
      deletedAt: Value(t.deletedAt),
    );
  }
}
