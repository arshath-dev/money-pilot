class BillModel {
  final String id;
  final String name;
  final double amount;
  final DateTime dueDate;
  final String status;
  final String frequency;
  final bool reminderEnabled;
  final String accountId;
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
    required this.accountId,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  /// 'paid', 'overdue' (due date has passed) or 'upcoming', for display.
  /// Nothing stores 'overdue', so it is worked out from the due date.
  String get displayStatus {
    if (status == 'paid') return 'paid';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return dueDate.isBefore(today) ? 'overdue' : 'upcoming';
  }

  BillModel copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? dueDate,
    String? status,
    String? frequency,
    bool? reminderEnabled,
    String? accountId,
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
      accountId: accountId ?? this.accountId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
