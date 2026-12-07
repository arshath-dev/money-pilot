import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/business/providers/clients_provider.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';

class ClientPickerField extends ConsumerWidget {
  final String? selectedClientId;
  final ValueChanged<String?> onChanged;

  const ClientPickerField({
    super.key,
    this.selectedClientId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientsAsync = ref.watch(clientsProvider);
    final colors = context.appColors;

    return clientsAsync.when(
      skipLoadingOnReload: true,
      data: (clients) {
        final selectedClient = clients.where((a) => a.id == selectedClientId).firstOrNull;

        return InkWell(
          onTap: () async {
            final items = clients.map((a) => SearchablePickerItem<String>(
              value: a.id,
              label: a.name,
              leading: Icon(FluentIcons.person_24_regular, color: colors.primary),
            )).toList();

            final selected = await SearchablePicker.show<String>(
              context: context,
              title: 'Select Client',
              items: items,
              initialValue: selectedClientId,
            );

            if (selected != null) {
              onChanged(selected);
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Client',
              prefixIcon: Icon(FluentIcons.person_24_regular, color: colors.textSecondary),
              suffixIcon: Icon(FluentIcons.chevron_down_24_regular, color: colors.textSecondary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
            ),
            child: Text(
              selectedClient?.name ?? 'Select Client',
              style: TextStyle(
                color: selectedClient != null ? colors.textPrimary : colors.textSecondary,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Error loading clients'),
    );
  }
}
