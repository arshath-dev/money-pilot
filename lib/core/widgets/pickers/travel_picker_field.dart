import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/travel/providers/travel_providers.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';
import '../app_ui.dart';

class TravelPickerField extends ConsumerWidget {
  final String? selectedTravelId;
  final ValueChanged<String?> onChanged;

  const TravelPickerField({super.key, this.selectedTravelId, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final travelsAsync = ref.watch(travelsStreamProvider);
    final colors = context.appColors;

    return travelsAsync.when(
      skipLoadingOnReload: true,
      data: (travels) {
        final selectedTravel = travels.where((a) => a.id == selectedTravelId).firstOrNull;

        return AppSelectField(
          label: 'Trip',
          icon: FluentIcons.airplane_24_regular,
          value: selectedTravel?.title,
          placeholder: 'Choose travel trip',
          onTap: () async {
            final items = travels
                .map(
                  (a) => SearchablePickerItem<String>(
                    value: a.id,
                    label: a.title,
                    subtitle: a.destination,
                    leading: Icon(FluentIcons.airplane_24_regular, color: colors.primary),
                  ),
                )
                .toList();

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
        );
      },
      loading: () => const SkeletonBox(height: 66, radius: 16),
      error: (_, __) => const Text('Error loading travel trips'),
    );
  }
}
