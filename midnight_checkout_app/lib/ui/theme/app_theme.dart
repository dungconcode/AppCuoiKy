import 'package:flutter/material.dart';

import '../models/ui_models.dart';

/// Visual tokens derived directly from `Assets/00_art_style_guide/` and
/// the approved 1080x1920 screen mockups in `Assets/01_screen_mockups/`.
class AppColors {
  const AppColors._();

  // Core palette (art_direction.md & render_base.py)
  static const Color ink = Color(0xFF10232D);
  static const Color inkDeep = Color(0xFF0A1B24);
  static const Color inkResult = Color(0xFF102932);
  static const Color inkCert = Color(0xFF162933);
  static const Color paper = Color(0xFFE9F4E9);
  static const Color paperWarm = Color(0xFFF3F4E7);
  static const Color light = Color(0xFFEBF8F5);
  static const Color secondaryText = Color(0xFFCCE2E0);
  static const Color mutedText = Color(0xFF9CB8B7);

  // Accent colors
  static const Color mint = Color(0xFF72E3BF);
  static const Color mintSoft = Color(0xFF9BE4D3);
  static const Color mintBright = Color(0xFFBBE8D9);
  static const Color gold = Color(0xFFFFCA70);
  static const Color goldLight = Color(0xFFFFE1A1);
  static const Color goldBright = Color(0xFFF9D88D);
  static const Color goldTitle = Color(0xFFFFE3A4);
  static const Color teal = Color(0xFF28515C);
  static const Color tealDark = Color(0xFF153038);
  static const Color ghostPurple = Color(0xFFDCA1EF);
  static const Color ghostSoft = Color(0xFFEDDFF5);
  static const Color dangerRed = Color(0xFFF78483);
  static const Color dangerText = Color(0xFFFFACAE);
  static const Color floorBase = Color(0xFF92B6B6);

  // Glass HUD & panels (render_gameplay.py)
  static const Color glassFill = Color(0xFF0D2C36);
  static const Color glassRim = Color(0x67D6FDF5);
  static const Color glassHighlight = Color(0x32E1FFFC);
  static const Color dpadFill = Color(0xFF679798);
  static const Color dpadRim = Color(0x6CCDF9F2);
  static const Color actionBtnFill = Color(0xFF1E474F);
  static const Color badgePillBg = Color(0xFFD7E9E6);
  static const Color badgePillRim = Color(0xFFF1FAF8);

  // Receipt & certificate surfaces (render_results.py & render_manager.py)
  static const Color receiptPaper = Color(0xFFF3EBD2);
  static const Color receiptHeader = Color(0xFFF7E5B7);
  static const Color receiptBorder = Color(0xFFFFF8E2);
  static const Color receiptDivider = Color(0xFFC5C2AD);
  static const Color receiptLabel = Color(0xFF2B4447);
  static const Color receiptMuted = Color(0xFF4D5C56);
  static const Color receiptBrown = Color(0xFF875D26);

  static const Color certPaper = Color(0xFFF3E8CA);
  static const Color certHeader = Color(0xFF3D372C);
  static const Color certBorder = Color(0xFFB89155);
  static const Color certSubtle = Color(0xFF65583E);

  // Pause overlay (render_pause.py)
  static const Color pauseBackdrop = Color(0x98081520);
  static const Color pauseMetricBg = Color(0xFF2C5364);
  static const Color pauseMetricRim = Color(0xFF5A8C98);
  static const Color pauseTitleGold = Color(0xFFF7E2A1);
  static const Color pauseLeaveText = Color(0xFFF7D8D8);

  // Board overlays
  static const Color visionFill = Color(0x709A74B8);
  static const Color visionStripe = Color(0x55E2C4F5);
  static const Color flashlightFill = Color(0x55FFF1B8);
  static const Color flashlightBorder = Color(0xAAFFE382);
  static const Color puddleFill = Color(0xBB3E8DA8);
  static const Color puddleRim = Color(0xDD9CE4F5);
  static const Color wallHitFlash = Color(0xCCFF7C7C);
  static const Color playerHighlight = Color(0xFF72E3BF);
  static const Color exitAmber = Color(0xFFEAB16D);
}

