import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as drift;
import 'package:finance_manager/data/local/app_database.dart';
import 'package:finance_manager/data/repositories/providers.dart';
import '../services/vault_crypto_service.dart';
import '../models/vault_item_model.dart';

final vaultCryptoServiceProvider = Provider((ref) => VaultCryptoService());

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
    state = state.copyWith(isSetup: setup, isLoading: false);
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
    final encryptedData = await _crypto.encryptPayload(payloadJson);
    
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
      encryptedPayload: encryptedData['cipherText']!,
      nonce: encryptedData['nonce']!,
      mac: encryptedData['mac']!,
    );

    await _db.into(_db.secureVaultItems).insertOnConflictUpdate(dbItem);
    await loadItems();
  }
  
  Future<void> deleteItem(String id) async {
    await (_db.update(_db.secureVaultItems)..where((t) => t.id.equals(id)))
        .write(SecureVaultItemsCompanion(deletedAt: drift.Value(DateTime.now())));
    await loadItems();
  }
}

final secureVaultProvider = StateNotifierProvider<SecureVaultNotifier, SecureVaultState>((ref) {
  final db = ref.watch(databaseProvider);
  final crypto = ref.watch(vaultCryptoServiceProvider);
  return SecureVaultNotifier(db, crypto);
});
