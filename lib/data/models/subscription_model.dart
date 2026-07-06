class SubscriptionModel {
  final String id;
  final String name;
  final double amount;
  final DateTime nextRenewalDate;
  final String status;
  final String billingCycle;
  final String? note;
  final String accountId;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  SubscriptionModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.nextRenewalDate,
    required this.status,
    required this.billingCycle,
    this.note,
    required this.accountId,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  SubscriptionModel copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? nextRenewalDate,
    String? status,
    String? billingCycle,
    String? note,
    String? accountId,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return SubscriptionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      nextRenewalDate: nextRenewalDate ?? this.nextRenewalDate,
      status: status ?? this.status,
      billingCycle: billingCycle ?? this.billingCycle,
      note: note ?? this.note,
      accountId: accountId ?? this.accountId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
