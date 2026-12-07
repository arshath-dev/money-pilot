import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/secure_vault_provider.dart';
import '../../../core/utils/navigation_utils.dart';

class VaultSettingsScreen extends ConsumerStatefulWidget {
  const VaultSettingsScreen({super.key});

  @override
  ConsumerState<VaultSettingsScreen> createState() => _VaultSettingsScreenState();
}

class _VaultSettingsScreenState extends ConsumerState<VaultSettingsScreen> {
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSettings();
    });
  }

  Future<void> _loadSettings() async {
    final cryptoService = ref.read(vaultCryptoServiceProvider);
    final enabled = await cryptoService.isBiometricEnabled();
    if (mounted) {
      setState(() => _biometricEnabled = enabled);
    }
  }

  Future<void> _toggleBiometric(bool enable) async {
    final cryptoService = ref.read(vaultCryptoServiceProvider);
    await cryptoService.setBiometricEnabled(enable);
    setState(() => _biometricEnabled = enable);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) NavigationUtils.safePopOrGo(context, '/secure-vault');
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Vault Settings'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => NavigationUtils.safePopOrGo(context, '/secure-vault'),
          ),
        ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Biometric Unlock'),
            subtitle: const Text('Use fingerprint/face to unlock the vault during session'),
            value: _biometricEnabled,
            onChanged: _toggleBiometric,
          ),
          ListTile(
            title: const Text('Change Master Password'),
            leading: const Icon(Icons.password),
            onTap: () {
              context.push('/secure-vault/change-password');
            },
          ),
          ListTile(
            title: const Text('Export Encrypted Vault'),
            subtitle: const Text('Creates a backup file'),
            leading: const Icon(Icons.file_download),
            onTap: () {
              context.push('/secure-vault/export');
            },
          ),
          ListTile(
            title: const Text('Import Vault Backup'),
            leading: const Icon(Icons.file_upload),
            onTap: () {
              context.push('/secure-vault/import');
            },
          ),
        ],
      ),
    ));
  }
}
