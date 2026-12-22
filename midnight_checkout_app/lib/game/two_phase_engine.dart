import 'dart:collection';
import 'dart:math';
import 'dart:ui' show Offset;

import '../ui/models/ui_models.dart';
import 'two_phase_config.dart';

class _TwoPhaseGhost {
  _TwoPhaseGhost({
    required this.id,
    required this.type,
    required this.pos,
    required this.facing,
    required this.nextMoveAt,
  });

  final String id;
  final UiGhostType type;
  UiGridPos pos;
  UiDirection facing;
  UiGhostMode mode = UiGhostMode.patrol;
  int steps = 0;
  int nextMoveAt;
  int waypointCount = 0;
  UiGridPos? waypoint;
  GhostMotion? motion;

  Offset positionAt(int ms) => motion != null && ms < motion!.endsMs
      ? motion!.positionAt(pos, ms)
      : Offset(pos.col.toDouble(), pos.row.toDouble());
}

/// Authoritative Two-Phase Shift engine (GDD-Two-Phase-Shift.md v1.0, rules 3.0).
class TwoPhaseSession {
  static const int alertPreparationMs = 240;
  static const _ghostTimings = [
    (
      patrolInterval: 960,
      patrolTravel: 420,
      chaseInterval: 660,
      chaseTravel: 350,
    ),
    (
      patrolInterval: 900,
      patrolTravel: 400,
      chaseInterval: 600,
      chaseTravel: 330,
    ),
    (
      patrolInterval: 840,
      patrolTravel: 380,
      chaseInterval: 540,
      chaseTravel: 300,
    ),
    (
      patrolInterval: 780,
      patrolTravel: 360,
      chaseInterval: 485,
      chaseTravel: 280,
    ),
    (
      patrolInterval: 720,
      patrolTravel: 340,
      chaseInterval: 435,
      chaseTravel: 260,
    ),
    (
      patrolInterval: 660,
      patrolTravel: 320,
      chaseInterval: 385,
      chaseTravel: 240,
    ),
  ];

  int get patrolIntervalMs =>
      _ghostTimings[config.levelNumber - 1].patrolInterval;
  int get patrolTravelMs => _ghostTimings[config.levelNumber - 1].patrolTravel;
  int get chaseIntervalMs =>
      _ghostTimings[config.levelNumber - 1].chaseInterval;
  int get chaseTravelMs => _ghostTimings[config.levelNumber - 1].chaseTravel;
  static const double chaseRadius = 4.0;
  static const double catchDistance = 0.75;
  static const int puddleDurationMs = 2000;

  TwoPhaseSession._(this.config, Stopwatch? clock)
    : _clock = clock ?? Stopwatch();

  final TwoPhaseLevelConfig config;
  final Stopwatch _clock;

  String runId = '';
  int revision = 0;
  int turn = 0;

  UiShiftPhase phase = UiShiftPhase.normal;
  bool? won;
  UiLossKind lossKind = UiLossKind.customerDemon;

  // Separate phase step counters and clocks (ms).
  int normalSteps = 0;
  int hauntedSteps = 0;
  int _normalBaseMs = 0;
  int _hauntedBaseMs = 0;

  UiGridPos player = const UiGridPos(2, 2);
  Offset _playerPos = const Offset(2, 2);
  UiDirection facing = UiDirection.down;

  // Normal phase bag & floor state.
  final List<UiBagSlot> bagSlots = <UiBagSlot>[];
  int? selectedBagIndex;
  final Map<String, TwoPhaseItemSpawn> normalFloor =
      <String, TwoPhaseItemSpawn>{};
  UiGridPos? suppressedReturnPos;

  // Haunted phase state.
  bool hauntedSpawned = false;
  bool hauntedCheckoutArmed = false;
  final Set<String> hauntedCollected = <String>{};
  UiWishStatus wishStatus = UiWishStatus.empty;
  bool ghostLiberated = false;
  bool pendingExactDelivery = false;
  UiGridPos? liberationGhostPos;
  UiDirection? liberationGhostFacing;
  _TwoPhaseGhost? _ghost;

  // Flashlight, sprint, puddles (haunted).
  bool light = false;
  UiDirection beamFacing = UiDirection.down;
  int charges = 3;
  UiSprintState sprintState = UiSprintState.ready;
  int slowUntil = 0;
  final Map<UiGridPos, int> wetUntil = <UiGridPos, int>{};

  // Last discrepancy / notice metadata.
  List<String> lastMissingSkus = const <String>[];
  List<String> lastWrongSkus = const <String>[];
  UiNoticeMessage? _notice;
  int _noticeExpiresAt = 0;

  UiNoticeMessage? get notice =>
      totalElapsedMs < _noticeExpiresAt ? _notice : null;

  void _showNotice(UiNoticeMessage message) {
    _notice = message;
    _noticeExpiresAt = totalElapsedMs + 3000;
  }

  int get totalSteps => normalSteps + hauntedSteps;

  int get normalElapsedMs =>
      _normalBaseMs +
      (phase == UiShiftPhase.normal && _clock.isRunning
          ? _clock.elapsedMilliseconds
          : 0);

