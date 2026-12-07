import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/providers/settings_provider.dart';
import '../theme/app_colors_extension.dart';
import '../utils/currency_formatter.dart';

/// Which colour the small currency text takes.
enum MoneyTone {
  /// Light red when the amount is negative, signed with a minus or drawn in
  /// red; light green otherwise.
  auto,

  /// Light green: money in, balances and other neutral amounts.
  income,

  /// Light red: money out.
  expense,
}

/// An amount where the number leads and the currency follows: the digits at
/// the given style, the symbol or code smaller and lighter (light green for
/// money in, light red for money out). Hidden as **** in privacy mode.
class MoneyText extends ConsumerWidget {
  final double amount;

  /// The style of the digits; the currency is derived from it.
  final TextStyle? style;
  final MoneyTone tone;

  /// '+' or '-' to show before the amount; null shows '-' only for a
  /// negative amount.
  final String? sign;

  /// Another currency than the app's, e.g. what a transaction was entered in.
  final String? currencyCode;

  /// Overrides the currency colour (e.g. on a coloured card).
  final Color? currencyColor;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  /// Show 50 instead of 50.00 for whole amounts (chips, round figures).
  final bool dropZeroCents;

  const MoneyText(
    this.amount, {
    super.key,
    this.style,
    this.tone = MoneyTone.auto,
    this.sign,
    this.currencyCode,
    this.currencyColor,
    this.textAlign,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
    this.dropZeroCents = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(privacyModeProvider);
    ref.watch(currencyProvider);
    return Text.rich(
      span(
        context,
        amount,
        style: style,
        tone: tone,
        sign: sign,
        currencyCode: currencyCode,
        currencyColor: currencyColor,
        dropZeroCents: dropZeroCents,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: maxLines != 1,
    );
  }

  static final _nbsp = String.fromCharCode(0xA0);
  static final _hairSpace = String.fromCharCode(0x200A);
  static final _endsInLetter = RegExp(r'[\p{L}.]$', unicode: true);

  /// The amount as a text span, to place inside other text (Text.rich).
  static InlineSpan span(
    BuildContext context,
    double amount, {
    TextStyle? style,
    MoneyTone tone = MoneyTone.auto,
    String? sign,
    String? currencyCode,
    Color? currencyColor,
    bool dropZeroCents = false,
  }) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final numberStyle = base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    if (CurrencyFormatter.isPrivacyModeEnabled) {
      return TextSpan(text: '****', style: numberStyle);
    }

    final parts = CurrencyFormatter.parts(amount, code: currencyCode);
    final shownSign = switch (sign) {
      '+' => '+',
      '-' || '−' => '−',
      _ => amount < 0 ? '−' : '',
    };
    final size = base.fontSize ?? 14;
    final colors = Theme.of(context).extension<AppColorsExtension>();
    final numberColor = base.color ?? colors?.textPrimary ?? Colors.black;

    final resolvedTone = tone != MoneyTone.auto
        ? tone
        : (shownSign == '−' || isReddish(numberColor) ? MoneyTone.expense : MoneyTone.income);
    final Color symbolColor;
    if (currencyColor != null) {
      symbolColor = currencyColor;
    } else if (numberColor.computeLuminance() > 0.75 && Theme.of(context).brightness == Brightness.light) {
      // White digits on a coloured card: a pale tint of the digits instead.
      symbolColor = resolvedTone == MoneyTone.expense ? const Color(0xFFFFD2D2) : const Color(0xFFC8F0D6);
    } else {
      symbolColor = resolvedTone == MoneyTone.expense
          ? (colors?.currencyExpense ?? const Color(0xFFE07A7A))
          : (colors?.currencyIncome ?? const Color(0xFF3BA163));
    }

    final symbol = parts.symbol;
    var number = parts.number;
    if (dropZeroCents) number = number.replaceFirst(RegExp(r'[.,]0+$'), '');
    final gap = _endsInLetter.hasMatch(symbol) ? _nbsp : _hairSpace;
    return TextSpan(
      style: numberStyle,
      children: [
        if (shownSign.isNotEmpty) TextSpan(text: '$shownSign$_hairSpace'),
        TextSpan(
          text: '$symbol$gap',
          style: numberStyle.copyWith(
            fontSize: (6 + size * 0.26).clamp(8.5, 22.0),
            fontWeight: FontWeight.w700,
            color: symbolColor,
            letterSpacing: 0.2,
          ),
        ),
        TextSpan(text: number),
      ],
    );
  }

  /// Red-ish digits mean money out, whichever red the screen chose.
  static bool isReddish(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl.saturation > 0.35 && hsl.lightness > 0.2 && hsl.lightness < 0.8 && (hsl.hue < 18 || hsl.hue > 340);
  }
}

/// A money amount (a number) drawn as [MoneyText]; anything else as plain
/// text. For helpers that show either an amount or a label.
Widget moneyOrText(
  Object value, {
  TextStyle? style,
  TextAlign? textAlign,
  int? maxLines = 1,
  TextOverflow? overflow = TextOverflow.ellipsis,
}) {
  if (value is num) {
    return MoneyText(value.toDouble(), style: style, textAlign: textAlign, maxLines: maxLines, overflow: overflow);
  }
  return Text('$value', style: style, textAlign: textAlign, maxLines: maxLines, overflow: overflow);
}
