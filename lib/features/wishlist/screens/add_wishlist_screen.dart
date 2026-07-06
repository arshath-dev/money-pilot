import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../data/models/wishlist_model.dart';
import '../../../data/repositories/providers.dart';
import '../providers/wishlist_provider.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';

class AddWishlistScreen extends ConsumerStatefulWidget {
  final String? wishlistId;

  const AddWishlistScreen({super.key, this.wishlistId});

  @override
  ConsumerState<AddWishlistScreen> createState() => _AddWishlistScreenState();
}

class _AddWishlistScreenState extends ConsumerState<AddWishlistScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _costController = TextEditingController();
  final _savedAmountController = TextEditingController();
  
  DateTime? _targetDate;
  String _priority = 'medium';
  bool _isLoading = false;

  final List<String> _priorities = ['low', 'medium', 'high'];
  WishlistModel? _existingItem;

  @override
  void initState() {
    super.initState();
    if (widget.wishlistId != null) {
      _loadExistingWishlist();
    }
  }

  Future<void> _loadExistingWishlist() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(wishlistRepositoryProvider);
      final item = await repo.getWishlistById(widget.wishlistId!);
      if (item != null && mounted) {
        setState(() {
          _existingItem = item;
          _nameController.text = item.itemName;
          _costController.text = item.estimatedCost.toString();
          if (item.savedAmount > 0) {
            _savedAmountController.text = item.savedAmount.toString();
          }
          _targetDate = item.targetDate;
          _priority = item.priority;
        });
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: 'Failed to load wishlist item: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _costController.dispose();
    _savedAmountController.dispose();
    super.dispose();
  }

  void _saveItem() async {
    if (!_formKey.currentState!.validate()) return;
    
    final cost = double.tryParse(_costController.text);
    final saved = double.tryParse(_savedAmountController.text) ?? 0.0;

    if (cost == null || cost <= 0) {
      AppFeedback.error(context, title: 'Invalid input', message: 'Please enter a valid cost.');
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final item = WishlistModel(
        id: widget.wishlistId ?? const Uuid().v4(),
        itemName: _nameController.text.trim(),
        estimatedCost: cost,
        savedAmount: saved,
        targetDate: _targetDate,
        status: saved >= cost ? 'purchased' : 'planning',
        priority: _priority,
        createdAt: _existingItem?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repo = ref.read(wishlistRepositoryProvider);
      if (widget.wishlistId != null) {
        await repo.updateWishlist(item);
      } else {
        await repo.insertWishlist(item);
      }
      ref.invalidate(wishlistProvider);
      
      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Action failed', message: e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() => _targetDate = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.wishlistId != null ? 'Edit Wishlist' : 'Add to Wishlist', style: const TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Item Name',
                  prefixIcon: const Icon(FluentIcons.star_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _costController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Estimated Cost',
                  prefixIcon: const Icon(FluentIcons.money_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _savedAmountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Already Saved (Optional)',
                  prefixIcon: const Icon(FluentIcons.money_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Priority',
                  prefixIcon: const Icon(FluentIcons.important_24_regular),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                initialValue: _priority,
                items: _priorities.map((p) => DropdownMenuItem(value: p, child: Text(p.toUpperCase()))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _priority = val);
                },
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Target Date (Optional)',
                    prefixIcon: const Icon(FluentIcons.calendar_24_regular),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(_targetDate != null ? DateFormat.yMMMd().format(_targetDate!) : 'Select Date'),
                ),
              ),
              const SizedBox(height: 32),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveItem,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: context.appColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(widget.wishlistId != null ? 'Update Wishlist' : 'Save to Wishlist', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
