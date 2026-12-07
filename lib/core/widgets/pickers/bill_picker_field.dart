import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/bills/providers/bills_provider.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';
import '../app_ui.dart';

class BillPickerField extends ConsumerWidget {
  final String? selectedBillId;
  final ValueChanged<String?> onChanged;

  const BillPickerField({super.key, this.selectedBillId, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billsAsync = ref.watch(billsProvider);
    final colors = context.appColors;

    return billsAsync.when(
      skipLoadingOnReload: true,
      data: (bills) {
        final selectedBill = bills.where((a) => a.id == selectedBillId).firstOrNull;

        return AppSelectField(
          label: 'Bill',
          icon: FluentIcons.receipt_24_regular,
          value: selectedBill?.name,
          placeholder: 'Choose bill',
          onTap: () async {
            final items = bills
                .map(
                  (a) => SearchablePickerItem<String>(
                    value: a.id,
                    label: a.name,
                    leading: Icon(FluentIcons.receipt_24_regular, color: colors.primary),
                  ),
                )
                .toList();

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
        );
      },
      loading: () => const SkeletonBox(height: 66, radius: 16),
      error: (_, __) => const Text('Error loading bills'),
    );
  }
}
