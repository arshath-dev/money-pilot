import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../providers/secure_vault_provider.dart';

class VaultUnlockScreen extends ConsumerStatefulWidget {
  const VaultUnlockScreen({super.key});

  @override
  ConsumerState<VaultUnlockScreen> createState() => _VaultUnlockScreenState();
}

class _VaultUnlockScreenState extends ConsumerState<VaultUnlockScreen> {
  final _passwordController = TextEditingController();
  final _localAuth = LocalAuthentication();
  final _secureStorage = const FlutterSecureStorage();
  
  bool _isObscured = true;
  bool _isSubmitting = false;
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    final enabledStr = await _secureStorage.read(key: 'vault_biometric_enabled');
    if (enabledStr == 'true') {
      setState(() => _biometricEnabled = true);
      _attemptBiometricUnlock();
    }
  }

  Future<void> _attemptBiometricUnlock() async {
    try {
      final canAuthenticate = await _localAuth.canCheckBiometrics || await _localAuth.isDeviceSupported();
      if (!canAuthenticate) return;

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Unlock Secure Vault',
        stickyAuth: true,
        biometricOnly: true,
      );

      if (didAuthenticate) {
        // Since we don't have the master password here, and cryptography requires the KEK, 
        // we can't truly decrypt the vault with *just* a biometric boolean unless we stored the master password
        // encrypted by the device keystore. Let's retrieve the master password from secure storage if biometrics passed.
        final storedPassword = await _secureStorage.read(key: 'vault_master_password_bio');
        if (storedPassword != null) {
          _passwordController.text = storedPassword;
          await _unlockVault();
        } else {
          // Fallback to manual entry if it wasn't saved
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter master password to re-enable biometrics.')));
        }
      }
    } catch (e) {
      // Ignore fallback
    }
  }

  Future<void> _unlockVault() async {
    if (_passwordController.text.isEmpty) return;
    
    setState(() => _isSubmitting = true);
    final success = await ref.read(secureVaultProvider.notifier).unlockVault(_passwordController.text);
    
    if (mounted) {
      if (success) {
        context.go('/secure-vault');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Incorrect Master Password')),
        );
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Unlock Vault'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(), // Go back to where they came from
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock, size: 64, color: Colors.green),
              const SizedBox(height: 24),
              Text(
                'Enter Master Password',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              
              TextField(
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
                onSubmitted: (_) => _unlockVault(),
              ),
              const SizedBox(height: 24),
              
              ElevatedButton(
                onPressed: _isSubmitting ? null : _unlockVault,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: _isSubmitting
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white))
                    : const Text('Unlock'),
              ),
              
              if (_biometricEnabled) ...[
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: _attemptBiometricUnlock,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Use Biometrics'),
                )
              ]
            ],
          ),
        ),
      ),
    );
  }
}
