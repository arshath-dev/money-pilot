import 'package:flutter/material.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/utils/currency_formatter.dart';


class SmartAddResult {
  final double? amount;
  final String? type;
  final String? moneyAction;
  final String? title;
  
  SmartAddResult({this.amount, this.type, this.moneyAction, this.title});
}

class SmartAddDialog extends StatefulWidget {
  const SmartAddDialog({super.key});

  @override
  State<SmartAddDialog> createState() => _SmartAddDialogState();
}

class _SmartAddDialogState extends State<SmartAddDialog> {
  final _controller = TextEditingController();
  SmartAddResult? _suggestion;

  void _parse() {
    final text = _controller.text.toLowerCase();
    double? amount;
    String? type;
    String? moneyAction;
    String? title;

    // Very simple local parser
    final RegExp amountExp = RegExp(r'(?:rs|inr|\₹|\$)?\s?(\d+(?:\.\d{1,2})?)');
    final match = amountExp.firstMatch(text);
    if (match != null) {
      amount = double.tryParse(match.group(1)!);
    }

    if (text.contains('paid') || text.contains('spent') || text.contains('bought')) {
      type = 'expense';
      moneyAction = 'normal_expense';
    } else if (text.contains('received') || text.contains('earned') || text.contains('got')) {
      type = 'income';
      moneyAction = 'normal_income';
    }

    // Extract title (everything after 'for' or just the whole text if not found, stripping common words)
    if (text.contains('for ')) {
      title = text.split('for ')[1].trim();
      // remove things after 'from'
      if (title.contains(' from ')) {
        title = title.split(' from ')[0].trim();
      }
    } else {
      title = _controller.text.trim();
    }

    setState(() {
      _suggestion = SmartAddResult(
        amount: amount,
        type: type,
        moneyAction: moneyAction,
        title: title,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    
    return AlertDialog(
      backgroundColor: colors.surface,
      title: Row(
        children: [
          Icon(Icons.auto_awesome, color: colors.primary),
          const SizedBox(width: 8),
          Text('Smart Add', style: TextStyle(color: colors.textPrimary)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Enter your transaction naturally and we will parse it locally.', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            style: TextStyle(color: colors.textPrimary),
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'e.g. Paid 250 for tea and snacks from cash',
              hintStyle: TextStyle(color: colors.textSecondary),
              filled: true,
              fillColor: colors.background,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            onChanged: (val) {
              if (val.length > 5) {
                _parse();
              } else {
                setState(() => _suggestion = null);
              }
            },
          ),
          if (_suggestion != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Suggestion', style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 8),
                  if (_suggestion!.amount != null) Text('Amount: ${CurrencyFormatter.format(_suggestion!.amount!)}', style: TextStyle(color: colors.textPrimary)),
                  if (_suggestion!.type != null) Text('Type: ${_suggestion!.type}', style: TextStyle(color: colors.textPrimary)),
                  if (_suggestion!.title != null) Text('Title: ${_suggestion!.title}', style: TextStyle(color: colors.textPrimary)),
                ],
              ),
            ),
          ]
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: colors.textSecondary)),
        ),
        TextButton(
          onPressed: _suggestion != null ? () => Navigator.pop(context, _suggestion) : null,
          child: Text('Apply', style: TextStyle(color: _suggestion != null ? colors.primary : colors.textSecondary)),
        ),
      ],
    );
  }
}
