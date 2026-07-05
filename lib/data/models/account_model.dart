class AccountModel {
  final String id;
  final String name;
  final String type;
  final double openingBalance;
  final double currentBalance;
  final String icon;
  final int color;
  final DateTime createdAt;
  final DateTime updatedAt;
  // Sync-ready fields
  final String? remoteId;
  final String syncStatus;
  final DateTime? lastSyncedAt;
  final DateTime? deletedAt;
  final String? deviceId;

  AccountModel({
    required this.id,
    required this.name,
    required this.type,
    required this.openingBalance,
    required this.currentBalance,
    required this.icon,
    required this.color,
    required this.createdAt,
    required this.updatedAt,
    this.remoteId,
    this.syncStatus = 'local_only',
    this.lastSyncedAt,
    this.deletedAt,
    this.deviceId,
  });

  AccountModel copyWith({
    String? id,
    String? name,
    String? type,
    double? openingBalance,
    double? currentBalance,
    String? icon,
    int? color,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? remoteId,
    String? syncStatus,
    DateTime? lastSyncedAt,
    DateTime? deletedAt,
    String? deviceId,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      openingBalance: openingBalance ?? this.openingBalance,
      currentBalance: currentBalance ?? this.currentBalance,
      icon: icon ?? this.icon,
      color: color ?? this.color,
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
