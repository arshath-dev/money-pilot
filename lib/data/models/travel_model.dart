import 'package:flutter/foundation.dart';

@immutable
class TravelModel {
  final String id;
  final String title;
  final String destination;
  final String tripType;
  final DateTime startDate;
  final DateTime endDate;
  final double budgetAmount;
  final int peopleCount;
  final String status;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const TravelModel({
    required this.id,
    required this.title,
    required this.destination,
    required this.tripType,
    required this.startDate,
    required this.endDate,
    required this.budgetAmount,
    required this.peopleCount,
    required this.status,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  TravelModel copyWith({
    String? id,
    String? title,
    String? destination,
    String? tripType,
    DateTime? startDate,
    DateTime? endDate,
    double? budgetAmount,
    int? peopleCount,
    String? status,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return TravelModel(
      id: id ?? this.id,
      title: title ?? this.title,
      destination: destination ?? this.destination,
      tripType: tripType ?? this.tripType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budgetAmount: budgetAmount ?? this.budgetAmount,
      peopleCount: peopleCount ?? this.peopleCount,
      status: status ?? this.status,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'destination': destination,
      'tripType': tripType,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'budgetAmount': budgetAmount,
      'peopleCount': peopleCount,
      'status': status,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }

  factory TravelModel.fromMap(Map<String, dynamic> map) {
    return TravelModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      destination: map['destination'] ?? '',
      tripType: map['tripType'] ?? 'other',
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      budgetAmount: (map['budgetAmount'] ?? 0).toDouble(),
      peopleCount: map['peopleCount']?.toInt() ?? 1,
      status: map['status'] ?? 'planned',
      note: map['note'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      deletedAt: map['deletedAt'] != null ? DateTime.parse(map['deletedAt']) : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TravelModel &&
        other.id == id &&
        other.title == title &&
        other.destination == destination &&
        other.tripType == tripType &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        other.budgetAmount == budgetAmount &&
        other.peopleCount == peopleCount &&
        other.status == status &&
        other.note == note &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.deletedAt == deletedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        destination.hashCode ^
        tripType.hashCode ^
        startDate.hashCode ^
        endDate.hashCode ^
        budgetAmount.hashCode ^
        peopleCount.hashCode ^
        status.hashCode ^
        note.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        deletedAt.hashCode;
  }
}
