import 'package:material_ui/material_ui.dart';

import 'board/atlas_cache.dart';
import 'models/ui_models.dart';
import 'screens/gameplay_screen.dart';
import 'screens/level_select_and_brief_screens.dart';
import 'screens/level_select_screen.dart';
import 'screens/outcome_and_settings_screens.dart';
import 'screens/shift_intro_screen.dart';
import 'screens/splash_and_menu_screens.dart';
import 'theme/app_strings.dart';
import 'theme/app_theme.dart';
import 'widgets/camera_fx.dart';
import 'widgets/pause_and_modals.dart';
import 'widgets/outcome_sequence.dart';

/// Pure presentation root widget that renders every route and overlay of
/// Midnight Checkout from [UiAppState] and dispatches all user intents via
/// [UiCallbacks].
class MidnightShell extends StatefulWidget {
  const MidnightShell({
    super.key,
    required this.state,
    required this.callbacks,
    this.feedbackStream,
    this.preloadedAtlas,
  });

  final UiAppState state;
  final UiCallbacks callbacks;
  final Stream<UiFeedbackEvent>? feedbackStream;
  final BoardAtlasBundle? preloadedAtlas;

  @override
  State<MidnightShell> createState() => _MidnightShellState();
}

class _MidnightShellState extends State<MidnightShell> {
  BoardAtlasBundle? _atlas;
  BoardAtlasBundle? _ownedAtlas;
  final GlobalKey _gameBoard = GlobalKey();
  final ValueNotifier<bool> _firstPerson = ValueNotifier(false);
  final ValueNotifier<bool> _flatBoard = ValueNotifier(false);
  String? _cameraRun;

  @override
  void initState() {
    super.initState();
    _atlas = widget.preloadedAtlas;
    if (_atlas == null) {
      BoardAtlasBundle.load().then((loaded) {
        if (mounted) {
          _ownedAtlas = loaded;
          setState(() => _atlas = loaded);
        } else {
          loaded.dispose();
        }
      });
    }
  }

