class ProjectModel {
  final String id;
  final String clientId;
  final String title;
  final String status;
  final DateTime? startDate;
  final DateTime? endDate;
  final double budgetAmount;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  ProjectModel({
    required this.id,
    required this.clientId,
    required this.title,
    required this.status,
    this.startDate,
    this.endDate,
    required this.budgetAmount,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  ProjectModel copyWith({
    String? id,
    String? clientId,
    String? title,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
    double? budgetAmount,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      title: title ?? this.title,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budgetAmount: budgetAmount ?? this.budgetAmount,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
