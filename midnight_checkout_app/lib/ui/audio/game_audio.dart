import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../models/ui_models.dart';

/// Every sound in the game. To swap one, replace its file in `assets/audio/`
/// or point the entry at another file.
enum GameSound {
  menuLoop('loop_menu.wav', .8),
  storeLoop('loop_store.wav', .9),
  heartbeatLoop('loop_heartbeat.wav', 1),
  footstep('footstep.wav', .9),
  pickUp('pick_up.wav', .8),
  scan('scan.wav', .5),
  bump('bump.wav', .8),
  missing('missing.wav', .8),
  flashlight('flashlight.wav', .9),
  doorChime('door_chime.wav', .6),
  signalLost('signal_lost.wav', .9),
  ghostWhisper('ghost_whisper.wav', .8),
  button('button.wav', .6),
  win('win.wav', .9),
  lose('lose.wav', .9);

  const GameSound(this.file, this.volume);

  final String file;
  final double volume;
}

/// Sounds that should loop while [state] is on screen.
Set<GameSound> loopsFor(UiAppState state) {
  if (!state.settings.soundEnabled) return const {};
  final paused = state.overlay != UiOverlayKind.none;
  switch (state.route) {
    case UiScreenRoute.splash:
    case UiScreenRoute.caught:
    case UiScreenRoute.levelComplete:
      return const {};
    case UiScreenRoute.gameplay:
      final hunted =
          !paused &&
          (state.activeSnapshot?.ghosts.any(
                (g) =>
                    g.mode == UiGhostMode.chase || g.mode == UiGhostMode.alert,
              ) ??
              false);
      return {GameSound.storeLoop, if (hunted) GameSound.heartbeatLoop};
    case UiScreenRoute.mainMenu:
    case UiScreenRoute.levelSelect:
    case UiScreenRoute.bestResults:
    case UiScreenRoute.orderBrief:
    case UiScreenRoute.shiftIntro:
    case UiScreenRoute.promotion:
      return const {GameSound.menuLoop};
    case UiScreenRoute.settings:
      return paused ? const {} : const {GameSound.menuLoop};
  }
}

/// One-shot sounds caused by the change from [before] to [after].
List<GameSound> soundsBetween(UiAppState before, UiAppState after) {
  if (!after.settings.soundEnabled) return const [];
  if (before.route != after.route) {
    if (after.route == UiScreenRoute.caught) return const [GameSound.lose];
    if (after.route == UiScreenRoute.levelComplete ||
        after.route == UiScreenRoute.promotion) {
      return const [GameSound.win];
    }
  }
  // The splash screen leaves by itself; every other change is a button press.
  final pressed =
      before.route != UiScreenRoute.splash &&
      (before.route != after.route ||
          before.overlay != after.overlay ||
          before.settings.language != after.settings.language ||
          before.settings.vibrationEnabled != after.settings.vibrationEnabled ||
          before.settings.reduceMotion != after.settings.reduceMotion ||
          !before.settings.soundEnabled);
  final button = [if (pressed) GameSound.button];
  final now = after.activeSnapshot, old = before.activeSnapshot;
  if (now == null || after.route != UiScreenRoute.gameplay) return button;
  if (old?.runId != now.runId) return const [GameSound.doorChime];
  if (old == null) return button;
  return [
    ...button,
    if (now.steps > old.steps) GameSound.footstep,
    if (now.flashlightOn != old.flashlightOn) GameSound.flashlight,
    if (old.phase == UiShiftPhase.normal &&
        now.phase == UiShiftPhase.glitchPending)
      GameSound.scan,
  ];
}

GameSound? soundForFeedback(UiFeedbackKind kind) => switch (kind) {
  UiFeedbackKind.wallBump => GameSound.bump,
  UiFeedbackKind.itemCollected ||
  UiFeedbackKind.itemReturned ||
  UiFeedbackKind.wishCollected => GameSound.pickUp,
  UiFeedbackKind.earlyExitMissing ||
  UiFeedbackKind.wrongItemPicked ||
  UiFeedbackKind.bagFull => GameSound.missing,
  UiFeedbackKind.glitchStarted => GameSound.signalLost,
  UiFeedbackKind.ghostAlert => GameSound.ghostWhisper,
  UiFeedbackKind.ghostLiberated => GameSound.doorChime,
  // The loss screen that follows has its own sound.
  UiFeedbackKind.demonRejected || UiFeedbackKind.saveError => null,
};

/// Plays the store ambience and the short cues. The game keeps working when
/// the device cannot play sound.
class GameAudio {
  final _loops = <GameSound, AudioPlayer>{};
  final _pools = <GameSound, Future<AudioPool>>{};
  Set<GameSound> _wanted = const {};
  UiAppState? _last;
  bool _background = false;
  Future<void> _queue = Future.value();

  Future<void> prepare() => _guard(() async {
    // Without this every new sound would take audio focus from the ambience.
    await AudioPlayer.global.setAudioContext(
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
    );
    AudioCache.instance.prefix = 'assets/audio/';
  });

  void onState(UiAppState state) {
    final before = _last;
    _last = state;
    if (before != null) soundsBetween(before, state).forEach(play);
    _syncLoops();
  }

  void onFeedback(UiFeedbackKind kind) {
    if (_last?.settings.soundEnabled != true) return;
    final sound = soundForFeedback(kind);
    if (sound != null) play(sound);
  }

  void setBackground(bool background) {
    _background = background;
    _syncLoops();
  }

  void play(GameSound sound) {
    if (_background) return;
    unawaited(
      _guard(() async {
        final pool = await (_pools[sound] ??= AudioPool.createFromAsset(
          path: sound.file,
          maxPlayers: 2,
        ));
        await pool.start(volume: sound.volume);
      }),
    );
  }

  void _syncLoops() {
    final state = _last;
    final wanted = _background || state == null
        ? const <GameSound>{}
        : loopsFor(state);
    if (setEquals(wanted, _wanted)) return;
    _wanted = wanted;
    // Changes run one after another, and each uses the newest wish.
    _queue = _queue.then((_) => _guard(_applyLoops));
  }

  Future<void> _applyLoops() async {
    for (final sound in {..._loops.keys, ..._wanted}) {
      final player = _loops[sound];
      if (!_wanted.contains(sound)) {
        await player?.pause();
      } else if (player != null) {
        await player.resume();
      } else {
        final started = _loops[sound] = AudioPlayer();
        await started.setReleaseMode(ReleaseMode.loop);
        await started.play(AssetSource(sound.file), volume: sound.volume);
      }
    }
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('Sound unavailable: $error');
    }
  }

  Future<void> dispose() => _guard(() async {
    for (final player in _loops.values) {
      await player.dispose();
    }
    for (final pool in _pools.values) {
      await (await pool).dispose();
    }
  });
}
