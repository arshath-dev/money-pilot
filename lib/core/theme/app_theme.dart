import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors_extension.dart';

class AppTheme {
  // Soft off-white light mode.
  static const _lightColors = AppColorsExtension(
    background: Color(0xFFF6F8F7),
    surface: Color(0xFFFFFFFF),
    surfaceLight: Color(0xFFFFFFFF),
    primary: Color(0xFF158F43),
    primaryDark: Color(0xFF0F7A37), // darker green for small text on white
    accent: Color(0xFF158F43),
    income: Color(0xFF128A41),
    expense: Color(0xFFC93C3C),
    savings: Color(0xFF0284C7),
    pending: Color(0xFFA35E00),
    transfer: Color(0xFF1D6FD1),
    textPrimary: Color(0xFF101828),
    textSecondary: Color(0xFF5B6876),
    textDisabled: Color(0xFF94A3B8),
    border: Color(0xFFE5EAE7),
    divider: Color(0xFFEEF1EF),
    budgetSafe: Color(0xFF158F43),
    budgetCareful: Color(0xFFD97706),
    budgetWarning: Color(0xFFEA580C),
    budgetOverspent: Color(0xFFC93C3C),
    currencyIncome: Color(0xFF3BA163),
    currencyExpense: Color(0xFFE07A7A),
  );

  static const _darkColors = AppColorsExtension(
    background: Color(0xFF000000),
    surface: Color(0xFF111111),
    surfaceLight: Color(0xFF181818),
    primary: Color(0xFF1FA756),
    primaryDark: Color(0xFF3CC274), // lighter green reads better on black
    accent: Color(0xFF2ECC71),
    income: Color(0xFF2EBD68),
    expense: Color(0xFFEF4444),
    savings: Color(0xFF3B82F6),
    pending: Color(0xFFF59E0B),
    transfer: Color(0xFF5B9BF0),
    textPrimary: Color(0xFFF5F5F5),
    textSecondary: Color(0xFFA3A3A3),
    textDisabled: Color(0xFF737373),
    border: Color(0xFF2A2A2A),
    divider: Color(0xFF222222),
    budgetSafe: Color(0xFF1FA756),
    budgetCareful: Color(0xFFF59E0B),
    budgetWarning: Color(0xFFF97316),
    budgetOverspent: Color(0xFFEF4444),
    currencyIncome: Color(0xFF6CCB92),
    currencyExpense: Color(0xFFF39A9A),
  );

  static ThemeData get lightTheme => _build(_lightColors, Brightness.light);
  static ThemeData get darkTheme => _build(_darkColors, Brightness.dark);

