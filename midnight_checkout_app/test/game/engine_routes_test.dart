import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Offset;
import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/game/engine.dart';
import 'package:midnight_checkout/ui/models/ui_models.dart';

void main() {
  final levels =
      jsonDecode(File('assets/data/preview_levels.json').readAsStringSync())
          as List;
  test(
    'Wall, flashlight aim, and sprint preparation consume no enemy turn',
    () {
      final s = GameSession.start(levels[0], 1);
      expect(s.sprint(), isTrue);
      expect(s.move(UiDirection.up), isFalse);
      expect(s.waitTurn(), isFalse);
      expect(s.toggleLight(), isTrue);
      expect(s.aim(UiDirection.right), isTrue);
      expect(s.turn, 0);
      expect(s.steps, 0);
      expect(s.snapshot.flashlightCharges, 2);
      final firstGhost = s.snapshot.ghosts.first.pos;
      expect(s.move(UiDirection.right), isTrue);
      expect(s.snapshot.ghosts.first.pos, firstGhost);
      expect(s.waitTurn(), isFalse);
      expect(s.move(UiDirection.right), isTrue);
      expect(s.snapshot.earlyExitMissingNames, ['Hộp cơm', 'Chai nước']);
      expect(s.won, isNull);
      expect(s.move(UiDirection.left), isTrue);
      expect(s.snapshot.earlyExitMissingNames, isEmpty);
      expect(s.sprint(), isFalse);
    },
  );
  test('All flashlight charges and paused state persist across restore', () {
    final s = GameSession.start(levels[1], 2);
    for (var i = 0; i < 3; i++) {
      expect(s.toggleLight(), isTrue);
      if (i < 2) expect(s.toggleLight(), isTrue);
    }
    s.pause();
    final restored = GameSession.restore(levels[1], s.toJson());
    expect(restored.snapshot.isPaused, isTrue);
    expect(restored.snapshot.flashlightOn, isTrue);
    expect(restored.snapshot.flashlightCharges, 0);
    expect(restored.move(UiDirection.down), isFalse);
    restored.resume();
    expect(restored.toggleLight(), isTrue);
    expect(restored.toggleLight(), isFalse);
  });
  test('Random patrol explores reachable aisles outside its original route',
      () {
    final clock = _TestClock();
    final session = GameSession.start({
      ...levels[0] as Map<String, dynamic>,
      'rows': ['#########', '#.....#S#', '#.....###', '#1...E###', '#########'],
      'items': ['bento'],
      'item_names': ['Bento'],
      'patrols': [
        [2, 2, 2, 4]
      ],
    }, 1, clock: clock)
      ..runId = 'test-613';
    final visited = {session.snapshot.ghosts.single.pos};
    for (var i = 0; i < 45; i++) {
      clock.advance(GameSession.patrolIntervalMs);
      session.advancePatrol();
      final ghost = session.snapshot.ghosts.single;
      expect(ghost.mode, UiGhostMode.patrol);
      expect(session.rows[ghost.pos.row - 1][ghost.pos.col - 1], isNot('#'));
      visited.add(ghost.pos);
    }
    expect(visited.length, greaterThan(4));
    expect(visited.any((cell) => cell.row > 2), isTrue);
    expect(session.steps, 0);
    expect(session.won, isNull);
  });

  test(
      'Chase follows around shelves within four cells and resumes roaming outside',
      () {
    final clock = _TestClock();
    final level = {
      ...levels[0] as Map<String, dynamic>,
      'rows': ['#########', '#...S...#', '####....#', '#1.....E#', '#########'],
      'items': ['bento'],
      'item_names': ['Bento'],
      'patrols': [
        [2, 2, 2, 4]
      ],
    };
    final session = GameSession.start(level, 1, clock: clock);
    session.advancePatrol();
    expect(session.snapshot.ghosts.single.mode, UiGhostMode.alert);
    expect(session.move(UiDirection.down), isTrue);
    expect(session.snapshot.visionCells, isNot(contains(session.player)));
    clock.advance(GameSession.alertPreparationMs);
    session.advancePatrol();
    final ghost = session.snapshot.ghosts.single;
    expect(ghost.mode, UiGhostMode.chase);
    expect(ghost.pos, const UiGridPos(2, 3));

    clock.advance(GameSession.chaseTravelMs);
    session.advancePatrol();
    expect(session.move(UiDirection.up), isTrue);
    expect(session.move(UiDirection.right), isTrue);
    expect(session.move(UiDirection.right), isTrue);
    expect(session.player, const UiGridPos(2, 7));
    expect(session.snapshot.ghosts.single.mode, UiGhostMode.chase);
    expect(session.move(UiDirection.down), isTrue);
    expect(session.snapshot.ghosts.single.mode, UiGhostMode.patrol);
    clock.advance(GameSession.patrolIntervalMs);
    session.advancePatrol();
    expect(session.snapshot.ghosts.single.pos, isNot(ghost.pos));
    expect(session.won, isNull);
  });

  test('A valid step faces all four ways and sprint leaves patrol timing alone',
      () {
    final clock = _TestClock();
    final session = GameSession.start({
      ...levels[0] as Map<String, dynamic>,
      'rows': ['#######', '#.....#', '#.S.1E#', '#.....#', '#######'],
      'items': ['bento'],
      'item_names': ['Bento'],
      'patrols': [
        [4, 4, 4, 6]
      ],
    }, 1, clock: clock);
    expect(session.sprint(), isTrue);
    for (final direction in [
      UiDirection.right,
      UiDirection.left,
      UiDirection.up,
      UiDirection.down,
    ]) {
      expect(session.move(direction), isTrue);
      expect(session.snapshot.playerFacing, direction);
    }
    clock.advance(800);
    session.advancePatrol();
    expect(session.turn, 1);
  });

  test('Pause and restore preserve the remaining patrol interval', () {
    final clock = _TestClock();
    final session = GameSession.start(levels[2], 3, clock: clock);
    clock.advance(850);
    session.advancePatrol();
    session.pause();
    final before = session.toJson();
    clock.advance(4000);
    session.advancePatrol();
    expect(session.toJson(), before);
    final restoredClock = _TestClock();
    final restored =
        GameSession.restore(levels[2], before, clock: restoredClock);
    expect(restored.toJson(), before);
    restored.resume();
    restoredClock.advance(749);
    restored.advancePatrol();
    expect(restored.turn, 1);
    restoredClock.advance(1);
    restored.advancePatrol();
    expect(restored.turn, 2);
    expect(restored.snapshot.puddles, isNotEmpty);
  });

  test('Chase is faster and a reserved cell does not catch Linh early', () {
    final clock = _TestClock();
    final session = GameSession.start({
      ...levels[0] as Map<String, dynamic>,
      'rows': ['########', '#...S..#', '#1....E#', '########'],
      'items': ['bento'],
      'item_names': ['Bento'],
      'patrols': [
        [2, 2, 2, 4]
      ],
    }, 1, clock: clock);

    session.advancePatrol();
    expect(session.snapshot.ghosts.single.mode, UiGhostMode.alert);
    expect(GameSession.chaseIntervalMs, lessThan(GameSession.patrolIntervalMs));
    clock.advance(GameSession.alertPreparationMs - 1);
    session.advancePatrol();
    expect(session.snapshot.ghosts.single.pos, const UiGridPos(2, 2));
    expect(session.snapshot.ghosts.single.mode, UiGhostMode.alert);
    clock.advance(1);
    session.advancePatrol();
    expect(session.snapshot.ghosts.single.mode, UiGhostMode.chase);
    expect(session.snapshot.ghosts.single.pos, const UiGridPos(2, 3));
    expect(session.snapshot.ghosts.single.motion!.durationMs,
        GameSession.chaseTravelMs);

    clock.advance(GameSession.chaseIntervalMs * 2);
    session.advancePatrol();
    final ghost = session.snapshot.ghosts.single;
    expect(ghost.pos, session.player);
    expect(ghost.motion!.positionAt(ghost.pos, session.elapsedMs),
        const Offset(4, 2));
    expect(session.won, isNull);

    clock.advance(64);
    session.advancePatrol();
    expect(session.won, isNull);
    clock.advance(1);
    session.advancePatrol();
    expect(session.won, isFalse);
  });

  test('Contact uses Linh?s position between grid centres', () {
    final clock = _TestClock();
    final session = GameSession.start({
      ...levels[0] as Map<String, dynamic>,
      'rows': ['########', '#...S..#', '#1....E#', '########'],
      'items': ['bento'],
      'item_names': ['Bento'],
      'patrols': [
        [2, 2, 2, 4]
      ],
    }, 1, clock: clock);

    session.advancePatrol();
    clock.advance(
        GameSession.alertPreparationMs + GameSession.chaseIntervalMs * 2);
    session.advancePatrol();
    session.updatePlayerPosition(const Offset(5.8, 2));
    clock.advance(GameSession.chaseTravelMs);
    session.advancePatrol();
    expect(session.won, isNull);
    session.updatePlayerPosition(const Offset(5.7, 2));
    session.advancePatrol();
    expect(session.won, isFalse);
  });

  test('Crossing into the sight overlay triggers alert before cell commit', () {
    final clock = _TestClock();
    final session = GameSession.start({
      ...levels[0] as Map<String, dynamic>,
      'rows': ['########', '#......#', '####S..#', '#1....E#', '########'],
      'items': ['bento'],
      'item_names': ['Bento'],
      'patrols': [
        [2, 2, 2, 4]
      ],
    }, 1, clock: clock);
    session.updatePlayerPosition(const Offset(5, 2.4));
    expect(session.awarenessDue, isTrue);
    session.advancePatrol();
    expect(session.player, const UiGridPos(3, 5));
    expect(session.snapshot.ghosts.single.mode, UiGhostMode.alert);

    session.updatePlayerPosition(const Offset(5, 2.7));
    session.advancePatrol();
    expect(session.snapshot.ghosts.single.mode, UiGhostMode.alert);
    clock.advance(GameSession.alertPreparationMs);
    session.advancePatrol();
    expect(session.snapshot.ghosts.single.mode, UiGhostMode.chase);
    expect(session.snapshot.ghosts.single.pos, const UiGridPos(2, 3));
  });

  test('Chasing ghost can catch Linh while she stands still', () {
    final clock = _TestClock();
    final session = GameSession.start({
      ...levels[0] as Map<String, dynamic>,
      'rows': ['#####', '#S..#', '#1.E#', '#####'],
      'items': ['bento'],
      'item_names': ['Bento'],
      'patrols': [
        [2, 4, 2, 2]
      ],
    }, 1, clock: clock);
    clock.advance(1600);
    session.advancePatrol();
    expect(session.won, isFalse);
    expect(session.steps, 0);
  });
}

class _TestClock extends Fake implements Stopwatch {
  int _elapsed = 0;
  bool _running = false;
  void advance(int duration) {
    if (_running) _elapsed += duration;
  }

  @override
  int get elapsedMilliseconds => _elapsed;
  @override
  bool get isRunning => _running;
  @override
  void start() => _running = true;
  @override
  void stop() => _running = false;
  @override
  void reset() => _elapsed = 0;
}
