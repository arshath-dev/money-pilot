import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../providers/secure_vault_provider.dart';

class VaultSettingsScreen extends ConsumerStatefulWidget {
  const VaultSettingsScreen({super.key});

  @override
  ConsumerState<VaultSettingsScreen> createState() => _VaultSettingsScreenState();
}

class _VaultSettingsScreenState extends ConsumerState<VaultSettingsScreen> {
  final _secureStorage = const FlutterSecureStorage();
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final bioStr = await _secureStorage.read(key: 'vault_biometric_enabled');
    if (mounted) {
      setState(() => _biometricEnabled = bioStr == 'true');
    }
  }

  Future<void> _toggleBiometric(bool enable) async {
    if (enable) {
      // Need master password to cache it for biometric unlock
      final pwdController = TextEditingController();
      final authed = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Enable Biometrics'),
          content: TextField(
            controller: pwdController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Confirm Master Password'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                final success = await ref.read(secureVaultProvider.notifier).unlockVault(pwdController.text);
                Navigator.pop(c, success);
              }, 
              child: const Text('Verify'),
            ),
          ],
        ),
      );

      if (authed == true) {
        await _secureStorage.write(key: 'vault_biometric_enabled', value: 'true');
        await _secureStorage.write(key: 'vault_master_password_bio', value: pwdController.text);
        setState(() => _biometricEnabled = true);
      }
    } else {
      await _secureStorage.delete(key: 'vault_biometric_enabled');
      await _secureStorage.delete(key: 'vault_master_password_bio');
      setState(() => _biometricEnabled = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vault Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Biometric Unlock'),
            subtitle: const Text('Use fingerprint/face to unlock the vault'),
            value: _biometricEnabled,
            onChanged: _toggleBiometric,
          ),
          ListTile(
            title: const Text('Change Master Password'),
            leading: const Icon(Icons.password),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not implemented yet')));
            },
          ),
          ListTile(
            title: const Text('Export Encrypted Vault'),
            subtitle: const Text('Creates a backup file'),
            leading: const Icon(Icons.file_download),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not implemented yet')));
            },
          ),
          ListTile(
            title: const Text('Import Vault Backup'),
            leading: const Icon(Icons.file_upload),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not implemented yet')));
            },
          ),
        ],
      ),
    );
  }
}