  int get hauntedElapsedMs =>
      _hauntedBaseMs +
      (phase == UiShiftPhase.haunted && _clock.isRunning
          ? _clock.elapsedMilliseconds
          : 0);

  int get totalElapsedMs => normalElapsedMs + hauntedElapsedMs;

  bool get isPaused => !_clock.isRunning;

  bool get patrolDue =>
      phase == UiShiftPhase.haunted &&
      !isPaused &&
      won == null &&
      _ghost != null &&
      !ghostLiberated &&
      hauntedElapsedMs >= _ghost!.nextMoveAt;

  bool get contactDue =>
      phase == UiShiftPhase.haunted &&
      !isPaused &&
      won == null &&
      _ghost != null &&
      !ghostLiberated &&
      _isContact(_playerPos, _ghost!.positionAt(hauntedElapsedMs));

  bool get awarenessDue =>
      phase == UiShiftPhase.haunted &&
      !isPaused &&
      won == null &&
      _ghost != null &&
      !ghostLiberated &&
      _ghost!.mode == UiGhostMode.patrol &&
      _ghostSeesPlayer(_ghost!);

  int get stars {
    if (won != true) return 0;
    if (!ghostLiberated) return 1;
    return totalSteps <= config.parSteps ? 3 : 2;
  }

  factory TwoPhaseSession.start(
    TwoPhaseLevelConfig config, {
    Stopwatch? clock,
    String? runId,
  }) {
    final s = TwoPhaseSession._(config, clock);
    s.runId =
        runId ??
        'tp_${config.levelNumber}_${DateTime.now().microsecondsSinceEpoch}';
    s.player = config.startPos;
    s._playerPos = Offset(
      config.startPos.col.toDouble(),
      config.startPos.row.toDouble(),
    );
    s.facing = UiDirection.down;
    s.beamFacing = UiDirection.down;
    s.phase = UiShiftPhase.normal;
    for (final spawn in config.allNormalSpawns) {
      s.normalFloor[spawn.instanceId] = spawn;
    }
    s._clock.start();
    return s;
  }

  void _commitClock() {
    final delta = _clock.elapsedMilliseconds;
    if (phase == UiShiftPhase.normal) {
      _normalBaseMs += delta;
    } else if (phase == UiShiftPhase.haunted) {
      _hauntedBaseMs += delta;
    }
    _clock.reset();
  }

  void pause() {
    if (_clock.isRunning) {
      _clock.stop();
      _commitClock();
    }
  }

  void resume() {
    if (won != null) return;
    if (phase == UiShiftPhase.normal || phase == UiShiftPhase.haunted) {
      if (!_clock.isRunning) _clock.start();
    }
  }

  static UiGridPos _step(UiGridPos p, UiDirection d) => switch (d) {
    UiDirection.up => UiGridPos(p.row - 1, p.col),
    UiDirection.down => UiGridPos(p.row + 1, p.col),
    UiDirection.left => UiGridPos(p.row, p.col - 1),
    UiDirection.right => UiGridPos(p.row, p.col + 1),
  };

  static UiDirection _facingOf(UiGridPos a, UiGridPos b) => b.col > a.col
      ? UiDirection.right
      : b.row > a.row
      ? UiDirection.down
      : b.col < a.col
      ? UiDirection.left
      : UiDirection.up;

  static int _dist(UiGridPos a, UiGridPos b) =>
      (a.row - b.row).abs() + (a.col - b.col).abs();

  static const _dirs = [
    UiDirection.right,
    UiDirection.down,
    UiDirection.left,
    UiDirection.up,
  ];

  bool _open(UiGridPos p) => config.isWalkable(p);

  List<UiGridPos> _walkableCells() => [
    for (var r = 1; r <= config.grid.length; r++)
      for (var c = 1; c <= config.grid[r - 1].length; c++)
        if (_open(UiGridPos(r, c))) UiGridPos(r, c),
  ];

  Set<UiGridPos> _ray(UiGridPos origin, UiDirection d, {int length = 3}) {
    final out = <UiGridPos>{};
    var p = origin;
    for (var i = 0; i < length; i++) {
      p = _step(p, d);
      if (!_open(p)) break;
      out.add(p);
    }
    return out;
  }

  bool _hasWallBetween(Offset a, Offset b) {
    for (final t in const [0.25, 0.5, 0.75]) {
      final col = (a.dx + (b.dx - a.dx) * t).round();
      final row = (a.dy + (b.dy - a.dy) * t).round();
      if (!_open(UiGridPos(row, col))) return true;
    }
    return false;
  }

  bool _isContact(Offset a, Offset b) =>
      (a - b).distance <= catchDistance && !_hasWallBetween(a, b);

  int _seed(int salt) {
    var hash = 2166136261 ^ salt;
    for (final unit in runId.codeUnits) {
      hash = ((hash ^ unit) * 16777619) & 0x7fffffff;
    }
    return hash;
  }

  UiGridPos _pickWaypoint(_TwoPhaseGhost g) {
    final cells = _walkableCells()..removeWhere((c) => c == g.pos);
    if (cells.isEmpty) return g.pos;
    final rng = Random(_seed((g.waypointCount + 1) * 7919));
    return cells[rng.nextInt(cells.length)];
  }

