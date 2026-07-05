import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../theme/app_colors_extension.dart';

class SearchablePickerItem<T> {
  final T value;
  final String label;
  final String? subtitle;
  final Widget? leading;

  SearchablePickerItem({
    required this.value,
    required this.label,
    this.subtitle,
    this.leading,
  });
}

class SearchablePicker<T> extends StatefulWidget {
  final String title;
  final List<SearchablePickerItem<T>> items;
  final T? initialValue;
  final ValueChanged<T> onSelected;
  final String? addActionLabel;
  final VoidCallback? onAddAction;

  const SearchablePicker({
    super.key,
    required this.title,
    required this.items,
    this.initialValue,
    required this.onSelected,
    this.addActionLabel,
    this.onAddAction,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<SearchablePickerItem<T>> items,
    T? initialValue,
    String? addActionLabel,
    VoidCallback? onAddAction,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SearchablePicker<T>(
        title: title,
        items: items,
        initialValue: initialValue,
        onSelected: (val) => Navigator.pop(context, val),
        addActionLabel: addActionLabel,
        onAddAction: onAddAction,
      ),
    );
  }

  @override
  State<SearchablePicker<T>> createState() => _SearchablePickerState<T>();
}

class _SearchablePickerState<T> extends State<SearchablePicker<T>> {
  final _searchController = TextEditingController();
  List<SearchablePickerItem<T>> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredItems = widget.items;
      } else {
        _filteredItems = widget.items
            .where((item) => item.label.toLowerCase().contains(query.toLowerCase()) || 
                             (item.subtitle?.toLowerCase().contains(query.toLowerCase()) ?? false))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            height: 4,
            width: 40,
            decoration: BoxDecoration(
              color: colors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Title & Add Action
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (widget.addActionLabel != null && widget.onAddAction != null)
                  TextButton.icon(
                    onPressed: widget.onAddAction,
                    icon: const Icon(FluentIcons.add_24_regular, size: 20),
                    label: Text(widget.addActionLabel!),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.primary,
                    ),
                  ),
              ],
            ),
          ),
          
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: _filterItems,
              style: TextStyle(color: colors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search...',
                hintStyle: TextStyle(color: colors.textSecondary),
                prefixIcon: Icon(FluentIcons.search_24_regular, color: colors.textSecondary),
                filled: true,
                fillColor: colors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          
          // List
          Expanded(
            child: _filteredItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(FluentIcons.search_24_regular, size: 48, color: colors.textSecondary.withValues(alpha: 0.5)),
                        const SizedBox(height: 16),
                        Text('No items found', style: TextStyle(color: colors.textSecondary)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];
                      final isSelected = item.value == widget.initialValue;
                      
                      return ListTile(
                        onTap: () => widget.onSelected(item.value),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        leading: item.leading,
                        title: Text(
                          item.label,
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        subtitle: item.subtitle != null 
                            ? Text(item.subtitle!, style: TextStyle(color: colors.textSecondary)) 
                            : null,
                        trailing: isSelected 
                            ? Icon(FluentIcons.checkmark_24_regular, color: colors.primary) 
                            : null,
                        tileColor: isSelected ? colors.primary.withValues(alpha: 0.1) : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
