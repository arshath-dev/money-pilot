import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../../../core/currency/currency_catalog.dart';
import '../../../core/theme/app_colors_extension.dart';

/// Shown first while nothing is typed in the search box.
const _popularCodes = ['USD', 'EUR', 'GBP', 'INR', 'AED', 'SAR', 'SGD', 'AUD', 'CAD', 'JPY', 'CNY', 'CHF'];

/// A search box over every currency, with the popular ones first.
class CurrencyList extends StatefulWidget {
  final String? selectedCode;
  final ValueChanged<CurrencyInfo> onSelected;
  final ScrollController? scrollController;

  const CurrencyList({super.key, this.selectedCode, required this.onSelected, this.scrollController});

  @override
  State<CurrencyList> createState() => _CurrencyListState();
}

class _CurrencyListState extends State<CurrencyList> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final searching = _query.trim().isNotEmpty;
    final matches = currencyCatalog.where((c) => c.matches(_query)).toList();
    final popular = [for (final code in _popularCodes) currencyByCode(code)!];

    final rows = <Widget>[
      if (!searching) ...[
        _header('Popular', colors),
        for (final c in popular) _tile(c, colors),
        _header('All currencies', colors),
      ],
      for (final c in matches) _tile(c, colors),
      if (matches.isEmpty)
        Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No currency matches "${_query.trim()}".',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.textSecondary),
          ),
        ),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search by country currency or code',
              prefixIcon: Icon(FluentIcons.search_24_regular, color: colors.textSecondary),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: Icon(FluentIcons.dismiss_24_regular, color: colors.textSecondary),
                      onPressed: () => setState(() {
                        _search.clear();
                        _query = '';
                      }),
                    ),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: rows,
          ),
        ),
      ],
    );
  }

  Widget _header(String text, AppColorsExtension colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
      ),
    );
  }

  Widget _tile(CurrencyInfo c, AppColorsExtension colors) {
    final selected = c.code == widget.selectedCode;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colors.primary.withValues(alpha: 0.12),
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Text(c.symbol, style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
      title: Text(c.name, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600)),
      subtitle: Text(c.code, style: TextStyle(color: colors.textSecondary)),
      trailing: selected ? Icon(FluentIcons.checkmark_circle_24_filled, color: colors.primary) : null,
      onTap: () => widget.onSelected(c),
    );
  }
}

/// A bottom sheet to choose a currency; returns its code, or null.
Future<String?> showCurrencyPickerSheet(BuildContext context, {String? selectedCode, String title = 'Choose currency'}) {
  final colors = context.appColors;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.background,
    showDragHandle: true,
    builder: (sheetContext) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Column(
        children: [
          Text(title, style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
          Expanded(
            child: CurrencyList(
              selectedCode: selectedCode,
              scrollController: scrollController,
              onSelected: (c) => Navigator.pop(sheetContext, c.code),
            ),
          ),
        ],
      ),
    ),
  );
}
