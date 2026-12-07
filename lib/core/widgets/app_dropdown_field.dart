import 'package:flutter/material.dart';

import 'app_ui.dart';
import 'searchable_picker.dart';

/// The app's replacement for DropdownButtonFormField, taking the same
/// arguments. Two to four short choices show as one-tap segments; longer
/// lists show as a select field that opens the shared bottom sheet.
class AppDropdownField<T> extends FormField<T> {
  AppDropdownField({
    super.key,
    required List<DropdownMenuItem<T>>? items,
    required ValueChanged<T?>? onChanged,
    InputDecoration? decoration,
    T? initialValue,
    T? value,
    super.validator,
    super.onSaved,
    super.autovalidateMode,
    // Accepted for compatibility with DropdownButtonFormField; the new look
    // comes from the theme instead.
    Color? dropdownColor,
    TextStyle? style,
    bool isExpanded = false,
    Color? iconEnabledColor,
    Widget? hint,

    /// Set false to always use the select field, even for a few choices.
    bool inlineChoices = true,
  }) : super(
          initialValue: value ?? initialValue,
          enabled: onChanged != null,
          builder: (state) => _AppDropdownView<T>(
            state: state,
            items: items ?? const [],
            onChanged: onChanged,
            decoration: decoration,
            inlineChoices: inlineChoices,
          ),
        );

  @override
  FormFieldState<T> createState() => _AppDropdownFieldState<T>();
}

class _AppDropdownFieldState<T> extends FormFieldState<T> {
  @override
  void didUpdateWidget(covariant FormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Like DropdownButtonFormField's value: follow the parent's value.
    if (widget.initialValue != oldWidget.initialValue) setValue(widget.initialValue);
  }
}

class _Option<T> {
  final T? value;
  final String? text;
  final IconData? icon;
  final Widget child;
  const _Option(this.value, this.text, this.icon, this.child);
}

String? _textOf(Widget widget) {
  if (widget is Text) return widget.data ?? widget.textSpan?.toPlainText();
  if (widget is RichText) return widget.text.toPlainText();
  if (widget is Flex) {
    final parts = widget.children.map(_textOf).whereType<String>().toList();
    return parts.isEmpty ? null : parts.join(' ');
  }
  if (widget is Padding && widget.child != null) return _textOf(widget.child!);
  if (widget is Align && widget.child != null) return _textOf(widget.child!);
  if (widget is SizedBox && widget.child != null) return _textOf(widget.child!);
  if (widget is Flexible) return _textOf(widget.child);
  return null;
}

IconData? _iconOf(Widget widget) {
  if (widget is Icon) return widget.icon;
  if (widget is Flex) {
    for (final child in widget.children) {
      final icon = _iconOf(child);
      if (icon != null) return icon;
    }
  }
  if (widget is Padding && widget.child != null) return _iconOf(widget.child!);
  return null;
}

class _AppDropdownView<T> extends StatelessWidget {
  final FormFieldState<T> state;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final InputDecoration? decoration;
  final bool inlineChoices;

  const _AppDropdownView({
    super.key,
    required this.state,
    required this.items,
    required this.onChanged,
    required this.decoration,
    required this.inlineChoices,
  });

  void _choose(T? value) {
    state.didChange(value);
    onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context);
    final options = [
      for (final item in items) _Option<T>(item.value, _textOf(item.child), _iconOf(item.child), item.child),
    ];
    final label = decoration?.labelText ?? decoration?.hintText ?? 'Choose';
    final prefix = decoration?.prefixIcon;
    final icon = prefix is Icon ? prefix.icon : null;
    final selectedIndex = options.indexWhere((o) => o.value == state.value);
    final selected = selectedIndex < 0 ? null : options[selectedIndex];
    final errorText = state.errorText;

    final texts = options.map((o) => o.text).toList();
    final segmented = inlineChoices &&
        options.length >= 2 &&
        options.length <= 4 &&
        texts.every((t) => t != null && t.trim().length <= 10) &&
        texts.fold<int>(0, (sum, t) => sum + t!.trim().length) <= 30;

    if (segmented) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(label,
                style: TextStyle(
                  color: errorText != null ? colors.colorScheme.error : colors.colorScheme.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                )),
          ),
          AppSegmented<int>(
            segments: [for (var i = 0; i < options.length; i++) AppSegment(i, options[i].text!.trim())],
            selected: selectedIndex < 0 ? null : selectedIndex,
            onChanged: onChanged == null ? null : (i) => _choose(options[i].value),
          ),
          if (errorText != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
              child: Text(errorText,
                  style: TextStyle(color: colors.colorScheme.error, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
        ],
      );
    }

    return AppSelectField(
      label: label,
      icon: icon,
      value: selected?.text,
      valueWidget: selected != null && selected.text == null ? selected.child : null,
      placeholder: decoration?.hintText != null && decoration?.labelText != null ? decoration!.hintText : 'Choose',
      errorText: errorText,
      onTap: onChanged == null
          ? null
          : () async {
              FocusScope.of(context).unfocus();
              final index = await SearchablePicker.show<int>(
                context: context,
                title: label,
                initialValue: selectedIndex < 0 ? null : selectedIndex,
                items: [
                  for (var i = 0; i < options.length; i++)
                    SearchablePickerItem<int>(
                      value: i,
                      label: options[i].text ?? '',
                      titleWidget: options[i].text == null ? options[i].child : null,
                      leading: options[i].icon != null ? Icon(options[i].icon) : null,
                    ),
                ],
              );
              if (index != null) _choose(options[index].value);
            },
    );
  }
}
