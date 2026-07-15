import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/secure_vault_provider.dart';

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

    if (!state.isUnlocked) {
      // Just an empty scaffold while it redirects
      return const Scaffold();
    }

    return Scaffold(
      appBar: AppBar(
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
                        backgroundColor: Colors.green.withOpacity(0.2),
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
    );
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
}
