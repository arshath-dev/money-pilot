class WishlistModel {
  final String id;
  final String itemName;
  final double estimatedCost;
  final double savedAmount;
  final DateTime? targetDate;
  final String status;
  final String priority;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  WishlistModel({
    required this.id,
    required this.itemName,
    required this.estimatedCost,
    required this.savedAmount,
    this.targetDate,
    required this.status,
    required this.priority,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  WishlistModel copyWith({
    String? id,
    String? itemName,
    double? estimatedCost,
    double? savedAmount,
    DateTime? targetDate,
    String? status,
    String? priority,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return WishlistModel(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      savedAmount: savedAmount ?? this.savedAmount,
      targetDate: targetDate ?? this.targetDate,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
