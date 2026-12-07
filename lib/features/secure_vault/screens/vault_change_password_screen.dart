import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/secure_vault_provider.dart';

class VaultChangePasswordScreen extends ConsumerStatefulWidget {
  const VaultChangePasswordScreen({super.key});

  @override
  ConsumerState<VaultChangePasswordScreen> createState() => _VaultChangePasswordScreenState();
}

class _VaultChangePasswordScreenState extends ConsumerState<VaultChangePasswordScreen> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isObscuredCurrent = true;
  bool _isObscuredNew = true;
  bool _isSubmitting = false;

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSubmitting = true);
    
    final success = await ref.read(secureVaultProvider.notifier).changeMasterPassword(
      _currentPasswordController.text,
      _newPasswordController.text,
    );
    
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Master password changed successfully.'), backgroundColor: Colors.green),
        );
        context.pop();
      } else {
        final error = ref.read(secureVaultProvider).error ?? 'Failed to change password';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change Master Password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.password, size: 64, color: Colors.green),
                const SizedBox(height: 24),
                Text(
                  'Change Password',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                
                TextFormField(
                  controller: _currentPasswordController,
                  obscureText: _isObscuredCurrent,
                  decoration: InputDecoration(
                    labelText: 'Current Master Password',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(_isObscuredCurrent ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _isObscuredCurrent = !_isObscuredCurrent),
                    ),
                  ),
                  validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 24),
                
                TextFormField(
                  controller: _newPasswordController,
                  obscureText: _isObscuredNew,
                  decoration: InputDecoration(
                    labelText: 'New Master Password',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(_isObscuredNew ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _isObscuredNew = !_isObscuredNew),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Required';
                    if (val.length < 8) return 'Minimum 8 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _isObscuredNew,
                  decoration: const InputDecoration(
                    labelText: 'Confirm New Password',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) {
                    if (val != _newPasswordController.text) return 'Passwords do not match';
                    return null;
                  },
                  onFieldSubmitted: (_) => _changePassword(),
                ),
                const SizedBox(height: 32),
                
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _changePassword,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white))
                      : const Text('Change Password'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
