import 'package:material_ui/material_ui.dart';

import '../models/ui_models.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/ui_assets.dart';
import 'mc_asset_image.dart';
import 'mc_glass.dart';

/// Pause overlay matching `Assets/01_screen_mockups/pause_popup.png`.
/// Keeps the frozen live board visible behind a darkened backdrop.
class PauseOverlay extends StatelessWidget {
  const PauseOverlay({
    super.key,
    required this.snapshot,
    required this.onResume,
    required this.onRestart,
    required this.onSettings,
    required this.onExitToMenu,
    this.language = UiLanguage.en,
  });

  final UiBoardSnapshot snapshot;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onSettings;
  final VoidCallback onExitToMenu;
  final UiLanguage language;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    return Container(
      key: const Key('overlay_pause'),
      color: AppColors.pauseBackdrop,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: <Widget>[
            // Main glass-bevel frame
            Container(
              margin: const EdgeInsets.only(top: 26),
              padding: const EdgeInsets.fromLTRB(18, 42, 18, 20),
              decoration: BoxDecoration(
                image: const DecorationImage(image: AssetImage(UiAssets.pauseGlassFrame), fit: BoxFit.fill),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0xF0274E5C), Color(0xF51F2B3D)],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xC276DFD8),
                  width: 2.2,
                ),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x80041219),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // 4 metric pills (Ca, clock, steps, basket)
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      _PauseMetricPill(label: tr.shiftPill(snapshot.levelNumber)),
                      _PauseMetricPill(
                        iconName: 'timer',
                        label: formatHudClock(snapshot.elapsedMs),
                      ),
                      _PauseMetricPill(
                        iconName: 'steps',
                        label: tr.stepsLabel(snapshot.steps),
                      ),
                      _PauseMetricPill(
                        iconName: 'basket',
                        label: tr.itemsPill(
                          snapshot.isTwoPhase &&
                                  snapshot.phase == UiShiftPhase.normal
                              ? snapshot.bagSlots.length
                              : snapshot.collectedCount,
                          snapshot.isTwoPhase &&
                                  snapshot.phase == UiShiftPhase.normal
                              ? snapshot.bagCapacity
                              : snapshot.totalItems,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  McButton(
                    key: const Key('pause_btn_resume'),
                    label: tr.btnResume,
                    iconName: 'play',
                    variant: McButtonVariant.pauseResume,
                    onPressed: onResume,
                  ),
                  const SizedBox(height: 10),
                  McButton(
                    key: const Key('pause_btn_restart'),
                    label: tr.btnRestart,
                    iconName: 'restart',
                    variant: McButtonVariant.pauseSecondary,
                    onPressed: onRestart,
                  ),
                  const SizedBox(height: 10),
                  McButton(
                    key: const Key('pause_btn_settings'),
                    label: tr.btnSettings,
                    iconName: 'settings',
                    variant: McButtonVariant.pauseSecondary,
                    onPressed: onSettings,
                  ),
                  const SizedBox(height: 10),
                  McButton(
                    key: const Key('pause_btn_leave'),
                    label: tr.btnSaveAndExit,
                    iconName: 'logout',
                    variant: McButtonVariant.pauseLeave,
                    onPressed: onExitToMenu,
                  ),
                ],
              ),
            ),
            // Floating title plate
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                image: const DecorationImage(image: AssetImage(UiAssets.pauseTitlePlate), fit: BoxFit.fill),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0xFF316973), Color(0xFF1E3247)],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF82C5C5), width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    tr.pauseTitle,
                    style: AppTypography.heading(
                      24,
                      color: AppColors.pauseTitleGold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  McIcon(
                    'pause',
                    size: 22,
                    color: AppColors.light,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PauseMetricPill extends StatelessWidget {
  const _PauseMetricPill({required this.label, this.iconName});

  final String label;
  final String? iconName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pauseMetricBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.pauseMetricRim, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (iconName != null) ...<Widget>[
            McIcon(iconName!, size: 16, color: AppColors.goldLight),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: AppTypography.metric(13, color: AppColors.light),
          ),
        ],
      ),
    );
  }
}

/// Shared modal dialog matching `confirm_restart.png`, `confirm_exit.png`,
/// `continue_game.png`, and `save_error.png`.
class McConfirmModal extends StatelessWidget {
  const McConfirmModal({
    super.key,
    required this.title,
    required this.bodyLines,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimary,
    required this.onSecondary,
  });

  final String title;
  final List<String> bodyLines;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.pauseBackdrop,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
          decoration: BoxDecoration(
            color: const Color(0xF21A3743),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF7CA7AC), width: 1.8),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x99041016),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                height: 2,
                margin: const EdgeInsets.only(bottom: 14),
                color: const Color(0x668AC4C2),
              ),
              Text(
                title,
                style: AppTypography.heading(22, color: AppColors.light),
              ),
              const SizedBox(height: 10),
              for (final line in bodyLines) ...<Widget>[
                Text(
                  line,
                  style: AppTypography.body(15, color: AppColors.secondaryText),
                ),
                const SizedBox(height: 6),
              ],
              const SizedBox(height: 14),
              McButton(
                key: const Key('modal_primary_btn'),
                label: primaryLabel,
                variant: McButtonVariant.primary,
                onPressed: onPrimary,
              ),
              const SizedBox(height: 10),
              McButton(
                key: const Key('modal_secondary_btn'),
                label: secondaryLabel,
                variant: McButtonVariant.secondary,
                onPressed: onSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Optional subtle background plate for pause artwork when bundled.
class PauseFrameBackdrop extends StatelessWidget {
  const PauseFrameBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return const McAssetImage(
      UiAssets.pauseGlassFrame,
      fit: BoxFit.contain,
    );
  }
}
