import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart' show GoogleFonts;
import 'app_colors.dart';

/// Role-based Material 3 themes with Noto Sans Khmer, line-height 1.5,
/// and tabular numerals for financial/stock figures.
abstract final class AppTheme {
  static TextStyle _khmer(
    TextStyle? base, {
    required Color color,
    double? fontSize,
    FontWeight? fontWeight,
  }) {
    return GoogleFonts.notoSansKhmer(
      textStyle: base,
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.5,
    );
  }

  static TextTheme _buildTextTheme(
    TextTheme base,
    Color textColor,
    Color mutedColor,
  ) {
    return base.copyWith(
      displayLarge: _khmer(base.displayLarge, color: textColor, fontWeight: FontWeight.w700),
      headlineLarge: _khmer(base.headlineLarge, color: textColor, fontSize: 24, fontWeight: FontWeight.w700),
      headlineMedium: _khmer(base.headlineMedium, color: textColor, fontSize: 20, fontWeight: FontWeight.w600),
      titleLarge: _khmer(base.titleLarge, color: textColor, fontSize: 18, fontWeight: FontWeight.w600),
      titleMedium: _khmer(base.titleMedium, color: textColor, fontSize: 16, fontWeight: FontWeight.w600),
      bodyLarge: _khmer(base.bodyLarge, color: textColor, fontSize: 16, fontWeight: FontWeight.w400),
      bodyMedium: _khmer(base.bodyMedium, color: textColor, fontSize: 14, fontWeight: FontWeight.w400),
      bodySmall: _khmer(base.bodySmall, color: mutedColor, fontSize: 12, fontWeight: FontWeight.w400),
      labelLarge: _khmer(base.labelLarge, color: textColor, fontSize: 14, fontWeight: FontWeight.w600),
      labelMedium: _khmer(base.labelMedium, color: mutedColor, fontSize: 12, fontWeight: FontWeight.w600),
      labelSmall: _khmer(base.labelSmall, color: mutedColor, fontSize: 11, fontWeight: FontWeight.w500),
    );
  }

  /// Helper to apply tabular numerals (`tnum`) to any TextStyle.
  static TextStyle tabular(
    TextStyle? base, {
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
  }) {
    return (base ?? const TextStyle()).copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Emerald Green light theme for Auth, Owner, and Sales Staff.
  static ThemeData emeraldLight() {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = _buildTextTheme(
      base.textTheme,
      AppColors.lightOnBackground,
      AppColors.lightOnSurfaceVariant,
    );
    return base.copyWith(
      colorScheme: const ColorScheme.light(
        primary: AppColors.brandEmerald,
        onPrimary: Colors.white,
        primaryContainer: AppColors.brandEmeraldTint,
        onPrimaryContainer: Color(0xFF002113),
        secondary: AppColors.warehouseBlue,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.warehouseBlueTint,
        onSecondaryContainer: Color(0xFF00174B),
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightOnBackground,
        surfaceContainerHighest: AppColors.lightSurfaceVariant,
        onSurfaceVariant: AppColors.lightOnSurfaceVariant,
        outline: AppColors.lightOutline,
        error: AppColors.statusUnpaid,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: AppColors.lightBackground,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightSurface,
        foregroundColor: AppColors.lightOnBackground,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.lightOutline),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightOutline,
        thickness: 1,
        space: 1,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedItemColor: AppColors.brandEmeraldDark,
        unselectedItemColor: AppColors.lightOnSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }

  /// Warehouse Blue light theme for Stock Keeper.
  static ThemeData warehouseBlue() {
    final emerald = emeraldLight();
    return emerald.copyWith(
      colorScheme: emerald.colorScheme.copyWith(
        primary: AppColors.warehouseBlue,
        onPrimary: Colors.white,
        primaryContainer: AppColors.warehouseBlueTint,
        onPrimaryContainer: const Color(0xFF00174B),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedItemColor: AppColors.warehouseBlue,
        unselectedItemColor: AppColors.lightOnSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }

  /// Dark Slate theme for Super Admin.
  static ThemeData darkSlate() {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = _buildTextTheme(
      base.textTheme,
      AppColors.darkOnBackground,
      AppColors.darkOnSurfaceVariant,
    );
    return base.copyWith(
      colorScheme: const ColorScheme.dark(
        primary: AppColors.brandEmerald,
        onPrimary: Color(0xFF003824),
        primaryContainer: Color(0xFF005236),
        onPrimaryContainer: Color(0xFFBEFFDB),
        secondary: AppColors.darkSecondary,
        onSecondary: Color(0xFF002A78),
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkOnBackground,
        surfaceContainerHighest: AppColors.darkSurfaceVariant,
        onSurfaceVariant: AppColors.darkOnSurfaceVariant,
        outline: AppColors.darkOutline,
        error: AppColors.darkError,
        onError: Color(0xFF410002),
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.darkOnBackground,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.darkOutline),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkOutline,
        thickness: 1,
        space: 1,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedItemColor: AppColors.darkPrimary,
        unselectedItemColor: AppColors.darkOnSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}
