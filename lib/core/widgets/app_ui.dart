import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../theme/app_colors_extension.dart';

/// Shared building blocks of the redesigned screens: cards, grouped list
/// rows, section headers, icon tiles, pills, segmented choices, select
/// fields and empty states. They follow the theme, light and dark.

bool _isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

/// A faint fill for tracks and placeholders.
Color mutedFill(BuildContext context) {
  final c = context.appColors;
  return Color.alphaBlend(c.textPrimary.withValues(alpha: _isDark(context) ? 0.08 : 0.05), c.background);
}

/// An icon on a soft tinted square.
class IconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double? iconSize;
  final Color? background;

  const IconTile({super.key, required this.icon, required this.color, this.size = 40, this.iconSize, this.background});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: _isDark(context) ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: color, size: iconSize ?? size * 0.5),
    );
  }
}

/// A white card with a hairline border. Tappable when [onTap] is set, with
/// a gentle press effect.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final double radius;

  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.color, this.radius = 20});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final card = Material(
      color: color ?? c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius), side: BorderSide(color: c.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
    return onTap == null ? card : PressScale(child: card);
  }
}

/// Shrinks its child slightly while pressed, so taps feel physical.
class PressScale extends StatefulWidget {
  final Widget child;
  const PressScale({super.key, required this.child});

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Rows inside one card, separated by inset dividers.
class AppListGroup extends StatelessWidget {
  final List<Widget> children;
  final double dividerIndent;

  const AppListGroup({super.key, required this.children, this.dividerIndent = 68});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(Divider(height: 1, thickness: 1, indent: dividerIndent, color: c.divider));
      rows.add(children[i]);
    }
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: c.border)),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, children: rows),
    );
  }
}

/// One row of a list: icon tile, title and subtitle, then a trailing value.
class AppListRow extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final EdgeInsetsGeometry padding;

  const AppListRow({
    super.key,
    this.icon,
    this.iconColor,
    this.leading,
    required this.title,
    this.subtitle,
    this.subtitleWidget,
    this.trailing,
    this.onTap,
    this.showChevron = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            if (leading != null) leading! else if (icon != null) IconTile(icon: icon!, color: iconColor ?? c.primary),
            if (leading != null || icon != null) const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: c.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
                  if (subtitleWidget != null) ...[
                    const SizedBox(height: 3),
                    subtitleWidget!,
                  ] else if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: c.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            if (showChevron) ...[
              const SizedBox(width: 6),
              Icon(FluentIcons.chevron_right_20_regular, size: 18, color: c.textSecondary),
            ],
          ],
        ),
      ),
    );
  }
}

/// A section title with an optional count and an action such as "See all".
class SectionHeader extends StatelessWidget {
  final String title;
  final int? count;
  final Color? countColor;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  const SectionHeader({
    super.key,
    required this.title,
    this.count,
    this.countColor,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.only(bottom: 10),
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final pillColor = countColor ?? c.pending;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          // Title and count take the free width, so the action sits at the
          // right edge whatever the title's length.
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: c.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
                ),
                if (count != null && count! > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                    decoration: BoxDecoration(color: pillColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
                    child: Text('$count', style: TextStyle(color: pillColor, fontSize: 12, fontWeight: FontWeight.w800)),
                  ),
                ],
              ],
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(44, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

/// A small upper-case status label: OVERDUE, PAID, ACTIVE.
class StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const StatusPill({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: _isDark(context) ? 0.2 : 0.12), borderRadius: BorderRadius.circular(7)),
      child: Text(label.toUpperCase(),
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.3)),
    );
  }
}

/// A small upper-case label above a group of fields or rows.
class GroupLabel extends StatelessWidget {
  final String text;
  final EdgeInsetsGeometry padding;
  const GroupLabel(this.text, {super.key, this.padding = const EdgeInsets.fromLTRB(4, 8, 4, 8)});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Text(text.toUpperCase(),
          style: TextStyle(color: context.appColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
    );
  }
}

/// One choice of an [AppSegmented].
class AppSegment<T> {
  final T value;
  final String label;
  final IconData? icon;
  const AppSegment(this.value, this.label, {this.icon});
}

/// Two to four choices side by side; the chosen one sits on a raised pill.
/// All choices stay visible, one tap each.
class AppSegmented<T> extends StatelessWidget {
  final List<AppSegment<T>> segments;
  final T? selected;
  final ValueChanged<T>? onChanged;
  final Color? selectedColor;

