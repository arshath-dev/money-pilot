import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import '../providers/secure_vault_provider.dart';
import '../../../core/utils/navigation_utils.dart';

class VaultUnlockScreen extends ConsumerStatefulWidget {
  const VaultUnlockScreen({super.key});

  @override
  ConsumerState<VaultUnlockScreen> createState() => _VaultUnlockScreenState();
}

class _VaultUnlockScreenState extends ConsumerState<VaultUnlockScreen> {
  final _passwordController = TextEditingController();
  final _localAuth = LocalAuthentication();
  
  bool _isObscured = true;
  bool _isSubmitting = false;
  bool _biometricEnabled = false;
  bool _canBiometricUnlock = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkBiometrics();
    });
  }

  Future<void> _checkBiometrics() async {
    final cryptoService = ref.read(vaultCryptoServiceProvider);
    final enabled = await cryptoService.isBiometricEnabled();
    final canUnlock = cryptoService.canBiometricUnlock;
    
    setState(() {
      _biometricEnabled = enabled;
      _canBiometricUnlock = canUnlock;
    });

    if (enabled && canUnlock) {
      _attemptBiometricUnlock();
    }
  }

  Future<void> _attemptBiometricUnlock() async {
    try {
      final canAuthenticate = await _localAuth.canCheckBiometrics || await _localAuth.isDeviceSupported();
      if (!canAuthenticate) return;

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Unlock Secure Vault',
      );

      if (didAuthenticate) {
        final success = await ref.read(secureVaultProvider.notifier).biometricUnlock();
        if (success && mounted) {
          context.go('/secure-vault');
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to unlock vault via biometrics.')),
          );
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) NavigationUtils.safePopOrGo(context, '/more');
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Unlock Vault'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => NavigationUtils.safePopOrGo(context, '/more'),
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
              
              if (_biometricEnabled && _canBiometricUnlock) ...[
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: _attemptBiometricUnlock,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Use Biometrics'),
                )
              ] else if (_biometricEnabled && !_canBiometricUnlock) ...[
                const SizedBox(height: 16),
                Text(
                  'Biometrics unavailable. Enter master password once to enable biometrics for this session.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
              ]
            ],
          ),
        ),
      ),
    ));
  }
}
