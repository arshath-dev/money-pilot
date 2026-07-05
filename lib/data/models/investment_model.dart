class InvestmentModel {
  final String id;
  final String name;
  final String type;
  final double amountInvested;
  final double currentValue;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final String? remoteId;
  final String syncStatus;
  final DateTime? lastSyncedAt;
  final String? deviceId;

  InvestmentModel({
    required this.id,
    required this.name,
    required this.type,
    required this.amountInvested,
    required this.currentValue,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.remoteId,
    this.syncStatus = "local_only",
    this.lastSyncedAt,
    this.deviceId,
  });

  InvestmentModel copyWith({
    String? id,
    String? name,
    String? type,
    double? amountInvested,
    double? currentValue,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? remoteId,
    String? syncStatus,
    DateTime? lastSyncedAt,
    String? deviceId,
  }) {
    return InvestmentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      amountInvested: amountInvested ?? this.amountInvested,
      currentValue: currentValue ?? this.currentValue,
      status: status ?? this.status,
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
