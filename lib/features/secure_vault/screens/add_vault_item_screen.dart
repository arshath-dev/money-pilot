import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/vault_item_model.dart';
import '../providers/secure_vault_provider.dart';
import '../services/vault_password_generator_service.dart';
import '../services/vault_strength_service.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class AddVaultItemScreen extends ConsumerStatefulWidget {
  final String? existingId;

  const AddVaultItemScreen({super.key, this.existingId});

  @override
  ConsumerState<AddVaultItemScreen> createState() => _AddVaultItemScreenState();
}

class _AddVaultItemScreenState extends ConsumerState<AddVaultItemScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _titleController = TextEditingController();
  final _websiteController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedType = 'Login';
  bool _isFavorite = false;
  bool _isObscured = true;
  bool _isLoading = false;

  final List<String> _types = [
    'Login', 'Bank', 'UPI', 'Card', 'API_Key', 'Recovery_Codes', 'Note', 'WiFi', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingId != null) {
      _loadExisting();
    }
  }
  
  Future<void> _loadExisting() async {
    setState(() => _isLoading = true);
    final item = await ref.read(secureVaultProvider.notifier).getDecryptedItem(widget.existingId!);
    if (item != null && mounted) {
      setState(() {
        _titleController.text = item.title;
        _websiteController.text = item.website ?? '';
        _usernameController.text = item.username ?? '';
        _passwordController.text = item.password ?? '';
        _notesController.text = item.note ?? '';
        _selectedType = item.type;
        _isFavorite = item.favorite;
      });
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final item = VaultItemModel(
      id: widget.existingId ?? '',
      title: _titleController.text,
      type: _selectedType,
      website: _websiteController.text.isNotEmpty ? _websiteController.text : null,
      favorite: _isFavorite,
      tags: [],
      passwordStrength: VaultStrengthService.calculateStrength(_passwordController.text),
      createdAt: widget.existingId == null ? DateTime.now() : DateTime.now(), // Real app would keep old createdAt
      updatedAt: DateTime.now(),
      
      // Plaintext fields that will be encrypted in the provider
      username: _usernameController.text.isNotEmpty ? _usernameController.text : null,
      password: _passwordController.text.isNotEmpty ? _passwordController.text : null,
      note: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    try {
      await ref.read(secureVaultProvider.notifier).saveItem(item);
      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingId == null ? 'Add Vault Item' : 'Edit Vault Item'),
        actions: [
          IconButton(
            icon: Icon(_isFavorite ? Icons.star : Icons.star_border, color: _isFavorite ? Colors.amber : null),
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
          ),
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveItem,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDropdownField<String>(
                value: _selectedType,
                decoration: const InputDecoration(labelText: 'Item Type', border: OutlineInputBorder()),
                items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t.replaceAll('_', ' ')))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title (e.g. Google, Netflix)', border: OutlineInputBorder()),
                validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username / Email', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _passwordController,
                obscureText: _isObscured,
                decoration: InputDecoration(
                  labelText: 'Password / Secret',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(_isObscured ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _isObscured = !_isObscured),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _showPasswordGenerator(context),
                  icon: const Icon(Icons.password),
                  label: const Text('Generate'),
                ),
              ),
              const SizedBox(height: 8),
              
              TextFormField(
                controller: _websiteController,
                decoration: const InputDecoration(labelText: 'Website / App Name', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Secure Notes', border: OutlineInputBorder()),
                maxLines: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPasswordGenerator(BuildContext context) {
    int length = 16;
    bool uppercase = true;
    bool lowercase = true;
    bool numbers = true;
    bool symbols = true;
    String generated = VaultPasswordGeneratorService.generatePassword();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (c) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            void regenerate() {
              setSheetState(() {
                generated = VaultPasswordGeneratorService.generatePassword(
                  length: length,
                  includeUppercase: uppercase,
                  includeLowercase: lowercase,
                  includeNumbers: numbers,
                  includeSymbols: symbols,
                );
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16, right: 16, top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Password Generator', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      children: [
                        Expanded(child: Text(generated, style: const TextStyle(fontSize: 18, fontFamily: 'monospace'))),
                        IconButton(icon: const Icon(Icons.refresh), onPressed: regenerate),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('Length'),
                      Expanded(
                        child: Slider(
                          value: length.toDouble(),
                          min: 8, max: 64,
                          divisions: 56,
                          label: length.toString(),
                          onChanged: (v) {
                            length = v.toInt();
                            regenerate();
                          },
                        ),
                      ),
                      Text(length.toString()),
                    ],
                  ),
                  SwitchListTile(title: const Text('Uppercase'), value: uppercase, onChanged: (v) { uppercase = v; regenerate(); }),
                  SwitchListTile(title: const Text('Lowercase'), value: lowercase, onChanged: (v) { lowercase = v; regenerate(); }),
                  SwitchListTile(title: const Text('Numbers'), value: numbers, onChanged: (v) { numbers = v; regenerate(); }),
                  SwitchListTile(title: const Text('Symbols'), value: symbols, onChanged: (v) { symbols = v; regenerate(); }),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _passwordController.text = generated;
                      setState((){});
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48), backgroundColor: Colors.green, foregroundColor: Colors.white),
                    child: const Text('Use Password'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }
        );
      },
    );
  }
}
