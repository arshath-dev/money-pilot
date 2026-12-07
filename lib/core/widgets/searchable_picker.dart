import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../theme/app_colors_extension.dart';
import 'app_ui.dart';

class SearchablePickerItem<T> {
  final T value;
  final String label;
  final String? subtitle;
  final Widget? leading;

  /// Drawn instead of [label] when the choice is more than plain text.
  final Widget? titleWidget;

  SearchablePickerItem({
    required this.value,
    required this.label,
    this.subtitle,
    this.leading,
    this.titleWidget,
  });
}

/// The one bottom sheet every list choice opens: a title, search when the
/// list is long, rows with icon tiles, a tick on the current choice, and an
/// optional button to add a new item.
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
      useSafeArea: true,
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

  bool get _searchable => widget.items.length > 7;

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
    final q = query.trim().toLowerCase();
    setState(() {
      _filteredItems = q.isEmpty
          ? widget.items
          : widget.items
              .where((item) =>
                  item.label.toLowerCase().contains(q) || (item.subtitle?.toLowerCase().contains(q) ?? false))
              .toList();
    });
  }

  Widget? _leading(SearchablePickerItem<T> item, AppColorsExtension colors) {
    final leading = item.leading;
    if (leading is Icon && leading.icon != null) {
      return IconTile(icon: leading.icon!, color: leading.color ?? colors.primary);
    }
    return leading;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * (_searchable ? 0.88 : 0.75)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 4),
              height: 4,
              width: 40,
              decoration: BoxDecoration(color: colors.border, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(widget.title,
                        style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(FluentIcons.dismiss_24_regular, color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            if (_searchable)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: _filterItems,
                  style: TextStyle(color: colors.textPrimary, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: 'Search',
                    prefixIcon: Icon(FluentIcons.search_24_regular, color: colors.textSecondary),
                    filled: true,
                    fillColor: mutedFill(context),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: colors.primary, width: 1.4),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            Flexible(
              child: _filteredItems.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        widget.items.isEmpty ? 'Nothing to choose yet.' : 'Nothing matches "${_searchController.text.trim()}".',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.textSecondary, fontSize: 14),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
                      itemCount: _filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = _filteredItems[index];
                        final isSelected = item.value == widget.initialValue;
                        final leading = _leading(item, colors);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: Material(
                            color: isSelected ? colors.primary.withValues(alpha: 0.1) : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => widget.onSelected(item.value),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                child: Row(
                                  children: [
                                    if (leading != null) ...[leading, const SizedBox(width: 12)],
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          DefaultTextStyle.merge(
                                            style: TextStyle(
                                              color: colors.textPrimary,
                                              fontSize: 15,
                                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                            ),
                                            child: item.titleWidget ?? Text(item.label),
                                          ),
                                          if (item.subtitle != null && item.subtitle!.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 2),
                                              child: Text(item.subtitle!,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (isSelected)
                                      Icon(FluentIcons.checkmark_24_filled, color: colors.primaryDark, size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (widget.addActionLabel != null && widget.onAddAction != null)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: widget.onAddAction,
                      style: TextButton.styleFrom(
                        backgroundColor: colors.primary.withValues(alpha: 0.1),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(FluentIcons.add_20_regular, size: 18),
                      label: Text(widget.addActionLabel!),
                    ),
                  ),
                ),
              )
            else
              SizedBox(height: media.padding.bottom),
          ],
        ),
      ),
    );
  }
}
