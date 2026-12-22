import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/game/two_phase_config.dart';
import 'package:midnight_checkout/game/two_phase_engine.dart';
import 'package:midnight_checkout/ui/models/ui_models.dart';

class _FakeStopwatch implements Stopwatch {
  int _elapsedMs = 0;
  bool _running = false;

  void advance(int ms) {
    if (_running) _elapsedMs += ms;
  }

  @override
  int get elapsedMilliseconds => _elapsedMs;
  @override
  Duration get elapsed => Duration(milliseconds: _elapsedMs);
  @override
  int get elapsedMicroseconds => _elapsedMs * 1000;
  @override
  int get elapsedTicks => _elapsedMs;
  @override
  int get frequency => 1000;
  @override
  bool get isRunning => _running;
  @override
  void reset() => _elapsedMs = 0;
  @override
  void start() => _running = true;
  @override
  void stop() => _running = false;
}

TwoPhaseLevelPack _loadPack() {
  final raw = jsonDecode(
    File('assets/data/two_phase_levels.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  return TwoPhaseLevelPack.parseAndValidate(raw);
}

List<UiDirection> _shortestPath(
  TwoPhaseLevelConfig config,
  UiGridPos from,
  UiGridPos to, {
  Set<UiGridPos> avoid = const {},
}) {
  final queue = <UiGridPos>[from];
  final prev = <UiGridPos, (UiGridPos, UiDirection)>{};
  final seen = <UiGridPos>{from};
  const dirs = [
    (UiDirection.right, 0, 1),
    (UiDirection.down, 1, 0),
    (UiDirection.left, 0, -1),
    (UiDirection.up, -1, 0),
  ];
  while (queue.isNotEmpty) {
    final cur = queue.removeAt(0);
    if (cur == to) break;
    for (final (d, dr, dc) in dirs) {
      final nxt = UiGridPos(cur.row + dr, cur.col + dc);
      if (!config.isWalkable(nxt) ||
          (avoid.contains(nxt) && nxt != to) ||
          !seen.add(nxt)) {
        continue;
      }
      prev[nxt] = (cur, d);
      queue.add(nxt);
    }
  }
  expect(prev.containsKey(to) || from == to, isTrue,
      reason: 'Expected path from $from to $to');
  final path = <UiDirection>[];
  var cur = to;
  while (cur != from) {
    final (p, d) = prev[cur]!;
    path.add(d);
    cur = p;
  }
  return path.reversed.toList();
}

void _walk(TwoPhaseSession session, List<UiDirection> path) {
  for (final d in path) {
    expect(session.move(d), isTrue);
  }
}

void main() {
  late TwoPhaseLevelPack pack;

  setUpAll(() {
    pack = _loadPack();
  });

  group('Map pack & spawn validation', () {
    test('all 6 shifts parse, validate, and match GDD pars and capacities', () {
      expect(pack.mapVersion, '2.0');
      expect(pack.rulesVersion, '3.0');
      expect(pack.levels.length, 6);
      expect(
        pack.levels.map((l) => l.parSteps).toList(),
        [52, 68, 68, 68, 78, 78],
      );
      expect(
        pack.levels.map((l) => l.bagCapacity).toList(),
        [2, 3, 3, 4, 4, 4],
      );
      expect(
        pack.levels.map((l) => l.hauntedOrder.length).toList(),
        [2, 3, 4, 5, 6, 7],
      );
    });

    test('every shift has a clean normal checkout route and haunted route', () {
      for (final level in pack.levels) {
        final s = TwoPhaseSession.start(
          level,
          clock: _FakeStopwatch(),
          runId: 'clean_${level.levelNumber}',
        );
        final decoys = level.normalDecoys.map((d) => d.pos).toSet();
        var cur = level.startPos;
        for (final item in level.normalOrder) {
          final path = _shortestPath(level, cur, item.pos,
              avoid: {...decoys, level.exitPos});
          _walk(s, path);
          cur = item.pos;
        }
        _walk(s, _shortestPath(level, cur, level.exitPos, avoid: decoys));
        expect(s.phase, UiShiftPhase.glitchPending,
            reason: 'Shift ${level.levelNumber} should reach glitchPending');
        expect(s.snapshot.ghosts, isEmpty);
      }
    });
  });

  group('Normal shift bag, decoy, return, and checkout rules', () {
    test('shelf notice costs no step and stays visible for three seconds', () {
      final clock = _FakeStopwatch();
      final s = TwoPhaseSession.start(pack.levels.first, clock: clock);
      expect(s.move(UiDirection.left), isFalse);
      expect(s.normalSteps, 0);
      expect(s.notice?.kind, UiNoticeKind.wallBump);
      clock.advance(2999);
      expect(s.move(UiDirection.down), isTrue);
      expect(s.notice?.kind, UiNoticeKind.wallBump);
      clock.advance(1);
      expect(s.notice, isNull);
    });

    test('all shifts have the specified patrol and chase timing', () {
      final timings = <(int, int, int, int)>[
        (960, 420, 660, 350),
        (900, 400, 600, 330),
        (840, 380, 540, 300),
        (780, 360, 485, 280),
        (720, 340, 435, 260),
        (660, 320, 385, 240),
      ];
      for (final level in pack.levels) {
        final s = TwoPhaseSession.start(level, clock: _FakeStopwatch());
        expect(
          (
            s.patrolIntervalMs,
            s.patrolTravelMs,
            s.chaseIntervalMs,
            s.chaseTravelMs
          ),
          timings[level.levelNumber - 1],
        );
      }
    });
    test('empty bag at E reports all missing SKUs and lets Linh leave', () {
      final level = pack.levels[0];
      final s = TwoPhaseSession.start(level, clock: _FakeStopwatch());
      // Shift 1: S=(2,2), (2,3) is decoy milk, E=(2,4). Walk right twice -> picks milk, then E.
      // Instead test empty bag by reaching E via bottom or direct check:
      // Walk right to (2,3) -> milk decoy; return it; then move right to E with empty bag!
      expect(s.move(UiDirection.right), isTrue); // (2,3) picks decoy milk
      expect(s.bagSlots.length, 1);
      expect(s.bagSlots.first.isWrong, isTrue);
      expect(s.selectBagSlot(0), isTrue);
      expect(s.returnWrongItem(), isTrue);
      expect(s.bagSlots, isEmpty);
      expect(s.normalSteps, 1); // Returning costs 0 steps.
      expect(s.move(UiDirection.right), isTrue); // (2,4) = E with empty bag
      expect(s.phase, UiShiftPhase.normal);
      expect(s.won, isNull);
      expect(s.notice?.kind, UiNoticeKind.normalCheckoutIncomplete);
      expect(s.notice?.missingSkus, ['bento', 'water']);
      expect(s.move(UiDirection.left), isTrue);
      expect(s.stars, 0);
    });

    test(
        'full bag leaves floor item in place; return requires origin + selection; repickup suppressed until exit and re-enter',
        () {
      final level = pack.levels[0]; // capacity 2
      final s = TwoPhaseSession.start(level, clock: _FakeStopwatch());
      // Pick decoy milk at (2,3)
      expect(s.move(UiDirection.right), isTrue);
      final milkInstanceId = s.bagSlots.first.instanceId;
      // Walk to bento at (4,2)
      _walk(s, _shortestPath(level, s.player, const UiGridPos(4, 2)));
      expect(s.bagSlots.length, 2); // Full! (milk + bento)

      // Walk to water at (5,8) -> bag is full so water remains on floor!
      _walk(s, _shortestPath(level, s.player, const UiGridPos(5, 8)));
      expect(s.bagSlots.length, 2);
      expect(s.normalFloor.values.any((i) => i.sku == 'water'), isTrue);
      expect(s.notice?.kind, UiNoticeKind.bagFull);

      // Try returning without selecting -> rejected, state consistent
      expect(s.returnWrongItem(), isFalse);
      expect(s.notice?.kind, UiNoticeKind.returnSelectWrongItem);

      // Select wrong item (index 0) and try returning away from (2,3) -> rejected
      expect(s.selectBagSlot(0), isTrue);
      expect(s.returnWrongItem(), isFalse);
      expect(s.notice?.kind, UiNoticeKind.returnNotAtOrigin);

      // Select correct item (bento at index 1) and try returning -> rejected
      expect(s.selectBagSlot(1), isTrue);
      expect(s.returnWrongItem(), isFalse);

      // Walk back to (2,3), select milk, return it -> restores exact same instanceId, 0 steps
      _walk(
          s,
          _shortestPath(level, s.player, const UiGridPos(2, 3),
              avoid: {level.exitPos}));
      final stepsBeforeReturn = s.normalSteps;
      expect(s.selectBagSlot(0), isTrue);
      expect(s.returnWrongItem(), isTrue);
      expect(s.normalSteps, stepsBeforeReturn);
      expect(s.bagSlots.length, 1);
      expect(s.normalFloor.containsKey(milkInstanceId), isTrue);

      // Duplicate return command does nothing
      expect(s.returnWrongItem(), isFalse);

      // Exit (2,3) and re-enter (2,3) -> repickup works again!
      expect(s.move(UiDirection.left), isTrue); // (2,2)
      expect(s.move(UiDirection.right), isTrue); // (2,3)
      expect(s.bagSlots.length, 2);
      expect(s.bagSlots.last.instanceId, milkInstanceId);
    });

    test('mixed/wrong bag reports missing and wrong items without ending play',
        () {
      final level = pack.levels[0];
      final s = TwoPhaseSession.start(level, clock: _FakeStopwatch());
      // Pick decoy milk at (2,3), then enter E at (2,4)
      expect(s.move(UiDirection.right), isTrue);
      expect(s.move(UiDirection.right), isTrue);
      expect(s.phase, UiShiftPhase.normal);
      expect(s.notice?.wrongSkus, ['milk']);
      expect(s.notice?.missingSkus, ['bento', 'water']);
    });
  });

  group('Glitch transition, Haunted phase, Ghost AI, and Liberation', () {
    TwoPhaseSession enterHauntedShift1(_FakeStopwatch clock,
        {String runId = 'seed_1'}) {
      final level = pack.levels[0];
      final s = TwoPhaseSession.start(level, clock: clock, runId: runId);
      final decoys = level.normalDecoys.map((d) => d.pos).toSet();
      var cur = level.startPos;
      for (final item in level.normalOrder) {
        _walk(
            s,
            _shortestPath(level, cur, item.pos,
                avoid: {...decoys, level.exitPos}));
        cur = item.pos;
      }
      _walk(s, _shortestPath(level, cur, level.exitPos, avoid: decoys));
      expect(s.phase, UiShiftPhase.glitchPending);
      final runIdBefore = s.runId;
      final normalStepsBefore = s.normalSteps;

      // Moves ignored during glitchPending
      expect(s.move(UiDirection.left), isFalse);
      expect(s.snapshot.ghosts, isEmpty);

      // Complete glitch once; calling twice is idempotent
      expect(s.completeGlitchTransition(), isTrue);
      expect(s.completeGlitchTransition(), isFalse);
      expect(s.phase, UiShiftPhase.haunted);
      expect(s.runId, runIdBefore);
      expect(s.normalSteps, normalStepsBefore);
      expect(s.player, level.exitPos);
      expect(s.hauntedCheckoutArmed, isFalse);
      expect(s.snapshot.ghosts.length, 1);
      expect(s.snapshot.ghosts.first.pos, level.ghostSpawnPos);
      return s;
    }

    test('glitch cold restore opens paused with haunted spawned exactly once',
        () {
      final level = pack.levels[0];
      final s = TwoPhaseSession.start(level,
          clock: _FakeStopwatch(), runId: 'glitch_restore');
      final decoys = level.normalDecoys.map((d) => d.pos).toSet();
      var cur = level.startPos;
      for (final item in level.normalOrder) {
        _walk(
            s,
            _shortestPath(level, cur, item.pos,
                avoid: {...decoys, level.exitPos}));
        cur = item.pos;
      }
      _walk(s, _shortestPath(level, cur, level.exitPos, avoid: decoys));
      expect(s.phase, UiShiftPhase.glitchPending);

      final restored =
          TwoPhaseSession.restore(level, s.toJson(), clock: _FakeStopwatch());
      expect(restored.isPaused, isTrue);
      expect(restored.phase, UiShiftPhase.haunted);
      expect(restored.hauntedSpawned, isTrue);
      expect(restored.runId, 'glitch_restore');
      expect(restored.snapshot.ghosts.length, 1);
    });

    test('early haunted E shows missing SKUs and remains playable', () {
      final clock = _FakeStopwatch();
      final s = enterHauntedShift1(clock);
      // Leave E to (2,3) -> arms checkout, then return to E without cargo
      expect(s.move(UiDirection.left), isTrue);
      expect(s.hauntedCheckoutArmed, isTrue);
      expect(s.move(UiDirection.right), isTrue);
      expect(s.phase, UiShiftPhase.haunted);
      expect(s.won, isNull);
      expect(s.snapshot.earlyExitMissingSkus, ['bento', 'water']);
    });

    test('seeded patrol is deterministic at the same elapsed time', () {
      final clockA = _FakeStopwatch();
      final clockB = _FakeStopwatch();
      final a = enterHauntedShift1(clockA, runId: 'det_seed_42');
      final b = enterHauntedShift1(clockB, runId: 'det_seed_42');
      clockA.advance(2500);
      clockB.advance(2500);
      a.advancePatrol();
      b.advancePatrol();
      expect(a.snapshot.ghosts.first.pos, b.snapshot.ghosts.first.pos);
      expect(a.snapshot.ghosts.first.facing, b.snapshot.ghosts.first.facing);
    });

    test(
        'contact without wish commits ghostCaught; contact with wish liberates atomically and never respawns',
        () {
      final clock = _FakeStopwatch();
      final s = enterHauntedShift1(clock, runId: 'lib_test');
      final level = pack.levels[0];

      // Without wish: walk into ghost at (6,5)
      _walk(s, _shortestPath(level, s.player, level.ghostSpawnPos));
      expect(s.phase, UiShiftPhase.lostGhostCaught);
      expect(s.won, isFalse);
      expect(s.lossKind, UiLossKind.ghostCaught);
      expect(s.stars, 0);

      // With wish: pick Q=(4,8) first, then meet ghost at G=(6,5)
      final s2 = enterHauntedShift1(_FakeStopwatch(), runId: 'lib_test_2');
      _walk(
          s2,
          _shortestPath(level, s2.player, level.wishPos,
              avoid: {level.ghostSpawnPos}));
      expect(s2.wishStatus, UiWishStatus.carried);
      _walk(s2, _shortestPath(level, s2.player, level.ghostSpawnPos));
      expect(s2.phase, UiShiftPhase.liberationPresentation);
      expect(s2.ghostLiberated, isTrue);
      expect(s2.wishStatus, UiWishStatus.liberated);
      expect(s2.snapshot.ghosts, isEmpty);
      expect(s2.snapshot.visionCells, isEmpty);

      // Skip/complete liberation resumes haunted play with ghost permanently gone
      expect(s2.completeLiberation(), isTrue);
      expect(s2.phase, UiShiftPhase.haunted);
      expect(s2.snapshot.ghosts, isEmpty);
    });

    test(
        'star boundaries (1★, 2★ at par+1, 3★ at par) and no deadline loss in rules 3.0',
        () {
      final level = pack.levels[0]; // par 52
      final clock = _FakeStopwatch();
      final s1Star = enterHauntedShift1(clock, runId: 'star_1');
      // Avoid ghost at G=(6,5), collect bento & water, deliver at E -> 1 star
      var cur = s1Star.player;
      for (final item in level.hauntedOrder) {
        _walk(s1Star,
            _shortestPath(level, cur, item.pos, avoid: {level.ghostSpawnPos}));
        cur = item.pos;
      }
      // Advance clock way past deadline (e.g. 500s) -> must NOT lose on deadline!
      clock.advance(500000);
      _walk(
          s1Star,
          _shortestPath(level, cur, level.exitPos,
              avoid: {level.ghostSpawnPos}));
      expect(s1Star.won, isTrue);
      expect(s1Star.ghostLiberated, isFalse);
      expect(s1Star.stars, 1);

      // Liberate + finish <= 52 -> 3 stars
      final s3Star = enterHauntedShift1(_FakeStopwatch(), runId: 'star_3');
      cur = s3Star.player;
      _walk(
          s3Star,
          _shortestPath(level, cur, level.wishPos,
              avoid: {level.ghostSpawnPos}));
      cur = level.wishPos;
      _walk(s3Star, _shortestPath(level, cur, level.ghostSpawnPos));
      expect(s3Star.completeLiberation(), isTrue);
      cur = level.ghostSpawnPos;
      for (final item in level.hauntedOrder) {
        if (!s3Star.hauntedCollected.contains(item.instanceId)) {
          _walk(s3Star, _shortestPath(level, cur, item.pos));
          cur = item.pos;
        }
      }
      _walk(s3Star, _shortestPath(level, cur, level.exitPos));
      expect(s3Star.won, isTrue);
      expect(s3Star.ghostLiberated, isTrue);
      expect(s3Star.totalSteps <= level.parSteps, isTrue);
      expect(s3Star.stars, 3);

      // Liberate + finish > 52 (par + 1) -> 2 stars
      final s2Star = enterHauntedShift1(_FakeStopwatch(), runId: 'star_2');
      cur = s2Star.player;
      _walk(
          s2Star,
          _shortestPath(level, cur, level.wishPos,
              avoid: {level.ghostSpawnPos}));
      cur = level.wishPos;
      _walk(s2Star, _shortestPath(level, cur, level.ghostSpawnPos));
      expect(s2Star.completeLiberation(), isTrue);
      cur = level.ghostSpawnPos;
      for (final item in level.hauntedOrder) {
        if (!s2Star.hauntedCollected.contains(item.instanceId)) {
          _walk(s2Star, _shortestPath(level, cur, item.pos));
          cur = item.pos;
        }
      }
      // Burn extra steps so totalSteps > 52
      while (s2Star.totalSteps <= level.parSteps) {
        if (s2Star.move(UiDirection.left)) {
          s2Star.move(UiDirection.right);
        } else {
          s2Star.move(UiDirection.down);
          s2Star.move(UiDirection.up);
        }
      }
      _walk(s2Star, _shortestPath(level, s2Star.player, level.exitPos));
      expect(s2Star.won, isTrue);
      expect(s2Star.ghostLiberated, isTrue);
      expect(s2Star.totalSteps > level.parSteps, isTrue);
      expect(s2Star.stars, 2);
    });
  });
}
