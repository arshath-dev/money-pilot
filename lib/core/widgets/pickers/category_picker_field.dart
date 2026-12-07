import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/categories/providers/categories_provider.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';
import '../../utils/icon_mapper.dart';

class CategoryPickerField extends ConsumerWidget {
  final String? selectedCategoryId;
  final String type; // 'income' or 'expense'
  final ValueChanged<String?> onChanged;

  const CategoryPickerField({
    super.key,
    this.selectedCategoryId,
    required this.type,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final colors = context.appColors;

    return categoriesAsync.when(
      skipLoadingOnReload: true,
      data: (allCategories) {
        final categories = allCategories.where((c) => c.type == type).toList();
        final selectedCategory = categories.where((c) => c.id == selectedCategoryId).firstOrNull;

        return InkWell(
          onTap: () async {
            final items = categories.map((c) {
              final catColor = Color(c.color);
              return SearchablePickerItem<String>(
                value: c.id,
                label: c.name,
                leading: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(IconMapper.getIcon(c.icon), color: catColor, size: 16),
                ),
              );
            }).toList();

            final selected = await SearchablePicker.show<String>(
              context: context,
              title: 'Select Category',
              items: items,
              initialValue: selectedCategoryId,
            );

            if (selected != null) {
              onChanged(selected);
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Category',
              prefixIcon: selectedCategory != null
                  ? Icon(IconMapper.getIcon(selectedCategory.icon), color: Color(selectedCategory.color))
                  : Icon(FluentIcons.grid_24_regular, color: colors.textSecondary),
              suffixIcon: Icon(FluentIcons.chevron_down_24_regular, color: colors.textSecondary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
            ),
            child: Text(
              selectedCategory?.name ?? 'Select Category',
              style: TextStyle(
                color: selectedCategory != null ? colors.textPrimary : colors.textSecondary,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Error loading categories'),
    );
  }
}
