import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class VaultCryptoService {
  final _secureStorage = const FlutterSecureStorage();
  
  // Storage Keys for Vault Metadata
  static const _keySalt = 'vault_master_salt';
  static const _keyNonce = 'vault_key_nonce';
  static const _keyMac = 'vault_key_mac';
  static const _keyEncryptedVaultKey = 'vault_encrypted_key';

  // In-memory decrypted Vault Key. Null when locked.
  SecretKey? _decryptedVaultKey;

  bool get isVaultUnlocked => _decryptedVaultKey != null;

  /// Setup the vault for the first time.
  /// 1. Generate a random Vault Key.
  /// 2. Derive KEK from masterPassword + random salt.
  /// 3. Encrypt Vault Key with KEK.
  /// 4. Save salt, nonce, mac, encryptedVaultKey securely.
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

    // Store in Secure Storage
    await _secureStorage.write(key: _keySalt, value: base64Encode(salt));
    await _secureStorage.write(key: _keyNonce, value: base64Encode(encryptionNonce));
    await _secureStorage.write(key: _keyMac, value: base64Encode(secretBox.mac.bytes));
    await _secureStorage.write(key: _keyEncryptedVaultKey, value: base64Encode(secretBox.cipherText));

    // Keep decrypted key in memory for current session
    _decryptedVaultKey = vaultKey;
  }

  /// Unlock the vault.
  /// 1. Read metadata.
  /// 2. Derive KEK from masterPassword + saved salt.
  /// 3. Decrypt Vault Key with KEK.
  /// 4. Store Vault Key in memory.
  Future<bool> unlockVault(String masterPassword) async {
    try {
      final saltStr = await _secureStorage.read(key: _keySalt);
      final nonceStr = await _secureStorage.read(key: _keyNonce);
      final macStr = await _secureStorage.read(key: _keyMac);
      final cipherStr = await _secureStorage.read(key: _keyEncryptedVaultKey);

      if (saltStr == null || nonceStr == null || macStr == null || cipherStr == null) {
        return false; // Vault not setup
      }

      final salt = base64Decode(saltStr);
      final nonce = base64Decode(nonceStr);
      final macBytes = base64Decode(macStr);
      final cipherText = base64Decode(cipherStr);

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

      _decryptedVaultKey = SecretKey(vaultKeyBytes);
      return true;
    } catch (e) {
      // Decryption failed (wrong password)
      return false;
    }
  }

  /// Check if vault is already setup
  Future<bool> isVaultSetup() async {
    final salt = await _secureStorage.read(key: _keySalt);
    return salt != null;
  }

  /// Lock the vault by clearing the key from memory.
  void lockVault() {
    _decryptedVaultKey = null;
  }

  /// Encrypt a string payload (e.g. JSON of item details).
  /// Returns a map with 'cipherText', 'nonce', and 'mac' as base64 strings.
  Future<Map<String, String>> encryptPayload(String plaintext) async {
    if (_decryptedVaultKey == null) {
      throw Exception('Vault is locked');
    }

    final aesGcm = AesGcm.with256bits();
    final nonce = aesGcm.newNonce();
    
    final secretBox = await aesGcm.encrypt(
      utf8.encode(plaintext),
      secretKey: _decryptedVaultKey!,
      nonce: nonce,
    );

    return {
      'cipherText': base64Encode(secretBox.cipherText),
      'nonce': base64Encode(nonce),
      'mac': base64Encode(secretBox.mac.bytes),
    };
  }

  /// Decrypt a payload.
  Future<String> decryptPayload(String cipherTextBase64, String nonceBase64, String macBase64) async {
    if (_decryptedVaultKey == null) {
      throw Exception('Vault is locked');
    }

    final aesGcm = AesGcm.with256bits();
    final secretBox = SecretBox(
      base64Decode(cipherTextBase64),
      nonce: base64Decode(nonceBase64),
      mac: Mac(base64Decode(macBase64)),
    );

    final clearTextBytes = await aesGcm.decrypt(
      secretBox,
      secretKey: _decryptedVaultKey!,
    );

    return utf8.decode(clearTextBytes);
  }

  /// Helper to generate random bytes
  List<int> _generateRandomBytes(int length) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256));
  }
  
  /// Change Master Password
  Future<bool> changeMasterPassword(String oldPassword, String newPassword) async {
    final unlocked = await unlockVault(oldPassword);
    if (!unlocked || _decryptedVaultKey == null) {
      return false; // Wrong old password
    }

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
    final vaultKeyBytes = await _decryptedVaultKey!.extractBytes();
    final encryptionNonce = aesGcm.newNonce();
    
    final secretBox = await aesGcm.encrypt(
      vaultKeyBytes,
      secretKey: newKek,
      nonce: encryptionNonce,
    );

    // Update Secure Storage
    await _secureStorage.write(key: _keySalt, value: base64Encode(salt));
    await _secureStorage.write(key: _keyNonce, value: base64Encode(encryptionNonce));
    await _secureStorage.write(key: _keyMac, value: base64Encode(secretBox.mac.bytes));
    await _secureStorage.write(key: _keyEncryptedVaultKey, value: base64Encode(secretBox.cipherText));
    
    return true;
  }
}
