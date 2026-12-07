import 'package:flutter/material.dart';
import '../../../core/widgets/app_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../../../data/models/money_rule_model.dart';
import '../../../data/repositories/providers.dart';
import '../../../core/services/money_rules_service.dart';
import '../../transactions/models/money_action_config.dart';
import '../../../core/widgets/pickers/category_picker_field.dart';
import '../../../core/widgets/pickers/life_area_picker_field.dart';
import '../../../core/widgets/app_dropdown_field.dart';

final allMoneyRulesProvider = FutureProvider.autoDispose<List<MoneyRuleModel>>((ref) async {
  final repo = ref.watch(moneyRulesRepositoryProvider);
  return repo.getRules();
});

class MoneyRulesScreen extends ConsumerStatefulWidget {
  const MoneyRulesScreen({super.key});

  @override
  ConsumerState<MoneyRulesScreen> createState() => _MoneyRulesScreenState();
}

class _MoneyRulesScreenState extends ConsumerState<MoneyRulesScreen> {
  @override
  Widget build(BuildContext context) {
    final rulesAsync = ref.watch(allMoneyRulesProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        backgroundColor: context.appColors.surface,
        title: Text('Money Rules', style: TextStyle(color: context.appColors.textPrimary)),
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
      ),
      body: rulesAsync.when(
        skipLoadingOnReload: true,
        data: (rules) {
          if (rules.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'No money rules configured.\n\nCreate a rule to automate transaction classification!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.appColors.textSecondary, height: 1.5),
                ),
              ),
            );
          }
          return ListView.builder(
            itemCount: rules.length,
            itemBuilder: (context, index) {
              final rule = rules[index];
              return ListTile(
                title: Text(rule.name, style: TextStyle(color: context.appColors.textPrimary)),
                subtitle: Text(
                  'Matches: "${rule.matchText}" (${rule.matchType})',
                  style: TextStyle(color: context.appColors.textSecondary),
                ),
                trailing: Switch(
                  value: rule.isActive,
                  onChanged: (val) async {
                    final repo = ref.read(moneyRulesRepositoryProvider);
                    await repo.updateRule(rule.copyWith(isActive: val));
                    ref.invalidate(allMoneyRulesProvider);
                    ref.invalidate(activeMoneyRulesProvider);
                  },
                ),
                onTap: () => _showRuleDialog(context, rule: rule),
              );
            },
          );
        },
        loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 4)),
        error: (err, _) => Center(child: Text('Error: $err', style: TextStyle(color: context.appColors.expense))),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: context.appColors.primary,
        onPressed: () => _showRuleDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showRuleDialog(BuildContext context, {MoneyRuleModel? rule}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: _RuleFormDialog(rule: rule),
      ),
    ).then((_) {
      ref.invalidate(allMoneyRulesProvider);
      ref.invalidate(activeMoneyRulesProvider);
    });
  }
}

class _RuleFormDialog extends ConsumerStatefulWidget {
  final MoneyRuleModel? rule;

  const _RuleFormDialog({this.rule});

  @override
  ConsumerState<_RuleFormDialog> createState() => _RuleFormDialogState();
}

class _RuleFormDialogState extends ConsumerState<_RuleFormDialog> {
  final _nameController = TextEditingController();
  final _matchTextController = TextEditingController();

  String _matchType = 'contains';
  String? _applyCategoryId;
  String? _applyMoneyAction;
  String? _applyLifeArea;

