import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../theme/app_colors_extension.dart';

class AppFeedback {
  static void _show(
    BuildContext context, {
    required String title,
    String? message,
    required Color color,
    required IconData icon,
  }) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.hideCurrentSnackBar();
    scaffoldMessenger.showSnackBar(
      SnackBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        behavior: SnackBarBehavior.floating,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        duration: const Duration(seconds: 4),
        content: Container(
          decoration: BoxDecoration(
            color: context.appColors.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.appColors.border, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: context.appColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        message,
                        style: TextStyle(
                          color: context.appColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void success(
    BuildContext context, {
    required String title,
    String? message,
  }) {
    _show(
      context,
      title: title,
      message: message,
      color: context.appColors.income, // green
      icon: FluentIcons.checkmark_circle_24_regular,
    );
  }

  static void error(
    BuildContext context, {
    required String title,
    String? message,
  }) {
    _show(
      context,
      title: title,
      message: message,
      color: context.appColors.expense, // red
      icon: FluentIcons.error_circle_24_regular,
    );
  }

  static void warning(
    BuildContext context, {
    required String title,
    String? message,
  }) {
    _show(
      context,
      title: title,
      message: message,
      color: context.appColors.budgetWarning, // orange
      icon: FluentIcons.warning_24_regular,
    );
  }

  static void info(
    BuildContext context, {
    required String title,
    String? message,
  }) {
    _show(
      context,
      title: title,
      message: message,
      color: context.appColors.primary, // blue
      icon: FluentIcons.info_24_regular,
    );
  }
}
