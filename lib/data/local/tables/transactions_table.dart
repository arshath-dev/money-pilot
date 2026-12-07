import 'package:drift/drift.dart';

class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().nullable()();
  TextColumn get type => text()(); // 'income', 'expense', 'transfer'
  RealColumn get amount => real()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get accountId => text()();
  TextColumn get toAccountId => text().nullable()(); // For transfers
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().nullable()();
  // Replaced by linkedClientId, linkedProjectId, and spendingNature
  // Removed personOrClient and isBusinessExpense
  
  // Advanced tracking
  TextColumn get moneyAction => text().withDefault(const Constant('normal_expense'))(); // MoneyAction enum
  TextColumn get lifeArea => text().nullable()(); // LifeArea enum
  TextColumn get needWantType => text().nullable()(); // NeedWant enum
  TextColumn get purchaseItemName => text().nullable()();
  TextColumn get shop => text().nullable()();
  TextColumn get satisfaction => text().nullable()(); // 'good', 'bad', etc
  TextColumn get linkedBillId => text().nullable()();
  TextColumn get linkedSubscriptionId => text().nullable()();
  TextColumn get linkedInvestmentId => text().nullable()();
  TextColumn get linkedWishlistId => text().nullable()();
  TextColumn get linkedRecurringId => text().nullable()();
  TextColumn get linkedPendingPaymentId => text().nullable()();
  TextColumn get linkedTravelId => text().nullable()();
  TextColumn get linkedTravelBookingId => text().nullable()();
  TextColumn get linkedClientId => text().nullable()();
  TextColumn get linkedProjectId => text().nullable()();
  TextColumn get linkedGoalId => text().nullable()();

  // Multi-currency: when a transaction was entered in a currency other than the
  // app's base currency, [amount] holds the converted base-currency value and
  // these columns keep what the user actually paid/received.
  TextColumn get originalCurrency => text().nullable()(); // ISO code, e.g. 'USD'
  RealColumn get originalAmount => real().nullable()();
  RealColumn get exchangeRate => real().nullable()(); // base units per 1 original unit
  TextColumn get receivedFromName => text().nullable()();
  TextColumn get receivedFromType => text().nullable()(); // friend, family, client, etc.
  TextColumn get peopleMoneyNature => text().nullable()(); // support, gift, borrowed, repayment_received, etc.
  TextColumn get repaymentStatus => text().nullable()(); // not_required, repayable, uncertain, repaid, partially_repaid
  TextColumn get paidToName => text().nullable()();
  TextColumn get paidToType => text().nullable()(); // friend, family, etc.
  TextColumn get spendingNature => text().nullable()(); // fixed, flexible, waste, growth
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  // Attachment fields
  TextColumn get attachmentPath => text().nullable()(); // Replaces local/remote path
  TextColumn get localAttachmentPath => text().nullable()(); // Kept for safe backwards compatibility migration
  TextColumn get remoteAttachmentPath => text().nullable()();
  TextColumn get attachmentUploadStatus => text().withDefault(const Constant('none'))(); // none, pending, uploaded, failed

  // Sync-ready fields
  TextColumn get remoteId => text().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('local_only'))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get deviceId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
