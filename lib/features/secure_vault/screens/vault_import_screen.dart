import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import '../providers/secure_vault_provider.dart';
import '../providers/vault_lock_provider.dart';

class VaultImportScreen extends ConsumerStatefulWidget {
  const VaultImportScreen({super.key});

  @override
  ConsumerState<VaultImportScreen> createState() => _VaultImportScreenState();
}

class _VaultImportScreenState extends ConsumerState<VaultImportScreen> {
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  File? _selectedFile;
  bool _isObscured = true;
  bool _isSubmitting = false;
  bool _isReplaceMode = false;

  Future<void> _pickFile() async {
    // The picker backgrounds the app; don't let that auto-lock the vault.
    final result = await ref.read(vaultLockProvider).runWithoutAutoLock(
          () => FilePicker.platform.pickFiles(
            type: FileType.custom,
            allowedExtensions: ['json'],
          ),
        );

    if (!mounted) return;
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
      });
    }
  }

  Future<void> _importVault() async {
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a backup file to import.')),
      );
      return;
    }
    
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSubmitting = true);
    
    try {
      final jsonString = await _selectedFile!.readAsString();
      
      final success = await ref.read(secureVaultProvider.notifier).importEncryptedVault(
        jsonString,
        _passwordController.text,
        _isReplaceMode,
      );
      
      if (!mounted) return;
  
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup imported successfully.'), backgroundColor: Colors.green),
        );
        context.go('/secure-vault'); // Go back to root of vault to see items
      } else {
        final error = ref.read(secureVaultProvider).error ?? 'Failed to import backup';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
        setState(() => _isSubmitting = false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to read file: $e'), backgroundColor: Colors.red),
        );
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import Vault Backup')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.file_upload, size: 64, color: Colors.green),
                const SizedBox(height: 24),
                Text(
                  'Import Encrypted Backup',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Select Backup File',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _pickFile,
                          icon: const Icon(Icons.folder_open),
                          label: const Text('Choose .json file'),
                        ),
                        if (_selectedFile != null) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(Icons.check_circle, color: Colors.green),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _selectedFile!.path.split(Platform.pathSeparator).last,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          )
                        ]
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                TextFormField(
                  controller: _passwordController,
                  obscureText: _isObscured,
                  decoration: InputDecoration(
                    labelText: 'Backup Master Password',
                    helperText: 'The password used when this backup was created.',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(_isObscured ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _isObscured = !_isObscured),
                    ),
                  ),
                  validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 24),
                
                SwitchListTile(
                  title: const Text('Replace entire vault'),
                  subtitle: const Text('Warning: Deletes current vault and replaces it with the backup.'),
                  value: _isReplaceMode,
                  onChanged: (val) => setState(() => _isReplaceMode = val),
                  activeThumbColor: Colors.red,
                ),
                const SizedBox(height: 32),
                
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _importVault,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white))
                      : const Text('Import Backup'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
