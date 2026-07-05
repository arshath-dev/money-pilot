class MoneyRuleModel {
  final String id;
  final String name;
  final String matchType; // 'exact', 'startsWith', 'contains'
  final String matchText;
  final String? applyCategoryId;
  final String? applyMoneyAction;
  final String? applyLifeArea;
  final String? applyNeedWantType;
  final String? applySpendingNature;
  final String? applyAccountId;
  final int priority;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  // Sync-ready fields
  final String? remoteId;
  final String syncStatus;
  final DateTime? lastSyncedAt;
  final String? deviceId;

  MoneyRuleModel({
    required this.id,
    required this.name,
    required this.matchType,
    required this.matchText,
    this.applyCategoryId,
    this.applyMoneyAction,
    this.applyLifeArea,
    this.applyNeedWantType,
    this.applySpendingNature,
    this.applyAccountId,
    this.priority = 0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.remoteId,
    this.syncStatus = 'local_only',
    this.lastSyncedAt,
    this.deviceId,
  });

  MoneyRuleModel copyWith({
    String? id,
    String? name,
    String? matchType,
    String? matchText,
    String? applyCategoryId,
    String? applyMoneyAction,
    String? applyLifeArea,
    String? applyNeedWantType,
    String? applySpendingNature,
    String? applyAccountId,
    int? priority,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? remoteId,
    String? syncStatus,
    DateTime? lastSyncedAt,
    String? deviceId,
  }) {
    return MoneyRuleModel(
      id: id ?? this.id,
      name: name ?? this.name,
      matchType: matchType ?? this.matchType,
      matchText: matchText ?? this.matchText,
      applyCategoryId: applyCategoryId ?? this.applyCategoryId,
      applyMoneyAction: applyMoneyAction ?? this.applyMoneyAction,
      applyLifeArea: applyLifeArea ?? this.applyLifeArea,
      applyNeedWantType: applyNeedWantType ?? this.applyNeedWantType,
      applySpendingNature: applySpendingNature ?? this.applySpendingNature,
      applyAccountId: applyAccountId ?? this.applyAccountId,
      priority: priority ?? this.priority,
      isActive: isActive ?? this.isActive,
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
