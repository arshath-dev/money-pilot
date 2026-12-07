import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../features/investments/providers/investments_provider.dart';
import '../searchable_picker.dart';
import '../../theme/app_colors_extension.dart';
import '../app_ui.dart';

class InvestmentPickerField extends ConsumerWidget {
  final String? selectedInvestmentId;
  final ValueChanged<String?> onChanged;

  const InvestmentPickerField({super.key, this.selectedInvestmentId, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final investmentsAsync = ref.watch(investmentsProvider);
    final colors = context.appColors;

    return investmentsAsync.when(
      skipLoadingOnReload: true,
      data: (investments) {
        final selectedInvestment = investments.where((a) => a.id == selectedInvestmentId).firstOrNull;

        return AppSelectField(
          label: 'Investment',
          icon: FluentIcons.data_trending_24_regular,
          value: selectedInvestment?.name,
          placeholder: 'Choose investment',
          onTap: () async {
            final items = investments
                .map(
                  (a) => SearchablePickerItem<String>(
                    value: a.id,
                    label: a.name,
                    subtitle: a.type,
                    leading: Icon(FluentIcons.data_trending_24_regular, color: colors.primary),
                  ),
                )
                .toList();

            final selected = await SearchablePicker.show<String>(
              context: context,
              title: 'Select Investment',
              items: items,
              initialValue: selectedInvestmentId,
            );

            if (selected != null) {
              onChanged(selected);
            }
          },
        );
      },
      loading: () => const SkeletonBox(height: 66, radius: 16),
      error: (_, __) => const Text('Error loading investments'),
    );
  }
}
