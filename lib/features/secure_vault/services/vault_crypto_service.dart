import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:finance_manager/data/local/app_database.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class VaultCryptoService {
  final AppDatabase _db;
  
  VaultCryptoService(this._db);

  // In-memory keys
  SecretKey? _sessionVaultKey; // Kept in memory for biometric re-unlock
  bool _isSoftLocked = true; // True when vault is locked but key is in memory

  bool get isVaultUnlocked => _sessionVaultKey != null && !_isSoftLocked;
  bool get canBiometricUnlock => _sessionVaultKey != null;

  /// Setup the vault for the first time.
  Future<void> setupVault(String masterPassword) async {
    final argon2 = Argon2id(
      memory: 65536,
      iterations: 3,
      parallelism: 4,
      hashLength: 32,
    );
    
    // Generate new Vault Key (256-bit)
    final aesGcm = AesGcm.with256bits();
    final vaultKey = await aesGcm.newSecretKey();
    
    // Generate Salt for Argon2id (16 bytes)
    final salt = _generateRandomBytes(16);
    
    // Derive KEK
    final kek = await argon2.deriveKeyFromPassword(
      password: masterPassword,
      nonce: salt,
    );
    
    // Encrypt Vault Key using KEK
    final vaultKeyBytes = await vaultKey.extractBytes();
    final encryptionNonce = aesGcm.newNonce();
    
    final secretBox = await aesGcm.encrypt(
      vaultKeyBytes,
      secretKey: kek,
      nonce: encryptionNonce,
    );

    // Save metadata in database
    await _db.into(_db.secureVaultMetadata).insert(
      SecureVaultMetadataCompanion.insert(
        isSetup: const drift.Value(true),
        kdfAlgorithm: 'argon2id',
        kdfParamsJson: jsonEncode({'memory': 65536, 'iterations': 3, 'parallelism': 4, 'hashLength': 32}),
        salt: base64Encode(salt),
        encryptedVaultKey: base64Encode(secretBox.cipherText),
        vaultKeyNonce: base64Encode(encryptionNonce),
        vaultKeyMac: base64Encode(secretBox.mac.bytes),
      ),
    );

    // Keep decrypted key in memory for current session
    _sessionVaultKey = vaultKey;
    _isSoftLocked = false;
  }

  /// Unlock the vault.
  Future<bool> unlockVault(String masterPassword) async {
    try {
      final metadataList = await _db.select(_db.secureVaultMetadata).get();
      if (metadataList.isEmpty) return false;
      
      final metadata = metadataList.first;

      final salt = base64Decode(metadata.salt);
      final nonce = base64Decode(metadata.vaultKeyNonce);
      final macBytes = base64Decode(metadata.vaultKeyMac);
      final cipherText = base64Decode(metadata.encryptedVaultKey);

      final argon2 = Argon2id(
        memory: 65536,
        iterations: 3,
        parallelism: 4,
        hashLength: 32,
      );

      // Derive KEK
      final kek = await argon2.deriveKeyFromPassword(
        password: masterPassword,
        nonce: salt,
      );

      final aesGcm = AesGcm.with256bits();
      final secretBox = SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes));

      final vaultKeyBytes = await aesGcm.decrypt(
        secretBox,
        secretKey: kek,
      );

      _sessionVaultKey = SecretKey(vaultKeyBytes);
      _isSoftLocked = false;
      return true;
    } catch (e) {
      // Decryption failed (wrong password)
      return false;
    }
  }

  /// Unlock via biometric (requires session key)
  bool biometricUnlock() {
    if (_sessionVaultKey != null) {
      _isSoftLocked = false;
      return true;
    }
    return false;
  }

  /// Older builds stored the encrypted vault key in flutter_secure_storage.
  /// Move it into the metadata table so existing vaults keep working.
  Future<void> migrateLegacyMetadataIfNeeded() async {
    final existing = await _db.select(_db.secureVaultMetadata).get();
    if (existing.isNotEmpty) return;
    try {
      const storage = FlutterSecureStorage();
      final salt = await storage.read(key: 'vault_master_salt');
      final nonce = await storage.read(key: 'vault_key_nonce');
      final mac = await storage.read(key: 'vault_key_mac');
      final cipher = await storage.read(key: 'vault_encrypted_key');
      if (salt == null || nonce == null || mac == null || cipher == null) return;
      await _db.into(_db.secureVaultMetadata).insert(
        SecureVaultMetadataCompanion.insert(
          isSetup: const drift.Value(true),
          kdfAlgorithm: 'argon2id',
          kdfParamsJson: jsonEncode({'memory': 65536, 'iterations': 3, 'parallelism': 4, 'hashLength': 32}),
          salt: salt,
          encryptedVaultKey: cipher,
          vaultKeyNonce: nonce,
          vaultKeyMac: mac,
        ),
      );
      // Remove the legacy copy so a later vault reset can't resurrect it.
      for (final k in ['vault_master_salt', 'vault_key_nonce', 'vault_key_mac', 'vault_encrypted_key']) {
        await storage.delete(key: k);
      }
    } catch (_) {
      // Secure storage unavailable on this platform; nothing to migrate.
    }
  }

  /// Check if vault is already setup
  Future<bool> isVaultSetup() async {
    await migrateLegacyMetadataIfNeeded();
    final metadataList = await _db.select(_db.secureVaultMetadata).get();
    return metadataList.isNotEmpty && metadataList.first.isSetup;
  }
  
  /// Check if biometric is enabled
  Future<bool> isBiometricEnabled() async {
    final metadataList = await _db.select(_db.secureVaultMetadata).get();
    if (metadataList.isEmpty) return false;
    return metadataList.first.biometricEnabled;
  }
  
  /// Set biometric enabled
  Future<void> setBiometricEnabled(bool enabled) async {
    final metadataList = await _db.select(_db.secureVaultMetadata).get();
    if (metadataList.isEmpty) return;
    
    await (_db.update(_db.secureVaultMetadata)..where((t) => t.id.equals(metadataList.first.id)))
        .write(SecureVaultMetadataCompanion(biometricEnabled: drift.Value(enabled)));
  }

  /// Lock the vault by soft locking.
  void lockVault() {
    _isSoftLocked = true;
  }

  /// Encrypt a string payload (e.g. JSON of item details).
  Future<String> encryptPayload(String jsonPayload) async {
    if (!isVaultUnlocked) throw Exception("Vault is locked");

    final aesGcm = AesGcm.with256bits();
    final nonce = aesGcm.newNonce();
    
    final payloadBytes = utf8.encode(jsonPayload);
    final secretBox = await aesGcm.encrypt(
      payloadBytes,
      secretKey: _sessionVaultKey!,
      nonce: nonce,
    );

    // Format: base64(nonce):base64(mac):base64(cipherText)
    final nonceB64 = base64Encode(nonce);
    final macB64 = base64Encode(secretBox.mac.bytes);
    final cipherB64 = base64Encode(secretBox.cipherText);

    return "$nonceB64:$macB64:$cipherB64";
  }

  /// Decrypt a string payload
  Future<String> decryptPayload(String encryptedString, [String? legacyNonce, String? legacyMac]) async {
    if (!isVaultUnlocked) throw Exception("Vault is locked");

    List<int> nonce;
    List<int> macBytes;
    List<int> cipherText;

    if (encryptedString.contains(':')) {
      final parts = encryptedString.split(':');
      if (parts.length != 3) throw Exception("Invalid encrypted payload format");
      nonce = base64Decode(parts[0]);
      macBytes = base64Decode(parts[1]);
      cipherText = base64Decode(parts[2]);
    } else {
      if (legacyNonce == null || legacyMac == null) throw Exception("Legacy items require nonce and mac");
      nonce = base64Decode(legacyNonce);
      macBytes = base64Decode(legacyMac);
      cipherText = base64Decode(encryptedString);
    }

    final aesGcm = AesGcm.with256bits();
    final secretBox = SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes));

    final decryptedBytes = await aesGcm.decrypt(
      secretBox,
      secretKey: _sessionVaultKey!,
    );

    return utf8.decode(decryptedBytes);
  }

  /// Helper to generate random bytes
  List<int> _generateRandomBytes(int length) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256));
  }
  
  /// Change Master Password
  Future<bool> changeMasterPassword(String oldPassword, String newPassword) async {
    final unlocked = await unlockVault(oldPassword);
    if (!unlocked || !isVaultUnlocked) {
      return false; // Wrong old password
    }

    final metadataList = await _db.select(_db.secureVaultMetadata).get();
    if (metadataList.isEmpty) return false;
    final metadataId = metadataList.first.id;

    final argon2 = Argon2id(
      memory: 65536,
      iterations: 3,
      parallelism: 4,
      hashLength: 32,
    );
    
    final salt = _generateRandomBytes(16);
    
    // Derive NEW KEK
    final newKek = await argon2.deriveKeyFromPassword(
      password: newPassword,
      nonce: salt,
    );
    
    // Encrypt existing Vault Key using NEW KEK
    final aesGcm = AesGcm.with256bits();
    final vaultKeyBytes = await _sessionVaultKey!.extractBytes();
    final encryptionNonce = aesGcm.newNonce();
    
    final secretBox = await aesGcm.encrypt(
      vaultKeyBytes,
      secretKey: newKek,
      nonce: encryptionNonce,
    );

    await (_db.update(_db.secureVaultMetadata)..where((t) => t.id.equals(metadataId)))
        .write(SecureVaultMetadataCompanion(
          salt: drift.Value(base64Encode(salt)),
          vaultKeyNonce: drift.Value(base64Encode(encryptionNonce)),
          vaultKeyMac: drift.Value(base64Encode(secretBox.mac.bytes)),
          encryptedVaultKey: drift.Value(base64Encode(secretBox.cipherText)),
        ));
    
    return true;
  }

  Future<SecretKey?> deriveAndVerifyBackupKey(
    String password,
    String salt64,
    String encryptedVaultKey64,
    String vaultKeyNonce64,
    String vaultKeyMac64,
  ) async {
    try {
      final argon2 = Argon2id(
        memory: 65536,
        iterations: 3,
        parallelism: 4,
        hashLength: 32,
      );

      final salt = base64Decode(salt64);
      final kek = await argon2.deriveKeyFromPassword(
        password: password,
        nonce: salt,
      );

      final aesGcm = AesGcm.with256bits();
      final secretBox = SecretBox(
        base64Decode(encryptedVaultKey64),
        nonce: base64Decode(vaultKeyNonce64),
        mac: Mac(base64Decode(vaultKeyMac64)),
      );

      final vaultKeyBytes = await aesGcm.decrypt(secretBox, secretKey: kek);
      return SecretKey(vaultKeyBytes);
    } catch (e) {
      return null;
    }
  }

  Future<String> decryptPayloadWithKey(SecretKey key, String encryptedPayload) async {
    // Same "nonce:mac:cipher" base64 format produced by [encryptPayload].
    final parts = encryptedPayload.split(':');
    if (parts.length != 3) throw Exception('Invalid encrypted payload format');
    final aesGcm = AesGcm.with256bits();
    final secretBox = SecretBox(
      base64Decode(parts[2]),
      nonce: base64Decode(parts[0]),
      mac: Mac(base64Decode(parts[1])),
    );
    final decryptedBytes = await aesGcm.decrypt(secretBox, secretKey: key);
    return utf8.decode(decryptedBytes);
  }
}
