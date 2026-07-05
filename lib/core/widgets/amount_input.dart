import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors_extension.dart';

class AmountInput extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return TextFormField(
      controller: controller,
      textAlign: textAlign,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      style: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: color ?? colors.textPrimary,
      ),
      decoration: InputDecoration(
        prefixText: '₹ ',
        prefixStyle: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: color ?? colors.textPrimary,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
