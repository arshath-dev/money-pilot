import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/settings/providers/settings_provider.dart';
import 'money_text.dart';

/// An amount that counts up when it first appears. Drawn like [MoneyText]:
/// the number leads, the currency is small and tinted.
class AmountText extends ConsumerWidget {
  final double amount;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final bool hideIfZero;
  final MoneyTone tone;
  final Color? currencyColor;

  const AmountText({
    super.key,
    required this.amount,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.hideIfZero = false,
    this.tone = MoneyTone.auto,
    this.currencyColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (hideIfZero && amount == 0) return const SizedBox.shrink();

    final isPrivate = ref.watch(privacyModeProvider);
    ref.watch(currencyProvider); // redraw in the new currency after a switch
    final sign = prefix.trim() == '+' || prefix.trim() == '-' ? prefix.trim() : null;
    final textPrefix = sign == null ? prefix : '';

    Widget build(double value) => Text.rich(
          TextSpan(children: [
            if (textPrefix.isNotEmpty) TextSpan(text: textPrefix),
            MoneyText.span(context, value, style: style, tone: tone, sign: sign, currencyColor: currencyColor),
            if (suffix.isNotEmpty) TextSpan(text: suffix),
          ]),
          style: style,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );

    if (isPrivate) return build(amount);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: amount),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => build(value),
    );
  }
}
