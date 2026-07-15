import 'dart:convert';
import 'package:finance_manager/data/local/app_database.dart';

class VaultItemModel {
  final String id;
  final String title;
  final String type;
  final String? category;
  final String? website;
  final String? appName;
  final bool favorite;
  final List<String> tags;
  final String? passwordStrength;
  final DateTime? lastPasswordChangeAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  // Decrypted sensitive fields (held only in memory temporarily)
  final String? username;
  final String? password;
  final String? note;
  final List<String>? recoveryCodes;
  final Map<String, dynamic>? customFields;

  VaultItemModel({
    required this.id,
    required this.title,
    required this.type,
    this.category,
    this.website,
    this.appName,
    required this.favorite,
    required this.tags,
    this.passwordStrength,
    this.lastPasswordChangeAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.username,
    this.password,
    this.note,
    this.recoveryCodes,
    this.customFields,
  });

  /// Convert to JSON payload for encryption
  String get privatePayloadJson {
    final payload = {
      if (username != null) 'username': username,
      if (password != null) 'password': password,
      if (note != null) 'note': note,
      if (recoveryCodes != null) 'recoveryCodes': recoveryCodes,
      if (customFields != null) 'customFields': customFields,
    };
    return jsonEncode(payload);
  }

  /// Create model from Drift entity and decrypted payload
  factory VaultItemModel.fromDb(SecureVaultItem dbItem, String decryptedPayloadJson) {
    Map<String, dynamic> payload = {};
    if (decryptedPayloadJson.isNotEmpty) {
      try {
        payload = jsonDecode(decryptedPayloadJson);
      } catch (e) {
        // Handle bad json
      }
    }

    return VaultItemModel(
      id: dbItem.id,
      title: dbItem.title,
      type: dbItem.type,
      category: dbItem.category,
      website: dbItem.website,
      appName: dbItem.appName,
      favorite: dbItem.favorite,
      tags: List<String>.from(jsonDecode(dbItem.tagsJson)),
      passwordStrength: dbItem.passwordStrength,
      lastPasswordChangeAt: dbItem.lastPasswordChangeAt,
      createdAt: dbItem.createdAt,
      updatedAt: dbItem.updatedAt,
      deletedAt: dbItem.deletedAt,
      username: payload['username'],
      password: payload['password'],
      note: payload['note'],
      recoveryCodes: payload['recoveryCodes'] != null ? List<String>.from(payload['recoveryCodes']) : null,
      customFields: payload['customFields'],
    );
  }

  /// Create model just for listing (without decrypting payload)
  factory VaultItemModel.metadataFromDb(SecureVaultItem dbItem) {
    return VaultItemModel(
      id: dbItem.id,
      title: dbItem.title,
      type: dbItem.type,
      category: dbItem.category,
      website: dbItem.website,
      appName: dbItem.appName,
      favorite: dbItem.favorite,
      tags: List<String>.from(jsonDecode(dbItem.tagsJson)),
      passwordStrength: dbItem.passwordStrength,
      lastPasswordChangeAt: dbItem.lastPasswordChangeAt,
      createdAt: dbItem.createdAt,
      updatedAt: dbItem.updatedAt,
      deletedAt: dbItem.deletedAt,
    );
  }
}
