import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../models/parsed_transaction_draft.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/text_utils.dart';
import '../models/money_action_config.dart';

class SmartAddConfirmationDialog extends ConsumerStatefulWidget {
  final ParsedTransactionDraft draft;
  final ValueChanged<ParsedTransactionDraft> onSave;
  final VoidCallback onCancel;

  const SmartAddConfirmationDialog({
    super.key,
    required this.draft,
    required this.onSave,
    required this.onCancel,
  });

  @override
  ConsumerState<SmartAddConfirmationDialog> createState() => _SmartAddConfirmationDialogState();
}

class _SmartAddConfirmationDialogState extends ConsumerState<SmartAddConfirmationDialog> {
  late ParsedTransactionDraft _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.draft;
  }

  @override
  Widget build(BuildContext context) {
    final bool canSave = _draft.missingFields.isEmpty;

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: context.appColors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Review Transaction',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Parsed via ${_draft.parserSource.toUpperCase()} (Confidence: ${(_draft.confidence * 100).toInt()}%)',
              style: TextStyle(color: context.appColors.textSecondary, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            
            // Preview Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.appColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.appColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPreviewRow('Title', _draft.title.isEmpty ? 'Missing' : _draft.title, _draft.title.isEmpty),
                  const Divider(),
                  _buildPreviewRow('Amount', _draft.amount <= 0 ? 'Missing' : CurrencyFormatter.format(_draft.amount), _draft.amount <= 0),
                  const Divider(),
                  _buildPreviewRow('Type', capitalizeFirst(_draft.type), false),
                  const Divider(),
                  _buildPreviewRow('Action', MoneyActionConfig.getActionById(_draft.moneyAction)?.title ?? _draft.moneyAction, false),
                  const Divider(),
                  _buildPreviewRow('Account', _draft.accountId == null ? 'Missing' : 'Selected', _draft.accountId == null),
                  if (_draft.type == 'transfer') ...[
                    const Divider(),
                    _buildPreviewRow('To Account', _draft.toAccountId == null ? 'Missing' : 'Selected', _draft.toAccountId == null),
                  ],
                  if (_draft.type == 'income' && (_draft.receivedFromName != null || _draft.peopleMoneyNature != null)) ...[
                    const Divider(),
                    _buildPreviewRow('Received From', _draft.receivedFromName ?? 'Missing', _draft.receivedFromName == null),
                  ],
                  if (_draft.type == 'expense' && (_draft.paidToName != null || _draft.peopleMoneyNature != null)) ...[
                    const Divider(),
                    _buildPreviewRow('Paid To', _draft.paidToName ?? 'Missing', _draft.paidToName == null),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),
            
            if (!canSave) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.appColors.expense.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Missing required fields: ${_draft.missingFields.join(", ")}',
                  style: TextStyle(color: context.appColors.expense),
                ),
              ),
              const SizedBox(height: 24),
            ],

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onCancel,
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: canSave ? () => widget.onSave(_draft) : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: context.appColors.primary,
                      disabledBackgroundColor: context.appColors.border,
                    ),
                    child: const Text('Save Transaction'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewRow(String label, String value, bool isError) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: context.appColors.textSecondary)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isError ? context.appColors.expense : context.appColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