  const AppSegmented({super.key, required this.segments, required this.selected, required this.onChanged, this.selectedColor});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final dark = _isDark(context);
    final pill = dark ? Color.alphaBlend(Colors.white.withValues(alpha: 0.12), c.surface) : Colors.white;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Color.alphaBlend(c.textPrimary.withValues(alpha: dark ? 0.1 : 0.06), c.background),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
              child: Semantics(
                selected: s.value == selected,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onChanged == null ? null : () => onChanged!(s.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    constraints: const BoxConstraints(minHeight: 40),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    decoration: BoxDecoration(
                      color: s.value == selected ? pill : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: s.value == selected && !dark
                          ? [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, 1))]
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (s.icon != null) ...[
                          Icon(s.icon, size: 16, color: s.value == selected ? (selectedColor ?? c.primaryDark) : c.textSecondary),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            s.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: s.value == selected ? FontWeight.w800 : FontWeight.w600,
                              color: s.value == selected ? (selectedColor ?? c.primaryDark) : c.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A field that opens a picker: icon tile, a small label, the chosen value
/// (or a grey prompt) and a chevron. Used for every list choice in forms.
class AppSelectField extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final String? value;
  final Widget? valueWidget;
  final String placeholder;
  final VoidCallback? onTap;
  final String? errorText;

  /// Inside an [AppListGroup]: no border of its own.
  final bool grouped;

  const AppSelectField({
    super.key,
    required this.label,
    this.icon,
    this.iconColor,
    this.value,
    this.valueWidget,
    String? placeholder,
    this.onTap,
    this.errorText,
    this.grouped = false,
  }) : placeholder = placeholder ?? 'Choose';

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final hasValue = valueWidget != null || (value != null && value!.isNotEmpty);
    final hasError = errorText != null && errorText!.isNotEmpty;
    final row = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            if (icon != null) ...[
              IconTile(
                icon: icon!,
                color: hasValue ? (iconColor ?? c.primary) : c.textSecondary,
                background: hasValue ? null : mutedFill(context),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: hasError ? c.expense : c.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  if (valueWidget != null)
                    DefaultTextStyle.merge(
                      style: TextStyle(color: c.textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      child: valueWidget!,
                    )
                  else
                    Text(
                      hasValue ? value! : placeholder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: hasValue ? c.textPrimary : c.textSecondary,
                        fontSize: 15,
                        fontWeight: hasValue ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(FluentIcons.chevron_right_20_regular, size: 18, color: onTap == null ? c.textDisabled : c.textSecondary),
          ],
        ),
      ),
    );

    final field = grouped
        ? Material(color: Colors.transparent, child: row)
        : Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: hasError ? c.expense : c.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: row,
          );
    if (!hasError) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        field,
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
          child: Text(errorText!, style: TextStyle(color: c.expense, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}

/// A friendly empty state: icon, a line of explanation and one action.
class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppEmptyState({super.key, required this.icon, required this.title, this.message, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTile(icon: icon, color: c.primary, size: 64, iconSize: 30),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(message!,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 14, height: 1.4)),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(FluentIcons.add_20_regular, size: 18),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// A grey block that gently pulses while content loads, in place of a
/// spinner.
class SkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;
  const SkeletonBox({super.key, this.width, this.height = 16, this.radius = 10});

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fill = mutedFill(context);
    return FadeTransition(
      opacity: Tween<double>(begin: 0.55, end: 1).animate(_controller),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(widget.radius)),
      ),
    );
  }
}

/// Placeholder rows shaped like a list, shown while it loads.
class SkeletonList extends StatelessWidget {
  final int rows;
  const SkeletonList({super.key, this.rows = 4});

  @override
  Widget build(BuildContext context) {
    // Top-aligned so it stays one short card even when given a whole page.
    return Align(
      alignment: Alignment.topCenter,
      child: AppListGroup(
      children: [
        for (var i = 0; i < rows; i++)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                SkeletonBox(width: 40, height: 40, radius: 12),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 140, height: 14),
                      SizedBox(height: 8),
                      SkeletonBox(width: 90, height: 12),
                    ],
                  ),
                ),
                SkeletonBox(width: 64, height: 16),
              ],
            ),
          ),
      ],
    ),
    );
  }
}
