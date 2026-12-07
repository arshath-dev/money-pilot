import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../theme/app_colors_extension.dart';

/// The app's bottom bar: four tabs with a raised add button in the middle.
/// The open tab sits on a soft green pill.
class AppBottomNav extends StatelessWidget {
  final Widget child;

  const AppBottomNav({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final colors = context.appColors;

    int currentIndex = 0;
    if (location == '/') currentIndex = 0;
    if (location == '/transactions') currentIndex = 1;
    if (location == '/reports') currentIndex = 2;
    if (location == '/more') currentIndex = 3;

    void go(String path) {
      HapticFeedback.selectionClick();
      context.go(path);
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                _NavItem(
                  icon: FluentIcons.home_24_regular,
                  activeIcon: FluentIcons.home_24_filled,
                  label: 'Home',
                  selected: currentIndex == 0,
                  onTap: () => go('/'),
                ),
                _NavItem(
                  icon: FluentIcons.list_24_regular,
                  activeIcon: FluentIcons.list_24_filled,
                  label: 'Transactions',
                  selected: currentIndex == 1,
                  onTap: () => go('/transactions'),
                ),
                Expanded(
                  child: Center(
                    child: Semantics(
                      button: true,
                      label: 'Add transaction',
                      child: Material(
                        color: colors.primary,
                        shape: const CircleBorder(),
                        elevation: 3,
                        shadowColor: colors.primary.withValues(alpha: 0.5),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            HapticFeedback.lightImpact();
                            context.push('/add-transaction');
                          },
                          child: const SizedBox(
                            width: 54,
                            height: 54,
                            child: Icon(FluentIcons.add_24_regular, color: Colors.white, size: 28),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _NavItem(
                  icon: FluentIcons.data_pie_24_regular,
                  activeIcon: FluentIcons.data_pie_24_filled,
                  label: 'Reports',
                  selected: currentIndex == 2,
                  onTap: () => go('/reports'),
                ),
                _NavItem(
                  icon: FluentIcons.more_horizontal_24_regular,
                  activeIcon: FluentIcons.more_horizontal_24_filled,
                  label: 'More',
                  selected: currentIndex == 3,
                  onTap: () => go('/more'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final color = selected ? colors.primaryDark : colors.textSecondary;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                width: 56,
                height: 30,
                decoration: BoxDecoration(
                  color: selected ? colors.primary.withValues(alpha: 0.14) : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(selected ? activeIcon : icon, color: color, size: 22),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
