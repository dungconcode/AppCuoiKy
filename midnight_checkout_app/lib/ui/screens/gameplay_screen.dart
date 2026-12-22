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
  final GlobalKey _localBoardKey = GlobalKey();
  GlobalKey get _boardKey => widget.boardKey ?? _localBoardKey;

  bool _usesFirstPerson(bool requested) => boardUsesFirstPerson(
    widget.snapshot,
    requested: requested,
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
      if (!_ghostIdleController.isAnimating) _ghostIdleController.repeat();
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snap = widget.snapshot;
    final caCode = snap.levelNumber.toString().padLeft(2, '0');
    final tr = AppStrings.of(widget.settings.language);
    final boardState = _boardKey.currentState as MazeBoard3dState?;

    return Scaffold(
      backgroundColor: AppColors.floorBase,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Edge-to-edge tiled convenience store floor
          CustomPaint(
            painter: TiledFloorShellPainter(
              gridSize: snap.gridSize,
              atlas: widget.atlas,
            ),
          ),
          SafeArea(
            child: Column(
              children: <Widget>[
                // Top Glass HUD
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _cameraMode,
                    builder: (context, firstPerson, _) => _GameplayHudCard(
                      caCode: caCode,
                      snapshot: snap,
                      language: widget.settings.language,
                      onPause: widget.callbacks.onPause,
                      firstPerson: _usesFirstPerson(firstPerson),
                      onToggleCamera: _toggleCamera,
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
                            !_cameraMode.value &&
                            !snap.inputLocked &&
                            !widget.presentationPaused;
                        final board = MazeBoard3d(
                          key: _boardKey,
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
                                right: 8,
                                top: 8,
                                child: GlassSurface(
                                  fillOpacity: .92,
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
                                    fillOpacity: .88,
                                    padding: const EdgeInsets.all(8),
                                    child: Text(
                                      tr.dragBoardCamera,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.body(12),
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
                    reduceMotion: widget.settings.reduceMotion,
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
          if (MazeBoard3d.usesWebView)
            Positioned.fill(
              child: Board3dLoadingOverlay(
                status: boardState?.loadFor(snap.runId) ?? Board3dLoad.loading,
                reduceMotion: widget.settings.reduceMotion,
                language: widget.settings.language,
                onRetry: boardState?.retry,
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
  });

  final Board3dLoad status;
  final bool reduceMotion;
  final UiLanguage language;
  final VoidCallback? onRetry;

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
                  color: Colors.black,
                  child: Center(
                    child: widget.status == Board3dLoad.failed
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(tr.boardLoadFailed),
                              TextButton(
                                onPressed: widget.onRetry,
                                child: Text(tr.retryBoardLoad),
                              ),
                            ],
                          )
                        : CircularProgressIndicator(
                            color: AppColors.mintSoft,
                            semanticsLabel: tr.loadingBoard,
                          ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _GameplayHudCard extends StatelessWidget {
  const _GameplayHudCard({
    required this.caCode,
    required this.snapshot,
    required this.language,
    required this.onPause,
    required this.firstPerson,
    required this.onToggleCamera,
  });

  final String caCode;
  final UiBoardSnapshot snapshot;
  final UiLanguage language;
  final VoidCallback onPause;
  final bool firstPerson;
  final VoidCallback? onToggleCamera;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    return GlassSurface(
      borderRadius: 16,
      fillOpacity: 0.42,
      padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      tr.hudTitle(snapshot.levelNumber, snapshot.subtitleTag),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.heading(18, color: AppColors.light),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tr.hudStats(
                        snapshot.gridSize,
                        snapshot.totalItems,
                        snapshot.ghosts.length,
                        snapshot.optimalSteps,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(
                        11,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              _HudCircleButton(
                key: const Key('hud_btn_pause'),
                iconName: 'pause',
                semanticLabel: tr.pauseTitle,
                onTap: onPause,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              if (snapshot.isTwoPhase) ...<Widget>[
                TwoPhaseBadge(phase: snapshot.phase, language: language),
                const SizedBox(width: 6),
              ] else ...<Widget>[
                GlassSurface(
                  borderRadius: 8,
                  fillOpacity: 0.55,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  child: Text(
                    tr.hudOrderPrefix(snapshot.levelNumber),
                    style: AppTypography.heading(10, color: AppColors.light),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  tr.localizeLevelTitle(
                    snapshot.levelNumber,
                    snapshot.levelTitle,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.heading(12, color: AppColors.light),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: <Widget>[
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _HudMetricPill(
                          key: const Key('hud_metric_clock'),
                          iconName: 'timer',
                          value: formatHudClock(snapshot.elapsedMs),
                          semanticLabel:
                              '${tr.rowTime} ${formatHudClock(snapshot.elapsedMs)}',
                        ),
                        const SizedBox(width: 5),
                        _HudMetricPill(
                          key: const Key('hud_metric_steps'),
                          iconName: 'steps',
                          value: '${snapshot.steps}',
                          semanticLabel:
                              '${snapshot.steps} ${tr.isEn ? 'steps' : 'bước'}',
                        ),
                        const SizedBox(width: 5),
                        _HudMetricPill(
                          key: const Key('hud_metric_items'),
                          iconName: 'basket',
                          value:
                              snapshot.isTwoPhase &&
                                  snapshot.phase == UiShiftPhase.normal
                              ? '${snapshot.bagSlots.length}/${snapshot.bagCapacity}'
                              : '${snapshot.collectedCount}/${snapshot.totalItems}',
                          semanticLabel:
                              snapshot.isTwoPhase &&
                                  snapshot.phase == UiShiftPhase.normal
                              ? tr.bagCapacity(
                                  snapshot.bagSlots.length,
                                  snapshot.bagCapacity,
                                )
                              : tr.hauntedCargoProgress(
                                  snapshot.collectedCount,
                                  snapshot.totalItems,
                                ),
                        ),
                        if (onToggleCamera != null) ...[
                          const SizedBox(width: 5),
                          Tooltip(
                            message:
                                '${tr.boardCameraMode(firstPerson)}. '
                                '${tr.boardCameraHint(firstPerson)}',
                            child: OutlinedButton.icon(
                              key: const Key('hud_camera_3d_toggle'),
                              onPressed: snapshot.inputLocked
                                  ? null
                                  : onToggleCamera,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(52, 30),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: const StadiumBorder(),
                                foregroundColor: firstPerson
                                    ? AppColors.light
                                    : AppColors.mintSoft,
                                backgroundColor: firstPerson
                                    ? const Color(0xCC1C554F)
                                    : const Color(0xAA122D36),
                                side: BorderSide(
                                  color: AppColors.mintSoft.withValues(
                                    alpha: firstPerson ? .85 : .5,
                                  ),
                                ),
                                iconSize: 15,
                              ),
                              icon: Icon(
                                firstPerson
                                    ? Icons.visibility_outlined
                                    : Icons.videocam_outlined,
                              ),
                              label: Text(
                                firstPerson ? '1P' : '3P',
                                style: AppTypography.metric(12),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (onToggleCamera != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          tr.changeBoardView,
                          style: AppTypography.body(
                            10,
                            color: AppColors.mintSoft,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (snapshot.isTwoPhase && snapshot.wishPocket != null)
                TwoPhaseWishPocketPill(
                  wish: snapshot.wishPocket!,
                  ghostAlertOrChase: snapshot.ghosts.any(
                    (g) =>
                        g.mode == UiGhostMode.alert ||
                        g.mode == UiGhostMode.chase,
                  ),
                  language: language,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HudCircleButton extends StatelessWidget {
  const _HudCircleButton({
    super.key,
    required this.iconName,
    required this.semanticLabel,
    required this.onTap,
  });

  final String iconName;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: AppTheme.minTouchTarget,
            height: AppTheme.minTouchTarget,
            alignment: Alignment.center,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.glassFill.withValues(alpha: 0.65),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.glassRim, width: 1.4),
              ),
              alignment: Alignment.center,
              child: McIcon(iconName, size: 20, color: AppColors.light),
            ),
          ),
        ),
      ),
    );
  }
}

class _HudMetricPill extends StatelessWidget {
  const _HudMetricPill({
    super.key,
    required this.iconName,
    required this.value,
    required this.semanticLabel,
  });

  final String iconName;
  final String value;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: GlassSurface(
        borderRadius: 10,
        fillOpacity: 0.6,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            McIcon(iconName, size: 17, color: AppColors.goldLight),
            const SizedBox(width: 6),
            Text(
              value,
              style: AppTypography.metric(14, color: AppColors.light),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderStatusBanner extends StatelessWidget {
  const _OrderStatusBanner({
    required this.snapshot,
    required this.reduceMotion,
    required this.language,
  });

  final UiBoardSnapshot snapshot;
  final bool reduceMotion;
  final UiLanguage language;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    final missing = snapshot.earlyExitMissingNames;
    final hasEarlyExit = missing.isNotEmpty;
    final noticeText = snapshot.isTwoPhase
        ? tr.localizeNotice(snapshot.notice)
        : null;

    if (snapshot.isTwoPhase) {
      final orderHeader = snapshot.phase == UiShiftPhase.normal
          ? tr.livingOrderTitle.toUpperCase()
          : tr.hauntedOrderTitle.toUpperCase();
      return IgnorePointer(
        // Strictly non-blocking so the banner never intercepts taps/swipes (GDD §7)
        child: GlassSurface(
          key: const Key('order_status_banner'),
          borderRadius: 14,
          fillOpacity: 0.78,
          rimColor: (hasEarlyExit || noticeText != null)
              ? AppColors.gold
              : AppColors.mint.withValues(alpha: 0.65),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    '$orderHeader:',
                    style: AppTypography.heading(11, color: AppColors.mint),
                  ),
                  for (final item in snapshot.items)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: item.collected
                            ? const Color(0x441A4D3E)
                            : const Color(0x66122936),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: item.collected
                              ? AppColors.mint
                              : AppColors.gold.withValues(alpha: 0.75),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          McAssetImage(
                            UiAssets.itemIcon(item.assetKey),
                            width: 16,
                            height: 16,
                            fallback: Icon(
                              item.collected
                                  ? Icons.check_circle
                                  : Icons.shopping_basket_outlined,
                              size: 14,
                              color: item.collected
                                  ? AppColors.mint
                                  : AppColors.goldLight,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tr.skuName(item.assetKey),
                            style:
                                AppTypography.heading(
                                  11,
                                  color: item.collected
                                      ? AppColors.mutedText
                                      : AppColors.goldLight,
                                ).copyWith(
                                  decoration: item.collected
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                          ),
                          if (item.collected) ...<Widget>[
                            const SizedBox(width: 3),
                            const Icon(
                              Icons.check,
                              size: 12,
                              color: AppColors.mint,
                            ),
                          ],
                        ],
                      ),
                    ),
                  if (snapshot.isSlowed)
                    Container(
                      key: const Key('slow_status_badge'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.puddleFill,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tr.badgeSlowed,
                        style: AppTypography.heading(
                          10,
                          color: AppColors.light,
                        ),
                      ),
                    ),
                ],
              ),
              if (snapshot.wishPocket != null &&
                  snapshot.ghostId != null) ...<Widget>[
                const SizedBox(height: 6),
                _GhostWishHintRow(
                  ghostId: snapshot.ghostId!,
                  wish: snapshot.wishPocket!,
                  language: language,
                ),
              ],
              if (noticeText != null || hasEarlyExit) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  noticeText ??
                      tr.hauntedCheckoutMissing(
                        snapshot.earlyExitMissingSkus.length,
                        tr.localizeSkuList(snapshot.earlyExitMissingSkus),
                      ),
                  key: Key(
                    hasEarlyExit
                        ? 'early_exit_banner_text'
                        : 'two_phase_notice_text',
                  ),
                  style: AppTypography.body(12, color: AppColors.goldLight),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return IgnorePointer(
      // Strictly non-blocking so the banner never intercepts taps/swipes (GDD §7)
      child: GlassSurface(
        key: const Key('order_status_banner'),
        borderRadius: 14,
        fillOpacity: 0.72,
        rimColor: (hasEarlyExit || noticeText != null)
            ? AppColors.gold
            : AppColors.glassRim,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: <Widget>[
            if (hasEarlyExit)
              Expanded(
                child: Text(
                  snapshot.isTwoPhase
                      ? tr.hauntedCheckoutMissing(
                          snapshot.earlyExitMissingSkus.length,
                          tr.localizeSkuList(snapshot.earlyExitMissingSkus),
                        )
                      : tr.earlyExitMissing(missing),
                  key: const Key('early_exit_banner_text'),
                  style: AppTypography.heading(12, color: AppColors.goldLight),
                ),
              )
            else if (noticeText != null)
              Expanded(
                child: Text(
                  noticeText,
                  key: const Key('two_phase_notice_text'),
                  style: AppTypography.heading(12, color: AppColors.goldLight),
                ),
              )
            else ...<Widget>[
              Expanded(
                child: RichText(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: AppTypography.body(12, color: AppColors.light),
                    children: <InlineSpan>[
                      for (
                        var i = 0;
                        i < snapshot.items.length;
                        i++
                      ) ...<InlineSpan>[
                        TextSpan(
                          text: snapshot.isTwoPhase
                              ? tr.skuName(snapshot.items[i].assetKey)
                              : tr.localizeItemName(snapshot.items[i].name),
                          style:
                              AppTypography.heading(
                                12,
                                color: snapshot.items[i].collected
                                    ? AppColors.mutedText
                                    : AppColors.goldLight,
                              ).copyWith(
                                decoration: snapshot.items[i].collected
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                        ),
                        if (i < snapshot.items.length - 1)
                          const TextSpan(
                            text: ' · ',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.mutedText,
                            ),
                          ),
                      ],
                      const TextSpan(
                        text: '  |  ',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF779999),
                        ),
                      ),
                      TextSpan(
                        text: tr.destinationLabel(snapshot.destination),
                        style: AppTypography.body(12, color: AppColors.light),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (snapshot.isSlowed) ...<Widget>[
              const SizedBox(width: 8),
              Container(
                key: const Key('slow_status_badge'),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.puddleFill,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  tr.badgeSlowed,
                  style: AppTypography.heading(10, color: AppColors.light),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Displays `[Ghost Portrait] Ghost Name : [Wish Sprite] Wish Item Name`
/// in Haunted Shift so the player immediately knows which item liberates the ghost.
class _GhostWishHintRow extends StatelessWidget {
  const _GhostWishHintRow({
    required this.ghostId,
    required this.wish,
    required this.language,
  });

  final String ghostId;
  final UiWishPocketState wish;
  final UiLanguage language;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    final liberated = wish.liberated;
    final carried = wish.carried;
    final rimColor = liberated
        ? AppColors.mint
        : carried
        ? const Color(0xFFFFD873)
        : const Color(0xFFC59CFF);

    return Wrap(
      key: const Key('ghost_wish_hint_row'),
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        // Ghost front-facing portrait cropped from cell (0,0) of the 4x3 ghost sheet
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0x66221636),
            shape: BoxShape.circle,
            border: Border.all(color: rimColor, width: 1.2),
          ),
          clipBehavior: Clip.antiAlias,
          child: ClipRect(
            child: Align(
              alignment: Alignment.topLeft,
              widthFactor: 0.25,
              heightFactor: 1 / 3,
              child: FractionallySizedBox(
                widthFactor: 4.0,
                heightFactor: 3.0,
                child: Image.asset(
                  UiAssets.twoPhaseGhostSheet(ghostId),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.visibility_rounded,
                    size: 14,
                    color: Color(0xFFC59CFF),
                  ),
                ),
              ),
            ),
          ),
        ),
        Text(
          '${tr.ghostName(ghostId).toUpperCase()}:',
          style: AppTypography.heading(11, color: const Color(0xFFD5B8FF)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: liberated
                ? const Color(0x441A4D3E)
                : carried
                ? const Color(0x664D340E)
                : const Color(0x55221636),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: rimColor.withValues(alpha: 0.85),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Image.asset(
                UiAssets.wishSprite(wish.wishId),
                width: 17,
                height: 17,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.auto_awesome,
                  size: 14,
                  color: Color(0xFFFFD873),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                tr.wishName(wish.wishId),
                style:
                    AppTypography.heading(
                      11,
                      color: liberated
                          ? AppColors.mutedText
                          : carried
                          ? const Color(0xFFFFE59A)
                          : AppColors.light,
                    ).copyWith(
                      decoration: liberated
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
              ),
              if (liberated) ...<Widget>[
                const SizedBox(width: 3),
                const Icon(Icons.check, size: 12, color: AppColors.mint),
              ] else if (carried) ...<Widget>[
                const SizedBox(width: 4),
                const Icon(
                  Icons.auto_awesome,
                  size: 12,
                  color: Color(0xFFFFD873),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
