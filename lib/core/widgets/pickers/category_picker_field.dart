import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/categories/providers/categories_provider.dart';
import '../searchable_picker.dart';
import '../../utils/icon_mapper.dart';
import '../app_ui.dart';

class CategoryPickerField extends ConsumerWidget {
  final String? selectedCategoryId;
  final String type; // 'income' or 'expense'
  final ValueChanged<String?> onChanged;

  const CategoryPickerField({super.key, this.selectedCategoryId, required this.type, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return categoriesAsync.when(
      skipLoadingOnReload: true,
      data: (allCategories) {
        final categories = allCategories.where((c) => c.type == type).toList();
        final selectedCategory = categories.where((c) => c.id == selectedCategoryId).firstOrNull;

        return AppSelectField(
          label: 'Category',
          icon: selectedCategory != null ? IconMapper.getIcon(selectedCategory.icon) : FluentIcons.grid_24_regular,
          iconColor: selectedCategory != null ? Color(selectedCategory.color) : null,
          value: selectedCategory?.name,
          placeholder: 'Choose category',
          onTap: () async {
            final items = categories.map((c) {
              final catColor = Color(c.color);
              return SearchablePickerItem<String>(
                value: c.id,
                label: c.name,
                leading: IconTile(icon: IconMapper.getIcon(c.icon), color: catColor),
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
        );
      },
      loading: () => const SkeletonBox(height: 66, radius: 16),
      error: (_, __) => const Text('Error loading categories'),
    );
  }
}
