import 'package:material_ui/material_ui.dart';

import '../models/ui_models.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/ui_assets.dart';
import '../widgets/mc_asset_image.dart';
import '../widgets/mc_glass.dart';

/// Splash screen matching `Assets/01_screen_mockups/splash_screen.png`.
class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    required this.progress,
    required this.statusText,
  });

  final double progress;
  final String statusText;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
          child: Column(
            children: <Widget>[
              const SizedBox(height: 28),
              McAssetImage(
                UiAssets.gameLogo,
                height: 92,
                fallback: Column(
                  children: <Widget>[
                    Text(
                      'MIDNIGHT',
                      style: AppTypography.heading(34, color: AppColors.light),
                    ),
                    Text(
                      'CHECKOUT',
                      style: AppTypography.heading(34, color: AppColors.mint),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const McIcon('basket', size: 52, color: AppColors.gold),
              const Spacer(),
              Text(
                statusText,
                style: AppTypography.body(14, color: AppColors.secondaryText),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: const Color(0xFF1E3A45),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.mint),
                ),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }
}

/// Main Menu screen matching `Assets/01_screen_mockups/main_menu.png`.
/// Uses `bg_menu.png` directly (which already depicts Linh + ghosts in the rain;
/// never overlays a duplicate Linh sprite).
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({
    super.key,
    required this.savedSession,
    required this.onContinue,
    required this.onSelectShift,
    required this.onBestResults,
    required this.onSettings,
    this.language = UiLanguage.en,
  });

  final UiSavedSessionBrief? savedSession;
  final VoidCallback onContinue;
  final VoidCallback onSelectShift;
  final VoidCallback onBestResults;
  final VoidCallback onSettings;
  final UiLanguage language;

  @override
  Widget build(BuildContext context) {
    final hasSave = savedSession != null;
    final tr = AppStrings.of(language);

    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const McAssetImage(
            UiAssets.bgMenu,
            fit: BoxFit.cover,
            fallback: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0xFF0E232E), Color(0xFF07131A)],
                ),
              ),
            ),
          ),
          // Bottom gradient scrim for readable menu controls
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: <double>[0.0, 0.58, 0.82, 1.0],
                colors: <Color>[
                  Color(0x66041119),
                  Color(0x00041119),
                  Color(0xA6041119),
                  Color(0xDC041119),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Column(
                children: <Widget>[
                  Column(
                    children: <Widget>[
                      Text(
                        'MIDNIGHT',
                        style: AppTypography.heading(44, color: AppColors.light),
                      ),
                      Text(
                        'CHECKOUT',
                        style: AppTypography.heading(44, color: AppColors.mint),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr.menuSubtitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.heading(15, color: AppColors.paper),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr.menuTagline,
                    textAlign: TextAlign.center,
                    style: AppTypography.body(13, color: AppColors.secondaryText),
                  ),
                  const Spacer(),
                  if (hasSave) ...<Widget>[
                    Text(
                      tr.savedSessionBanner(
                        savedSession!.levelNumber,
                        savedSession!.collectedItems,
                        savedSession!.totalItems,
                      ),
                      key: const Key('menu_saved_session_label'),
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        13,
                        color: AppColors.mintBright,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  McButton(
                    key: const Key('menu_btn_primary'),
                    label: hasSave ? tr.btnContinue : tr.btnNewGame,
                    iconName: 'play',
                    variant: McButtonVariant.primary,
                    onPressed: hasSave ? onContinue : onSelectShift,
                  ),
                  const SizedBox(height: 10),
                  McButton(
                    key: const Key('menu_btn_select_shift'),
                    label: tr.btnSelectShift,
                    iconName: 'flag',
                    variant: McButtonVariant.secondary,
                    onPressed: onSelectShift,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: McButton(
                          key: const Key('menu_btn_records'),
                          label: tr.btnRecords,
                          iconName: 'trophy',
                          variant: McButtonVariant.secondary,
                          onPressed: onBestResults,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: McButton(
                          key: const Key('menu_btn_settings'),
                          label: tr.btnSettings,
                          iconName: 'settings',
                          variant: McButtonVariant.secondary,
                          onPressed: onSettings,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
