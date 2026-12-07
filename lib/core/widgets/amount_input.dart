import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors_extension.dart';
import '../../core/utils/currency_formatter.dart';
import '../currency/currency_catalog.dart';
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

  /// The currency typed in, when not the app's (e.g. 'USD').
  final String? currencyCode;

  /// Makes the currency a button, e.g. to pick another one.
  final VoidCallback? onCurrencyTap;

  const AmountInput({
    super.key,
    required this.controller,
    this.color,
    this.textAlign = TextAlign.start,
    this.tone = MoneyTone.auto,
    this.currencyCode,
    this.onCurrencyTap,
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

    final code = (widget.currencyCode ?? CurrencyFormatter.currencyCode).toUpperCase();
    final decimals = CurrencyFormatter.decimalDigitsOf(code);
    final currencyColor = tone == MoneyTone.expense ? colors.currencyExpense : colors.currencyIncome;
    final symbolText = Text(
      // Another currency shows its code too, as several share a symbol.
      widget.currencyCode == null ? CurrencyFormatter.symbol : code,
      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 0.3, color: currencyColor),
    );

    // The currency is a separate widget (not prefixText) so it stays visible
    // while the field is empty, and sits on the digits' baseline.
    final Widget symbol = widget.onCurrencyTap == null
        ? Padding(padding: const EdgeInsets.only(right: 6), child: symbolText)
        : Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Semantics(
              button: true,
              label: 'Currency ${currencyByCode(code)?.name ?? code}. Change currency',
              excludeSemantics: true,
              child: Material(
                color: currencyColor.withValues(alpha: 0.12),
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: widget.onCurrencyTap,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      symbolText,
                      Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: currencyColor),
                    ]),
                  ),
                ),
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
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,' '${decimals > 2 ? decimals : 2}' r'}')),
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
