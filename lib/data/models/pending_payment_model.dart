class PendingPaymentModel {
  final String id;
  final String type; // 'receivable', 'payable'
  final String personOrClient;
  final double amount;
  final double? remainingAmount; // Null means same as amount
  final DateTime dueDate;
  final String status; // 'pending', 'paid', 'overdue'
  final String? linkedTransactionId;
  final String? linkedTravelId;
  final String? linkedClientId;
  final String? linkedProjectId;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? remoteId;
  final String syncStatus;
  final DateTime? lastSyncedAt;
  final DateTime? deletedAt;
  final String? deviceId;

  PendingPaymentModel({
    required this.id,
    required this.type,
    required this.personOrClient,
    required this.amount,
    this.remainingAmount,
    required this.dueDate,
    required this.status,
    this.linkedTransactionId,
    this.linkedTravelId,
    this.linkedClientId,
    this.linkedProjectId,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.remoteId,
    this.syncStatus = 'local_only',
    this.lastSyncedAt,
    this.deletedAt,
    this.deviceId,
  });

  PendingPaymentModel copyWith({
    String? id,
    String? type,
    String? personOrClient,
    double? amount,
    double? remainingAmount,
    DateTime? dueDate,
    String? status,
    String? linkedTransactionId,
    String? linkedTravelId,
    String? linkedClientId,
    String? linkedProjectId,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? remoteId,
    String? syncStatus,
    DateTime? lastSyncedAt,
    DateTime? deletedAt,
    String? deviceId,
  }) {
    return PendingPaymentModel(
      id: id ?? this.id,
      type: type ?? this.type,
      personOrClient: personOrClient ?? this.personOrClient,
      amount: amount ?? this.amount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
      linkedTravelId: linkedTravelId ?? this.linkedTravelId,
      linkedClientId: linkedClientId ?? this.linkedClientId,
      linkedProjectId: linkedProjectId ?? this.linkedProjectId,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      remoteId: remoteId ?? this.remoteId,
      syncStatus: syncStatus ?? this.syncStatus,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deviceId: deviceId ?? this.deviceId,
    );
  }
}
