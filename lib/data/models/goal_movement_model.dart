class GoalMovementModel {
  final String id;
  final String goalId;
  final double amount;
  final String type; // contribution, withdrawal
  final DateTime date;
  
  GoalMovementModel({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.type,
    required this.date,
  });

  GoalMovementModel copyWith({
    String? id,
    String? goalId,
    double? amount,
    String? type,
    DateTime? date,
  }) {
    return GoalMovementModel(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      date: date ?? this.date,
    );
  }
}
