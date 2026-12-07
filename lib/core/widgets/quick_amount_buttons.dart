import 'package:flutter/material.dart';
import '../theme/app_colors_extension.dart';
import '../../core/utils/currency_formatter.dart';

class QuickAmountButtons extends StatelessWidget {
  final List<double> amounts;
  final ValueChanged<double> onAmountSelected;

  const QuickAmountButtons({
    super.key,
    this.amounts = const [100, 500, 1000, 5000],
    required this.onAmountSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: amounts.map((amount) {
        return ActionChip(
          label: Text('${CurrencyFormatter.symbol}${amount.toInt()}'),
          backgroundColor: colors.surfaceLight,
          labelStyle: TextStyle(color: colors.primary, fontWeight: FontWeight.w600),
          side: BorderSide(color: colors.primary.withValues(alpha: 0.2)),
          onPressed: () => onAmountSelected(amount),
        );
      }).toList(),
    );
  }
}