  UiGridPos? _nextStepTowards(UiGridPos start, UiGridPos target) {
    if (start == target) return null;
    final queue = Queue<UiGridPos>()..add(target);
    final dist = <UiGridPos, int>{target: 0};
    while (queue.isNotEmpty) {
      final cur = queue.removeFirst();
      final d = dist[cur]!;
      for (final dir in _dirs) {
        final next = _step(cur, dir);
        if (_open(next) && !dist.containsKey(next)) {
          dist[next] = d + 1;
          queue.add(next);
        }
      }
    }
    final best = [for (final dir in _dirs) _step(start, dir)]
        .where((p) => dist.containsKey(p))
        .toList();
    if (best.isEmpty) return null;
    best.sort((a, b) => dist[a]!.compareTo(dist[b]!));
    return best.first;
  }

  bool _ghostSeesPlayer(_TwoPhaseGhost g) =>
      _ray(g.pos, g.facing, length: 3).contains(player);

  void _clearExpiredPuddles(int now) {
    wetUntil.removeWhere((_, until) => until <= now);
  }

  bool _ghostRevealed(_TwoPhaseGhost g) =>
      phase == UiShiftPhase.haunted &&
      light &&
      _ray(player, beamFacing).contains(g.pos);

  bool _ghostVisible(_TwoPhaseGhost g) =>
      g.type != UiGhostType.invisible ||
      _ghostRevealed(g) ||
      (g.steps % 2 == 0);

  // =========================================================================
  // Normal Phase Actions
  // =========================================================================

  bool selectBagSlot(int? index) {
    if (phase != UiShiftPhase.normal) return false;
    if (index == null) {
      selectedBagIndex = null;
      revision++;
      return true;
    }
    if (index < 0 || index >= bagSlots.length) return false;
    selectedBagIndex = index;
    final slot = bagSlots[index];
    if (slot.isWrong) {
      _showNotice(
        UiNoticeMessage(
          kind: UiNoticeKind.returnAtOrigin,
          sku: slot.sku,
          pos: slot.originPos,
        ),
      );
    }
    revision++;
    return true;
  }

  bool returnWrongItem() {
    if (phase != UiShiftPhase.normal) return false;
    final idx = selectedBagIndex;
    if (idx == null || idx < 0 || idx >= bagSlots.length) {
      _showNotice(
        const UiNoticeMessage(kind: UiNoticeKind.returnSelectWrongItem),
      );
      return false;
    }
    final slot = bagSlots[idx];
    if (!slot.isWrong) {
      _showNotice(
        const UiNoticeMessage(kind: UiNoticeKind.returnSelectWrongItem),
      );
      return false;
    }
    if (player != slot.originPos) {
      _showNotice(const UiNoticeMessage(kind: UiNoticeKind.returnNotAtOrigin));
      return false;
    }
    // Restore original floor instance with same ID; suppress repickup until exit + re-enter.
    bagSlots.removeAt(idx);
    selectedBagIndex = null;
    normalFloor[slot.instanceId] = TwoPhaseItemSpawn(
      instanceId: slot.instanceId,
      sku: slot.sku,
      pos: slot.originPos,
      isDecoy: true,
    );
    suppressedReturnPos = player;
    _showNotice(
      UiNoticeMessage(kind: UiNoticeKind.itemReturned, sku: slot.sku),
    );
    revision++;
    return true;
  }

  // =========================================================================
  // Phase Transitions (Idempotent)
  // =========================================================================

  /// Completes the glitch boundary and spawns the haunted phase exactly once.
  bool completeGlitchTransition({bool keepPaused = false}) {
    if (phase != UiShiftPhase.glitchPending) return false;
    if (hauntedSpawned) {
      phase = UiShiftPhase.haunted;
      if (!keepPaused) resume();
      return true;
    }
    hauntedSpawned = true;
    phase = UiShiftPhase.haunted;
    _hauntedBaseMs = 0;
    hauntedSteps = 0;
    hauntedCheckoutArmed = false;
    hauntedCollected.clear();
    wishStatus = UiWishStatus.empty;
    ghostLiberated = false;
    pendingExactDelivery = false;
    wetUntil.clear();
    slowUntil = 0;
    _ghost = _TwoPhaseGhost(
      id: config.ghostId,
      type: config.ghostType,
      pos: config.ghostSpawnPos,
      facing: UiDirection.down,
      nextMoveAt: patrolIntervalMs,
    );
    _showNotice(const UiNoticeMessage(kind: UiNoticeKind.hauntedCheckoutRearm));
    revision++;
    if (!keepPaused) {
      _clock.reset();
      _clock.start();
    }
    return true;
  }

  /// Completes or skips the liberation handover presentation.
  bool completeLiberation({bool keepPaused = false}) {
    if (phase != UiShiftPhase.liberationPresentation) return false;
    liberationGhostPos = null;
    liberationGhostFacing = null;
    if (pendingExactDelivery) {
      pendingExactDelivery = false;
      phase = UiShiftPhase.won;
      won = true;
      pause();
      revision++;
      return true;
    }
    phase = UiShiftPhase.haunted;
    revision++;
    if (!keepPaused) {
      _clock.reset();
      _clock.start();
    }
    return true;
  }

