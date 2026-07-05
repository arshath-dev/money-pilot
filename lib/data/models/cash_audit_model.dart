class CashAuditModel {
  final String id;
  final String accountId;
  final DateTime auditDate;
  final double expectedCash;
  final double actualCash;
  final double difference;
  final String? linkedTransactionId;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  CashAuditModel({
    required this.id,
    required this.accountId,
    required this.auditDate,
    required this.expectedCash,
    required this.actualCash,
    required this.difference,
    this.linkedTransactionId,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  CashAuditModel copyWith({
    String? id,
    String? accountId,
    DateTime? auditDate,
    double? expectedCash,
    double? actualCash,
    double? difference,
    String? linkedTransactionId,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CashAuditModel(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      auditDate: auditDate ?? this.auditDate,
      expectedCash: expectedCash ?? this.expectedCash,
      actualCash: actualCash ?? this.actualCash,
      difference: difference ?? this.difference,
      linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
