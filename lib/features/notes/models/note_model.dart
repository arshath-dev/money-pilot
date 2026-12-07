import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import '../../../data/local/app_database.dart';

class NoteModel {
  final String id;
  final String title;
  final String content;
  final String type; // general, finance, business, client, project, idea, reminder, meeting, personal
  final String? category;
  final String priority; // low, medium, high, urgent
  final String status; // open, done, archived
  final bool pinned;
  final bool favorite;
  final DateTime? reminderAt;
  
  final String? linkedClientId;
  final String? linkedProjectId;
  final String? linkedTransactionId;
  final String? linkedPendingPaymentId;
  final String? linkedSubscriptionId;
  final String? linkedWishlistId;
  final String? linkedTravelId;
  final String? linkedAccountId;
  final String? linkedPersonName;
  
  final List<String> tags;
  
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    this.category,
    required this.priority,
    required this.status,
    required this.pinned,
    required this.favorite,
    this.reminderAt,
    this.linkedClientId,
    this.linkedProjectId,
    this.linkedTransactionId,
    this.linkedPendingPaymentId,
    this.linkedSubscriptionId,
    this.linkedWishlistId,
    this.linkedTravelId,
    this.linkedAccountId,
    this.linkedPersonName,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory NoteModel.fromData(Note data) {
    return NoteModel(
      id: data.id,
      title: data.title,
      content: data.content,
      type: data.type,
      category: data.category,
      priority: data.priority,
      status: data.status,
      pinned: data.pinned,
      favorite: data.favorite,
      reminderAt: data.reminderAt,
      linkedClientId: data.linkedClientId,
      linkedProjectId: data.linkedProjectId,
      linkedTransactionId: data.linkedTransactionId,
      linkedPendingPaymentId: data.linkedPendingPaymentId,
      linkedSubscriptionId: data.linkedSubscriptionId,
      linkedWishlistId: data.linkedWishlistId,
      linkedTravelId: data.linkedTravelId,
      linkedAccountId: data.linkedAccountId,
      linkedPersonName: data.linkedPersonName,
      tags: List<String>.from(jsonDecode(data.tagsJson)),
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  NotesCompanion toCompanion() {
    return NotesCompanion.insert(
      id: id,
      title: title,
      content: content,
      type: type,
      category: category == null ? const drift.Value.absent() : drift.Value(category),
      priority: drift.Value(priority),
      status: drift.Value(status),
      pinned: drift.Value(pinned),
      favorite: drift.Value(favorite),
      reminderAt: reminderAt == null ? const drift.Value.absent() : drift.Value(reminderAt),
      linkedClientId: linkedClientId == null ? const drift.Value.absent() : drift.Value(linkedClientId),
      linkedProjectId: linkedProjectId == null ? const drift.Value.absent() : drift.Value(linkedProjectId),
      linkedTransactionId: linkedTransactionId == null ? const drift.Value.absent() : drift.Value(linkedTransactionId),
      linkedPendingPaymentId: linkedPendingPaymentId == null ? const drift.Value.absent() : drift.Value(linkedPendingPaymentId),
      linkedSubscriptionId: linkedSubscriptionId == null ? const drift.Value.absent() : drift.Value(linkedSubscriptionId),
      linkedWishlistId: linkedWishlistId == null ? const drift.Value.absent() : drift.Value(linkedWishlistId),
      linkedTravelId: linkedTravelId == null ? const drift.Value.absent() : drift.Value(linkedTravelId),
      linkedAccountId: linkedAccountId == null ? const drift.Value.absent() : drift.Value(linkedAccountId),
      linkedPersonName: linkedPersonName == null ? const drift.Value.absent() : drift.Value(linkedPersonName),
      tagsJson: drift.Value(jsonEncode(tags)),
      createdAt: createdAt,
      updatedAt: updatedAt,
      deletedAt: deletedAt == null ? const drift.Value.absent() : drift.Value(deletedAt),
    );
  }

  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    String? type,
    String? category,
    String? priority,
    String? status,
    bool? pinned,
    bool? favorite,
    DateTime? reminderAt,
    String? linkedClientId,
    String? linkedProjectId,
    String? linkedTransactionId,
    String? linkedPendingPaymentId,
    String? linkedSubscriptionId,
    String? linkedWishlistId,
    String? linkedTravelId,
    String? linkedAccountId,
    String? linkedPersonName,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      pinned: pinned ?? this.pinned,
      favorite: favorite ?? this.favorite,
      reminderAt: reminderAt ?? this.reminderAt,
      linkedClientId: linkedClientId ?? this.linkedClientId,
      linkedProjectId: linkedProjectId ?? this.linkedProjectId,
      linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
      linkedPendingPaymentId: linkedPendingPaymentId ?? this.linkedPendingPaymentId,
      linkedSubscriptionId: linkedSubscriptionId ?? this.linkedSubscriptionId,
      linkedWishlistId: linkedWishlistId ?? this.linkedWishlistId,
      linkedTravelId: linkedTravelId ?? this.linkedTravelId,
      linkedAccountId: linkedAccountId ?? this.linkedAccountId,
      linkedPersonName: linkedPersonName ?? this.linkedPersonName,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
