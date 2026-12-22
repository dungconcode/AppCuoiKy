import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/game/two_phase_config.dart';
import 'package:midnight_checkout/game/two_phase_engine.dart';
import 'package:midnight_checkout/ui/models/ui_models.dart';

class _FakeClock implements Stopwatch {
  int _ms = 0;
  bool _running = false;

  void advance(int ms) {
    if (_running) _ms += ms;
  }

  @override
  int get elapsedMilliseconds => _ms;
  @override
  Duration get elapsed => Duration(milliseconds: _ms);
  @override
  int get elapsedMicroseconds => _ms * 1000;
  @override
  int get elapsedTicks => _ms;
  @override
  int get frequency => 1000;
  @override
  bool get isRunning => _running;
  @override
  void reset() => _ms = 0;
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

List<UiDirection> _bfsPath(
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
      reason:
          'Level ${config.levelNumber}: no path $from -> $to (avoid $avoid)');
  final out = <UiDirection>[];
  var cur = to;
  while (cur != from) {
    final (p, d) = prev[cur]!;
    out.add(d);
    cur = p;
  }
  return out.reversed.toList();
}

void _walk(TwoPhaseSession s, List<UiDirection> dirs) {
  for (final d in dirs) {
    expect(s.move(d), isTrue);
  }
}

List<UiDirection> _optimalVisit(
  TwoPhaseLevelConfig config,
  UiGridPos start,
  List<UiGridPos> targets,
  UiGridPos end, {
  Set<UiGridPos> avoid = const {},
}) {
  // Exact Held-Karp / permutation search (targets.length <= 7) for shortest valid route.
  final pts = [start, ...targets, end];
  final m = pts.length;
  final dist = List.generate(m, (_) => List.filled(m, 9999));
  final paths =
      List.generate(m, (_) => List<List<UiDirection>?>.filled(m, null));
  for (var i = 0; i < m; i++) {
    for (var j = 0; j < m; j++) {
      if (i == j) {
        dist[i][j] = 0;
        paths[i][j] = const [];
      } else {
        final p = _bfsPath(config, pts[i], pts[j], avoid: avoid);
        dist[i][j] = p.length;
        paths[i][j] = p;
      }
    }
  }
  final k = targets.length;
  final full = (1 << k) - 1;
  final dp = List.generate(1 << k, (_) => List.filled(k, 999999));
  final parent = List.generate(1 << k, (_) => List.filled(k, -1));
  for (var i = 0; i < k; i++) {
    dp[1 << i][i] = dist[0][i + 1];
  }
  for (var mask = 1; mask <= full; mask++) {
    for (var last = 0; last < k; last++) {
      if ((mask & (1 << last)) == 0) continue;
      final curCost = dp[mask][last];
      if (curCost >= 999999) continue;
      for (var nxt = 0; nxt < k; nxt++) {
        if ((mask & (1 << nxt)) != 0) continue;
        final nMask = mask | (1 << nxt);
        final cost = curCost + dist[last + 1][nxt + 1];
        if (cost < dp[nMask][nxt]) {
          dp[nMask][nxt] = cost;
          parent[nMask][nxt] = last;
        }
      }
    }
  }
  var bestLast = 0;
  var bestTotal = 999999;
  for (var i = 0; i < k; i++) {
    final total = dp[full][i] + dist[i + 1][m - 1];
    if (total < bestTotal) {
      bestTotal = total;
      bestLast = i;
    }
  }
  final order = <int>[];
  var mask = full;
  var cur = bestLast;
  while (cur != -1) {
    order.add(cur);
    final p = parent[mask][cur];
    mask ^= (1 << cur);
    cur = p;
  }
  final seq = [0, ...order.reversed.map((i) => i + 1), m - 1];
  final route = <UiDirection>[];
  for (var i = 0; i < seq.length - 1; i++) {
    route.addAll(paths[seq[i]][seq[i + 1]]!);
  }
  return route;
}

TwoPhaseSession _completeNormalToHaunted(
  TwoPhaseLevelConfig level,
  _FakeClock clock,
  String runId,
) {
  final s = TwoPhaseSession.start(level, clock: clock, runId: runId);
  // Verify Normal-phase skills are rejected
  expect(s.toggleLight(), isFalse);
  expect(s.sprint(), isFalse);

  final decoys = level.normalDecoys.map((d) => d.pos).toSet();
  final normalRoute = _optimalVisit(
    level,
    level.startPos,
    [for (final item in level.normalOrder) item.pos],
    level.exitPos,
    avoid: {...decoys, level.exitPos},
  );
  _walk(s, normalRoute);
  expect(s.phase, UiShiftPhase.glitchPending);
  expect(s.completeGlitchTransition(), isTrue);
  expect(s.phase, UiShiftPhase.haunted);
  return s;
}

