import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:midnight_checkout/game/contract.dart';

import 'audio/game_audio.dart';
import 'contract_adapter.dart';
import 'midnight_shell.dart';
import 'models/ui_models.dart';
import 'theme/app_theme.dart';

/// Package entry widget required by the shared integration contract.
/// AI A mounts `MidnightApp(port: port)` inside `lib/main.dart`.
class MidnightApp extends StatelessWidget {
  const MidnightApp({super.key, required this.port, this.audio});

  final GamePort port;

  /// Left out in tests, where there is no sound device.
  final GameAudio? audio;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Midnight Checkout',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: _MidnightPortHost(port: port, audio: audio),
    );
  }
}

/// Single lifecycle integration point (`WidgetsBindingObserver`) forwarding
/// app foreground/background transitions to [GamePort] idempotently.
class _MidnightPortHost extends StatefulWidget {
  const _MidnightPortHost({required this.port, required this.audio});

  final GamePort port;
  final GameAudio? audio;

  @override
  State<_MidnightPortHost> createState() => _MidnightPortHostState();
}

class _MidnightPortHostState extends State<_MidnightPortHost>
    with WidgetsBindingObserver {
  final StreamController<UiFeedbackEvent> _uiFeedback =
      StreamController<UiFeedbackEvent>.broadcast();
  StreamSubscription<GameFeedback>? _portFeedbackSub;
  bool _isBackgrounded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.port.view.addListener(_updateAudio);
    _updateAudio();
    _portFeedbackSub = widget.port.feedback.listen((event) {
      widget.audio?.onFeedback(event.kind);
      if (!_uiFeedback.isClosed) {
        _uiFeedback.add(ContractAdapter.mapFeedback(event));
      }
    });
  }

  void _updateAudio() =>
      widget.audio?.onState(ContractAdapter.mapView(widget.port.view.value));

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final background =
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached;

    if (background && !_isBackgrounded) {
      _isBackgrounded = true;
      widget.audio?.setBackground(true);
      _dispatch(const AppBackgroundedCommand());
    } else if (state == AppLifecycleState.resumed && _isBackgrounded) {
      _isBackgrounded = false;
      widget.audio?.setBackground(false);
      _dispatch(const AppForegroundedCommand());
    }
  }

  void _dispatch(GameCommand command) {
    unawaited(widget.port.dispatch(command));
  }

  UiCallbacks _buildCallbacks() {
    return UiCallbacks(
      onContinueSavedSession: () =>
          _dispatch(const ContinueSavedSessionCommand()),
      onOpenLevelSelect: () => _dispatch(const OpenLevelSelectCommand()),
      onOpenBestResults: () => _dispatch(const OpenBestResultsCommand()),
      onOpenSettings: () => _dispatch(const OpenSettingsCommand()),
      onCloseSettings: () => _dispatch(const CloseSettingsCommand()),
      onBackToMenu: () => _dispatch(const BackToMenuCommand()),
      onSelectLevel: (level) => _dispatch(SelectLevelCommand(level)),
      onConfirmStartLevel: (level) => _dispatch(StartLevelCommand(level)),
      onFinishShiftIntro: () => _dispatch(const FinishShiftIntroCommand()),
      onConfirmReplaceSession: (level) =>
          _dispatch(ConfirmReplaceSessionCommand(level)),
      onCancelOverlay: () => _dispatch(const CancelOverlayCommand()),
      onMove: (dir) => _dispatch(MoveCommand(dir)),
      onPlayerPosition: widget.port.updatePlayerPosition,
      onWait: () => _dispatch(const WaitCommand()),
      onToggleFlashlight: () => _dispatch(const ToggleFlashlightCommand()),
      onAimFlashlight: (dir) => _dispatch(AimFlashlightCommand(dir)),
      onArmSprint: () => _dispatch(const ArmSprintCommand()),
      onPause: () => _dispatch(const PauseCommand()),
      onResume: () => _dispatch(const ResumeCommand()),
      onRequestRestart: () => _dispatch(const RequestRestartCommand()),
      onConfirmRestart: () => _dispatch(const ConfirmRestartCommand()),
      onRequestExitToMenu: () => _dispatch(const RequestExitToMenuCommand()),
      onConfirmSaveAndExit: () => _dispatch(const SaveAndExitToMenuCommand()),
      onRetrySave: () => _dispatch(const RetrySaveCommand()),
      onPlayNextLevel: () => _dispatch(const PlayNextLevelCommand()),
      onReplayCurrentLevel: () => _dispatch(const ReplayCurrentLevelCommand()),
      onUpdateSound: (v) => _dispatch(UpdateSettingsCommand(soundEnabled: v)),
      onUpdateVibration: (v) =>
          _dispatch(UpdateSettingsCommand(vibrationEnabled: v)),
      onUpdateReduceMotion: (v) =>
          _dispatch(UpdateSettingsCommand(reduceMotion: v)),
      onUpdateLanguage: (lang) =>
          _dispatch(UpdateSettingsCommand(language: lang)),
      onSelectBagSlot: (idx) => _dispatch(SelectBagSlotCommand(idx)),
      onReturnWrongItem: () => _dispatch(const ReturnWrongItemCommand()),
      onCompleteGlitchTransition: () =>
          _dispatch(const CompleteGlitchTransitionCommand()),
      onCompleteLiberation: () => _dispatch(const CompleteLiberationCommand()),
      onSkipLiberation: () => _dispatch(const SkipLiberationCommand()),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.port.view.removeListener(_updateAudio);
    unawaited(widget.audio?.dispose());
    _portFeedbackSub?.cancel();
    _uiFeedback.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final callbacks = _buildCallbacks();
    return ValueListenableBuilder<AppView>(
      valueListenable: widget.port.view,
      builder: (context, appView, _) {
        return MidnightShell(
          state: ContractAdapter.mapView(appView),
          callbacks: callbacks,
          feedbackStream: _uiFeedback.stream,
        );
      },
    );
  }
}
