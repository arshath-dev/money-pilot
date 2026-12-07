class TransactionModel {
  final String id;
  final String? title;
  final String type; // 'income', 'expense', 'transfer'
  final double amount;
  final String? categoryId;
  final String accountId;
  final String? toAccountId; // For transfers
  final DateTime date;
  final String? note;
  // Replaced with linkedClientId, linkedProjectId, spendingNature
  final DateTime createdAt;
  final DateTime updatedAt;
  // Advanced tracking fields
  final String moneyAction;
  final String? lifeArea;
  final String? needWantType;
  final String? purchaseItemName;
  final String? shop;
  final String? satisfaction;
  final String? linkedBillId;
  final String? linkedSubscriptionId;
  final String? linkedInvestmentId;
  final String? linkedWishlistId;
  final String? linkedRecurringId;
  final String? linkedPendingPaymentId;
  final String? linkedTravelId;
  final String? linkedTravelBookingId;
  final String? linkedClientId;
  final String? linkedProjectId;
  final String? linkedGoalId;
  // Multi-currency: [amount] is always in the base currency; these keep the
  // original entry when the transaction was made in another currency.
  final String? originalCurrency;
  final double? originalAmount;
  final double? exchangeRate; // base units per 1 original unit
  final String? receivedFromName;
  final String? receivedFromType;
  final String? peopleMoneyNature;
  final String? repaymentStatus;
  final String? paidToName;
  final String? paidToType;
  final String? spendingNature;
  // Attachment fields
  final String? attachmentPath;
  final String? localAttachmentPath;
  final String? remoteAttachmentPath;
  final String attachmentUploadStatus; // none, pending, uploaded, failed
  // Sync-ready fields
  final String? remoteId;
  final String syncStatus;
  final DateTime? lastSyncedAt;
  final DateTime? deletedAt;
  final String? deviceId;

  TransactionModel({
    required this.id,
    this.title,
    required this.type,
    required this.amount,
    this.categoryId,
    required this.accountId,
    this.toAccountId,
    required this.date,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.moneyAction = 'normal_expense',
    this.lifeArea,
    this.needWantType,
    this.purchaseItemName,
    this.shop,
    this.satisfaction,
    this.linkedBillId,
    this.linkedSubscriptionId,
    this.linkedInvestmentId,
    this.linkedWishlistId,
    this.linkedRecurringId,
    this.linkedPendingPaymentId,
    this.linkedTravelId,
    this.linkedTravelBookingId,
    this.linkedClientId,
    this.linkedProjectId,
    this.linkedGoalId,
    this.originalCurrency,
    this.originalAmount,
    this.exchangeRate,
    this.receivedFromName,
    this.receivedFromType,
    this.peopleMoneyNature,
    this.repaymentStatus,
    this.paidToName,
    this.paidToType,
    this.spendingNature,
    this.attachmentPath,
    this.localAttachmentPath,
    this.remoteAttachmentPath,
    this.attachmentUploadStatus = 'none',
    this.remoteId,
    this.syncStatus = 'local_only',
    this.lastSyncedAt,
    this.deletedAt,
    this.deviceId,
  });

  /// True when the transaction was entered in a currency other than the base.
  bool get isForeignCurrency =>
      originalCurrency != null && originalAmount != null;

  /// The currency, amount and rate to save with it: what it was entered as,
  /// or, with none recorded, the app's currency [mainCode] at rate 1.
  ({String currency, double amount, double rate}) entryFor(String mainCode) {
    if (originalCurrency != null && originalAmount != null) {
      final rate = exchangeRate ?? (originalAmount != 0 ? amount / originalAmount! : 1.0);
      return (currency: originalCurrency!.toUpperCase(), amount: originalAmount!, rate: rate);
    }
    return (currency: mainCode.toUpperCase(), amount: amount, rate: 1.0);
  }

  TransactionModel copyWith({
    String? id,
    String? title,
    String? type,
    double? amount,
    String? categoryId,
    String? accountId,
    String? toAccountId,
    DateTime? date,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? moneyAction,
    String? lifeArea,
    String? needWantType,
    String? purchaseItemName,
    String? shop,
    String? satisfaction,
    String? linkedBillId,
    String? linkedSubscriptionId,
    String? linkedInvestmentId,
    String? linkedWishlistId,
    String? linkedRecurringId,
    String? linkedPendingPaymentId,
    String? linkedTravelId,
    String? linkedTravelBookingId,
    String? linkedClientId,
    String? linkedProjectId,
    String? linkedGoalId,
    String? originalCurrency,
    double? originalAmount,
    double? exchangeRate,
    String? receivedFromName,
    String? receivedFromType,
    String? peopleMoneyNature,
    String? repaymentStatus,
    String? paidToName,
    String? paidToType,
    String? spendingNature,
    String? attachmentPath,
    String? localAttachmentPath,
    String? remoteAttachmentPath,
    String? attachmentUploadStatus,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      moneyAction: moneyAction ?? this.moneyAction,
      lifeArea: lifeArea ?? this.lifeArea,
      needWantType: needWantType ?? this.needWantType,
      purchaseItemName: purchaseItemName ?? this.purchaseItemName,
      shop: shop ?? this.shop,
      satisfaction: satisfaction ?? this.satisfaction,
      linkedBillId: linkedBillId ?? this.linkedBillId,
      linkedSubscriptionId: linkedSubscriptionId ?? this.linkedSubscriptionId,
      linkedInvestmentId: linkedInvestmentId ?? this.linkedInvestmentId,
      linkedWishlistId: linkedWishlistId ?? this.linkedWishlistId,
      linkedRecurringId: linkedRecurringId ?? this.linkedRecurringId,
      linkedPendingPaymentId: linkedPendingPaymentId ?? this.linkedPendingPaymentId,
      linkedTravelId: linkedTravelId ?? this.linkedTravelId,
      linkedTravelBookingId: linkedTravelBookingId ?? this.linkedTravelBookingId,
      linkedClientId: linkedClientId ?? this.linkedClientId,
      linkedProjectId: linkedProjectId ?? this.linkedProjectId,
      linkedGoalId: linkedGoalId ?? this.linkedGoalId,
      originalCurrency: originalCurrency ?? this.originalCurrency,
      originalAmount: originalAmount ?? this.originalAmount,
      exchangeRate: exchangeRate ?? this.exchangeRate,
      receivedFromName: receivedFromName ?? this.receivedFromName,
      receivedFromType: receivedFromType ?? this.receivedFromType,
      peopleMoneyNature: peopleMoneyNature ?? this.peopleMoneyNature,
      repaymentStatus: repaymentStatus ?? this.repaymentStatus,
      paidToName: paidToName ?? this.paidToName,
      paidToType: paidToType ?? this.paidToType,
      spendingNature: spendingNature ?? this.spendingNature,
      attachmentPath: attachmentPath ?? this.attachmentPath,
      localAttachmentPath: localAttachmentPath ?? this.localAttachmentPath,
      remoteAttachmentPath: remoteAttachmentPath ?? this.remoteAttachmentPath,
      attachmentUploadStatus: attachmentUploadStatus ?? this.attachmentUploadStatus,
      remoteId: remoteId,
      syncStatus: syncStatus,
      lastSyncedAt: lastSyncedAt,
      deletedAt: deletedAt,
      deviceId: deviceId,
    );
  }
}