  // =========================================================================
  // Movement, Contact & Turn Resolution
  // =========================================================================

  void updatePlayerPosition(Offset position) {
    if (phase != UiShiftPhase.haunted || isPaused) return;
    _playerPos = position;
    _checkContinuousContact(hauntedElapsedMs);
  }

  bool move(UiDirection dir) {
    if (won != null || isPaused) return false;
    if (phase != UiShiftPhase.normal && phase != UiShiftPhase.haunted) {
      return false;
    }
    if (phase == UiShiftPhase.haunted && slowUntil > hauntedElapsedMs) {
      return false;
    }
    final next = _step(player, dir);
    if (!_open(next)) {
      _showNotice(const UiNoticeMessage(kind: UiNoticeKind.wallBump));
      revision++;
      return false;
    }

    if (phase == UiShiftPhase.normal) {
      return _moveNormal(dir, next);
    } else {
      return _moveHaunted(dir, next);
    }
  }

  bool _moveNormal(UiDirection dir, UiGridPos next) {
    if (suppressedReturnPos != null && next != suppressedReturnPos) {
      suppressedReturnPos = null;
    }
    player = next;
    _playerPos = Offset(next.col.toDouble(), next.row.toDouble());
    facing = dir;
    normalSteps++;
    turn++;
    revision++;

    // Floor pickup at center (unless suppressed after returning on this cell).
    if (suppressedReturnPos != next) {
      TwoPhaseItemSpawn? found;
      for (final item in normalFloor.values) {
        if (item.pos == next) {
          found = item;
          break;
        }
      }
      if (found != null) {
        if (bagSlots.length < config.bagCapacity) {
          normalFloor.remove(found.instanceId);
          bagSlots.add(
            UiBagSlot(
              instanceId: found.instanceId,
              sku: found.sku,
              isWrong: found.isDecoy,
              originPos: found.pos,
            ),
          );
          if (found.isDecoy) {
            _showNotice(
              UiNoticeMessage(kind: UiNoticeKind.wrongPickup, sku: found.sku),
            );
          }
        } else {
          _showNotice(UiNoticeMessage(kind: UiNoticeKind.bagFull));
        }
      }
    }

    // Immediate submission upon arriving at E.
    if (next == config.exitPos) {
      _submitNormalCheckout();
    }
    return true;
  }

  void _submitNormalCheckout() {
    final expectedCounts = <String, int>{};
    for (final item in config.normalOrder) {
      expectedCounts[item.sku] = (expectedCounts[item.sku] ?? 0) + 1;
    }
    final actualCounts = <String, int>{};
    for (final slot in bagSlots) {
      actualCounts[slot.sku] = (actualCounts[slot.sku] ?? 0) + 1;
    }

    final missing = <String>[];
    for (final item in config.normalOrder) {
      final remaining =
          (expectedCounts[item.sku] ?? 0) - (actualCounts[item.sku] ?? 0);
      if (remaining > 0 && !missing.contains(item.sku)) {
        for (var i = 0; i < remaining; i++) {
          missing.add(item.sku);
        }
      }
    }

    final wrong = <String>[];
    for (final slot in bagSlots) {
      final expected = expectedCounts[slot.sku] ?? 0;
      if (expected <= 0) {
        wrong.add(slot.sku);
      } else {
        expectedCounts[slot.sku] = expected - 1;
      }
    }

    if (missing.isEmpty && wrong.isEmpty) {
      // Exact checkout! Commit glitchPending atomically.
      pause();
      bagSlots.clear();
      selectedBagIndex = null;
      normalFloor.clear();
      suppressedReturnPos = null;
      lastMissingSkus = const <String>[];
      lastWrongSkus = const <String>[];
      phase = UiShiftPhase.glitchPending;
      _showNotice(
        const UiNoticeMessage(kind: UiNoticeKind.livingOrderAccepted),
      );
      revision++;
    } else {
      _showNotice(
        UiNoticeMessage(
          kind: UiNoticeKind.normalCheckoutIncomplete,
          missingSkus: missing,
          wrongSkus: wrong,
        ),
      );
    }
  }

  bool _moveHaunted(UiDirection dir, UiGridPos next) {
    final now = hauntedElapsedMs;
    _clearExpiredPuddles(now);
    final prev = player;
    if (prev == config.exitPos && next != config.exitPos) {
      hauntedCheckoutArmed = true;
    }

    player = next;
    _playerPos = Offset(next.col.toDouble(), next.row.toDouble());
    facing = dir;
    hauntedSteps++;
    turn++;
    revision++;

    // Puddle slow check.
    if ((wetUntil[next] ?? 0) > now) {
      final slowMs =
          sprintState == UiSprintState.armed ||
              sprintState == UiSprintState.secondStep
          ? 160
          : 240;
      slowUntil = now + slowMs;
    }

    // Sprint state progression.
    if (sprintState == UiSprintState.armed) {
      sprintState = UiSprintState.secondStep;
    } else if (sprintState == UiSprintState.secondStep) {
      sprintState = UiSprintState.used;
    }

    // 1. Pickup first at committed cell center.
    for (final item in config.hauntedOrder) {
      if (item.pos == next && !hauntedCollected.contains(item.instanceId)) {
        hauntedCollected.add(item.instanceId);
      }
    }
    if (wishStatus == UiWishStatus.empty && next == config.wishPos) {
      wishStatus = UiWishStatus.carried;
      _showNotice(
        UiNoticeMessage(kind: UiNoticeKind.wishFound, ghostId: config.ghostId),
      );
    }

    // 2. Simultaneous contact second.
    if (_checkContinuousContact(now)) {
      return true;
    }

    // 3. Haunted checkout third.
    if (next == config.exitPos) {
      _evaluateHauntedCheckout();
    }
    return true;
  }

