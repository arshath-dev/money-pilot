import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:go_router/go_router.dart';
import '../providers/secure_vault_provider.dart';
import '../providers/vault_lock_provider.dart';

class VaultExportScreen extends ConsumerStatefulWidget {
  const VaultExportScreen({super.key});

  @override
  ConsumerState<VaultExportScreen> createState() => _VaultExportScreenState();
}

class _VaultExportScreenState extends ConsumerState<VaultExportScreen> {
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isObscured = true;
  bool _isSubmitting = false;

  Future<void> _exportVault() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSubmitting = true);
    
    final jsonBackup = await ref.read(secureVaultProvider.notifier).exportEncryptedVault(
      _passwordController.text,
    );
    
    if (!mounted) return;

    if (jsonBackup != null) {
      try {
        final dir = await getApplicationDocumentsDirectory();
        final now = DateTime.now();
        final filename = 'moneypilot_secure_vault_backup_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.json';
        final file = File('${dir.path}/$filename');
        await file.writeAsString(jsonBackup);
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup exported successfully.'), backgroundColor: Colors.green),
        );
        
        // Show dialog with share options
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Export Successful'),
            content: Text('Backup saved locally at:\n${file.path}\n\nYou can also share this backup securely.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Close'),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  // The share sheet backgrounds the app; don't auto-lock for it.
                  ref.read(vaultLockProvider).runWithoutAutoLock(
                        () => SharePlus.instance.share(ShareParams(files: [XFile(file.path)], text: 'MoneyPilot Secure Vault Backup')),
                      );
                },
                icon: const Icon(Icons.share),
                label: const Text('Share Backup'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
              )
            ],
          ),
        ).then((_) {
          if (mounted) context.pop(); // Pop export screen
        });
        
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save file: $e'), backgroundColor: Colors.red),
        );
        setState(() => _isSubmitting = false);
      }
    } else {
      final error = ref.read(secureVaultProvider).error ?? 'Failed to export backup';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Export Vault Backup')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.file_download, size: 64, color: Colors.green),
                const SizedBox(height: 24),
                Text(
                  'Export Encrypted Backup',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'This backup will contain all your vault items in an encrypted format. You will need your master password to import it later.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                
                TextFormField(
                  controller: _passwordController,
                  obscureText: _isObscured,
                  decoration: InputDecoration(
                    labelText: 'Master Password',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(_isObscured ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _isObscured = !_isObscured),
                    ),
                  ),
                  validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
                  onFieldSubmitted: (_) => _exportVault(),
                ),
                const SizedBox(height: 32),
                
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _exportVault,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white))
                      : const Text('Export Backup'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
