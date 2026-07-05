class InvestmentValueHistoryModel {
  final String id;
  final String investmentId;
  final double value;
  final DateTime date;
  final String? note;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final String? remoteId;
  final String syncStatus;
  final DateTime? lastSyncedAt;
  final String? deviceId;

  InvestmentValueHistoryModel({
    required this.id,
    required this.investmentId,
    required this.value,
    required this.date,
    this.note,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.remoteId,
    this.syncStatus = "local_only",
    this.lastSyncedAt,
    this.deviceId,
  });

  InvestmentValueHistoryModel copyWith({
    String? id,
    String? investmentId,
    double? value,
    DateTime? date,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? remoteId,
    String? syncStatus,
    DateTime? lastSyncedAt,
    String? deviceId,
  }) {
    return InvestmentValueHistoryModel(
      id: id ?? this.id,
      investmentId: investmentId ?? this.investmentId,
      value: value ?? this.value,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      remoteId: remoteId ?? this.remoteId,
      syncStatus: syncStatus ?? this.syncStatus,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      deviceId: deviceId ?? this.deviceId,
    );
  }
}
