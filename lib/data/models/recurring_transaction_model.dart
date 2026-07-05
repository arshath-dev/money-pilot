class RecurringTransactionModel {
  final String id;
  final String title;
  final String type; // 'income', 'expense'
  final double amount;
  final String? categoryId;
  final String accountId;
  final String frequency; // 'daily', 'weekly', 'monthly', 'yearly'
  final DateTime startDate;
  final DateTime nextDueDate;
  final DateTime? endDate;
  final bool autoCreateTransaction;
  final bool reminderEnabled;
  final String? note;
  final String status; // active, paused, completed
  final DateTime createdAt;
  final DateTime updatedAt;
  // Sync-ready fields
  final String? remoteId;
  final String syncStatus;
  final DateTime? lastSyncedAt;
  final DateTime? deletedAt;
  final String? deviceId;

  RecurringTransactionModel({
    required this.id,
    required this.title,
    required this.type,
    required this.amount,
    this.categoryId,
    required this.accountId,
    required this.frequency,
    required this.startDate,
    required this.nextDueDate,
    this.endDate,
    this.autoCreateTransaction = false,
    this.reminderEnabled = true,
    this.note,
    this.status = 'active',
    required this.createdAt,
    required this.updatedAt,
    this.remoteId,
    this.syncStatus = 'local_only',
    this.lastSyncedAt,
    this.deletedAt,
    this.deviceId,
  });

  RecurringTransactionModel copyWith({
    String? id,
    String? title,
    String? type,
    double? amount,
    String? categoryId,
    String? accountId,
    String? frequency,
    DateTime? startDate,
    DateTime? nextDueDate,
    DateTime? endDate,
    bool? autoCreateTransaction,
    bool? reminderEnabled,
    String? note,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return RecurringTransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      endDate: endDate ?? this.endDate,
      autoCreateTransaction: autoCreateTransaction ?? this.autoCreateTransaction,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      note: note ?? this.note,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      remoteId: remoteId,
      syncStatus: syncStatus,
      lastSyncedAt: lastSyncedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      deviceId: deviceId,
    );
  }
}
