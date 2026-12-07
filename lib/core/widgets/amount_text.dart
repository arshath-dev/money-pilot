import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/settings/providers/settings_provider.dart';
import '../utils/privacy_formatter.dart';

class AmountText extends ConsumerWidget {
  final double amount;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final bool hideIfZero;

  const AmountText({
    super.key,
    required this.amount,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.hideIfZero = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (hideIfZero && amount == 0) return const SizedBox.shrink();

    final isPrivate = ref.watch(privacyModeProvider);
    ref.watch(currencyProvider); // redraw in the new currency after a switch
    if (isPrivate) {
      final formattedAmount = PrivacyFormatter.formatAmount(
        amount: amount, 
        privacyMode: isPrivate,
      );
      return Text('$prefix$formattedAmount$suffix', style: style);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: amount),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final formattedAmount = PrivacyFormatter.formatAmount(
          amount: value, 
          privacyMode: false,
        );
        return Text('$prefix$formattedAmount$suffix', style: style);
      },
    );
  }
}
