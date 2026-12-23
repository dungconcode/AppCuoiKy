import 'package:material_ui/material_ui.dart';

import '../models/ui_models.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/ui_assets.dart';
import '../widgets/camera_fx.dart';
import '../widgets/mc_asset_image.dart';
import '../widgets/mc_glass.dart';

class _GameTitle extends StatelessWidget {
  const _GameTitle();

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GlitchText(
          'Midnight',
          style: AppTypography.heading(
            54,
            color: AppColors.paper,
          ).copyWith(height: 1.08),
        ),
        GlitchText(
          'Checkout',
          style: AppTypography.heading(
            54,
            color: AppColors.mint,
          ).copyWith(height: 1.08),
        ),
      ],
    ),
  );
}

/// The monitor warming up: static, the game title and a progress bar.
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
      backgroundColor: AppColors.inkDeep,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const Opacity(opacity: .16, child: CameraStatic()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const CameraTag(name: 'CAM 00', trailing: CameraClock()),
                  const Spacer(),
                  const _GameTitle(),
                  const Spacer(flex: 2),
                  Text(
                    statusText,
                    style: AppTypography.body(14, color: AppColors.paper),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: AppColors.tealDark,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.mint,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const CameraScreen(),
        ],
      ),
    );
  }
}

/// Main menu: camera 00 watching the shop front.
/// `bg_menu.png` already depicts Linh and the ghosts in the rain, so no
/// character sprite is drawn on top.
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
    final saved = savedSession;
    final tr = AppStrings.of(language);

    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const McAssetImage(
            UiAssets.bgMenu,
            fit: BoxFit.cover,
            fallback: ColoredBox(color: AppColors.inkDeep),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: <double>[0.0, 0.34, 0.66, 0.84, 1.0],
                colors: <Color>[
                  Color(0xB307141B),
                  Color(0x0007141B),
                  Color(0x0007141B),
                  Color(0xCC07141B),
                  Color(0xF207141B),
                ],
              ),
            ),
          ),
          const CameraScreen(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const CameraTag(name: 'CAM 00', trailing: CameraClock()),
                  const SizedBox(height: 14),
                  const _GameTitle(),
                  const Spacer(),
                  McButton(
                    key: const Key('menu_btn_primary'),
                    label: saved != null ? tr.btnContinue : tr.btnNewGame,
                    detail: saved == null
                        ? null
                        : Text(
                            tr.savedSessionBanner(
                              saved.levelNumber,
                              saved.collectedItems,
                              saved.totalItems,
                            ),
                            key: const Key('menu_saved_session_label'),
                            style: AppTypography.body(
                              13,
                              color: AppColors.tealDark,
                            ),
                          ),
                    iconName: 'play',
                    variant: McButtonVariant.primary,
                    onPressed: saved != null ? onContinue : onSelectShift,
                  ),
                  const SizedBox(height: 8),
                  McButton(
                    key: const Key('menu_btn_select_shift'),
                    label: tr.btnSelectShift,
                    iconName: 'flag',
                    onPressed: onSelectShift,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: McButton(
                          key: const Key('menu_btn_records'),
                          label: tr.btnRecords,
                          iconName: 'trophy',
                          onPressed: onBestResults,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: McButton(
                          key: const Key('menu_btn_settings'),
                          label: tr.btnSettings,
                          iconName: 'settings',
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
