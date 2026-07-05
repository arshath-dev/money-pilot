import 'package:flutter/foundation.dart';

@immutable
class TravelBookingModel {
  final String id;
  final String travelId;
  final String title;
  final String bookingType;
  final double amount;
  final DateTime bookingDate;
  final DateTime travelDate;
  final String paidStatus;
  final String? accountId;
  final String? linkedTransactionId;
  final String? attachmentPath;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const TravelBookingModel({
    required this.id,
    required this.travelId,
    required this.title,
    required this.bookingType,
    required this.amount,
    required this.bookingDate,
    required this.travelDate,
    required this.paidStatus,
    this.accountId,
    this.linkedTransactionId,
    this.attachmentPath,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  TravelBookingModel copyWith({
    String? id,
    String? travelId,
    String? title,
    String? bookingType,
    double? amount,
    DateTime? bookingDate,
    DateTime? travelDate,
    String? paidStatus,
    String? accountId,
    String? linkedTransactionId,
    String? attachmentPath,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return TravelBookingModel(
      id: id ?? this.id,
      travelId: travelId ?? this.travelId,
      title: title ?? this.title,
      bookingType: bookingType ?? this.bookingType,
      amount: amount ?? this.amount,
      bookingDate: bookingDate ?? this.bookingDate,
      travelDate: travelDate ?? this.travelDate,
      paidStatus: paidStatus ?? this.paidStatus,
      accountId: accountId ?? this.accountId,
      linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
      attachmentPath: attachmentPath ?? this.attachmentPath,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'travelId': travelId,
      'title': title,
      'bookingType': bookingType,
      'amount': amount,
      'bookingDate': bookingDate.toIso8601String(),
      'travelDate': travelDate.toIso8601String(),
      'paidStatus': paidStatus,
      'accountId': accountId,
      'linkedTransactionId': linkedTransactionId,
      'attachmentPath': attachmentPath,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }

  factory TravelBookingModel.fromMap(Map<String, dynamic> map) {
    return TravelBookingModel(
      id: map['id'] ?? '',
      travelId: map['travelId'] ?? '',
      title: map['title'] ?? '',
      bookingType: map['bookingType'] ?? 'other',
      amount: (map['amount'] ?? 0).toDouble(),
      bookingDate: DateTime.parse(map['bookingDate']),
      travelDate: DateTime.parse(map['travelDate']),
      paidStatus: map['paidStatus'] ?? 'unpaid',
      accountId: map['accountId'],
      linkedTransactionId: map['linkedTransactionId'],
      attachmentPath: map['attachmentPath'],
      note: map['note'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      deletedAt: map['deletedAt'] != null ? DateTime.parse(map['deletedAt']) : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TravelBookingModel &&
        other.id == id &&
        other.travelId == travelId &&
        other.title == title &&
        other.bookingType == bookingType &&
        other.amount == amount &&
        other.bookingDate == bookingDate &&
        other.travelDate == travelDate &&
        other.paidStatus == paidStatus &&
        other.accountId == accountId &&
        other.linkedTransactionId == linkedTransactionId &&
        other.attachmentPath == attachmentPath &&
        other.note == note &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.deletedAt == deletedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        travelId.hashCode ^
        title.hashCode ^
        bookingType.hashCode ^
        amount.hashCode ^
        bookingDate.hashCode ^
        travelDate.hashCode ^
        paidStatus.hashCode ^
        accountId.hashCode ^
        linkedTransactionId.hashCode ^
        attachmentPath.hashCode ^
        note.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        deletedAt.hashCode;
  }
}
