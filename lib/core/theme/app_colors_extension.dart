import 'package:flutter/material.dart';

class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color background;
  final Color surface;
  final Color surfaceLight;
  final Color primary;
  final Color primaryDark;
  final Color accent;
  final Color income;
  final Color expense;
  final Color savings;
  final Color pending;
  final Color transfer;
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;
  final Color border;
  final Color divider;
  final Color budgetSafe;
  final Color budgetCareful;
  final Color budgetWarning;
  final Color budgetOverspent;

  const AppColorsExtension({
    required this.background,
    required this.surface,
    required this.surfaceLight,
    required this.primary,
    required this.primaryDark,
    required this.accent,
    required this.income,
    required this.expense,
    required this.savings,
    required this.pending,
    required this.transfer,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.border,
    required this.divider,
    required this.budgetSafe,
    required this.budgetCareful,
    required this.budgetWarning,
    required this.budgetOverspent,
  });

  @override
  AppColorsExtension copyWith({
    Color? background,
    Color? surface,
    Color? surfaceLight,
    Color? primary,
    Color? primaryDark,
    Color? accent,
    Color? income,
    Color? expense,
    Color? savings,
    Color? pending,
    Color? transfer,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? border,
    Color? divider,
    Color? budgetSafe,
    Color? budgetCareful,
    Color? budgetWarning,
    Color? budgetOverspent,
  }) {
    return AppColorsExtension(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceLight: surfaceLight ?? this.surfaceLight,
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      accent: accent ?? this.accent,
      income: income ?? this.income,
      expense: expense ?? this.expense,
      savings: savings ?? this.savings,
      pending: pending ?? this.pending,
      transfer: transfer ?? this.transfer,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      budgetSafe: budgetSafe ?? this.budgetSafe,
      budgetCareful: budgetCareful ?? this.budgetCareful,
      budgetWarning: budgetWarning ?? this.budgetWarning,
      budgetOverspent: budgetOverspent ?? this.budgetOverspent,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) {
      return this;
    }
    return AppColorsExtension(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceLight: Color.lerp(surfaceLight, other.surfaceLight, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      savings: Color.lerp(savings, other.savings, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
      transfer: Color.lerp(transfer, other.transfer, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      budgetSafe: Color.lerp(budgetSafe, other.budgetSafe, t)!,
      budgetCareful: Color.lerp(budgetCareful, other.budgetCareful, t)!,
      budgetWarning: Color.lerp(budgetWarning, other.budgetWarning, t)!,
      budgetOverspent: Color.lerp(budgetOverspent, other.budgetOverspent, t)!,
    );
  }
}

// BuildContext extension for easy access
extension AppThemeContext on BuildContext {
  AppColorsExtension get appColors => Theme.of(this).extension<AppColorsExtension>()!;
}
