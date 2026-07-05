import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../theme/app_theme.dart';

class AppBottomNav extends StatelessWidget {
  final Widget child;

  const AppBottomNav({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final colors = context.colors;
    
    int currentIndex = 0;
    if (location == '/') currentIndex = 0;
    if (location == '/transactions') currentIndex = 1;
    if (location == '/reports') currentIndex = 2;
    if (location == '/more') currentIndex = 3;

    return Scaffold(
      body: child,
      floatingActionButton: Container(
        height: 64,
        width: 64,
        margin: const EdgeInsets.only(top: 30),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => context.push('/add-transaction'),
          backgroundColor: colors.primary,
          elevation: 0,
          child: const Icon(Icons.add, color: Colors.white, size: 32),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: colors.surface,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        height: 65,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              context,
              icon: FluentIcons.home_24_regular,
              activeIcon: FluentIcons.home_24_filled,
              label: 'Home',
              isSelected: currentIndex == 0,
              onTap: () => context.go('/'),
              colors: colors,
            ),
            _buildNavItem(
              context,
              icon: FluentIcons.list_24_regular,
              activeIcon: FluentIcons.list_24_filled,
              label: 'Transactions',
              isSelected: currentIndex == 1,
              onTap: () => context.go('/transactions'),
              colors: colors,
            ),
            const SizedBox(width: 40), // FAB space
            _buildNavItem(
              context,
              icon: FluentIcons.data_pie_24_regular,
              activeIcon: FluentIcons.data_pie_24_filled,
              label: 'Reports',
              isSelected: currentIndex == 2,
              onTap: () => context.go('/reports'),
              colors: colors,
            ),
            _buildNavItem(
              context,
              icon: FluentIcons.more_horizontal_24_regular,
              activeIcon: FluentIcons.more_horizontal_24_filled,
              label: 'More',
              isSelected: currentIndex == 3,
              onTap: () => context.go('/more'),
              colors: colors,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required dynamic colors,
  }) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? activeIcon : icon,
            color: isSelected ? colors.primary : colors.textDisabled,
            size: 24,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: isSelected ? colors.primary : colors.textDisabled,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