  void _evaluateHauntedCheckout() {
    if (!hauntedCheckoutArmed) {
      _showNotice(
        const UiNoticeMessage(kind: UiNoticeKind.hauntedCheckoutRearm),
      );
      return;
    }
    final missing = _missingHauntedSkus();
    if (missing.isEmpty) {
      pause();
      phase = UiShiftPhase.won;
      won = true;
      revision++;
    } else {
      _showNotice(
        UiNoticeMessage(
          kind: UiNoticeKind.hauntedCheckoutMissing,
          missingSkus: missing,
        ),
      );
    }
  }

  List<String> _missingHauntedSkus() => [
    for (final item in config.hauntedOrder)
      if (!hauntedCollected.contains(item.instanceId)) item.sku,
  ];

  bool _checkContinuousContact(int now) {
    final g = _ghost;
    if (g == null || ghostLiberated || phase != UiShiftPhase.haunted) {
      return false;
    }
    if (!_isContact(_playerPos, g.positionAt(now))) return false;

    if (wishStatus == UiWishStatus.carried) {
      // Atomic liberation transaction.
      pause();
      wishStatus = UiWishStatus.liberated;
      ghostLiberated = true;
      liberationGhostPos = g.pos;
      liberationGhostFacing = g.facing;
      _ghost = null;
      // If standing at armed E with all cargo, queue final delivery after handover.
      if (player == config.exitPos &&
          hauntedCheckoutArmed &&
          _missingHauntedSkus().isEmpty) {
        pendingExactDelivery = true;
      }
      phase = UiShiftPhase.liberationPresentation;
      revision++;
      return true;
    } else {
      // Caught without wish (beats simultaneous checkout).
      pause();
      phase = UiShiftPhase.lostGhostCaught;
      won = false;
      lossKind = UiLossKind.ghostCaught;
      revision++;
      return true;
    }
  }

  // =========================================================================
  // Haunted Auxiliary Controls (Wait, Flashlight, Sprint)
  // =========================================================================

  bool waitTurn() {
    if (won != null) return false;
    if (phase != UiShiftPhase.normal && phase != UiShiftPhase.haunted) {
      return false;
    }
    if (sprintState == UiSprintState.armed ||
        sprintState == UiSprintState.secondStep) {
      return false;
    }
    turn++;
    revision++;
    return true;
  }

  void aim(UiDirection dir) {
    if (phase != UiShiftPhase.haunted) return;
    beamFacing = dir;
    revision++;
  }

  bool toggleLight() {
    if (phase != UiShiftPhase.haunted) return false;
    if (light) {
      light = false;
      revision++;
      return true;
    }
    if (charges <= 0) return false;
    light = true;
    charges--;
    beamFacing = facing;
    revision++;
    return true;
  }

  bool sprint() {
    if (phase != UiShiftPhase.haunted) return false;
    if (sprintState != UiSprintState.ready) return false;
    sprintState = UiSprintState.armed;
    revision++;
    return true;
  }

  // =========================================================================
  // Ghost AI Tick (Haunted Phase Only)
  // =========================================================================

  bool advancePatrol() {
    if (phase != UiShiftPhase.haunted || isPaused || won != null) return false;
    final g = _ghost;
    if (g == null || ghostLiberated) return false;

    final now = hauntedElapsedMs;
    _clearExpiredPuddles(now);
    var changed = false;

    if (_checkContinuousContact(now)) return true;

    while (now >= g.nextMoveAt &&
        phase == UiShiftPhase.haunted &&
        _ghost != null) {
      final tickTime = g.nextMoveAt;
      final sees = _ghostSeesPlayer(g);
      final distToPlayer = _dist(g.pos, player);

      if (g.mode == UiGhostMode.patrol) {
        if (sees) {
          g.mode = UiGhostMode.alert;
          g.facing = _facingOf(g.pos, player);
          g.nextMoveAt = tickTime + alertPreparationMs;
          _showNotice(const UiNoticeMessage(kind: UiNoticeKind.ghostAlert));
          changed = true;
          continue;
        }
        if (g.waypoint == null || g.waypoint == g.pos) {
          g.waypointCount++;
          g.waypoint = _pickWaypoint(g);
        }
        final next = _nextStepTowards(g.pos, g.waypoint!);
        if (next != null) {
          _moveGhost(g, next, tickTime, patrolTravelMs);
          g.nextMoveAt = tickTime + patrolIntervalMs;
        } else {
          g.waypoint = null;
          g.nextMoveAt = tickTime + patrolIntervalMs;
        }
        changed = true;
      } else if (g.mode == UiGhostMode.alert) {
        g.mode = UiGhostMode.chase;
        final next = _nextStepTowards(g.pos, player);
        if (next != null) {
          _moveGhost(g, next, tickTime, chaseTravelMs);
        }
        g.nextMoveAt = tickTime + chaseIntervalMs;
        changed = true;
      } else {
        // Chase mode: track within 4 cells around shelves, else resume patrol.
        if (distToPlayer > chaseRadius) {
          g.mode = UiGhostMode.patrol;
          g.waypoint = null;
          g.nextMoveAt = tickTime + patrolIntervalMs;
          changed = true;
          continue;
        }
        final next = _nextStepTowards(g.pos, player);
        if (next != null) {
          _moveGhost(g, next, tickTime, chaseTravelMs);
        }
        g.nextMoveAt = tickTime + chaseIntervalMs;
        changed = true;
      }

      if (_checkContinuousContact(tickTime)) return true;
    }

    if (_checkContinuousContact(now)) return true;
    if (changed) revision++;
    return changed;
  }

