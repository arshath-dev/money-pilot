import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as drift;
import 'package:finance_manager/data/local/app_database.dart';
import 'package:finance_manager/data/repositories/providers.dart';
import '../services/vault_crypto_service.dart';
import '../models/vault_item_model.dart';

final vaultCryptoServiceProvider = Provider((ref) {
  final db = ref.watch(databaseProvider);
  return VaultCryptoService(db);
});

class SecureVaultState {
  final bool isSetup;
  final bool isUnlocked;
  final List<VaultItemModel> items; // Fetched without decryption for the list
  final String? error;
  final bool isLoading;

  SecureVaultState({
    this.isSetup = false,
    this.isUnlocked = false,
    this.items = const [],
    this.error,
    this.isLoading = true,
  });

  SecureVaultState copyWith({
    bool? isSetup,
    bool? isUnlocked,
    List<VaultItemModel>? items,
    String? error,
    bool? isLoading,
  }) {
    return SecureVaultState(
      isSetup: isSetup ?? this.isSetup,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      items: items ?? this.items,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SecureVaultNotifier extends StateNotifier<SecureVaultState> {
  final AppDatabase _db;
  final VaultCryptoService _crypto;

  SecureVaultNotifier(this._db, this._crypto) : super(SecureVaultState()) {
    _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true);
    final setup = await _crypto.isVaultSetup();
    
    if (!setup) {
      final itemsCount = (await _db.select(_db.secureVaultItems).get()).length;
      if (itemsCount > 0) {
        state = state.copyWith(
          isSetup: false,
          error: "RECOVERY_NEEDED", // We will use this flag in UI
          isLoading: false
        );
        return;
      }
    }
    
    state = state.copyWith(isSetup: setup, error: null, isLoading: false);
  }

  Future<void> setupVault(String masterPassword) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _crypto.setupVault(masterPassword);
      state = state.copyWith(isSetup: true, isUnlocked: true, isLoading: false);
      await loadItems();
    } catch (e) {
      state = state.copyWith(error: 'Failed to setup vault: $e', isLoading: false);
    }
  }

