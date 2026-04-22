import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'design_tokens.dart';

/// App theme — v2.
///
/// Exports `AppTheme.light()` and `AppTheme.dark()`. The MaterialApp wires
/// both and uses `ThemeMode.system` to follow the OS preference. Users can
/// override in Settings later (we'll store the choice in TokenStorage).
///
/// Typography is Inter via google_fonts. One typographic scale, two palettes.
class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(_lightScheme, AppColors.lightSemantics);
  static ThemeData dark() => _build(_darkScheme, AppColors.darkSemantics);

  // ---------------------------------------------------------------------------
  // ColorScheme — feeds Material widgets we don't manually style.
  // ---------------------------------------------------------------------------
  static const _lightScheme = ColorScheme.light(
    primary: AppColors.navy900,
    onPrimary: Colors.white,
    secondary: AppColors.gold600,
    onSecondary: Colors.white,
    surface: Colors.white,
    onSurface: Color(0xFF141414),
    error: AppColors.red600,
    onError: Colors.white,
  );

  static const _darkScheme = ColorScheme.dark(
    primary: AppColors.navy400,
    onPrimary: Colors.white,
    secondary: AppColors.gold400,
    onSecondary: Color(0xFF0A0F19),
    surface: Color(0xFF0F1623),
    onSurface: Color(0xFFF5F6F8),
    error: AppColors.red600,
    onError: Colors.white,
  );

  static ThemeData _build(ColorScheme scheme, SemanticColors s) {
    final base = GoogleFonts.interTextTheme(
      scheme.brightness == Brightness.dark
          ? ThemeData.dark().textTheme
          : ThemeData.light().textTheme,
    );

    final textTheme = base.copyWith(
      // Display — used for big screen titles like "Welcome Back".
      displayLarge: base.displayLarge?.copyWith(
        fontSize: 34, fontWeight: FontWeight.w700, height: 1.15,
        letterSpacing: -0.8, color: s.textPrimary,
      ),
      displayMedium: base.displayMedium?.copyWith(
        fontSize: 28, fontWeight: FontWeight.w700, height: 1.2,
        letterSpacing: -0.6, color: s.textPrimary,
      ),

      // Headlines — screen and section titles.
      headlineLarge: base.headlineLarge?.copyWith(
        fontSize: 24, fontWeight: FontWeight.w700, height: 1.2,
        letterSpacing: -0.4, color: s.textPrimary,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 20, fontWeight: FontWeight.w700, height: 1.25,
        letterSpacing: -0.2, color: s.textPrimary,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 18, fontWeight: FontWeight.w600, height: 1.3,
        color: s.textPrimary,
      ),

      // Title — card headers.
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 17, fontWeight: FontWeight.w600, height: 1.3,
        color: s.textPrimary,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 15, fontWeight: FontWeight.w600, height: 1.35,
        color: s.textPrimary,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontSize: 13, fontWeight: FontWeight.w600, height: 1.35,
        color: s.textPrimary, letterSpacing: 0.1,
      ),

      // Body text.
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 15, fontWeight: FontWeight.w400, height: 1.5,
        color: s.textPrimary,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 13, fontWeight: FontWeight.w400, height: 1.5,
        color: s.textSecondary,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 11, fontWeight: FontWeight.w400, height: 1.4,
        color: s.textTertiary, letterSpacing: 0.2,
      ),

      // Labels — button text, chips, tags.
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1,
        color: s.textPrimary,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12, fontWeight: FontWeight.w600,
        color: s.textPrimary,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5,
        color: s.textTertiary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      scaffoldBackgroundColor: s.background,
      colorScheme: scheme,
      textTheme: textTheme,

      appBarTheme: AppBarTheme(
        backgroundColor: s.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: s.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: s.textPrimary, size: 22),
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: scheme.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),

      cardTheme: CardTheme(
        color: s.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardLarge),
        margin: EdgeInsets.zero,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 56),
          backgroundColor: s.surfaceInverted,
          foregroundColor: s.textInverted,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 15, color: s.textInverted,
          ),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl, vertical: AppSpacing.lg),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: s.brandPrimary,
          textStyle: textTheme.labelLarge,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: s.surface,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 18, vertical: 18),
        hintStyle: textTheme.bodyLarge?.copyWith(color: s.textTertiary),
        prefixIconColor: s.textSecondary,
        suffixIconColor: s.textSecondary,
        border: OutlineInputBorder(
          borderRadius: AppRadius.pillAll,
          borderSide: BorderSide(color: s.border, width: 0.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.pillAll,
          borderSide: BorderSide(color: s.border, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.pillAll,
          borderSide: BorderSide(color: s.brandPrimary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.pillAll,
          borderSide: const BorderSide(color: AppColors.red600, width: 1),
        ),
      ),

      dividerTheme: DividerThemeData(
        color: s.divider, space: 1, thickness: 0.5,
      ),

      // Bottom sheets (date picker etc).
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: s.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
      ),

      // Snack bars.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: s.surfaceInverted,
        contentTextStyle: TextStyle(color: s.textInverted, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
      ),

      splashFactory: InkSparkle.splashFactory,
    );
  }
}
