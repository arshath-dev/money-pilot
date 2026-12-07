import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/pending/providers/pending_payments_provider.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';
import '../../utils/currency_formatter.dart';
import 'package:intl/intl.dart';
import '../app_ui.dart';

class PendingPaymentPickerField extends ConsumerWidget {
  final String? selectedPendingPaymentId;
  final ValueChanged<String?> onChanged;

  const PendingPaymentPickerField({super.key, this.selectedPendingPaymentId, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingPaymentsProvider);
    final colors = context.appColors;

    return pendingAsync.when(
      skipLoadingOnReload: true,
      data: (allPending) {
        // Only show unsettled pending payments
        final activePending = allPending.where((p) => p.status != 'settled').toList();
        final selectedPayment = allPending.where((p) => p.id == selectedPendingPaymentId).firstOrNull;

        return AppSelectField(
          label: 'Pending payment',
          icon: FluentIcons.link_24_regular,
          value: selectedPayment != null
              ? '${selectedPayment.personOrClient} - ${CurrencyFormatter.format(selectedPayment.remainingAmount ?? selectedPayment.amount)}'
              : null,
          placeholder: 'Choose a payment to settle',
          onTap: () async {
            final items = activePending.map((p) {
              final typeLabel = p.type == 'payable' ? 'Payable' : 'Receivable';
              final amt = CurrencyFormatter.format(p.remainingAmount ?? p.amount);
              final date = DateFormat.yMMMd().format(p.dueDate);

              return SearchablePickerItem<String>(
                value: p.id,
                label: '${p.personOrClient} - $amt ($typeLabel)',
                subtitle: 'Due: $date',
                leading: Icon(
                  p.type == 'payable' ? FluentIcons.arrow_upload_24_regular : FluentIcons.arrow_download_24_regular,
                  color: p.type == 'payable' ? colors.expense : colors.income,
                ),
              );
            }).toList();

            final selected = await SearchablePicker.show<String>(
              context: context,
              title: 'Select Pending Payment',
              items: items,
              initialValue: selectedPendingPaymentId,
            );

            if (selected != null) {
              onChanged(selected);
            }
          },
        );
      },
      loading: () => const SkeletonBox(height: 66, radius: 16),
      error: (e, st) => InputDecorator(
        decoration: InputDecoration(
          labelText: 'Link Pending Payment',
          prefixIcon: Icon(FluentIcons.error_circle_24_regular, color: colors.expense),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text('Error loading payments', style: TextStyle(color: colors.expense)),
      ),
    );
  }
}
