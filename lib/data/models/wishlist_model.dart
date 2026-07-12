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
  final String? categoryId;
  final String? lifeArea;
  final String? needWantType;
  final String? shop;
  final String? link;
  final String? note;
  final String? linkedTransactionId;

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
    this.categoryId,
    this.lifeArea,
    this.needWantType,
    this.shop,
    this.link,
    this.note,
    this.linkedTransactionId,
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
    String? categoryId,
    String? lifeArea,
    String? needWantType,
    String? shop,
    String? link,
    String? note,
    String? linkedTransactionId,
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
      categoryId: categoryId ?? this.categoryId,
      lifeArea: lifeArea ?? this.lifeArea,
      needWantType: needWantType ?? this.needWantType,
      shop: shop ?? this.shop,
      link: link ?? this.link,
      note: note ?? this.note,
      linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
    );
  }
}
