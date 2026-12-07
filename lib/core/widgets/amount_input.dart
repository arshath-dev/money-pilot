import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors_extension.dart';
import '../../core/utils/currency_formatter.dart';
import 'money_text.dart';

/// The big amount field: large bold digits with the currency small and
/// tinted beside them (light green for money in, light red for money out).
class AmountInput extends StatefulWidget {
  final TextEditingController controller;

  /// Colour of the digits.
  final Color? color;
  final TextAlign textAlign;

  /// Colour of the currency; auto picks light red for red digits.
  final MoneyTone tone;

  const AmountInput({
    super.key,
    required this.controller,
    this.color,
    this.textAlign = TextAlign.start,
    this.tone = MoneyTone.auto,
  });

  @override
  State<AmountInput> createState() => _AmountInputState();
}

class _AmountInputState extends State<AmountInput> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textAlign = widget.textAlign;
    final textColor = widget.color ?? colors.textPrimary;
    final amountStyle = TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w800,
      color: textColor,
      letterSpacing: -0.5,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final tone = widget.tone != MoneyTone.auto
        ? widget.tone
        : (MoneyText.isReddish(textColor) ? MoneyTone.expense : MoneyTone.income);

    // The currency is a separate widget (not prefixText) so it stays visible
    // while the field is empty, and sits on the digits' baseline.
    final symbol = Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Text(
        CurrencyFormatter.symbol,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
          color: tone == MoneyTone.expense ? colors.currencyExpense : colors.currencyIncome,
        ),
      ),
    );

    final centered = textAlign == TextAlign.center;

    final field = TextFormField(
      controller: widget.controller,
      focusNode: _focusNode,
      textAlign: centered ? TextAlign.start : textAlign,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        // Dinars (KWD, BHD, OMR) have 3 decimals; allow what the currency uses.
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,' '${CurrencyFormatter.decimalDigits > 2 ? CurrencyFormatter.decimalDigits : 2}' r'}')),
      ],
      style: amountStyle,
      cursorColor: textColor,
      decoration: InputDecoration(
        hintText: '0',
        hintStyle: amountStyle.copyWith(color: textColor.withValues(alpha: 0.3)),
        isDense: true,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
    );

    // Tapping anywhere on the row focuses the field.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _focusNode.requestFocus(),
      child: Row(
        mainAxisAlignment: centered ? MainAxisAlignment.center : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          symbol,
          if (centered)
            // Keep "<currency> <amount>" together in the middle; the field
            // grows with its content.
            Flexible(
              child: IntrinsicWidth(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 40),
                  child: field,
                ),
              ),
            )
          else
            Expanded(child: field),
        ],
      ),
    );
  }
}
