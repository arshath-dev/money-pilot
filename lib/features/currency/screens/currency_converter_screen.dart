import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';

import '../../../core/currency/currency_catalog.dart';
import '../../../core/currency/exchange_rate_service.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../settings/providers/settings_provider.dart';
import '../widgets/currency_list.dart';
import 'currency_settings_screen.dart' show formatRate;

/// Converts an amount between any two currencies at the market rate.
/// Changes nothing in the app's data.
class CurrencyConverterScreen extends ConsumerStatefulWidget {
  const CurrencyConverterScreen({super.key});

  @override
  ConsumerState<CurrencyConverterScreen> createState() => _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends ConsumerState<CurrencyConverterScreen> {
  final _amount = TextEditingController(text: '1000');
  late String _from;
  late String _to;
  RateQuote? _quote;
  bool _loading = true;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _from = ref.read(currencyProvider);
    _to = _from == 'USD' ? 'EUR' : 'USD';
    _amount.addListener(() => setState(() {}));
    _loadRate();
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _loadRate({bool force = false}) async {
    final request = ++_request;
    setState(() => _loading = true);
    final quote = await ref.read(exchangeRateServiceProvider).quote(_from, _to, forceRefresh: force);
    if (!mounted || request != _request) return; // a newer pair was chosen meanwhile
    setState(() {
      _quote = quote;
      _loading = false;
    });
  }

  Future<void> _pick({required bool from}) async {
    final code = await showCurrencyPickerSheet(
      context,
      selectedCode: from ? _from : _to,
      title: from ? 'Convert from' : 'Convert to',
    );
    if (code == null) return;
    setState(() {
      if (from) {
        _from = code;
      } else {
        _to = code;
      }
    });
    _loadRate();
  }

  void _swap() {
    setState(() {
      final old = _from;
      _from = _to;
      _to = old;
    });
    _loadRate();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final amount = double.tryParse(_amount.text.trim().replaceAll(',', '.'));
    final quote = _quote;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('Currency Converter', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600)),
        backgroundColor: colors.background,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Refresh rate',
            icon: const Icon(FluentIcons.arrow_clockwise_24_regular),
            onPressed: _loading ? null : () => _loadRate(force: true),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                  style: TextStyle(color: colors.textPrimary, fontSize: 28, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixText: '${currencySymbolOf(_from)} ',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _currencyButton(_from, 'From', () => _pick(from: true), colors)),
                    IconButton(
                      tooltip: 'Swap currencies',
                      icon: Icon(FluentIcons.arrow_swap_24_regular, color: colors.primary),
                      onPressed: _swap,
                    ),
                    Expanded(child: _currencyButton(_to, 'To', () => _pick(from: false), colors)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_loading && quote == null)
                  const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
                else if (quote == null)
                  Text(
                    'No rate for $_from to $_to yet. Connect to the internet and tap refresh.',
                    style: TextStyle(color: colors.textSecondary),
                  )
                else ...[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      amount == null ? '—' : CurrencyFormatter.formatExact(_to, amount * quote.rate),
                      style: TextStyle(color: colors.textPrimary, fontSize: 32, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '1 $_from = ${formatRate(quote.rate)} $_to\n1 $_to = ${formatRate(1 / quote.rate)} $_from',
                    style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(_statusText(quote), style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                  if (_loading) ...[
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '${ExchangeRateService.attribution}. Rates are updated once a day and are for reference; '
            'banks and card providers add their own margin.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  String _statusText(RateQuote quote) {
    final when = DateFormat('d MMM yyyy, HH:mm').format(quote.asOf);
    if (quote.source == 'manual') return 'Offline: using a rate you entered on $when.';
    if (quote.isLive) return 'Market rate, updated $when.';
    return 'Offline: saved market rate from $when.';
  }

  Widget _currencyButton(String code, String label, VoidCallback onTap, AppColorsExtension colors) {
    final info = currencyByCode(code);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: Icon(FluentIcons.chevron_down_24_regular, color: colors.textSecondary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(code, style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            Text(
              info?.name ?? code,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