  @override
  void dispose() {
    _ownedAtlas?.dispose();
    _firstPerson.dispose();
    _flatBoard.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MidnightShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final run = widget.state.activeSnapshot?.runId;
    if (run != null && run != _cameraRun) {
      _cameraRun = run;
      // ValueListenableBuilder may still be mounted under the previous route.
      if (_firstPerson.value) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _cameraRun == run) _firstPerson.value = false;
        });
      }
    }
  }

  Widget _buildBaseScreen() {
    final s = widget.state;
    final cb = widget.callbacks;
    final lang = s.settings.language;
    final tr = AppStrings.of(lang);

    switch (s.route) {
      case UiScreenRoute.splash:
        return SplashScreen(
          progress: s.splashProgress,
          statusText: tr.splashLoading,
        );
      case UiScreenRoute.mainMenu:
        return MainMenuScreen(
          savedSession: s.savedSessionBrief,
          onContinue: cb.onContinueSavedSession,
          onSelectShift: cb.onOpenLevelSelect,
          onBestResults: cb.onOpenBestResults,
          onSettings: cb.onOpenSettings,
          language: lang,
        );
      case UiScreenRoute.levelSelect:
      case UiScreenRoute.bestResults:
        return LevelSelectScreen(
          levels: s.levels,
          isRecordsView: s.route == UiScreenRoute.bestResults,
          onSelectLevel: cb.onSelectLevel,
          onSettings: cb.onOpenSettings,
          onBackToMenu: cb.onBackToMenu,
          language: lang,
        );
      case UiScreenRoute.orderBrief:
        final level =
            s.selectedLevel ?? (s.levels.isNotEmpty ? s.levels.first : null);
        if (level == null) {
          return SplashScreen(progress: 1, statusText: tr.splashOrderMissing);
        }
        return OrderBriefScreen(
          level: level,
          onStartShift: () => cb.onConfirmStartLevel(level.levelNumber),
          onBack: cb.onOpenLevelSelect,
          language: lang,
        );
      case UiScreenRoute.shiftIntro:
        return ShiftIntroScreen(
          language: lang,
          reduceMotion: s.settings.reduceMotion,
          enabled: s.overlay == UiOverlayKind.none,
          onFinish: cb.onFinishShiftIntro,
          onBack: cb.onOpenLevelSelect,
        );
      case UiScreenRoute.gameplay:
        final snap = s.activeSnapshot;
        if (snap == null) {
          return SplashScreen(progress: 1, statusText: tr.splashPreparing);
        }
        return GameplayScreen(
          snapshot: snap,
          settings: s.settings,
          atlas: _atlas,
          callbacks: cb,
          feedbackStream: widget.feedbackStream,
          presentationPaused: s.overlay != UiOverlayKind.none,
          boardKey: _gameBoard,
          cameraMode: _firstPerson,
          flatBoard: _flatBoard,
        );
      case UiScreenRoute.caught:
        final result = s.lastResult;
        if (result == null) {
          return SplashScreen(progress: 1, statusText: tr.splashLoadingResult);
        }
        return CaughtScreen(
          result: result,
          onRetry: cb.onReplayCurrentLevel,
          onBackToLevels: cb.onOpenLevelSelect,
          language: lang,
        );
      case UiScreenRoute.levelComplete:
        final result = s.lastResult;
        if (result == null) {
          return SplashScreen(progress: 1, statusText: tr.splashLoadingReceipt);
        }
        return LevelCompleteScreen(
          result: result,
          onNextLevel: cb.onPlayNextLevel,
          onReplay: cb.onReplayCurrentLevel,
          onBackToMenu: cb.onBackToMenu,
          language: lang,
        );
      case UiScreenRoute.promotion:
        final promo = s.promotion;
        if (promo == null) {
          return SplashScreen(progress: 1, statusText: tr.splashLoadingCert);
        }
        return PromotionScreen(
          promotion: promo,
          onBackToMenu: cb.onBackToMenu,
          onReplayShift: cb.onReplayCurrentLevel,
          onOpenRecords: cb.onOpenBestResults,
          language: lang,
        );
      case UiScreenRoute.settings:
        return SettingsScreen(
          settings: s.settings,
          onToggleSound: cb.onUpdateSound,
          onToggleVibration: cb.onUpdateVibration,
          onToggleReduceMotion: cb.onUpdateReduceMotion,
          onChangeLanguage: cb.onUpdateLanguage,
          onBack: cb.onCloseSettings,
        );
    }
  }

  Widget? _buildOverlay() {
    final s = widget.state;
    final cb = widget.callbacks;
    final snap = s.activeSnapshot;
    final lang = s.settings.language;
    final tr = AppStrings.of(lang);

    switch (s.overlay) {
      case UiOverlayKind.none:
        return null;
      case UiOverlayKind.pause:
        if (snap == null) return null;
        return PauseOverlay(
          snapshot: snap,
          onResume: cb.onResume,
          onRestart: cb.onRequestRestart,
          onSettings: cb.onOpenSettings,
          onExitToMenu: cb.onRequestExitToMenu,
          language: lang,
        );
      case UiOverlayKind.confirmRestart:
        return McConfirmModal(
          key: const Key('overlay_confirm_restart'),
          title: tr.confirmRestartTitle,
          bodyLines: <String>[tr.confirmRestartBody],
          primaryLabel: tr.btnRestart,
          secondaryLabel: tr.btnCancel,
          onPrimary: cb.onConfirmRestart,
          onSecondary: cb.onCancelOverlay,
        );
      case UiOverlayKind.confirmExit:
        final stepCount = snap != null ? snap.steps : 0;
        return McConfirmModal(
          key: const Key('overlay_confirm_exit'),
          title: tr.confirmExitTitle,
          bodyLines: <String>[tr.confirmExitBody(stepCount)],
          primaryLabel: tr.btnSaveAndExit,
          secondaryLabel: tr.btnStay,
          onPrimary: cb.onConfirmSaveAndExit,
          onSecondary: cb.onCancelOverlay,
        );
      case UiOverlayKind.confirmReplaceSession:
        final saved = s.savedSessionBrief;
        final target =
            s.pendingReplaceLevelNumber ?? s.selectedLevelNumber ?? 1;
        return McConfirmModal(
          key: const Key('overlay_confirm_replace'),
          title: tr.confirmReplaceTitle,
          bodyLines: <String>[
            if (saved != null)
              tr.confirmReplaceSavedInfo(
                saved.levelNumber,
                saved.steps,
                saved.collectedItems,
                saved.totalItems,
              ),
            tr.confirmReplaceTarget(target),
          ],
          primaryLabel: tr.btnStartNewShift,
          secondaryLabel: tr.btnCancel,
          onPrimary: () => cb.onConfirmReplaceSession(target),
          onSecondary: cb.onCancelOverlay,
        );
      case UiOverlayKind.continueSavedSession:
        final saved = s.savedSessionBrief;
        if (saved == null && snap == null) return null;
        final levelNum = saved?.levelNumber ?? snap!.levelNumber;
        final rawTitle = saved?.levelTitle ?? snap!.levelTitle;
        final title = tr.localizeLevelTitle(levelNum, rawTitle);
        final clock = formatHudClock(saved?.elapsedMs ?? snap!.elapsedMs);
        final steps = saved?.steps ?? snap!.steps;
        final got = saved?.collectedItems ?? snap!.collectedCount;
        final total = saved?.totalItems ?? snap!.totalItems;
        final pos = saved?.playerPos ?? snap!.playerPos;
        return McConfirmModal(
          key: const Key('overlay_continue_saved'),
          title: tr.continueSavedTitle,
          bodyLines: <String>[
            title,
            '$clock · ${tr.stepsLabel(steps)} · ${tr.itemsPill(got, total)}',
            tr.linhPositionLine(pos.row, pos.col),
          ],
          primaryLabel: tr.btnResume,
          secondaryLabel: tr.btnCancel,
          onPrimary: cb.onResume,
          onSecondary: cb.onCancelOverlay,
        );
      case UiOverlayKind.saveError:
        return McConfirmModal(
          key: const Key('overlay_save_error'),
          title: tr.saveErrorTitle,
          bodyLines: <String>[s.errorMessage ?? tr.saveErrorDefault],
          primaryLabel: tr.btnRetrySave,
          secondaryLabel: tr.btnBackToMenu,
          onPrimary: cb.onRetrySave,
          onSecondary: cb.onBackToMenu,
        );
    }
  }

  bool get _backLeavesApp =>
      widget.state.overlay == UiOverlayKind.none &&
      (widget.state.route == UiScreenRoute.mainMenu ||
          widget.state.route == UiScreenRoute.splash);

  /// Android Back does what the on-screen way out of each screen does.
  void _handleBack() {
    final cb = widget.callbacks;
    switch (widget.state.overlay) {
      case UiOverlayKind.none:
        break;
      case UiOverlayKind.pause:
        return cb.onResume();
      case UiOverlayKind.saveError:
        return; // The player must choose between retrying and leaving.
      case UiOverlayKind.confirmRestart:
      case UiOverlayKind.confirmExit:
      case UiOverlayKind.confirmReplaceSession:
      case UiOverlayKind.continueSavedSession:
        return cb.onCancelOverlay();
    }
    switch (widget.state.route) {
      case UiScreenRoute.splash:
      case UiScreenRoute.mainMenu:
      case UiScreenRoute.shiftIntro: // Handled by ShiftIntroScreen.
        break;
      case UiScreenRoute.gameplay:
        cb.onPause();
      case UiScreenRoute.settings:
        cb.onCloseSettings();
      case UiScreenRoute.orderBrief:
      case UiScreenRoute.caught:
        cb.onOpenLevelSelect();
      case UiScreenRoute.levelSelect:
      case UiScreenRoute.bestResults:
      case UiScreenRoute.levelComplete:
      case UiScreenRoute.promotion:
        cb.onBackToMenu();
    }
  }

  Widget _buildScreen() {
    final state = widget.state;
    final snapshot = switch (state.route) {
      UiScreenRoute.caught => state.defeatSnapshot,
      UiScreenRoute.levelComplete ||
      UiScreenRoute.promotion => state.victorySnapshot,
      _ => null,
    };
    final result = _buildBaseScreen();
    if (snapshot == null) return result;
    final defeated = state.route == UiScreenRoute.caught;
    return OutcomeSequence(
      defeated: defeated,
      key: ValueKey(snapshot.runId),
      reduceMotion: state.settings.reduceMotion,
      result: result,
      board: (animation) => GameplayScreen(
        snapshot: snapshot,
        settings: state.settings,
        atlas: _atlas,
        callbacks: widget.callbacks,
        victoryAnimation: defeated ? null : animation,
        defeatAnimation: defeated ? animation : null,
        boardKey: _gameBoard,
        cameraMode: _firstPerson,
        flatBoard: _flatBoard,
      ),
    );
  }

  /// Which camera the player is looking at. A finished shift keeps its feed so
  /// the closing board animation stays visible.
  Object get _feed => switch (widget.state.route) {
    UiScreenRoute.gameplay ||
    UiScreenRoute.caught ||
    UiScreenRoute.levelComplete ||
    UiScreenRoute.promotion => 'shift',
    final route => route,
  };

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final overlay = _buildOverlay();
    return Theme(
      data: AppTheme.build(),
      child: MediaQuery(
        data: media.copyWith(
          disableAnimations:
              media.disableAnimations || widget.state.settings.reduceMotion,
        ),
        child: PopScope(
          canPop: _backLeavesApp,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) _handleBack();
          },
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              ExcludeSemantics(
                excluding: overlay != null,
                child: IgnorePointer(
                  ignoring: overlay != null,
                  child: CameraCut(feed: _feed, child: _buildScreen()),
                ),
              ),
              if (overlay != null)
                Material(type: MaterialType.transparency, child: overlay),
            ],
          ),
        ),
      ),
    );
  }
}
