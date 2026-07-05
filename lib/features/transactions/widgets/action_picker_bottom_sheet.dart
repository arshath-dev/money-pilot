import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../models/money_action_config.dart';

class MoneyActionBottomSheet extends StatefulWidget {
  final String? initialSelectionId;
  const MoneyActionBottomSheet({super.key, this.initialSelectionId});

  @override
  State<MoneyActionBottomSheet> createState() => _MoneyActionBottomSheetState();
}

class _MoneyActionBottomSheetState extends State<MoneyActionBottomSheet> {
  String _searchQuery = '';
  late List<MoneyActionGroup> _groups;

  @override
  void initState() {
    super.initState();
    _groups = MoneyActionGroup.values;
  }

  void _filter(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
  }

  List<MoneyActionConfig> _getItemsForGroup(MoneyActionGroup group) {
    var items = allMoneyActionConfigs.where((a) => a.group == group).toList();
    if (_searchQuery.isNotEmpty) {
      items = items.where((a) => 
        a.title.toLowerCase().contains(_searchQuery) ||
        a.description.toLowerCase().contains(_searchQuery)
      ).toList();
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    // Only show groups that have items matching the search query
    final visibleGroups = _groups.where((g) => _getItemsForGroup(g).isNotEmpty).toList();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: context.appColors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: context.appColors.textSecondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'What are you adding?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: context.appColors.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(FluentIcons.dismiss_24_regular, color: context.appColors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: TextField(
              onChanged: _filter,
              style: TextStyle(color: context.appColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search actions...',
                prefixIcon: Icon(FluentIcons.search_24_regular, color: context.appColors.textSecondary),
                filled: true,
                fillColor: context.appColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              itemCount: visibleGroups.length,
              itemBuilder: (context, index) {
                final group = visibleGroups[index];
                final items = _getItemsForGroup(group);
                
                final initiallyExpanded = _searchQuery.isNotEmpty || 
                  items.any((i) => i.id == widget.initialSelectionId);

                return Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: initiallyExpanded,
                    tilePadding: EdgeInsets.zero,
                    title: Text(
                      group.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: context.appColors.textPrimary,
                      ),
                    ),
                    children: items.map((item) {
                      final isSelected = item.id == widget.initialSelectionId;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        tileColor: isSelected ? context.appColors.primary.withValues(alpha: 0.1) : null,
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? context.appColors.primary.withValues(alpha: 0.2) 
                                : context.appColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: isSelected ? null : Border.all(color: context.appColors.border),
                          ),
                          child: Icon(
                            item.icon,
                            color: isSelected ? context.appColors.primary : context.appColors.textSecondary,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          item.title,
                          style: TextStyle(
                            color: context.appColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 15,
                          ),
                        ),
                        subtitle: Text(
                          item.description,
                          style: TextStyle(
                            color: context.appColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context, item);
                        },
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