class AppTypography {
  const AppTypography._();

  static UiLanguage activeLanguage = UiLanguage.en;

  static String fontFor(UiLanguage language) =>
      language == UiLanguage.vi ? 'GrenzeGotisch' : 'Creepster';

  static String get primaryFontFamily => fontFor(activeLanguage);
  static const List<String> fallbackFontFamilies = <String>['GrenzeGotisch'];

  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextStyle heading(double size, {Color color = AppColors.light}) {
    final isVi = activeLanguage == UiLanguage.vi;
    return TextStyle(
      fontFamily: primaryFontFamily,
      fontFamilyFallback: fallbackFontFamilies,
      fontSize: isVi ? size * 1.04 : size,
      fontWeight: isVi ? FontWeight.w700 : FontWeight.w400,
      color: color,
      height: 1.15,
      letterSpacing: isVi ? 0.3 : 0.6,
    );
  }

  static TextStyle body(
    double size, {
    Color color = AppColors.secondaryText,
    FontWeight weight = FontWeight.w400,
  }) {
    final isVi = activeLanguage == UiLanguage.vi;
    return TextStyle(
      fontFamily: primaryFontFamily,
      fontFamilyFallback: fallbackFontFamilies,
      fontSize: isVi ? size * 1.05 : size,
      fontWeight: isVi ? FontWeight.w500 : weight,
      color: color,
      height: 1.3,
      letterSpacing: isVi ? 0.2 : 0.4,
    );
  }

  static TextStyle metric(double size, {Color color = AppColors.light}) {
    final isVi = activeLanguage == UiLanguage.vi;
    return TextStyle(
      fontFamily: primaryFontFamily,
      fontFamilyFallback: fallbackFontFamilies,
      fontSize: isVi ? size * 1.04 : size,
      fontWeight: isVi ? FontWeight.w700 : FontWeight.w400,
      color: color,
      height: 1.1,
      letterSpacing: 0.5,
      fontFeatures: tabularFigures,
    );
  }
}

class AppTheme {
  const AppTheme._();

  /// Minimum interactive touch target per GDD §14.
  static const double minTouchTarget = 48.0;

  /// Swipe distance threshold in logical pixels (dp) per GDD §6.
  static const double swipeThresholdDp = 24.0;

  static ThemeData build({UiLanguage language = UiLanguage.en}) {
    final family = AppTypography.fontFor(language);
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      fontFamily: family,
      fontFamilyFallback: AppTypography.fallbackFontFamilies,
    );
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.ink,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.mint,
        onPrimary: AppColors.ink,
        secondary: AppColors.gold,
        onSecondary: AppColors.ink,
        surface: AppColors.tealDark,
        onSurface: AppColors.light,
        error: AppColors.dangerRed,
        onError: AppColors.ink,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: family,
        fontFamilyFallback: AppTypography.fallbackFontFamilies,
        bodyColor: AppColors.paper,
        displayColor: AppColors.light,
      ),
    );
  }
}

/// Formats elapsed milliseconds as `MM:SS` for HUD (completed seconds per GDD §11).
String formatHudClock(int elapsedMs) {
  final safeMs = elapsedMs < 0 ? 0 : elapsedMs;
  final totalSeconds = safeMs ~/ 1000;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = seconds.toString().padLeft(2, '0');
  return '$mm:$ss';
}

/// Formats elapsed milliseconds as `MM:SS,mmm` for results & promotion receipts
/// (Vietnamese decimal comma matching `level_complete.png` and `all_levels_completed.png`).
String formatReceiptClock(int elapsedMs) {
  final safeMs = elapsedMs < 0 ? 0 : elapsedMs;
  final totalSeconds = safeMs ~/ 1000;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  final millis = safeMs % 1000;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = seconds.toString().padLeft(2, '0');
  final mmm = millis.toString().padLeft(3, '0');
  return '$mm:$ss,$mmm';
}