  Future<bool> biometricUnlock() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final success = _crypto.biometricUnlock();
      if (success) {
        state = state.copyWith(isUnlocked: true, isLoading: false);
        await loadItems();
      } else {
        state = state.copyWith(error: 'Biometric unlock failed', isLoading: false);
      }
      return success;
    } catch (e) {
      state = state.copyWith(error: 'Failed to unlock via biometric: $e', isLoading: false);
      return false;
    }
  }

  Future<bool> unlockVault(String masterPassword) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final success = await _crypto.unlockVault(masterPassword);
      if (success) {
        state = state.copyWith(isUnlocked: true, isLoading: false);
        await loadItems();
        return true;
      } else {
        state = state.copyWith(error: 'Incorrect master password', isLoading: false);
        return false;
      }
    } catch (e) {
      state = state.copyWith(error: 'Unlock failed: $e', isLoading: false);
      return false;
    }
  }

  void lockVault() {
    _crypto.lockVault();
    state = state.copyWith(isUnlocked: false, items: []);
  }

  Future<void> loadItems() async {
    if (!state.isUnlocked) return;
    
    final dbItems = await (_db.select(_db.secureVaultItems)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => drift.OrderingTerm.desc(t.createdAt)]))
        .get();

    final models = dbItems.map((e) => VaultItemModel.metadataFromDb(e)).toList();
    state = state.copyWith(items: models);
  }

  /// Get decrypted details for a specific item
  Future<VaultItemModel?> getDecryptedItem(String id) async {
    if (!state.isUnlocked) return null;
    
    final dbItem = await (_db.select(_db.secureVaultItems)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (dbItem == null) return null;

    try {
      final decryptedJson = await _crypto.decryptPayload(dbItem.encryptedPayload, dbItem.nonce, dbItem.mac);
      return VaultItemModel.fromDb(dbItem, decryptedJson);
    } catch (e) {
      return null;
    }
  }

  Future<void> saveItem(VaultItemModel item) async {
    if (!state.isUnlocked) throw Exception('Vault is locked');

    final payloadJson = item.privatePayloadJson;
    final encryptedString = await _crypto.encryptPayload(payloadJson);
    
    final dbItem = SecureVaultItemsCompanion.insert(
      id: item.id.isEmpty ? const Uuid().v4() : item.id,
      title: item.title,
      type: item.type,
      category: drift.Value(item.category),
      website: drift.Value(item.website),
      appName: drift.Value(item.appName),
      favorite: drift.Value(item.favorite),
      tagsJson: drift.Value(jsonEncode(item.tags)),
      passwordStrength: drift.Value(item.passwordStrength),
      lastPasswordChangeAt: drift.Value(item.lastPasswordChangeAt),
      createdAt: item.createdAt,
      updatedAt: DateTime.now(),
      encryptedPayload: encryptedString,
      nonce: '', // deprecated, bundled in encryptedPayload
      mac: '', // deprecated, bundled in encryptedPayload
    );

    await _db.into(_db.secureVaultItems).insertOnConflictUpdate(dbItem);
    await loadItems();
  }
  
  Future<void> deleteItem(String id) async {
    await (_db.update(_db.secureVaultItems)..where((t) => t.id.equals(id)))
        .write(SecureVaultItemsCompanion(deletedAt: drift.Value(DateTime.now())));
    await loadItems();
  }

  Future<bool> changeMasterPassword(String currentPassword, String newPassword) async {
    state = state.copyWith(isLoading: true);
    try {
      final success = await _crypto.changeMasterPassword(currentPassword, newPassword);
      if (success) {
        state = state.copyWith(isLoading: false, error: null);
        return true;
      } else {
        state = state.copyWith(isLoading: false, error: 'Current password is incorrect');
        return false;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<String?> exportEncryptedVault(String password) async {
    state = state.copyWith(isLoading: true);
    try {
      final unlocked = await _crypto.unlockVault(password);
      if (!unlocked) {
        state = state.copyWith(isLoading: false, error: 'Incorrect master password');
        return null;
      }
      
      final meta = await _db.select(_db.secureVaultMetadata).getSingle();
      final items = await (_db.select(_db.secureVaultItems)..where((t) => t.deletedAt.isNull())).get();
      
      final json = {
        "format": "moneypilot_secure_vault",
        "version": 1,
        "createdAt": DateTime.now().toIso8601String(),
        "metadata": {
          "kdfAlgorithm": meta.kdfAlgorithm,
          "kdfParamsJson": meta.kdfParamsJson,
          "salt": meta.salt,
          "encryptedVaultKey": meta.encryptedVaultKey,
          "vaultKeyNonce": meta.vaultKeyNonce,
          "vaultKeyMac": meta.vaultKeyMac,
        },
        "items": items.map((i) => {
          "id": i.id,
          "title": i.title,
          "type": i.type,
          "category": i.category,
          "website": i.website,
          "appName": i.appName,
          // Legacy rows keep nonce/mac in separate columns; bundle them so
          // every exported payload uses the "nonce:mac:cipher" format.
          "encryptedPayload": i.encryptedPayload.contains(':')
              ? i.encryptedPayload
              : '${i.nonce}:${i.mac}:${i.encryptedPayload}',
          "favorite": i.favorite,
          "tagsJson": i.tagsJson,
          "passwordStrength": i.passwordStrength,
          "lastPasswordChangeAt": i.lastPasswordChangeAt?.toIso8601String(),
          "createdAt": i.createdAt.toIso8601String(),
          "updatedAt": i.updatedAt.toIso8601String(),
        }).toList(),
      };
      
      state = state.copyWith(isLoading: false, error: null);
      return jsonEncode(json);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  Future<bool> importEncryptedVault(String jsonString, String backupPassword, bool replace) async {
    state = state.copyWith(isLoading: true);
    try {
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      if (map['format'] != 'moneypilot_secure_vault') {
        throw Exception('Invalid backup format');
      }

      final metaMap = map['metadata'] as Map<String, dynamic>;
      final itemsList = map['items'] as List<dynamic>;

      // Verify backup password
      final backupKey = await _crypto.deriveAndVerifyBackupKey(
        backupPassword,
        metaMap['salt'] as String,
        metaMap['encryptedVaultKey'] as String,
        metaMap['vaultKeyNonce'] as String,
        metaMap['vaultKeyMac'] as String,
      );

      if (backupKey == null) {
        state = state.copyWith(isLoading: false, error: 'Incorrect backup password');
        return false;
      }

      if (replace) {
        await resetVault(); // Clears all data
        // Set new metadata
        await _db.into(_db.secureVaultMetadata).insert(
          SecureVaultMetadataCompanion.insert(
            isSetup: const drift.Value(true),
            kdfAlgorithm: metaMap['kdfAlgorithm'] as String,
            kdfParamsJson: metaMap['kdfParamsJson'] as String,
            salt: metaMap['salt'] as String,
            encryptedVaultKey: metaMap['encryptedVaultKey'] as String,
            vaultKeyNonce: metaMap['vaultKeyNonce'] as String,
            vaultKeyMac: metaMap['vaultKeyMac'] as String,
            createdAt: drift.Value(DateTime.now()),
            updatedAt: drift.Value(DateTime.now()),
          )
        );
        
        // Import all items verbatim (since vault key is the same)
        for (final item in itemsList) {
          final iMap = item as Map<String, dynamic>;
          await _db.into(_db.secureVaultItems).insert(
            SecureVaultItemsCompanion.insert(
              id: iMap['id'] as String,
              title: iMap['title'] as String,
              type: iMap['type'] as String,
              category: drift.Value(iMap['category'] as String?),
              website: drift.Value(iMap['website'] as String?),
              appName: drift.Value(iMap['appName'] as String?),
              favorite: drift.Value(iMap['favorite'] as bool? ?? false),
              tagsJson: drift.Value(iMap['tagsJson'] as String? ?? '[]'),
              passwordStrength: drift.Value(iMap['passwordStrength'] as String?),
              lastPasswordChangeAt: drift.Value(iMap['lastPasswordChangeAt'] != null ? DateTime.parse(iMap['lastPasswordChangeAt'] as String) : null),
              createdAt: DateTime.parse(iMap['createdAt'] as String),
              updatedAt: DateTime.parse(iMap['updatedAt'] as String),
              encryptedPayload: iMap['encryptedPayload'] as String,
              nonce: '',
              mac: '',
            )
          );
        }
        final unlocked = await _crypto.unlockVault(backupPassword);
        state = state.copyWith(isSetup: true, isUnlocked: unlocked);
      } else {
        // Merge mode
        if (!state.isUnlocked) {
          throw Exception('Unlock current vault first before merging.');
        }

        for (final item in itemsList) {
          final iMap = item as Map<String, dynamic>;
          // Decrypt with backupKey
          final decryptedPayload = await _crypto.decryptPayloadWithKey(
            backupKey,
            iMap['encryptedPayload'] as String,
          );
          
          // Encrypt with current session key
          final newEncryptedPayload = await _crypto.encryptPayload(decryptedPayload);
          
          await _db.into(_db.secureVaultItems).insert(
            SecureVaultItemsCompanion.insert(
              id: const Uuid().v4(), // generate new ID to avoid collisions
              title: iMap['title'] as String,
              type: iMap['type'] as String,
              category: drift.Value(iMap['category'] as String?),
              website: drift.Value(iMap['website'] as String?),
              appName: drift.Value(iMap['appName'] as String?),
              favorite: drift.Value(iMap['favorite'] as bool? ?? false),
              tagsJson: drift.Value(iMap['tagsJson'] as String? ?? '[]'),
              passwordStrength: drift.Value(iMap['passwordStrength'] as String?),
              lastPasswordChangeAt: drift.Value(iMap['lastPasswordChangeAt'] != null ? DateTime.parse(iMap['lastPasswordChangeAt'] as String) : null),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
              encryptedPayload: newEncryptedPayload,
              nonce: '',
              mac: '',
            )
          );
        }
      }
      
      await loadItems();
      state = state.copyWith(isLoading: false, error: null);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Import failed: ${e.toString()}');
      return false;
    }
  }

  Future<void> resetVault() async {
    state = state.copyWith(isLoading: true);
    await _db.delete(_db.secureVaultItems).go();
    await _db.delete(_db.secureVaultMetadata).go();
    _crypto.lockVault();
    state = state.copyWith(
      isSetup: false,
      isUnlocked: false,
      items: [],
      error: null,
      isLoading: false,
    );
  }
}

final secureVaultProvider = StateNotifierProvider<SecureVaultNotifier, SecureVaultState>((ref) {
  final db = ref.watch(databaseProvider);
  final crypto = ref.watch(vaultCryptoServiceProvider);
  return SecureVaultNotifier(db, crypto);
});
