import 'package:flutter/material.dart';
import '../theme/app_colors_extension.dart';
import 'money_text.dart';

/// "+ AED 50" style chips that add to the amount being typed.
class QuickAmountButtons extends StatelessWidget {
  final List<double> amounts;
  final ValueChanged<double> onAmountSelected;

  /// Another currency than the app's, e.g. what the amount is typed in.
  final String? currencyCode;

  const QuickAmountButtons({
    super.key,
    this.amounts = const [100, 500, 1000, 5000],
    required this.onAmountSelected,
    this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final amount in amounts)
          QuickAmountChip(amount: amount, currencyCode: currencyCode, onTap: () => onAmountSelected(amount)),
      ],
    );
  }
}

/// One "+ AED 50" chip: the currency small and tinted, the number bold.
class QuickAmountChip extends StatelessWidget {
  final double amount;
  final VoidCallback onTap;
  final String? currencyCode;

  const QuickAmountChip({super.key, required this.amount, required this.onTap, this.currencyCode});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surface,
      shape: StadiumBorder(side: BorderSide(color: colors.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: MoneyText(
            amount,
            sign: '+',
            currencyCode: currencyCode,
            tone: MoneyTone.income,
            dropZeroCents: true,
            style: TextStyle(color: colors.textPrimary, fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}