void main() {
  final pack = _loadPack();

  group('Full E2E QA across all 6 Shifts (1–6)', () {
    for (final level in pack.levels) {
      test(
          'Shift ${level.levelNumber}: early checkout, Ghost loss, 1★, 3★, 2★, skills & cold restore',
          () {
        // 1. Early checkout (missing/wrong items at E)
        {
          final s = TwoPhaseSession.start(level,
              clock: _FakeClock(), runId: 'qa_early_${level.levelNumber}');
          _walk(s, _bfsPath(level, s.player, level.exitPos));
          expect(s.phase, UiShiftPhase.normal);
          expect(s.won, isNull);
          expect(s.notice?.kind, UiNoticeKind.normalCheckoutIncomplete);
          expect(s.stars, 0);
        }

        // 2. Ghost Caught without Wish
        {
          final clock = _FakeClock();
          final s = _completeNormalToHaunted(
              level, clock, 'qa_caught_${level.levelNumber}');
          _walk(
              s,
              _bfsPath(level, s.player, level.ghostSpawnPos,
                  avoid: {level.wishPos}));
          expect(s.phase, UiShiftPhase.lostGhostCaught);
          expect(s.won, isFalse);
          expect(s.lossKind, UiLossKind.ghostCaught);
          expect(s.stars, 0);
        }

        // 3. 1-Star Win (deliver haunted order without liberating ghost)
        {
          final clock = _FakeClock();
          final s = _completeNormalToHaunted(
              level, clock, 'qa_1star_${level.levelNumber}');
          // Test Haunted skills: Flashlight (3->2->1->0), Sprint (ready->armed->secondStep->used), Wait
          expect(s.toggleLight(), isTrue);
          expect(s.charges, 2);
          s.aim(UiDirection.left);
          expect(s.toggleLight(), isTrue); // off
          expect(s.sprint(), isTrue);
          expect(s.sprintState, UiSprintState.armed);
          expect(s.waitTurn(), isFalse); // Wait blocked while sprint armed!

          var cur = s.player;
          for (final item in level.hauntedOrder) {
            _walk(
                s,
                _bfsPath(level, cur, item.pos,
                    avoid: {level.ghostSpawnPos, level.wishPos}));
            cur = item.pos;
          }
          expect(s.sprintState, UiSprintState.used);
          expect(s.waitTurn(), isTrue); // Wait allowed after sprint used!
          _walk(
              s,
              _bfsPath(level, cur, level.exitPos,
                  avoid: {level.ghostSpawnPos, level.wishPos}));
          expect(s.won, isTrue);
          expect(s.ghostLiberated, isFalse);
          expect(s.stars, 1);
        }

        // 4. 3-Star Win (liberate ghost + finish <= par) + mid-liberation cold restore check
        {
          final clock = _FakeClock();
          final s = _completeNormalToHaunted(
              level, clock, 'qa_3star_${level.levelNumber}');
          // Verify the first patrol uses the configured interval.
          expect(s.patrolDue, isFalse);
          clock.advance(s.patrolIntervalMs - 1);
          expect(s.patrolDue, isFalse);
          clock.advance(1);
          expect(s.patrolDue, isTrue);

          var cur = s.player;
          _walk(
              s,
              _bfsPath(level, cur, level.wishPos,
                  avoid: {level.ghostSpawnPos}));
          expect(s.wishStatus, UiWishStatus.carried);
          cur = level.wishPos;
          _walk(s, _bfsPath(level, cur, level.ghostSpawnPos));
          expect(s.phase, UiShiftPhase.liberationPresentation);
          expect(s.ghostLiberated, isTrue);

          // Cold restore during liberationPresentation settles once, paused, ghost gone
          final restored =
              TwoPhaseSession.restore(level, s.toJson(), clock: _FakeClock());
          expect(restored.isPaused, isTrue);
          expect(restored.phase, UiShiftPhase.haunted);
          expect(restored.ghostLiberated, isTrue);
          expect(restored.snapshot.ghosts, isEmpty);

          // Resume live session via Skip/Complete liberation
          expect(s.completeLiberation(), isTrue);
          expect(s.phase, UiShiftPhase.haunted);
          final remaining = [
            for (final item in level.hauntedOrder)
              if (!s.hauntedCollected.contains(item.instanceId)) item.pos,
          ];
          if (remaining.isNotEmpty) {
            _walk(
                s,
                _optimalVisit(
                    level, level.ghostSpawnPos, remaining, level.exitPos));
          } else {
            _walk(s, _bfsPath(level, level.ghostSpawnPos, level.exitPos));
          }
          expect(s.won, isTrue);
          expect(s.ghostLiberated, isTrue);
          expect(s.totalSteps <= level.parSteps, isTrue,
              reason:
                  'Shift ${level.levelNumber}: ${s.totalSteps} > par ${level.parSteps}');
          expect(s.stars, 3);
        }

        // 5. 2-Star Win (liberate ghost + finish > par)
        {
          final clock = _FakeClock();
          final s = _completeNormalToHaunted(
              level, clock, 'qa_2star_${level.levelNumber}');
          var cur = s.player;
          _walk(
              s,
              _bfsPath(level, cur, level.wishPos,
                  avoid: {level.ghostSpawnPos}));
          _walk(s, _bfsPath(level, level.wishPos, level.ghostSpawnPos));
          expect(s.completeLiberation(), isTrue);
          cur = level.ghostSpawnPos;
          for (final item in level.hauntedOrder) {
            if (!s.hauntedCollected.contains(item.instanceId)) {
              _walk(s, _bfsPath(level, cur, item.pos));
              cur = item.pos;
            }
          }
          // Burn steps until strictly above par
          while (s.totalSteps <= level.parSteps) {
            if (s.move(UiDirection.left)) {
              s.move(UiDirection.right);
            } else if (s.move(UiDirection.right)) {
              s.move(UiDirection.left);
            } else if (s.move(UiDirection.up)) {
              s.move(UiDirection.down);
            } else {
              s.move(UiDirection.down);
              s.move(UiDirection.up);
            }
          }
          _walk(s, _bfsPath(level, s.player, level.exitPos));
          expect(s.won, isTrue);
          expect(s.ghostLiberated, isTrue);
          expect(s.totalSteps > level.parSteps, isTrue);
          expect(s.stars, 2);
        }
      });
    }
  });
}
