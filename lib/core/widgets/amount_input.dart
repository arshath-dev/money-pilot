import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors_extension.dart';
import '../../core/utils/currency_formatter.dart';

class AmountInput extends StatefulWidget {
  final TextEditingController controller;
  final Color? color;
  final TextAlign textAlign;

  const AmountInput({
    super.key,
    required this.controller,
    this.color,
    this.textAlign = TextAlign.start,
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
    final color = widget.color;
    final textAlign = widget.textAlign;
    final textColor = color ?? colors.textPrimary;
    final amountStyle = TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      color: textColor,
    );

    // The currency symbol is a separate widget (not prefixText) so it stays visible while
    // the field is empty and unfocused, and sits right next to the number.
    final symbol = Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Text(CurrencyFormatter.symbol, style: amountStyle),
    );

    final centered = textAlign == TextAlign.center;

    final field = TextFormField(
      controller: widget.controller,
      focusNode: _focusNode,
      textAlign: centered ? TextAlign.start : textAlign,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      style: amountStyle,
      decoration: InputDecoration(
        prefixIcon: centered ? null : symbol,
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        hintText: '0',
        hintStyle: amountStyle.copyWith(
          color: textColor.withValues(alpha: 0.3),
        ),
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

    if (!centered) return field;

    // Centered: keep "<symbol> <amount>" together as a group in the middle; the
    // field grows with its content.
    // Tapping anywhere on the row focuses the field.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _focusNode.requestFocus(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          symbol,
          Flexible(
            child: IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 40),
                child: field,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
