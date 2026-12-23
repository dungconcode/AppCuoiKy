import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';

import '../board/atlas_cache.dart';
import '../board/grid_motion.dart';
import '../board/maze_board_painter.dart';
import '../board/maze_gesture_layer.dart';
import '../board_3d/board_3d_frame.dart';
import '../board_3d/first_person_minimap.dart';
import '../board_3d/maze_board_3d.dart';
import '../models/ui_models.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/ui_assets.dart';
import '../widgets/camera_fx.dart';
import '../widgets/gameplay_controls.dart';
import '../widgets/mc_asset_image.dart';
import '../widgets/mc_glass.dart';
import '../widgets/two_phase_hud.dart';

/// Full-bleed portrait gameplay screen matching `gameplay_level_01..06.png`
/// and `early_exit.png`.
///
/// Visual-only interpolation (`AnimationController`) reflects committed state
/// transitions from the engine and NEVER drives timers or movement rules.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({
    super.key,
    required this.snapshot,
    required this.settings,
    required this.atlas,
    required this.callbacks,
    this.feedbackStream,
    this.victoryAnimation,
    this.defeatAnimation,
    this.presentationPaused = false,
    this.boardKey,
    this.cameraMode,
    this.flatBoard,
  });

  final UiBoardSnapshot snapshot;
  final UiSettingsData settings;
  final BoardAtlasBundle? atlas;
  final UiCallbacks callbacks;
  final Stream<UiFeedbackEvent>? feedbackStream;
  final Animation<double>? victoryAnimation;
  final Animation<double>? defeatAnimation;
  final bool presentationPaused;
  final GlobalKey? boardKey;
  final ValueNotifier<bool>? cameraMode;

  /// Top-down 2D map instead of the 3D scene.
  final ValueNotifier<bool>? flatBoard;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final GridMotion _motion;
  late final Ticker _movementTicker;
  Duration _lastFrame = Duration.zero;
  late final AnimationController _ghostIdleController;
  final _ghostFrameClock = Stopwatch();
  late final AnimationController _bumpController;
  StreamSubscription<UiFeedbackEvent>? _feedbackSub;

  UiDirection? _bumpDirection;
  UiDirection? _gestureFacing;
  final ValueNotifier<bool> _localCameraMode = ValueNotifier(false);
  ValueNotifier<bool> get _cameraMode => widget.cameraMode ?? _localCameraMode;
  final ValueNotifier<bool> _localFlatBoard = ValueNotifier(false);
  ValueNotifier<bool> get _flatBoard => widget.flatBoard ?? _localFlatBoard;
  final GlobalKey _localBoardKey = GlobalKey();
  GlobalKey get _boardKey => widget.boardKey ?? _localBoardKey;

  bool _usesFirstPerson(bool requested) => boardUsesFirstPerson(
    widget.snapshot,
    requested: requested && !_flatBoard.value,
    presentingOutcome:
        widget.victoryAnimation != null || widget.defeatAnimation != null,
  );
  bool _adjustingCamera = false;
  double _orbitYaw = 0;
  double _orbitPitch = 42;
  BoardMotionCue? _cue;
  int _cueSerial = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _motion = GridMotion(
      widget.snapshot.gridRows,
      widget.snapshot.playerPos,
      widget.snapshot.playerFacing,
      widget.callbacks.onMove,
      onBlocked: widget.callbacks.onMove,
    );
    _movementTicker = createTicker(_tickMovement);
    _ghostIdleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _syncGhostClock();
    _bumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      value: 0.0,
    );
    _subscribeFeedback();
  }

  void _tickMovement(Duration elapsed) {
    final seconds =
        (elapsed - _lastFrame).inMicroseconds / Duration.microsecondsPerSecond;
    _lastFrame = elapsed;
    if (!widget.snapshot.inputLocked && !widget.snapshot.isSlowed) {
      final sprint =
          widget.snapshot.sprintState == UiSprintState.armed ||
          widget.snapshot.sprintState == UiSprintState.secondStep;
      _motion.advance(seconds, sprint: sprint);
      widget.callbacks.onPlayerPosition?.call(
        widget.snapshot.runId,
        _motion.position,
      );
    }
    if (_motion.input == null || widget.snapshot.inputLocked) {
      _movementTicker.stop();
    }
  }

  void _steer(JoystickInput? input, {bool singleStep = false}) {
    if (input == null || singleStep || widget.snapshot.inputLocked) {
      _gestureFacing = null;
    }
    if (input != null && _cameraMode.value) {
      final facing = singleStep
          ? _motion.facing
          : (_gestureFacing ??= _motion.facing);
      input = (
        direction: directionInCamera(input.direction, facing),
        run: input.run,
      );
    }
    _motion.steer(
      widget.snapshot.inputLocked ? null : input,
      singleStep: singleStep,
    );
    if (_motion.input == null) {
      _movementTicker.stop();
    } else if (!_movementTicker.isActive) {
      _lastFrame = Duration.zero;
      _movementTicker.start();
    }
  }

  void _singleStep(UiDirection direction) =>
      _steer((direction: direction, run: false), singleStep: true);

  void _toggleCamera() {
    _steer(null);
    if (_adjustingCamera) setState(() => _adjustingCamera = false);
    _cameraMode.value = !_cameraMode.value;
  }

  void _setFlatBoard(bool flat) {
    _steer(null);
    setState(() {
      _adjustingCamera = false;
      if (flat) _cameraMode.value = false;
      _flatBoard.value = flat;
    });
    _syncGhostClock();
  }

  void _dragCamera(DragUpdateDetails details) {
    setState(() {
      _orbitYaw = (_orbitYaw - details.delta.dx * .55) % 360;
      _orbitPitch = (_orbitPitch - details.delta.dy * .32)
          .clamp(28.0, 78.0)
          .toDouble();
    });
  }

  void _resetCamera() {
    setState(() {
      _orbitYaw = 0;
      _orbitPitch = 42;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _steer(null);
  }

  void _syncGhostClock() {
    _ghostFrameClock.reset();
    if (widget.snapshot.isPaused || widget.defeatAnimation != null) {
      _ghostFrameClock.stop();
      _ghostIdleController.stop();
    } else {
      _ghostFrameClock.start();
      // The 3D scene animates itself, so only the 2D map needs a frame clock.
      if (MazeBoard3d.usesWebView && !_flatBoard.value) {
        _ghostIdleController.stop();
      } else if (!_ghostIdleController.isAnimating) {
        _ghostIdleController.repeat();
      }
    }
  }

  void _subscribeFeedback() {
    _feedbackSub?.cancel();
    _feedbackSub = widget.feedbackStream?.listen((event) {
      if (!mounted) return;
      if (event.kind == UiFeedbackKind.wallBump && event.direction != null) {
        setState(() {
          _bumpDirection = event.direction;
          _cue = BoardMotionCue.blocked;
          _cueSerial++;
        });
        if (widget.settings.reduceMotion) {
          _bumpController.value = 1.0;
          Future<void>.delayed(const Duration(milliseconds: 150), () {
            if (mounted) _bumpController.value = 0.0;
          });
        } else {
          _bumpController.forward(from: 0.0).then((_) {
            if (mounted) _bumpController.reverse();
          });
        }
      }
    });
  }

  @override
  void didUpdateWidget(covariant GameplayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncGhostClock();
    _motion.onArrive = widget.callbacks.onMove;
    _motion.onBlocked = widget.callbacks.onMove;
    final changedRun = oldWidget.snapshot.runId != widget.snapshot.runId;
    if (changedRun) {
      _adjustingCamera = false;
      _orbitYaw = 0;
      _orbitPitch = 42;
    }
    final before = oldWidget.snapshot;
    final after = widget.snapshot;
    if (!changedRun &&
        before.phase == after.phase &&
        (after.collectedCount > before.collectedCount ||
            after.bagSlots.length > before.bagSlots.length ||
            (after.wishPocket?.carried == true &&
                before.wishPocket?.carried != true))) {
      _cue = BoardMotionCue.collect;
      _cueSerial++;
    }
    if (changedRun || widget.snapshot.inputLocked) _steer(null);
    if (changedRun ||
        widget.snapshot.inputLocked ||
        oldWidget.snapshot.playerPos != widget.snapshot.playerPos) {
      _motion.rows = widget.snapshot.gridRows;
      _motion.reconcile(
        widget.snapshot.playerPos,
        widget.snapshot.playerFacing,
        reset: changedRun,
      );
    }
    if (oldWidget.snapshot.playerPos == widget.snapshot.playerPos &&
        oldWidget.snapshot.playerFacing != widget.snapshot.playerFacing) {
      _motion.facing = widget.snapshot.playerFacing;
    }
    if (oldWidget.feedbackStream != widget.feedbackStream) {
      _subscribeFeedback();
    }
  }

  @override
  void dispose() {
    _feedbackSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _movementTicker.dispose();
    _motion.dispose();
    _ghostIdleController.dispose();
    _bumpController.dispose();
    _localCameraMode.dispose();
    _localFlatBoard.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snap = widget.snapshot;
    final flat = _flatBoard.value;
    final hunted = snap.ghosts.any((g) => g.mode == UiGhostMode.chase);
    final tr = AppStrings.of(widget.settings.language);
    final boardState = _boardKey.currentState as MazeBoard3dState?;

    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _cameraMode,
                    builder: (context, firstPerson, _) => _GameplayHud(
                      snapshot: snap,
                      language: widget.settings.language,
                      onPause: widget.callbacks.onPause,
                      firstPerson: _usesFirstPerson(firstPerson),
                      onToggleCamera: flat ? null : _toggleCamera,
                      flatBoard: flat,
                      onToggleFlat: MazeBoard3d.usesWebView
                          ? () => _setFlatBoard(!flat)
                          : null,
                    ),
                  ),
                ),

                // Full gameplay viewport. Keep the 2D fallback square.
                Expanded(
                  child: MazeGestureLayer(
                    key: const Key('maze_gesture_layer'),
                    enabled:
                        !snap.inputLocked &&
                        !snap.isSlowed &&
                        !_adjustingCamera,
                    onSwipeDirection: _singleStep,
                    child: AnimatedBuilder(
                      animation: Listenable.merge(<Listenable>[
                        _motion,
                        _cameraMode,
                        if (widget.victoryAnimation case final celebration?)
                          celebration,
                        if (widget.defeatAnimation case final defeat?) defeat,
                        _ghostIdleController,
                        _bumpController,
                      ]),
                      builder: (context, _) {
                        final elapsed =
                            (snap.isTwoPhase
                                ? snap.hauntedElapsedMs
                                : snap.elapsedMs) +
                            _ghostFrameClock.elapsedMilliseconds;
                        final firstPerson = _usesFirstPerson(_cameraMode.value);
                        final canAdjust =
                            !flat &&
                            !_cameraMode.value &&
                            !snap.inputLocked &&
                            !widget.presentationPaused;
                        final board = MazeBoard3d(
                          key: _boardKey,
                          flat: flat,
                          onLoadChanged: () {
                            if (mounted) setState(() {});
                          },
                          frame: {
                            ...board3dFrame(
                              snapshot: snap,
                              player: _motion.position,
                              facing: _motion.facing,
                              moving: _motion.moving,
                              running:
                                  _motion.input?.run == true ||
                                  snap.sprintState == UiSprintState.armed ||
                                  snap.sprintState == UiSprintState.secondStep,
                              ghostElapsedMs: elapsed,
                              firstPerson: firstPerson,
                              reduceMotion: widget.settings.reduceMotion,
                              presentationPaused: widget.presentationPaused,
                              cueSerial: _cueSerial,
                              orbitYaw: _orbitYaw,
                              orbitPitch: _orbitPitch,
                              cue: _cue,
                              victoryProgress: widget.victoryAnimation?.value,
                              defeatProgress: widget.defeatAnimation?.value,
                            ),
                            if (firstPerson)
                              'minimapCorner':
                                  FirstPersonMinimap.extent +
                                  FirstPersonMinimap.inset,
                          },
                          fallback: Center(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: CustomPaint(
                                key: const Key('maze_board_canvas'),
                                painter: MazeBoardPainter(
                                  snapshot: snap,
                                  atlas: widget.atlas,
                                  playerPosition: _motion.position,
                                  victoryProgress:
                                      widget.victoryAnimation?.value,
                                  defeatProgress: widget.defeatAnimation?.value,
                                  playerFacing: _motion.facing,
                                  playerWalkCycle: _motion.moving
                                      ? _motion.walkCycle
                                      : null,
                                  ghostElapsedMs: elapsed,
                                  ghostIdlePhase: _ghostIdleController.value,
                                  wallBumpDirection: _bumpDirection,
                                  wallBumpIntensity: _bumpController.value,
                                  reduceMotion: widget.settings.reduceMotion,
                                ),
                                size: Size.infinite,
                              ),
                            ),
                          ),
                        );
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            GestureDetector(
                              key: const Key('board_camera_drag'),
                              behavior: HitTestBehavior.opaque,
                              onPanUpdate: canAdjust && _adjustingCamera
                                  ? _dragCamera
                                  : null,
                              child: board,
                            ),
                            IgnorePointer(
                              child: CameraCut(
                                feed: (firstPerson, flat),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    const CameraScreen(rolling: false),
                                    // A chasing ghost disturbs the picture.
                                    if (hunted && !snap.isPaused)
                                      const Opacity(
                                        opacity: .10,
                                        child: CameraStatic(),
                                      ),
                                    CustomPaint(
                                      painter: CameraBrackets(
                                        color: hunted
                                            ? AppColors.dangerRed
                                            : AppColors.paper,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (firstPerson)
                              Positioned(
                                top: FirstPersonMinimap.inset,
                                right: FirstPersonMinimap.inset,
                                width: FirstPersonMinimap.extent,
                                height: FirstPersonMinimap.extent,
                                child: IgnorePointer(
                                  child: CustomPaint(
                                    key: const Key('first_person_minimap'),
                                    painter: FirstPersonMinimap(
                                      snapshot: snap,
                                      player: _motion.position,
                                      facing: _motion.facing,
                                    ),
                                  ),
                                ),
                              ),
                            if (canAdjust)
                              Positioned(
                                right: 14,
                                top: 14,
                                child: GlassSurface(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (_adjustingCamera)
                                        IconButton(
                                          key: const Key('board_camera_reset'),
                                          tooltip: tr.resetBoardCamera,
                                          onPressed: _resetCamera,
                                          icon: const Icon(Icons.restart_alt),
                                        ),
                                      TextButton.icon(
                                        key: const Key('board_camera_adjust'),
                                        onPressed: () {
                                          _steer(null);
                                          setState(
                                            () => _adjustingCamera =
                                                !_adjustingCamera,
                                          );
                                        },
                                        icon: Icon(
                                          _adjustingCamera
                                              ? Icons.check
                                              : Icons.threed_rotation,
                                        ),
                                        label: Text(
                                          _adjustingCamera
                                              ? tr.finishBoardCamera
                                              : tr.adjustBoardCamera,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            if (canAdjust && _adjustingCamera)
                              Positioned(
                                left: 16,
                                right: 16,
                                bottom: 10,
                                child: IgnorePointer(
                                  child: GlassSurface(
                                    padding: const EdgeInsets.all(8),
                                    child: Text(
                                      tr.dragBoardCamera,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.body(13),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                // Non-blocking order / early-exit / two-phase notice banner below board
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                  child: _OrderStatusBanner(
                    snapshot: snap,
                    language: widget.settings.language,
                  ),
                ),

                // Two-Phase Normal Shift Carry Bag deck (tappable slots + Return button)
                if (snap.isTwoPhase &&
                    (snap.phase == UiShiftPhase.normal ||
                        snap.demonMorphActive))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                    child: TwoPhaseBagDeck(
                      snapshot: snap,
                      language: widget.settings.language,
                      onSelectSlot: (idx) =>
                          widget.callbacks.onSelectBagSlot?.call(idx),
                      onReturnWrongItem: () =>
                          widget.callbacks.onReturnWrongItem?.call(),
                    ),
                  ),

                // Joystick and action buttons
                GameplayControlsDeck(
                  snapshot: snap,
                  language: widget.settings.language,
                  onJoystick: _steer,
                  onPulse: _singleStep,
                  onWait: widget.callbacks.onWait,
                  onToggleFlashlight: widget.callbacks.onToggleFlashlight,
                  onAimFlashlight: (direction) =>
                      widget.callbacks.onAimFlashlight(
                        _cameraMode.value
                            ? directionInCamera(direction, _motion.facing)
                            : direction,
                      ),
                  onArmSprint: widget.callbacks.onArmSprint,
                ),
              ],
            ),
          ),
          if (widget.defeatAnimation case final defeat?)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: defeat,
                builder: (context, child) {
                  final fade = widget.settings.reduceMotion
                      ? defeat.value
                      : const Interval(.62, 1).transform(defeat.value);
                  return ColoredBox(
                    color: AppColors.inkDeep.withValues(alpha: fade * .94),
                    child: child == null
                        ? null
                        : Opacity(opacity: fade, child: child),
                  );
                },
                child: snap.demonMorphActive && !widget.settings.reduceMotion
                    ? const McAssetImage(
                        UiAssets.demonLungeMatte,
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
            ),
          if (snap.isTwoPhase && snap.phase == UiShiftPhase.glitchPending)
            TwoPhaseGlitchOverlay(
              reduceMotion: widget.settings.reduceMotion,
              paused: widget.presentationPaused,
              language: widget.settings.language,
              onComplete: () =>
                  widget.callbacks.onCompleteGlitchTransition?.call(),
            ),
          if (snap.isTwoPhase &&
              snap.phase == UiShiftPhase.liberationPresentation &&
              snap.ghostId != null)
            TwoPhaseLiberationOverlay(
              ghostId: snap.ghostId!,
              reduceMotion: widget.settings.reduceMotion,
              paused: widget.presentationPaused,
              language: widget.settings.language,
              onComplete: () => widget.callbacks.onCompleteLiberation?.call(),
              onSkip: () => widget.callbacks.onSkipLiberation?.call(),
            ),
          if (MazeBoard3d.usesWebView && !flat)
            Positioned.fill(
              child: Board3dLoadingOverlay(
                status: boardState?.loadFor(snap.runId) ?? Board3dLoad.loading,
                reduceMotion: widget.settings.reduceMotion,
                language: widget.settings.language,
                onRetry: boardState?.retry,
                onPlayFlat: () => _setFlatBoard(true),
              ),
            ),
        ],
      ),
    );
  }
}

class Board3dLoadingOverlay extends StatefulWidget {
  const Board3dLoadingOverlay({
    super.key,
    required this.status,
    required this.reduceMotion,
    required this.language,
    this.onRetry,
    this.onPlayFlat,
  });

  final Board3dLoad status;
  final bool reduceMotion;
  final UiLanguage language;
  final VoidCallback? onRetry;
  final VoidCallback? onPlayFlat;

  @override
  State<Board3dLoadingOverlay> createState() => _Board3dLoadingOverlayState();
}

class _Board3dLoadingOverlayState extends State<Board3dLoadingOverlay> {
  bool get _presented => widget.status == Board3dLoad.presented;
  late bool _revealed = _presented;

  @override
  void didUpdateWidget(covariant Board3dLoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_presented || widget.reduceMotion) _revealed = _presented;
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(widget.language);
    return IgnorePointer(
      ignoring: _revealed,
      child: AnimatedOpacity(
        opacity: _presented ? 0 : 1,
        duration: _presented && !widget.reduceMotion
            ? const Duration(milliseconds: 400)
            : Duration.zero,
        curve: Curves.easeOut,
        onEnd: () {
          if (_presented && !_revealed) setState(() => _revealed = true);
        },
        child: _revealed
            ? const SizedBox.expand()
            : Listener(
                behavior: HitTestBehavior.opaque,
                child: ColoredBox(
                  color: AppColors.inkDeep,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const Opacity(opacity: .28, child: CameraStatic()),
                      Center(
                        child: widget.status == Board3dLoad.failed
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    tr.boardLoadFailed,
                                    style: AppTypography.heading(20),
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: widget.onRetry,
                                    child: Text(tr.retryBoardLoad),
                                  ),
                                  if (widget.onPlayFlat != null)
                                    TextButton(
                                      key: const Key('board_play_flat'),
                                      onPressed: widget.onPlayFlat,
                                      child: Text(tr.playFlatBoard),
                                    ),
                                ],
                              )
                            : CircularProgressIndicator(
                                color: AppColors.mintSoft,
                                semanticsLabel: tr.loadingBoard,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

/// One slim line of numbers outside the picture, like a camera read-out.
class _GameplayHud extends StatelessWidget {
  const _GameplayHud({
    required this.snapshot,
    required this.language,
    required this.onPause,
    required this.firstPerson,
    required this.onToggleCamera,
    required this.flatBoard,
    required this.onToggleFlat,
  });

  final UiBoardSnapshot snapshot;
  final UiLanguage language;
  final VoidCallback onPause;
  final bool firstPerson;
  final VoidCallback? onToggleCamera;
  final bool flatBoard;
  final VoidCallback? onToggleFlat;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    final locked = snapshot.inputLocked;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              tr.shiftPill(snapshot.levelNumber),
              style: AppTypography.heading(21, color: AppColors.gold),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  children: <Widget>[
                    _HudMetric(
                      key: const Key('hud_metric_clock'),
                      iconName: 'timer',
                      value: formatHudClock(snapshot.elapsedMs),
                      semanticLabel:
                          '${tr.rowTime} ${formatHudClock(snapshot.elapsedMs)}',
                    ),
                    _HudMetric(
                      key: const Key('hud_metric_steps'),
                      iconName: 'steps',
                      value: '${snapshot.steps}',
                      semanticLabel: tr.stepsLabel(snapshot.steps),
                    ),
                    _HudMetric(
                      key: const Key('hud_metric_items'),
                      iconName: 'basket',
                      value:
                          '${snapshot.collectedCount}/${snapshot.totalItems}',
                      semanticLabel:
                          snapshot.isTwoPhase &&
                              snapshot.phase == UiShiftPhase.normal
                          ? tr.itemsPill(
                              snapshot.collectedCount,
                              snapshot.totalItems,
                            )
                          : tr.hauntedCargoProgress(
                              snapshot.collectedCount,
                              snapshot.totalItems,
                            ),
                    ),
                    if (onToggleCamera != null)
                      _HudSwitch(
                        key: const Key('hud_camera_3d_toggle'),
                        icon: firstPerson
                            ? Icons.visibility_outlined
                            : Icons.videocam_outlined,
                        label: firstPerson ? '1P' : '3P',
                        tooltip:
                            '${tr.boardCameraMode(firstPerson)}. '
                            '${tr.boardCameraHint(firstPerson)}',
                        onPressed: locked ? null : onToggleCamera,
                      ),
                    if (onToggleFlat != null)
                      _HudSwitch(
                        key: const Key('board_flat_toggle'),
                        icon: flatBoard
                            ? Icons.view_in_ar_outlined
                            : Icons.grid_view_outlined,
                        label: flatBoard ? '3D' : '2D',
                        tooltip: flatBoard
                            ? tr.switchToBoard3d
                            : tr.switchToFlatBoard,
                        onPressed: locked ? null : onToggleFlat,
                      ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
            Semantics(
              button: true,
              label: tr.pauseTitle,
              child: Material(
                color: AppColors.teal,
                child: InkWell(
                  key: const Key('hud_btn_pause'),
                  onTap: onPause,
                  child: const SizedBox.square(
                    dimension: AppTheme.minTouchTarget,
                    child: Center(
                      child: McIcon('pause', size: 18, color: AppColors.paper),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            if (snapshot.isTwoPhase)
              Flexible(
                child: TwoPhaseBadge(phase: snapshot.phase, language: language),
              ),
            if (onToggleCamera != null)
              Text(
                tr.changeBoardView,
                style: AppTypography.body(11, color: AppColors.mint),
              ),
          ],
        ),
      ],
    );
  }
}

class _HudMetric extends StatelessWidget {
  const _HudMetric({
    super.key,
    required this.iconName,
    required this.value,
    required this.semanticLabel,
  });

  final String iconName;
  final String value;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.only(right: 11),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          McIcon(iconName, size: 16, color: AppColors.gold),
          const SizedBox(width: 5),
          Text(value, style: AppTypography.metric(16, color: AppColors.paper)),
        ],
      ),
    ),
  );
}

class _HudSwitch extends StatelessWidget {
  const _HudSwitch({
    super.key,
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String label, tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Material(
        color: AppColors.tealDark,
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: AppColors.line, width: 1.5),
        ),
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            height: 40,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: 16, color: AppColors.mint),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: AppTypography.metric(13, color: AppColors.paper),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The order, the ghost's wish and short notices, below the picture.
class _OrderStatusBanner extends StatelessWidget {
  const _OrderStatusBanner({required this.snapshot, required this.language});

  final UiBoardSnapshot snapshot;
  final UiLanguage language;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    final missing = snapshot.earlyExitMissingNames;
    final notice = snapshot.isTwoPhase
        ? tr.localizeNotice(snapshot.notice)
        : null;
    final message =
        notice ??
        (missing.isEmpty
            ? null
            : snapshot.isTwoPhase
            ? tr.hauntedCheckoutMissing(
                snapshot.earlyExitMissingSkus.length,
                tr.localizeSkuList(snapshot.earlyExitMissingSkus),
              )
            : tr.earlyExitMissing(missing));

    return IgnorePointer(
      // Strictly non-blocking so the banner never intercepts taps/swipes (GDD §7)
      child: Column(
        key: const Key('order_status_banner'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final item in snapshot.items)
                _OrderChip(
                  assetKey: item.assetKey,
                  label: snapshot.isTwoPhase
                      ? tr.skuName(item.assetKey)
                      : tr.localizeItemName(item.name),
                  collected: item.collected,
                ),
              if (snapshot.isSlowed)
                Container(
                  key: const Key('slow_status_badge'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  color: AppColors.puddleFill,
                  child: Text(
                    tr.badgeSlowed,
                    style: AppTypography.heading(13, color: AppColors.paper),
                  ),
                ),
            ],
          ),
          if (snapshot.wishPocket != null &&
              snapshot.ghostId != null) ...<Widget>[
            const SizedBox(height: 8),
            _GhostWishHintRow(
              ghostId: snapshot.ghostId!,
              wish: snapshot.wishPocket!,
              ghostNear: snapshot.ghosts.any(
                (g) =>
                    g.mode == UiGhostMode.alert || g.mode == UiGhostMode.chase,
              ),
              language: language,
            ),
          ],
          if (message != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              message,
              key: Key(
                missing.isNotEmpty
                    ? 'early_exit_banner_text'
                    : 'two_phase_notice_text',
              ),
              style: AppTypography.body(14, color: AppColors.gold),
            ),
          ],
        ],
      ),
    );
  }
}

class _OrderChip extends StatelessWidget {
  const _OrderChip({
    required this.assetKey,
    required this.label,
    required this.collected,
  });

  final String assetKey, label;
  final bool collected;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(9, 6, 12, 6),
    decoration: BoxDecoration(
      color: AppColors.tealDark,
      border: Border(
        left: BorderSide(
          color: collected ? AppColors.mint : AppColors.gold,
          width: 4,
        ),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Opacity(
          opacity: collected ? .5 : 1,
          child: McAssetImage(
            UiAssets.itemIcon(assetKey),
            width: 20,
            height: 20,
            fallback: const Icon(
              Icons.shopping_basket_outlined,
              size: 18,
              color: AppColors.gold,
            ),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: AppTypography.heading(
            14,
            color: collected ? AppColors.mutedText : AppColors.paper,
          ).copyWith(decoration: collected ? TextDecoration.lineThrough : null),
        ),
      ],
    ),
  );
}

/// Who is haunting the shift and which item sets them free.
class _GhostWishHintRow extends StatelessWidget {
  const _GhostWishHintRow({
    required this.ghostId,
    required this.wish,
    required this.ghostNear,
    required this.language,
  });

  final String ghostId;
  final UiWishPocketState wish;
  final bool ghostNear;
  final UiLanguage language;

  static const _cell = 96.0;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    final line = wish.liberated
        ? tr.wishPocketLiberated
        : !wish.carried
        ? tr.wishLookingFor(tr.wishName(wish.wishId))
        : ghostNear
        ? tr.wishHandOverHint
        : tr.wishPocketHeld(tr.wishName(wish.wishId));
    final color = wish.liberated
        ? AppColors.mint
        : wish.carried
        ? AppColors.gold
        : AppColors.paper;

    return Row(
      key: const Key('ghost_wish_hint_row'),
      children: <Widget>[
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(color: Color(0xFF3A2A4D)),
          clipBehavior: Clip.hardEdge,
          // Face of the front-facing pose, cell (0,0) of the 4x3 ghost sheet.
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: 0,
            minHeight: 0,
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: Transform.translate(
              offset: const Offset(-_cell * .5 + 21, -_cell * .28 + 21),
              child: Image.asset(
                UiAssets.twoPhaseGhostSheet(ghostId),
                width: _cell * 4,
                height: _cell * 3,
                fit: BoxFit.fill,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                tr.ghostName(ghostId),
                style: AppTypography.heading(14, color: AppColors.ghostPurple),
              ),
              Text(line, style: AppTypography.body(14, color: color)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          key: const Key('two_phase_wish_pocket'),
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.tealDark,
            border: Border.all(
              color: wish.carried || wish.liberated ? color : AppColors.line,
              width: 1.5,
            ),
          ),
          child: wish.liberated
              ? const McIcon('check', size: 20, color: AppColors.mint)
              : Opacity(
                  opacity: wish.carried ? 1 : .45,
                  child: Image.asset(
                    UiAssets.wishSprite(wish.wishId),
                    width: 30,
                    height: 30,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.auto_awesome,
                      size: 18,
                      color: AppColors.gold,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
