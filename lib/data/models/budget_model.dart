class BudgetModel {
  final String id;
  final int month;
  final int year;
  final String? categoryId;
  final String? lifeArea;
  final double limitAmount;
  final DateTime createdAt;
  final DateTime updatedAt;
  // Sync-ready fields
  final String? remoteId;
  final String syncStatus;
  final DateTime? lastSyncedAt;
  final DateTime? deletedAt;
  final String? deviceId;

  BudgetModel({
    required this.id,
    required this.month,
    required this.year,
    this.categoryId,
    this.lifeArea,
    required this.limitAmount,
    required this.createdAt,
    required this.updatedAt,
    this.remoteId,
    this.syncStatus = 'local_only',
    this.lastSyncedAt,
    this.deletedAt,
    this.deviceId,
  });

  BudgetModel copyWith({
    String? id,
    int? month,
    int? year,
    String? categoryId,
    double? limitAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      month: month ?? this.month,
      year: year ?? this.year,
      categoryId: categoryId ?? this.categoryId,
      lifeArea: lifeArea ?? lifeArea,
      limitAmount: limitAmount ?? this.limitAmount,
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
