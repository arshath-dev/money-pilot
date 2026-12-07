import 'package:drift/drift.dart' as drift;
import '../../../../data/local/app_database.dart';

class BusinessFollowupModel {
  final String id;
  final String title;
  final String? description;
  final String? linkedClientId;
  final String? linkedProjectId;
  final DateTime? dueDate;
  final String status; // pending, completed, missed, cancelled
  final String priority; // low, medium, high, urgent
  final String type; // call, message, payment, meeting, proposal, requirement, delivery, support, other
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final DateTime? deletedAt;

  BusinessFollowupModel({
    required this.id,
    required this.title,
    this.description,
    this.linkedClientId,
    this.linkedProjectId,
    this.dueDate,
    required this.status,
    required this.priority,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.deletedAt,
  });

  bool get isPending => status == 'pending';
  bool get isCompleted => status == 'completed';
  
  bool get isOverdue {
    if (dueDate == null || status != 'pending' || deletedAt != null) return false;
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final dueStart = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return dueStart.isBefore(todayStart);
  }
  
  bool get isDueToday {
    if (dueDate == null || status != 'pending' || deletedAt != null) return false;
    final today = DateTime.now();
    return dueDate!.year == today.year && 
           dueDate!.month == today.month && 
           dueDate!.day == today.day;
  }

  String get priorityLabel {
    switch (priority) {
      case 'urgent': return 'Urgent';
      case 'high': return 'High';
      case 'medium': return 'Medium';
      case 'low': return 'Low';
      default: return priority.substring(0, 1).toUpperCase() + priority.substring(1);
    }
  }

  String get typeLabel {
    switch (type) {
      case 'call': return 'Call';
      case 'message': return 'Message';
      case 'payment': return 'Payment';
      case 'meeting': return 'Meeting';
      case 'proposal': return 'Proposal';
      case 'requirement': return 'Requirement';
      case 'delivery': return 'Delivery';
      case 'support': return 'Support';
      default: return 'Other';
    }
  }

  String get statusLabel {
    switch (status) {
      case 'pending': return 'Pending';
      case 'completed': return 'Completed';
      case 'missed': return 'Missed';
      case 'cancelled': return 'Cancelled';
      default: return status.substring(0, 1).toUpperCase() + status.substring(1);
    }
  }

  factory BusinessFollowupModel.fromData(BusinessFollowup data) {
    return BusinessFollowupModel(
      id: data.id,
      title: data.title,
      description: data.description,
      linkedClientId: data.linkedClientId,
      linkedProjectId: data.linkedProjectId,
      dueDate: data.dueDate,
      status: data.status,
      priority: data.priority,
      type: data.type,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      completedAt: data.completedAt,
      deletedAt: data.deletedAt,
    );
  }

  BusinessFollowupsCompanion toCompanion() {
    return BusinessFollowupsCompanion(
      id: drift.Value(id),
      title: drift.Value(title),
      description: drift.Value(description),
      linkedClientId: drift.Value(linkedClientId),
      linkedProjectId: drift.Value(linkedProjectId),
      dueDate: drift.Value(dueDate),
      status: drift.Value(status),
      priority: drift.Value(priority),
      type: drift.Value(type),
      createdAt: drift.Value(createdAt),
      updatedAt: drift.Value(updatedAt),
      completedAt: drift.Value(completedAt),
      deletedAt: drift.Value(deletedAt),
    );
  }

  BusinessFollowupModel copyWith({
    String? id,
    String? title,
    String? description,
    String? linkedClientId,
    String? linkedProjectId,
    DateTime? dueDate,
    String? status,
    String? priority,
    String? type,
    DateTime? updatedAt,
    DateTime? completedAt,
    DateTime? deletedAt,
  }) {
    return BusinessFollowupModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      linkedClientId: linkedClientId ?? this.linkedClientId,
      linkedProjectId: linkedProjectId ?? this.linkedProjectId,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      type: type ?? this.type,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