  void _moveGhost(
    _TwoPhaseGhost g,
    UiGridPos next,
    int tickTime,
    int travelMs,
  ) {
    final prev = g.pos;
    if (g.type == UiGhostType.water) {
      wetUntil[prev] = tickTime + puddleDurationMs;
    }
    g.facing = _facingOf(prev, next);
    g.motion = GhostMotion(prev, tickTime, travelMs);
    g.pos = next;
    g.steps++;
  }

  // =========================================================================
  // Snapshot Projection
  // =========================================================================

  UiBoardSnapshot get snapshot {
    final nowHaunted = hauntedElapsedMs;
    final ghostList = <UiGhostRenderData>[];
    final vision = <UiGridPos>{};
    if (phase == UiShiftPhase.haunted && _ghost != null && !ghostLiberated) {
      final g = _ghost!;
      final revealed = _ghostRevealed(g);
      final visible = _ghostVisible(g);
      ghostList.add(
        UiGhostRenderData(
          id: g.id,
          type: g.type,
          pos: g.pos,
          facing: g.facing,
          mode: g.mode,
          visible: visible,
          revealedByFlashlight: revealed,
          phase: g.steps % 2,
          motion: g.motion,
        ),
      );
      vision.addAll(_ray(g.pos, g.facing, length: 3));
    }

    final flashCells = phase == UiShiftPhase.haunted && light
        ? _ray(player, beamFacing, length: 3)
        : const <UiGridPos>{};

    final puddles = [
      for (final e in wetUntil.entries)
        if (e.value > nowHaunted)
          UiPuddleRenderData(pos: e.key, remainingMs: e.value - nowHaunted),
    ];

    // Map items list to either normal order or haunted order for HUD compatibility.
    final List<UiItemRenderData> hudItems;
    final List<UiFloorItem> activeFloor;
    if (phase == UiShiftPhase.normal ||
        phase == UiShiftPhase.lostCustomerDemon) {
      // Count how many of each required SKU are currently in bag.
      final bagSkus = <String, int>{};
      for (final slot in bagSlots) {
        bagSkus[slot.sku] = (bagSkus[slot.sku] ?? 0) + 1;
      }
      hudItems = [
        for (var i = 0; i < config.normalOrder.length; i++)
          () {
            final req = config.normalOrder[i];
            final have = (bagSkus[req.sku] ?? 0) > 0;
            if (have) bagSkus[req.sku] = bagSkus[req.sku]! - 1;
            return UiItemRenderData(
              id: req.digit ?? (i + 1),
              assetKey: req.sku,
              name: req.sku,
              pos: req.pos,
              collected: have,
            );
          }(),
      ];
      activeFloor = [
        for (final item in normalFloor.values)
          UiFloorItem(
            instanceId: item.instanceId,
            sku: item.sku,
            pos: item.pos,
            isDecoy: item.isDecoy,
            digit: item.digit,
          ),
      ];
    } else {
      hudItems = [
        for (var i = 0; i < config.hauntedOrder.length; i++)
          UiItemRenderData(
            id: config.hauntedOrder[i].digit ?? (i + 1),
            assetKey: config.hauntedOrder[i].sku,
            name: config.hauntedOrder[i].sku,
            pos: config.hauntedOrder[i].pos,
            collected: hauntedCollected.contains(
              config.hauntedOrder[i].instanceId,
            ),
          ),
      ];
      activeFloor = [
        for (final item in config.hauntedOrder)
          if (!hauntedCollected.contains(item.instanceId))
            UiFloorItem(
              instanceId: item.instanceId,
              sku: item.sku,
              pos: item.pos,
              isDecoy: false,
              digit: item.digit,
            ),
      ];
    }

    final activeNotice = notice;
    final missingAtCheckout = activeNotice?.missingSkus ?? const <String>[];

    return UiBoardSnapshot(
      runId: runId,
      revision: revision,
      levelNumber: config.levelNumber,
      levelTitle: config.title,
      subtitleTag: config.ghostType.name,
      destination: config.destination,
      exitAssetKey: config.exitAssetKey,
      optimalSteps: config.parSteps,
      deadlineSeconds: config.deadlineSeconds,
      gridRows: config.grid,
      startPos: config.startPos,
      exitPos: config.exitPos,
      playerPos: player,
      playerFacing: facing,
      items: hudItems,
      ghosts: ghostList,
      visionCells: vision,
      flashlightCells: flashCells,
      puddles: puddles,
      steps: totalSteps,
      elapsedMs: totalElapsedMs,
      flashlightOn: phase == UiShiftPhase.haunted && light,
      flashlightFacing: beamFacing,
      flashlightCharges: charges,
      flashlightMaxCharges: 3,
      sprintState: sprintState,
      slowRemainingMs: max(0, slowUntil - nowHaunted),
      isPaused: isPaused,
      earlyExitMissingNames: missingAtCheckout,
      earlyExitMissingSkus: missingAtCheckout,
      isTwoPhase: true,
      phase: phase,
      normalSteps: normalSteps,
      hauntedSteps: hauntedSteps,
      normalElapsedMs: normalElapsedMs,
      hauntedElapsedMs: hauntedElapsedMs,
      parSteps: config.parSteps,
      customerId: config.customerId,
      ghostId: config.ghostId,
      bagCapacity: config.bagCapacity,
      bagSlots: List<UiBagSlot>.unmodifiable(bagSlots),
      selectedBagIndex: selectedBagIndex,
      normalOrderSkus: [for (final item in config.normalOrder) item.sku],
      floorItems: activeFloor,
      wishPocket:
          phase == UiShiftPhase.haunted ||
              phase == UiShiftPhase.liberationPresentation ||
              phase == UiShiftPhase.won ||
              phase == UiShiftPhase.lostGhostCaught
          ? UiWishPocketState(
              wishId: config.wishId,
              pos: config.wishPos,
              status: wishStatus,
            )
          : null,
      hauntedCheckoutArmed: hauntedCheckoutArmed,
      notice: activeNotice,
      liberationGhostPos: liberationGhostPos,
      liberationGhostFacing: liberationGhostFacing,
      demonMorphActive: phase == UiShiftPhase.lostCustomerDemon,
    );
  }

