import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:finance_manager/core/theme/app_colors_extension.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import 'package:finance_manager/data/models/category_model.dart';
import 'package:finance_manager/data/repositories/providers.dart';
import '../providers/categories_provider.dart';
import '../../../core/widgets/app_dropdown_field.dart';

const _uuid = Uuid();

class AddCategoryScreen extends ConsumerStatefulWidget {
  final String? categoryId;
  final String? initialType;

  const AddCategoryScreen({super.key, this.categoryId, this.initialType});

  @override
  ConsumerState<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends ConsumerState<AddCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  
  String _type = 'expense';
  int _color = Colors.blue.toARGB32();
  String _icon = 'category';
  bool _isLoading = false;

  final List<String> _categoryTypes = ['expense', 'income'];
  final List<Color> _availableColors = [
    Colors.orange, Colors.red, Colors.green, Colors.blue,
    Colors.purple, Colors.teal, Colors.brown, Colors.pink,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialType != null && _categoryTypes.contains(widget.initialType!.toLowerCase())) {
      _type = widget.initialType!.toLowerCase();
    }
    
    if (widget.categoryId != null) {
      _loadCategory();
    }
  }

  Future<void> _loadCategory() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(categoryRepositoryProvider);
      final category = await repo.getCategoryById(widget.categoryId!);
      if (category != null) {
        setState(() {
          _nameController.text = category.name;
          _type = category.type;
          _color = category.color;
          _icon = category.icon;
        });
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: 'Failed to load category details.');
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
    super.dispose();
  }

  Future<void> _saveCategory() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(categoryRepositoryProvider);
      final categories = await repo.getCategories();
      final name = _nameController.text.trim();
      
      final exists = categories.any((c) => 
        c.name.toLowerCase() == name.toLowerCase() && 
        c.id != widget.categoryId
      );

      if (exists) {
        if (mounted) {
          AppFeedback.error(context, title: 'Error', message: 'A category with this name already exists.');
        }
        setState(() => _isLoading = false);
        return;
      }

      final now = DateTime.now();

      if (widget.categoryId == null) {
        // Create new category
        final newCategory = CategoryModel(
          id: _uuid.v4(),
          name: name,
          type: _type,
          icon: _icon,
          color: _color,
          createdAt: now,
          updatedAt: now,
        );
        await repo.insertCategory(newCategory);
        if (mounted) {
          AppFeedback.success(context, title: 'Category added', message: 'Your category was created successfully.');
        }
      } else {
        // Update existing category
        final existingCategory = await repo.getCategoryById(widget.categoryId!);
        if (existingCategory != null) {
          final updatedCategory = existingCategory.copyWith(
            name: _nameController.text.trim(),
            type: _type,
            icon: _icon,
            color: _color,
            updatedAt: now,
          );
          await repo.updateCategory(updatedCategory);
          if (mounted) {
            AppFeedback.success(context, title: 'Category updated', message: 'Your category details were saved.');
          }
        }
      }

      // Invalidate providers
      ref.invalidate(categoriesProvider);

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Error', message: e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(widget.categoryId == null ? 'Add Category' : 'Edit Category', style: TextStyle(color: colors.textPrimary)),
        backgroundColor: colors.surface,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      style: TextStyle(color: colors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Category Name',
                        labelStyle: TextStyle(color: colors.textSecondary),
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 16),
                    
                    AppDropdownField<String>(
                      initialValue: _type,
                      dropdownColor: colors.surface,
                      style: TextStyle(color: colors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Type',
                        labelStyle: TextStyle(color: colors.textSecondary),
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      items: _categoryTypes.map((type) {
                        return DropdownMenuItem(value: type, child: Text(type.toUpperCase()));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _type = val);
                      },
                    ),
                    const SizedBox(height: 24),

                    Text('Color', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableColors.map((color) {
                        final isSelected = _color == color.toARGB32();
                        return GestureDetector(
                          onTap: () => setState(() => _color = color.toARGB32()),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: isSelected ? Border.all(color: colors.textPrimary, width: 3) : null,
                            ),
                            child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 48),

                    ElevatedButton(
                      onPressed: _saveCategory,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(widget.categoryId == null ? 'Save Category' : 'Update Category', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