  static ThemeData _build(AppColorsExtension c, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = isDark ? ThemeData.dark() : ThemeData.light();
    // A faint fill for tracks, placeholders and pressed states.
    final muted = Color.alphaBlend(c.textPrimary.withValues(alpha: isDark ? 0.08 : 0.05), c.background);
    final softPrimary = c.primary.withValues(alpha: isDark ? 0.22 : 0.12);
    TextStyle font(double size, FontWeight weight, Color color) =>
        GoogleFonts.manrope(fontSize: size, fontWeight: weight, color: color);

    // Every Material surface uses our neutrals, so menus, chips, sheets and
    // dialogs never pick up the default purple/pink tint.
    final scheme = ColorScheme.fromSeed(seedColor: c.primary, brightness: brightness).copyWith(
      primary: c.primary,
      onPrimary: Colors.white,
      primaryContainer: softPrimary,
      onPrimaryContainer: c.primaryDark,
      secondary: c.primary,
      onSecondary: Colors.white,
      secondaryContainer: softPrimary,
      onSecondaryContainer: c.primaryDark,
      tertiary: c.savings,
      error: c.expense,
      onError: Colors.white,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceTint: Colors.transparent,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surface,
      surfaceContainerHighest: muted,
      outline: c.border,
      outlineVariant: c.divider,
      shadow: Colors.black,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: isDark ? const Color(0xFF333333) : c.border),
    );
    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      primaryColor: c.primary,
      canvasColor: c.surface,
      splashFactory: InkRipple.splashFactory,
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
      ),
      iconTheme: IconThemeData(color: c.textPrimary),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: c.textPrimary),
        titleTextStyle: font(18, FontWeight.w700, c.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.border),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: softPrimary,
        disabledColor: muted,
        side: BorderSide(color: c.border),
        shape: const StadiumBorder(),
        labelStyle: font(14, FontWeight.w600, c.textPrimary),
        secondaryLabelStyle: font(14, FontWeight.w700, c.primaryDark),
        checkmarkColor: c.primaryDark,
        iconTheme: IconThemeData(color: c.textSecondary, size: 18),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: Colors.black.withValues(alpha: 0.18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: font(15, FontWeight.w600, c.textPrimary),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: font(15, FontWeight.w600, c.textPrimary),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(c.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(6),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(c.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        dragHandleColor: c.border,
        dragHandleSize: const Size(40, 4),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        clipBehavior: Clip.antiAlias,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: font(20, FontWeight.w800, c.textPrimary),
        contentTextStyle: font(15, FontWeight.w500, c.textSecondary),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: c.primary,
        headerForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        todayBorder: BorderSide(color: c.primary),
        dividerColor: c.divider,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF262626) : c.textPrimary,
        contentTextStyle: font(14, FontWeight.w600, Colors.white),
        actionTextColor: c.currencyIncome,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        extendedTextStyle: font(15, FontWeight.w700, Colors.white),
      ),
      dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: buttonShape,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: font(16, FontWeight.w700, Colors.white),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: Colors.white,
          shape: buttonShape,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: font(15, FontWeight.w700, Colors.white),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          side: BorderSide(color: c.border),
          shape: buttonShape,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: font(15, FontWeight.w700, c.textPrimary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primaryDark,
          textStyle: font(14, FontWeight.w700, c.primaryDark),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.primary, width: 1.6)),
        errorBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.expense)),
        focusedErrorBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.expense, width: 1.6)),
        labelStyle: font(15, FontWeight.w500, c.textSecondary),
        floatingLabelStyle: font(14, FontWeight.w700, c.primaryDark),
        hintStyle: font(15, FontWeight.w500, c.textDisabled),
        prefixIconColor: c.textSecondary,
        suffixIconColor: c.textSecondary,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textSecondary,
        textColor: c.textPrimary,
        titleTextStyle: font(15, FontWeight.w600, c.textPrimary),
        subtitleTextStyle: font(13, FontWeight.w500, c.textSecondary),
      ),
      switchTheme: SwitchThemeData(
        // Off: a grey thumb on a muted track, so it reads on white cards.
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : c.textSecondary),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : muted),
        trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : c.border),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : null),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : c.textSecondary),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? softPrimary : c.surface),
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primaryDark : c.textPrimary),
          side: WidgetStatePropertyAll(BorderSide(color: c.border)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          textStyle: WidgetStatePropertyAll(font(14, FontWeight.w700, c.textPrimary)),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: c.primaryDark,
        unselectedLabelColor: c.textSecondary,
        indicatorColor: c.primary,
        dividerColor: Colors.transparent,
        labelStyle: font(14, FontWeight.w700, c.primaryDark),
        unselectedLabelStyle: font(14, FontWeight.w600, c.textSecondary),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: muted,
        circularTrackColor: Colors.transparent,
      ),
      sliderTheme: SliderThemeData(activeTrackColor: c.primary, thumbColor: c.primary, inactiveTrackColor: muted),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: c.surface,
        selectedItemColor: c.primaryDark,
        unselectedItemColor: c.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: isDark ? const Color(0xFF262626) : c.textPrimary, borderRadius: BorderRadius.circular(8)),
        textStyle: font(12, FontWeight.w600, Colors.white),
      ),
      extensions: [c],
    );
  }
}

extension AppThemeExtension on BuildContext {
  AppColorsExtension get colors => Theme.of(this).extension<AppColorsExtension>()!;
  TextTheme get textTheme => Theme.of(this).textTheme;

  // Money uses the app font with even-width digits, so amounts line up.
  TextStyle get amountLarge => GoogleFonts.manrope(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  TextStyle get amountMedium => GoogleFonts.manrope(
    fontSize: 17,
    fontWeight: FontWeight.w800,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  TextStyle get amountSmall => GoogleFonts.manrope(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
