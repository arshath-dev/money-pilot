import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/subscriptions/providers/subscriptions_provider.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';
import '../app_ui.dart';

class SubscriptionPickerField extends ConsumerWidget {
  final String? selectedSubscriptionId;
  final ValueChanged<String?> onChanged;

  const SubscriptionPickerField({super.key, this.selectedSubscriptionId, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionsAsync = ref.watch(subscriptionsProvider);
    final colors = context.appColors;

    return subscriptionsAsync.when(
      skipLoadingOnReload: true,
      data: (subscriptions) {
        final selectedSubscription = subscriptions.where((a) => a.id == selectedSubscriptionId).firstOrNull;

        return AppSelectField(
          label: 'Subscription',
          icon: FluentIcons.play_circle_24_regular,
          value: selectedSubscription?.name,
          placeholder: 'Choose subscription',
          onTap: () async {
            final items = subscriptions
                .map(
                  (a) => SearchablePickerItem<String>(
                    value: a.id,
                    label: a.name,
                    leading: Icon(FluentIcons.play_circle_24_regular, color: colors.primary),
                  ),
                )
                .toList();

            final selected = await SearchablePicker.show<String>(
              context: context,
              title: 'Select Subscription',
              items: items,
              initialValue: selectedSubscriptionId,
            );

            if (selected != null) {
              onChanged(selected);
            }
          },
        );
      },
      loading: () => const SkeletonBox(height: 66, radius: 16),
      error: (_, __) => const Text('Error loading subscriptions'),
    );
  }
}
