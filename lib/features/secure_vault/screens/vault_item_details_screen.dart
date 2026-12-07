import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import '../models/vault_item_model.dart';
import '../providers/secure_vault_provider.dart';
import '../../../core/theme/app_colors_extension.dart';

class VaultItemDetailsScreen extends ConsumerStatefulWidget {
  final String itemId;

  const VaultItemDetailsScreen({super.key, required this.itemId});

  @override
  ConsumerState<VaultItemDetailsScreen> createState() => _VaultItemDetailsScreenState();
}

class _VaultItemDetailsScreenState extends ConsumerState<VaultItemDetailsScreen> {
  VaultItemModel? _item;
  bool _isLoading = true;
  bool _isPasswordRevealed = false;

  @override
  void initState() {
    super.initState();
    _loadItem();
  }

  Future<void> _loadItem() async {
    setState(() => _isLoading = true);
    final item = await ref.read(secureVaultProvider.notifier).getDecryptedItem(widget.itemId);
    if (mounted) {
      setState(() {
        _item = item;
        _isLoading = false;
      });
    }
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied. Clipboard will clear in 30 seconds.'),
        duration: const Duration(seconds: 3),
      ),
    );
    
    // Future expansion: Actually clear clipboard after 30s
    Future.delayed(const Duration(seconds: 30), () async {
      final current = await Clipboard.getData(Clipboard.kTextPlain);
      if (current?.text == text) {
        Clipboard.setData(const ClipboardData(text: ''));
      }
    });
  }

  Future<void> _deleteItem() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete Secret?'),
        content: const Text('This secret will be removed from your active vault.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(c, true), 
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await ref.read(secureVaultProvider.notifier).deleteItem(widget.itemId);
      if (mounted) context.pop();
    }
  }

  Future<void> _handleReveal() async {
    if (_isPasswordRevealed) {
      setState(() => _isPasswordRevealed = false);
      return;
    }
    
    // Auth required to reveal. In Phase 5 we can wire up LocalAuth here.
    // For now, let's just ask for Master Password text entry.
    final passwordController = TextEditingController();
    final authed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Authentication Required'),
        content: TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Master Password'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              // Just doing a dummy check by trying to unlock the vault again
              final success = await ref.read(secureVaultProvider.notifier).unlockVault(passwordController.text);
              if (c.mounted) Navigator.pop(c, success);
            }, 
            child: const Text('Verify'),
          ),
        ],
      ),
    );

    if (authed == true && mounted) {
      setState(() => _isPasswordRevealed = true);
      // Auto-hide after 30 seconds
      Future.delayed(const Duration(seconds: 30), () {
        if (mounted) setState(() => _isPasswordRevealed = false);
      });
    } else if (authed == false && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Authentication failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    
    if (_item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Item not found or vault locked.')),
      );
    }

    final item = _item!;

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await context.push('/secure-vault/edit/${item.id}');
              _loadItem();
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteItem,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildFieldTile(
              label: 'Username / Email',
              value: item.username,
              isSensitive: false,
              onCopy: () => _copyToClipboard(item.username!, 'Username'),
            ),
            _buildFieldTile(
              label: 'Password / Secret',
              value: item.password,
              isSensitive: true,
              onCopy: () => _copyToClipboard(item.password!, 'Password'),
            ),
            _buildFieldTile(
              label: 'Website / App',
              value: item.website ?? item.appName,
              isSensitive: false,
              onCopy: () => _copyToClipboard(item.website ?? item.appName!, 'Website'),
            ),
            _buildFieldTile(
              label: 'Notes',
              value: item.note,
              isSensitive: true,
              onCopy: () => _copyToClipboard(item.note!, 'Notes'),
            ),
            if (item.recoveryCodes != null && item.recoveryCodes!.isNotEmpty)
              _buildFieldTile(
                label: 'Recovery Codes',
                value: item.recoveryCodes!.join('\n'),
                isSensitive: true,
                onCopy: () => _copyToClipboard(item.recoveryCodes!.join('\n'), 'Recovery Codes'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldTile({
    required String label,
    required String? value,
    required bool isSensitive,
    required VoidCallback onCopy,
  }) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();

    final displayValue = (isSensitive && !_isPasswordRevealed)
        ? '••••••••••••'
        : value;

    final colors = context.appColors;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(label, style: TextStyle(fontSize: 12, color: colors.textSecondary)),
        subtitle: Text(
          displayValue, 
          style: TextStyle(fontSize: 16, color: colors.textPrimary),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSensitive)
              IconButton(
                icon: Icon(_isPasswordRevealed ? Icons.visibility_off : Icons.visibility),
                onPressed: _handleReveal,
              ),
            IconButton(
              icon: const Icon(Icons.copy),
              onPressed: onCopy,
            ),
          ],
        ),
      ),
    );
  }
}
