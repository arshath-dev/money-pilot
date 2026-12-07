import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/secure_vault_provider.dart';
import '../../../core/utils/navigation_utils.dart';

class SecureVaultScreen extends ConsumerStatefulWidget {
  const SecureVaultScreen({super.key});

  @override
  ConsumerState<SecureVaultScreen> createState() => _SecureVaultScreenState();
}

class _SecureVaultScreenState extends ConsumerState<SecureVaultScreen> {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVaultState();
    });
  }

  void _checkVaultState() {
    final state = ref.read(secureVaultProvider);
    if (state.error == "RECOVERY_NEEDED") {
      // Don't redirect, we'll show recovery UI in build()
      return;
    }
    if (!state.isSetup) {
      context.go('/secure-vault/setup');
    } else if (!state.isUnlocked) {
      context.go('/secure-vault/unlock');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(secureVaultProvider);

    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    
    if (state.error == "RECOVERY_NEEDED") {
      return _buildRecoveryScreen(context);
    }

    if (!state.isUnlocked) {
      // Vault got locked (or isn't set up) while this screen is shown, e.g.
      // by the auto-lock: redirect instead of leaving a blank page.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkVaultState();
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) NavigationUtils.safePopOrGo(context, '/more');
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => NavigationUtils.safePopOrGo(context, '/more'),
          ),
          title: const Text('Secure Vault'),
          actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/secure-vault/settings'),
          ),
          IconButton(
            icon: const Icon(Icons.lock_outline),
            tooltip: 'Lock Vault',
            onPressed: () {
              ref.read(secureVaultProvider.notifier).lockVault();
              context.go('/secure-vault/unlock');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).cardColor,
            child: Row(
              children: [
                const Icon(Icons.shield, color: Colors.green, size: 40),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your vault is secure',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Encrypted on this device. Not synced with cloud.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          
          Expanded(
            child: state.items.isEmpty 
              ? const Center(
                  child: Text('Your vault is empty. Add a secret!'),
                )
              : ListView.builder(
                  itemCount: state.items.length,
                  itemBuilder: (context, index) {
                    final item = state.items[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.green.withValues(alpha: 0.2),
                        child: Icon(_getIconForType(item.type), color: Colors.green),
                      ),
                      title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(item.website ?? item.appName ?? item.type),
                      trailing: item.favorite ? const Icon(Icons.star, color: Colors.amber) : null,
                      onTap: () => context.push('/secure-vault/${item.id}'),
                    );
                  },
                ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/secure-vault/add'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    ));
  }

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'login': return Icons.login;
      case 'bank': return Icons.account_balance;
      case 'upi': return Icons.qr_code_scanner;
      case 'card': return Icons.credit_card;
      case 'api_key': return Icons.api;
      case 'recovery_codes': return Icons.security;
      case 'note': return Icons.notes;
      case 'wifi': return Icons.wifi;
      default: return Icons.lock;
    }
  }

  Widget _buildRecoveryScreen(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vault Recovery Needed')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded, size: 64, color: Colors.red),
            const SizedBox(height: 24),
            Text(
              'Secure Vault setup data is missing. Existing vault items may not be recoverable. You may need to reset Secure Vault.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => _showResetDialog(context),
              child: const Text('Reset Secure Vault', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Vault?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('This will delete all existing vault items permanently. Type RESET VAULT to confirm.'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'RESET VAULT'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              if (controller.text == 'RESET VAULT') {
                Navigator.pop(ctx);
                await ref.read(secureVaultProvider.notifier).resetVault();
                if (context.mounted) context.go('/secure-vault/setup');
              }
            },
            child: const Text('Confirm', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
