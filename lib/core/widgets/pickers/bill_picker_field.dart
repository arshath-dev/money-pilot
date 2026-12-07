import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/bills/providers/bills_provider.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';

class BillPickerField extends ConsumerWidget {
  final String? selectedBillId;
  final ValueChanged<String?> onChanged;

  const BillPickerField({
    super.key,
    this.selectedBillId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billsAsync = ref.watch(billsProvider);
    final colors = context.appColors;

    return billsAsync.when(
      skipLoadingOnReload: true,
      data: (bills) {
        final selectedBill = bills.where((a) => a.id == selectedBillId).firstOrNull;

        return InkWell(
          onTap: () async {
            final items = bills.map((a) => SearchablePickerItem<String>(
              value: a.id,
              label: a.name,
              leading: Icon(FluentIcons.receipt_24_regular, color: colors.primary),
            )).toList();

            final selected = await SearchablePicker.show<String>(
              context: context,
              title: 'Select Bill',
              items: items,
              initialValue: selectedBillId,
            );

            if (selected != null) {
              onChanged(selected);
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Bill',
              prefixIcon: Icon(FluentIcons.receipt_24_regular, color: colors.textSecondary),
              suffixIcon: Icon(FluentIcons.chevron_down_24_regular, color: colors.textSecondary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
            ),
            child: Text(
              selectedBill?.name ?? 'Select Bill',
              style: TextStyle(
                color: selectedBill != null ? colors.textPrimary : colors.textSecondary,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Error loading bills'),
    );
  }
}
