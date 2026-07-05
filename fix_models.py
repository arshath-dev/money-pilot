import os

models_dir = r"lib\data\models"

wishlist = '''class WishlistModel {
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
}'''

bill = '''class BillModel {
  final String id;
  final String name;
  final double amount;
  final DateTime dueDate;
  final String status;
  final String frequency;
  final bool reminderEnabled;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  BillModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.status,
    required this.frequency,
    required this.reminderEnabled,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  BillModel copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? dueDate,
    String? status,
    String? frequency,
    bool? reminderEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return BillModel(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      frequency: frequency ?? this.frequency,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}'''

sub = '''class SubscriptionModel {
  final String id;
  final String name;
  final double amount;
  final DateTime nextRenewalDate;
  final String status;
  final String billingCycle;
  final String? note;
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
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}'''

pending = '''class PendingPaymentModel {
  final String id;
  final String name;
  final double originalAmount;
  final double remainingAmount;
  final String type;
  final String status;
  final String? personOrClient;
  final String? note;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  PendingPaymentModel({
    required this.id,
    required this.name,
    required this.originalAmount,
    required this.remainingAmount,
    required this.type,
    required this.status,
    this.personOrClient,
    this.note,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  PendingPaymentModel copyWith({
    String? id,
    String? name,
    double? originalAmount,
    double? remainingAmount,
    String? type,
    String? status,
    String? personOrClient,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return PendingPaymentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      originalAmount: originalAmount ?? this.originalAmount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      type: type ?? this.type,
      status: status ?? this.status,
      personOrClient: personOrClient ?? this.personOrClient,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}'''

invest = '''class InvestmentModel {
  final String id;
  final String title;
  final double investedAmount;
  final double currentValue;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  InvestmentModel({
    required this.id,
    required this.title,
    required this.investedAmount,
    required this.currentValue,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  InvestmentModel copyWith({
    String? id,
    String? title,
    double? investedAmount,
    double? currentValue,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return InvestmentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      investedAmount: investedAmount ?? this.investedAmount,
      currentValue: currentValue ?? this.currentValue,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}'''

with open(os.path.join(models_dir, 'wishlist_model.dart'), 'w') as f:
    f.write(wishlist)
with open(os.path.join(models_dir, 'bill_model.dart'), 'w') as f:
    f.write(bill)
with open(os.path.join(models_dir, 'subscription_model.dart'), 'w') as f:
    f.write(sub)
with open(os.path.join(models_dir, 'pending_payment_model.dart'), 'w') as f:
    f.write(pending)
with open(os.path.join(models_dir, 'investment_model.dart'), 'w') as f:
    f.write(invest)

print('Models rewritten successfully.')
