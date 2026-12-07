import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/subscriptions/providers/subscriptions_provider.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';

class SubscriptionPickerField extends ConsumerWidget {
  final String? selectedSubscriptionId;
  final ValueChanged<String?> onChanged;

  const SubscriptionPickerField({
    super.key,
    this.selectedSubscriptionId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionsAsync = ref.watch(subscriptionsProvider);
    final colors = context.appColors;

    return subscriptionsAsync.when(
      skipLoadingOnReload: true,
      data: (subscriptions) {
        final selectedSubscription = subscriptions.where((a) => a.id == selectedSubscriptionId).firstOrNull;

        return InkWell(
          onTap: () async {
            final items = subscriptions.map((a) => SearchablePickerItem<String>(
              value: a.id,
              label: a.name,
              leading: Icon(FluentIcons.play_circle_24_regular, color: colors.primary),
            )).toList();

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
          borderRadius: BorderRadius.circular(16),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Subscription',
              prefixIcon: Icon(FluentIcons.play_circle_24_regular, color: colors.textSecondary),
              suffixIcon: Icon(FluentIcons.chevron_down_24_regular, color: colors.textSecondary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
            ),
            child: Text(
              selectedSubscription?.name ?? 'Select Subscription',
              style: TextStyle(
                color: selectedSubscription != null ? colors.textPrimary : colors.textSecondary,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Error loading subscriptions'),
    );
  }
}
