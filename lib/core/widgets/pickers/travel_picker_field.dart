import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/travel/providers/travel_providers.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';

class TravelPickerField extends ConsumerWidget {
  final String? selectedTravelId;
  final ValueChanged<String?> onChanged;

  const TravelPickerField({
    super.key,
    this.selectedTravelId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final travelsAsync = ref.watch(travelsStreamProvider);
    final colors = context.appColors;

    return travelsAsync.when(
      skipLoadingOnReload: true,
      data: (travels) {
        final selectedTravel = travels.where((a) => a.id == selectedTravelId).firstOrNull;

        return InkWell(
          onTap: () async {
            final items = travels.map((a) => SearchablePickerItem<String>(
              value: a.id,
              label: a.title,
              subtitle: a.destination,
              leading: Icon(FluentIcons.airplane_24_regular, color: colors.primary),
            )).toList();

            final selected = await SearchablePicker.show<String>(
              context: context,
              title: 'Select Travel Trip',
              items: items,
              initialValue: selectedTravelId,
            );

            if (selected != null) {
              onChanged(selected);
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Travel Trip',
              prefixIcon: Icon(FluentIcons.airplane_24_regular, color: colors.textSecondary),
              suffixIcon: Icon(FluentIcons.chevron_down_24_regular, color: colors.textSecondary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
            ),
            child: Text(
              selectedTravel?.title ?? 'Select Trip',
              style: TextStyle(
                color: selectedTravel != null ? colors.textPrimary : colors.textSecondary,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Error loading travel trips'),
    );
  }
}