  // =========================================================================
  // Serialization & Cold Restore
  // =========================================================================

  static List<int> _enc(UiGridPos p) => [p.row, p.col];
  static UiGridPos _dec(List<dynamic> p) =>
      UiGridPos((p[0] as num).toInt(), (p[1] as num).toInt());

  Map<String, dynamic> toJson() => {
    'twoPhase': true,
    'mapVersion': config.mapVersion,
    'rulesVersion': config.rulesVersion,
    'levelNumber': config.levelNumber,
    'runId': runId,
    'revision': revision,
    'turn': turn,
    'phase': phase.name,
    'won': won,
    'lossKind': lossKind.name,
    'normalSteps': normalSteps,
    'hauntedSteps': hauntedSteps,
    'normalElapsed': normalElapsedMs,
    'hauntedElapsed': hauntedElapsedMs,
    'pos': _enc(player),
    'facing': facing.name,
    'bagSlots': [
      for (final slot in bagSlots)
        {
          'instanceId': slot.instanceId,
          'sku': slot.sku,
          'isWrong': slot.isWrong,
          'originPos': _enc(slot.originPos),
        },
    ],
    'selectedBagIndex': selectedBagIndex,
    'normalFloorIds': normalFloor.keys.toList(),
    if (suppressedReturnPos != null)
      'suppressedReturnPos': _enc(suppressedReturnPos!),
    'hauntedSpawned': hauntedSpawned,
    'hauntedCheckoutArmed': hauntedCheckoutArmed,
    'hauntedCollected': hauntedCollected.toList(),
    'wishStatus': wishStatus.name,
    'ghostLiberated': ghostLiberated,
    'pendingExactDelivery': pendingExactDelivery,
    'light': light,
    'beam': beamFacing.name,
    'charges': charges,
    'sprint': sprintState.name,
    'slow': slowUntil,
    'water': [
      for (final e in wetUntil.entries)
        if (e.value > hauntedElapsedMs) [..._enc(e.key), e.value],
    ],
    'lastMissingSkus': lastMissingSkus,
    'lastWrongSkus': lastWrongSkus,
    if (_ghost != null)
      'ghost': {
        'pos': _enc(_ghost!.pos),
        'dir': _ghost!.facing.name,
        'mode': _ghost!.mode.name,
        'steps': _ghost!.steps,
        'nextMoveAt': _ghost!.nextMoveAt,
        'waypointCount': _ghost!.waypointCount,
        if (_ghost!.waypoint != null) 'waypoint': _enc(_ghost!.waypoint!),
        if (_ghost!.motion != null && _ghost!.motion!.endsMs > hauntedElapsedMs)
          'motion': [
            _enc(_ghost!.motion!.origin),
            _ghost!.motion!.startedMs,
            _ghost!.motion!.durationMs,
          ],
      },
  };

