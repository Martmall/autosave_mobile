import 'package:flutter/material.dart';

/// Design tokens — v2 (hybrid).
///
/// Strategy:
///   - BRAND palette stays fixed across modes (navy + gold — identity doesn't
///     change between light and dark, only the surfaces around it do).
///   - SEMANTIC tokens (surface, cardBg, textPrimary, border, etc) are
///     resolved per mode via the AppColors.of(context) extension on
///     BuildContext. This is how we get dark-mode support without scattering
///     `Theme.of(context).brightness == dark` checks through every widget.
///
/// Anti-pattern: do NOT use AppColors.navy900 for a background. Use
/// AppColors.of(context).surface instead. Brand tokens are for brand moments
/// (CTAs, logos, the hero banner), not for chrome.
class AppColors {
  AppColors._();

  // ==========================================================================
  // BRAND — fixed across light and dark modes.
  // ==========================================================================
  static const Color navy50 = Color(0xFFE6F1FB);
  static const Color navy100 = Color(0xFFB5D4F4);
  static const Color navy200 = Color(0xFF85B7EB);
  static const Color navy400 = Color(0xFF378ADD);
  static const Color navy600 = Color(0xFF185FA5);
  static const Color navy800 = Color(0xFF0C447C);
  static const Color navy900 = Color(0xFF042C53);
  static const Color navy950 = Color(0xFF021A33);

  static const Color gold50 = Color(0xFFFAEEDA);
  static const Color gold400 = Color(0xFFEF9F27);
  static const Color gold600 = Color(0xFFBA7517);
  static const Color gold700 = Color(0xFF854F0B);

  // Status colors — work on both modes.
  static const Color green600 = Color(0xFF1D9E75);
  static const Color green800 = Color(0xFF0F6E56);
  static const Color red600 = Color(0xFFE24B4A);
  static const Color red800 = Color(0xFF791F1F);
  static const Color amber500 = Color(0xFFEF9F27);

  // ==========================================================================
  // SEMANTIC — resolved per mode. Use via AppColors.of(context).
  // ==========================================================================
  static SemanticColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? _darkSemantics
        : _lightSemantics;
  }

  // Exposed to AppTheme so it can build a ThemeData against each palette.
  static const SemanticColors lightSemantics = _lightSemantics;
  static const SemanticColors darkSemantics = _darkSemantics;

  static const SemanticColors _lightSemantics = SemanticColors(
    // Page + card surfaces
    background: Color(0xFFF5F6F8),       // page background
    surface: Color(0xFFFFFFFF),          // card / sheet surface
    surfaceElevated: Color(0xFFFFFFFF),  // modal / floating surface
    surfaceMuted: Color(0xFFFAFAFA),     // skeleton / input background
    surfaceInverted: Color(0xFF0A1220),  // dark pill (nav, chips on light)

    // Text
    textPrimary: Color(0xFF141414),
    textSecondary: Color(0xFF5B5B5B),
    textTertiary: Color(0xFF9B9B9B),
    textInverted: Color(0xFFFFFFFF),     // for dark surfaces

    // Borders / dividers
    border: Color(0xFFECECEC),
    borderStrong: Color(0xFFDCDCDC),
    divider: Color(0x14000000),

    // Brand-mapped
    brandPrimary: navy900,
    brandPrimarySoft: Color(0xFFE6F1FB),  // navy50
    brandAccent: gold600,
    brandAccentSoft: gold50,
  );

  static const SemanticColors _darkSemantics = SemanticColors(
    // In dark mode the background is the deepest surface, cards are lifted.
    background: Color(0xFF050810),       // near-black with a blue cast
    surface: Color(0xFF0F1623),          // lifted card
    surfaceElevated: Color(0xFF18212F),  // modal / highest surface
    surfaceMuted: Color(0xFF0A0F19),     // input / skeleton (darker than bg)
    surfaceInverted: Color(0xFFFAFAFA),  // light pill (nav on dark)

    textPrimary: Color(0xFFF5F6F8),
    textSecondary: Color(0xFFA8ACB5),
    textTertiary: Color(0xFF6B7280),
    textInverted: Color(0xFF0A0F19),     // for light surfaces

    border: Color(0xFF1C2432),
    borderStrong: Color(0xFF2A3446),
    divider: Color(0x1FFFFFFF),

    // Brand — lighter navy in dark mode so it reads as brand rather than
    // vanishing into the background.
    brandPrimary: navy400,
    brandPrimarySoft: Color(0xFF0C447C),  // navy800 — softer brand surface
    brandAccent: gold400,                  // brighter gold in dark
    brandAccentSoft: Color(0xFF3A2910),   // warm dark surface
  );
}

/// Resolved color set for one brightness mode. Access via AppColors.of(ctx).
class SemanticColors {
  const SemanticColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.surfaceInverted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textInverted,
    required this.border,
    required this.borderStrong,
    required this.divider,
    required this.brandPrimary,
    required this.brandPrimarySoft,
    required this.brandAccent,
    required this.brandAccentSoft,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color surfaceInverted;

  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textInverted;

  final Color border;
  final Color borderStrong;
  final Color divider;

  final Color brandPrimary;
  final Color brandPrimarySoft;
  final Color brandAccent;
  final Color brandAccentSoft;
}

// ===========================================================================
// SPACING — consistent rhythm via a 4pt scale.
// ===========================================================================
class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;
  static const double massive = 64;
}

// ===========================================================================
// RADII — reference uses very rounded corners; match that.
// ===========================================================================
class AppRadius {
  AppRadius._();
  static const Radius xs = Radius.circular(8);
  static const Radius sm = Radius.circular(12);
  static const Radius md = Radius.circular(16);
  static const Radius lg = Radius.circular(20);
  static const Radius xl = Radius.circular(24);
  static const Radius xxl = Radius.circular(28);
  static const Radius pill = Radius.circular(999);

  static const BorderRadius cardSmall = BorderRadius.all(sm);
  static const BorderRadius card = BorderRadius.all(md);
  static const BorderRadius cardLarge = BorderRadius.all(lg);
  static const BorderRadius cardXLarge = BorderRadius.all(xl);
  static const BorderRadius sheet = BorderRadius.vertical(top: xxl);
  static const BorderRadius pillAll = BorderRadius.all(pill);
}

// ===========================================================================
// ELEVATION — subtle; relying on surface contrast for hierarchy.
// ===========================================================================
class AppElevation {
  AppElevation._();

  static List<BoxShadow> subtle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark ? const Color(0x3D000000) : const Color(0x0A000000),
        offset: const Offset(0, 2),
        blurRadius: 8,
      ),
    ];
  }

  static List<BoxShadow> raised(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark ? const Color(0x66000000) : const Color(0x14000000),
        offset: const Offset(0, 4),
        blurRadius: 16,
      ),
    ];
  }

  /// For the floating pill nav — more pronounced to separate it from content.
  static List<BoxShadow> floating(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark ? const Color(0x80000000) : const Color(0x1F000000),
        offset: const Offset(0, 8),
        blurRadius: 24,
        spreadRadius: -4,
      ),
    ];
  }
}
