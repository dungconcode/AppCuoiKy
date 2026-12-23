import 'package:material_ui/material_ui.dart';

import '../models/ui_models.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import 'camera_fx.dart';
import 'mc_asset_image.dart';
import 'mc_glass.dart';

/// Pause overlay.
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
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          const Positioned.fill(child: CameraScreen()),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              child: GlassSurface(
                fillOpacity: .97,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    CameraTag(
                      name:
                          'CAM ${snapshot.levelNumber.toString().padLeft(2, '0')}',
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tr.pauseTitle,
                      style: AppTypography.heading(30, color: AppColors.paper),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      children: <Widget>[
                        _PauseMetric(label: tr.shiftPill(snapshot.levelNumber)),
                        _PauseMetric(
                          iconName: 'timer',
                          label: formatHudClock(snapshot.elapsedMs),
                        ),
                        _PauseMetric(
                          iconName: 'steps',
                          label: tr.stepsLabel(snapshot.steps),
                        ),
                        _PauseMetric(
                          iconName: 'basket',
                          label: tr.itemsPill(
                            snapshot.collectedCount,
                            snapshot.totalItems,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    McButton(
                      key: const Key('pause_btn_resume'),
                      label: tr.btnResume,
                      iconName: 'play',
                      variant: McButtonVariant.primary,
                      onPressed: onResume,
                    ),
                    const SizedBox(height: 8),
                    McButton(
                      key: const Key('pause_btn_restart'),
                      label: tr.btnRestart,
                      iconName: 'restart',
                      onPressed: onRestart,
                    ),
                    const SizedBox(height: 8),
                    McButton(
                      key: const Key('pause_btn_settings'),
                      label: tr.btnSettings,
                      iconName: 'settings',
                      onPressed: onSettings,
                    ),
                    const SizedBox(height: 8),
                    McButton(
                      key: const Key('pause_btn_leave'),
                      label: tr.btnSaveAndExit,
                      iconName: 'logout',
                      variant: McButtonVariant.danger,
                      onPressed: onExitToMenu,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PauseMetric extends StatelessWidget {
  const _PauseMetric({required this.label, this.iconName});

  final String label;
  final String? iconName;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      if (iconName != null) ...<Widget>[
        McIcon(iconName!, size: 16, color: AppColors.gold),
        const SizedBox(width: 5),
      ],
      Text(label, style: AppTypography.metric(15, color: AppColors.paper)),
    ],
  );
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
        child: GlassSurface(
          fillOpacity: .97,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                title,
                style: AppTypography.heading(24, color: AppColors.paper),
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
                onPressed: onSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