  /// Restores a persisted Two-Phase session paused, resolving any committed
  /// `glitchPending` or `liberationPresentation` boundary exactly once.
  factory TwoPhaseSession.restore(
    TwoPhaseLevelConfig config,
    Map<String, dynamic> save, {
    Stopwatch? clock,
  }) {
    final s = TwoPhaseSession._(config, clock);
    s.runId = save['runId'] as String;
    s.revision = (save['revision'] as num).toInt();
    s.turn = (save['turn'] as num).toInt();
    s.phase = UiShiftPhase.values.byName(save['phase'] as String);
    s.won = save['won'] as bool?;
    if (save['lossKind'] case final String lk) {
      s.lossKind = UiLossKind.values.byName(lk);
    }
    s.normalSteps = (save['normalSteps'] as num).toInt();
    s.hauntedSteps = (save['hauntedSteps'] as num).toInt();
    s._normalBaseMs = (save['normalElapsed'] as num).toInt();
    s._hauntedBaseMs = (save['hauntedElapsed'] as num).toInt();
    s.player = _dec(save['pos'] as List<dynamic>);
    s._playerPos = Offset(s.player.col.toDouble(), s.player.row.toDouble());
    s.facing = UiDirection.values.byName(save['facing'] as String);

    // Restore bag & floor.
    for (final rawSlot in (save['bagSlots'] as List<dynamic>? ?? const [])) {
      final m = rawSlot as Map<String, dynamic>;
      s.bagSlots.add(
        UiBagSlot(
          instanceId: m['instanceId'] as String,
          sku: m['sku'] as String,
          isWrong: m['isWrong'] as bool,
          originPos: _dec(m['originPos'] as List<dynamic>),
        ),
      );
    }
    s.selectedBagIndex = (save['selectedBagIndex'] as num?)?.toInt();
    final floorIds = Set<String>.from(
      (save['normalFloorIds'] as List<dynamic>? ?? const []).cast<String>(),
    );
    for (final spawn in config.allNormalSpawns) {
      if (floorIds.contains(spawn.instanceId)) {
        s.normalFloor[spawn.instanceId] = spawn;
      }
    }
    if (save['suppressedReturnPos'] case final List<dynamic> srp) {
      s.suppressedReturnPos = _dec(srp);
    }

    // Restore haunted state.
    s.hauntedSpawned = save['hauntedSpawned'] as bool? ?? false;
    s.hauntedCheckoutArmed = save['hauntedCheckoutArmed'] as bool? ?? false;
    s.hauntedCollected.addAll(
      (save['hauntedCollected'] as List<dynamic>? ?? const []).cast<String>(),
    );
    if (save['wishStatus'] case final String ws) {
      s.wishStatus = UiWishStatus.values.byName(ws);
    }
    s.ghostLiberated = save['ghostLiberated'] as bool? ?? false;
    s.pendingExactDelivery = save['pendingExactDelivery'] as bool? ?? false;
    s.light = save['light'] as bool? ?? false;
    if (save['beam'] case final String beam) {
      s.beamFacing = UiDirection.values.byName(beam);
    }
    s.charges = (save['charges'] as num?)?.toInt() ?? 3;
    if (save['sprint'] case final String sp) {
      s.sprintState = UiSprintState.values.byName(sp);
    }
    s.slowUntil = (save['slow'] as num?)?.toInt() ?? 0;
    for (final w in (save['water'] as List<dynamic>? ?? const [])) {
      final list = w as List<dynamic>;
      s.wetUntil[_dec(list)] = (list[2] as num).toInt();
    }
    s.lastMissingSkus = (save['lastMissingSkus'] as List<dynamic>? ?? const [])
        .cast<String>();
    s.lastWrongSkus = (save['lastWrongSkus'] as List<dynamic>? ?? const [])
        .cast<String>();

    if (save['ghost'] case final Map<String, dynamic> gData
        when !s.ghostLiberated) {
      final g = _TwoPhaseGhost(
        id: config.ghostId,
        type: config.ghostType,
        pos: _dec(gData['pos'] as List<dynamic>),
        facing: UiDirection.values.byName(gData['dir'] as String),
        nextMoveAt: (gData['nextMoveAt'] as num).toInt(),
      );
      g.mode = UiGhostMode.values.byName(gData['mode'] as String);
      g.steps = (gData['steps'] as num).toInt();
      g.waypointCount = (gData['waypointCount'] as num).toInt();
      if (gData['waypoint'] case final List<dynamic> wp) {
        g.waypoint = _dec(wp);
      }
      if (gData['motion'] case final List<dynamic> mo) {
        g.motion = GhostMotion(
          _dec(mo[0] as List<dynamic>),
          (mo[1] as num).toInt(),
          (mo[2] as num).toInt(),
        );
      }
      s._ghost = g;
    }

    // Cold restore: settle committed glitchPending or liberationPresentation once, paused.
    if (s.phase == UiShiftPhase.glitchPending) {
      s.completeGlitchTransition(keepPaused: true);
    } else if (s.phase == UiShiftPhase.liberationPresentation) {
      s.completeLiberation(keepPaused: true);
    }
    s.pause();
    return s;
  }
}
