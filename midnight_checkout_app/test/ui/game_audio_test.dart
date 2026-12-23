import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/ui/audio/game_audio.dart';
import 'package:midnight_checkout/ui/models/ui_models.dart';

import 'ui_fixtures.dart';

UiAppState _state(
  UiScreenRoute route, {
  UiBoardSnapshot? snapshot,
  UiOverlayKind overlay = UiOverlayKind.none,
  bool sound = true,
}) => UiAppState(
  route: route,
  levels: const [],
  overlay: overlay,
  activeSnapshot: snapshot,
  settings: UiSettingsData(
    soundEnabled: sound,
    vibrationEnabled: false,
    reduceMotion: false,
  ),
);

void main() {
  test('every sound file is bundled', () {
    for (final sound in GameSound.values) {
      expect(File('assets/audio/${sound.file}').existsSync(), isTrue);
    }
  });

  test('the sound setting silences loops and cues', () {
    final menu = _state(UiScreenRoute.mainMenu, sound: false);
    final lost = _state(UiScreenRoute.caught, sound: false);
    expect(loopsFor(menu), isEmpty);
    expect(soundsBetween(menu, lost), isEmpty);
  });

  test('menu, shift and result screens use their own sounds', () {
    final menu = _state(UiScreenRoute.mainMenu);
    final shift = _state(
      UiScreenRoute.gameplay,
      snapshot: UiTestFixtures.level1Snapshot(),
    );
    expect(loopsFor(menu), {GameSound.menuLoop});
    expect(loopsFor(shift), contains(GameSound.storeLoop));
    expect(soundsBetween(menu, shift), [GameSound.doorChime]);
    expect(soundsBetween(shift, shift), isEmpty);
    expect(soundsBetween(shift, _state(UiScreenRoute.caught)), [
      GameSound.lose,
    ]);
    expect(soundsBetween(shift, _state(UiScreenRoute.levelComplete)), [
      GameSound.win,
    ]);
  });

  test('button presses click, automatic changes do not', () {
    final menu = _state(UiScreenRoute.mainMenu);
    final shift = _state(
      UiScreenRoute.gameplay,
      snapshot: UiTestFixtures.level1Snapshot(),
    );
    final paused = _state(
      UiScreenRoute.gameplay,
      snapshot: UiTestFixtures.level1Snapshot(),
      overlay: UiOverlayKind.pause,
    );
    expect(soundsBetween(_state(UiScreenRoute.splash), menu), isEmpty);
    expect(soundsBetween(menu, _state(UiScreenRoute.levelSelect)), [
      GameSound.button,
    ]);
    expect(soundsBetween(shift, paused), [GameSound.button]);
    expect(soundsBetween(menu, menu), isEmpty);
  });
}
