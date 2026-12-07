import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/life_areas/providers/life_areas_provider.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';

class LifeAreaPickerField extends ConsumerWidget {
  final String? selectedLifeAreaId;
  final ValueChanged<String?> onChanged;

  const LifeAreaPickerField({
    super.key,
    this.selectedLifeAreaId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lifeAreasAsync = ref.watch(lifeAreasProvider);
    final colors = context.appColors;

    return lifeAreasAsync.when(
      skipLoadingOnReload: true,
      data: (lifeAreas) {
        final selectedLifeArea = lifeAreas.where((a) => a.id == selectedLifeAreaId).firstOrNull;

        return InkWell(
          onTap: () async {
            final items = lifeAreas.map((a) => SearchablePickerItem<String>(
              value: a.id,
              label: a.name,
              leading: Icon(FluentIcons.data_pie_24_regular, color: colors.primary),
            )).toList();

            final selected = await SearchablePicker.show<String>(
              context: context,
              title: 'Select Life Area',
              items: items,
              initialValue: selectedLifeAreaId,
            );

            if (selected != null) {
              onChanged(selected);
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Life Area',
              prefixIcon: Icon(FluentIcons.data_pie_24_regular, color: colors.textSecondary),
              suffixIcon: Icon(FluentIcons.chevron_down_24_regular, color: colors.textSecondary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
            ),
            child: Text(
              selectedLifeArea?.name ?? 'Select Life Area',
              style: TextStyle(
                color: selectedLifeArea != null ? colors.textPrimary : colors.textSecondary,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Error loading life areas'),
    );
  }
}
