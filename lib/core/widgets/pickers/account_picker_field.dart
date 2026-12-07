import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/dashboard/providers/dashboard_provider.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';

class AccountPickerField extends ConsumerWidget {
  final String? selectedAccountId;
  final ValueChanged<String?> onChanged;
  final String label;
  final String? filterByType;
  final String? excludeType;

  const AccountPickerField({
    super.key,
    this.selectedAccountId,
    required this.onChanged,
    this.label = 'Account',
    this.filterByType,
    this.excludeType,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);
    final colors = context.appColors;

    return accountsAsync.when(
      skipLoadingOnReload: true,
      data: (accounts) {
        var filteredAccounts = accounts;
        if (filterByType != null) {
          filteredAccounts = filteredAccounts.where((a) => a.type.toLowerCase() == filterByType!.toLowerCase()).toList();
        }
        if (excludeType != null) {
          filteredAccounts = filteredAccounts.where((a) => a.type.toLowerCase() != excludeType!.toLowerCase()).toList();
        }

        final selectedAccount = accounts.where((a) => a.id == selectedAccountId).firstOrNull;

        return InkWell(
          onTap: () async {
            final items = filteredAccounts.map((a) => SearchablePickerItem<String>(
              value: a.id,
              label: a.name,
              subtitle: a.type,
              leading: Icon(FluentIcons.wallet_24_regular, color: colors.primary),
            )).toList();

            final selected = await SearchablePicker.show<String>(
              context: context,
              title: 'Select $label',
              items: items,
              initialValue: selectedAccountId,
            );

            if (selected != null) {
              onChanged(selected);
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              prefixIcon: Icon(FluentIcons.wallet_24_regular, color: colors.textSecondary),
              suffixIcon: Icon(FluentIcons.chevron_down_24_regular, color: colors.textSecondary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
            ),
            child: Text(
              selectedAccount?.name ?? 'Select $label',
              style: TextStyle(
                color: selectedAccount != null ? colors.textPrimary : colors.textSecondary,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Error loading accounts'),
    );
  }
}