  @override
  void initState() {
    super.initState();
    if (widget.rule != null) {
      _nameController.text = widget.rule!.name;
      _matchTextController.text = widget.rule!.matchText;
      _matchType = widget.rule!.matchType;
      _applyCategoryId = widget.rule!.applyCategoryId;
      _applyMoneyAction = widget.rule!.applyMoneyAction;
      _applyLifeArea = widget.rule!.applyLifeArea;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _matchTextController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameController.text.isEmpty || _matchTextController.text.isEmpty) return;

    final repo = ref.read(moneyRulesRepositoryProvider);
    
    if (widget.rule == null) {
      final newRule = MoneyRuleModel(
        id: const Uuid().v4(),
        name: _nameController.text,
        matchType: _matchType,
        matchText: _matchTextController.text,
        applyCategoryId: _applyCategoryId,
        applyMoneyAction: _applyMoneyAction,
        applyLifeArea: _applyLifeArea,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await repo.addRule(newRule);
    } else {
      await repo.updateRule(widget.rule!.copyWith(
        name: _nameController.text,
        matchType: _matchType,
        matchText: _matchTextController.text,
        applyCategoryId: _applyCategoryId,
        applyMoneyAction: _applyMoneyAction,
        applyLifeArea: _applyLifeArea,
        updatedAt: DateTime.now(),
      ));
    }
    
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (widget.rule != null) {
      final repo = ref.read(moneyRulesRepositoryProvider);
      await repo.deleteRule(widget.rule!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.rule == null ? 'New Money Rule' : 'Edit Rule', style: TextStyle(color: context.appColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            style: TextStyle(color: context.appColors.textPrimary),
            decoration: InputDecoration(
              labelText: 'Rule Name',
              labelStyle: TextStyle(color: context.appColors.textSecondary),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: context.appColors.border)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: context.appColors.primary)),
            ),
          ),
          const SizedBox(height: 16),
          AppDropdownField<String>(
            initialValue: _matchType,
            dropdownColor: context.appColors.surface,
            style: TextStyle(color: context.appColors.textPrimary),
            decoration: InputDecoration(
              labelText: 'Match Type',
              labelStyle: TextStyle(color: context.appColors.textSecondary),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: context.appColors.border)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: context.appColors.primary)),
            ),
            items: const [
              DropdownMenuItem(value: 'contains', child: Text('Contains')),
              DropdownMenuItem(value: 'startsWith', child: Text('Starts With')),
              DropdownMenuItem(value: 'exact', child: Text('Exact Match')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _matchType = v);
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _matchTextController,
            style: TextStyle(color: context.appColors.textPrimary),
            decoration: InputDecoration(
              labelText: 'Match Text (e.g. Uber)',
              labelStyle: TextStyle(color: context.appColors.textSecondary),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: context.appColors.border)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: context.appColors.primary)),
            ),
          ),
          const Divider(height: 32),
          Text('Apply when matched:', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          AppDropdownField<String?>(
            initialValue: _applyMoneyAction,
            dropdownColor: context.appColors.surface,
            style: TextStyle(color: context.appColors.textPrimary),
            decoration: InputDecoration(
              labelText: 'Money Action',
              labelStyle: TextStyle(color: context.appColors.textSecondary),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: context.appColors.border)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: context.appColors.primary)),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Do not change')),
              ...allMoneyActionConfigs.map((a) => DropdownMenuItem(value: a.id, child: Text(a.title))),
            ],
            onChanged: (v) => setState(() => _applyMoneyAction = v),
          ),
          const SizedBox(height: 16),
          CategoryPickerField(
            type: _applyMoneyAction != null && allMoneyActionConfigs.any((a) => a.id == _applyMoneyAction)
                ? allMoneyActionConfigs.firstWhere((a) => a.id == _applyMoneyAction).type
                : 'expense',
            selectedCategoryId: _applyCategoryId,
            onChanged: (val) => setState(() => _applyCategoryId = val),
          ),
          const SizedBox(height: 16),
          LifeAreaPickerField(
            selectedLifeAreaId: _applyLifeArea,
            onChanged: (val) => setState(() => _applyLifeArea = val),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              if (widget.rule != null)
                Expanded(
                  child: ElevatedButton(
                    onPressed: _delete,
                    style: ElevatedButton.styleFrom(backgroundColor: context.appColors.expense, padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: const Text('Delete', style: TextStyle(color: Colors.white)),
                  ),
                ),
              if (widget.rule != null) const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(backgroundColor: context.appColors.primary, padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: Text(widget.rule == null ? 'Create Rule' : 'Save Rule', style: const TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
