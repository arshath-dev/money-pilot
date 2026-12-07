import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/currency/currency_catalog.dart';
import '../../../core/currency/exchange_rate_service.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../settings/providers/settings_provider.dart';
import '../widgets/currency_list.dart';

/// Settings > Currency: choose the app's currency from every world currency.
class CurrencySettingsScreen extends ConsumerWidget {
  const CurrencySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final current = ref.watch(currencyProvider);
    final info = currencyByCode(current);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('Currency', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600)),
        backgroundColor: colors.background,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Amounts are in ${info?.name ?? current} ($current)',
                  style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choosing another currency converts your saved amounts at today\'s market rate. '
                  'You see the rate before anything changes.',
                  style: TextStyle(color: colors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          Expanded(
            child: CurrencyList(
              selectedCode: current,
              onSelected: (c) async {
                if (c.code == current) return;
                final changed = await showDialog<bool>(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => ConvertCurrencyDialog(from: current, to: c.code),
                );
                if (changed == true && context.mounted) {
                  Navigator.of(context).pop();
                  AppFeedback.success(context, title: 'Currency changed', message: 'Amounts are now in ${c.name} (${c.code}).');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows today's rate from [from] to [to], lets the user correct it (or type
/// one when offline), and converts everything when confirmed.
class ConvertCurrencyDialog extends ConsumerStatefulWidget {
  final String from;
  final String to;

  const ConvertCurrencyDialog({super.key, required this.from, required this.to});

  @override
  ConsumerState<ConvertCurrencyDialog> createState() => _ConvertCurrencyDialogState();
}

class _ConvertCurrencyDialogState extends ConsumerState<ConvertCurrencyDialog> {
  final _rate = TextEditingController();
  RateQuote? _quote;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _rate.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _rate.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final quote = await ref.read(exchangeRateServiceProvider).quote(widget.from, widget.to);
    if (!mounted) return;
    setState(() {
      _quote = quote;
      _loading = false;
      if (quote != null) _rate.text = formatRate(quote.rate);
    });
  }

  double? get _typedRate {
    final value = double.tryParse(_rate.text.trim().replaceAll(',', '.'));
    return value != null && value.isFinite && value > 0 ? value : null;
  }

  Future<void> _convert() async {
    final rate = _typedRate;
    if (rate == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final typedByUser = _quote == null || formatRate(_quote!.rate) != _rate.text.trim();
      if (typedByUser) {
        await ref.read(exchangeRateServiceProvider).saveManualRate(widget.from, widget.to, rate);
      }
      await ref.read(appSettingsProvider.notifier).changeCurrency(to: widget.to, rate: rate);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Could not change the currency. Nothing was changed.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final rate = _typedRate;
    final toInfo = currencyByCode(widget.to);
    final textStyle = TextStyle(color: colors.textSecondary, fontSize: 13, height: 1.35);

    return AlertDialog(
      backgroundColor: colors.surface,
      title: Text('Switch to ${widget.to}?', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_loading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Getting today\'s rate...', style: TextStyle(color: colors.textSecondary))),
                  ],
                ),
              )
            else ...[
              Row(
                children: [
                  Text('1 ${widget.from} = ', style: TextStyle(color: colors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
                  Expanded(
                    child: TextField(
                      controller: _rate,
                      enabled: !_saving,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(color: colors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                      decoration: const InputDecoration(isDense: true, hintText: 'Rate'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(widget.to, style: TextStyle(color: colors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 6),
              Text(_rateSourceText(), style: TextStyle(color: colors.textSecondary, fontSize: 12)),
              if (rate != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Example: ${CurrencyFormatter.formatIn(widget.from, 1000)} becomes ${CurrencyFormatter.formatIn(widget.to, 1000 * rate)}',
                  style: TextStyle(color: colors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
              const SizedBox(height: 12),
              Text('• Balances, budgets, bills, goals and other saved amounts are converted at this rate.', style: textStyle),
              Text('• Transactions stay in the currency they were entered in; totals count them in ${widget.to}.', style: textStyle),
              Text('• New transactions are in ${toInfo?.name ?? widget.to}, or pick another currency when adding one.', style: textStyle),
              Text('• You can switch back later. Transactions return to exactly what you typed; other amounts are converted at that day\'s rate.', style: textStyle),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: colors.expense, fontWeight: FontWeight.w600)),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _loading || _saving || rate == null ? null : _convert,
          child: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text('Convert to ${widget.to}'),
        ),
      ],
    );
  }

  String _rateSourceText() {
    final quote = _quote;
    if (quote == null) {
      return 'No internet and no saved rate. Type today\'s rate to continue.';
    }
    final when = DateFormat('d MMM yyyy, HH:mm').format(quote.asOf);
    if (quote.source == 'manual') return 'A rate you entered on $when. You can change it.';
    if (quote.isLive) return 'Market rate, updated $when. ${ExchangeRateService.attribution}.';
    return 'Offline: saved market rate from $when. You can change it.';
  }
}

/// A rate with enough digits to be useful (0.0118342, 84.51, 1.0832,
/// 0.0000394123 for a dong to a dollar).
String formatRate(double rate) {
  var text = rate >= 100
      ? rate.toStringAsFixed(2)
      : (rate >= 1 ? rate.toStringAsFixed(4) : rate.toStringAsPrecision(6));
  if (text.contains('e')) text = rate.toStringAsFixed(12);
  if (text.contains('.')) text = text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  return text;
}
