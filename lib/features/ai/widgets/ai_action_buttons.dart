import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors_extension.dart';

class AiActionButtons extends StatelessWidget {
  final String text;

  const AiActionButtons({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final lower = text.toLowerCase();
    
    final actions = <Map<String, dynamic>>[];
    
    if (lower.contains('subscription') || lower.contains('recurring')) {
      actions.add({'label': 'Review Subscriptions', 'icon': FluentIcons.arrow_sync_24_regular, 'route': '/subscriptions'});
    }
    if (lower.contains('cut back') || lower.contains('save money') || lower.contains('budget')) {
      actions.add({'label': 'Check Monthly Plan', 'icon': FluentIcons.calendar_ltr_24_regular, 'route': '/monthly-money-plan'});
    }
    if (lower.contains('waste') || lower.contains('unnecessary')) {
      actions.add({'label': 'Analyze Waste', 'icon': FluentIcons.lightbulb_24_regular, 'route': '/insights'});
    }
    if (lower.contains('owe') || lower.contains('pending')) {
      actions.add({'label': 'Pending Payments', 'icon': FluentIcons.clock_24_regular, 'route': '/pending-payments'});
    }
    if (lower.contains('cash flow') || lower.contains('cashflow')) {
      actions.add({'label': 'Cash Flow Timeline', 'icon': FluentIcons.list_24_regular, 'route': '/cash-flow'});
    }
    if (lower.contains('travel') || lower.contains('trip')) {
      actions.add({'label': 'Travel Budgets', 'icon': FluentIcons.airplane_24_regular, 'route': '/travel'});
    }

    if (actions.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: actions.map((a) {
          return InkWell(
            onTap: () => context.push(a['route']),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: context.appColors.primary.withValues(alpha: 0.1),
                border: Border.all(color: context.appColors.primary.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(a['icon'], size: 14, color: context.appColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    a['label'],
                    style: TextStyle(color: context.appColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
