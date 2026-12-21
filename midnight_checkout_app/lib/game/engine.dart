import 'dart:collection';
import 'dart:math';
import 'dart:ui' show Offset;

import '../ui/models/ui_models.dart';

UiGridPos _step(UiGridPos p, UiDirection d) => switch (d) {
      UiDirection.right => UiGridPos(p.row, p.col + 1),
      UiDirection.left => UiGridPos(p.row, p.col - 1),
      UiDirection.up => UiGridPos(p.row - 1, p.col),
      UiDirection.down => UiGridPos(p.row + 1, p.col),
    };
UiDirection _direction(UiGridPos a, UiGridPos b) => a.row == b.row
    ? (a.col < b.col ? UiDirection.right : UiDirection.left)
    : (a.row < b.row ? UiDirection.down : UiDirection.up);
List<int> _encode(UiGridPos p) => [p.row, p.col];
UiGridPos _decode(dynamic p) => UiGridPos(p[0] as int, p[1] as int);

class _Ghost {
  _Ghost(this.route, this.type, this.offset, this.ordinal, this.reachable)
      : pos = route.first,
        facing = _direction(route[0], route[1]);
  final List<UiGridPos> route;
  final UiGhostType type;
  final int offset, ordinal;
  final List<UiGridPos> reachable;
  UiGridPos pos;
  UiDirection facing;
  UiGridPos? waypoint;
  int waypointCount = 0;
  int steps = 0;
  int nextMoveAt = GameSession.patrolIntervalMs;
  GhostMotion? motion;
  UiGhostMode mode = UiGhostMode.patrol;
}

class GameSession {
  GameSession.start(this.level, this.levelNumber, {Stopwatch? clock})
      : _clock = clock ?? Stopwatch() {
    rows = List<String>.from(level['rows'] as List);
    for (var r = 0; r < rows.length; r++) {
      for (var c = 0; c < rows[r].length; c++) {
        final ch = rows[r][c], p = UiGridPos(r + 1, c + 1);
        if (ch == 'S') startPos = p;
        if (ch == 'E') exitPos = p;
        final id = int.tryParse(ch);
        if (id != null) itemPositions[id] = p;
      }
    }
    player = startPos;
    var invisible = 0;
    for (final e in (level['patrols'] as List).asMap().entries) {
      final p = e.value as List;
      final a = UiGridPos(p[0], p[1]), c = UiGridPos(p[2], p[3]);
      final b = UiGridPos((a.row + c.row) ~/ 2, (a.col + c.col) ~/ 2);
      final kind = UiGhostType.values.byName(
        level['ghost_types'][e.key] as String,
      );
      ghosts.add(
        _Ghost(
          [a, b, c, b],
          kind,
          kind == UiGhostType.invisible ? (invisible++ % 2) * 2 : 0,
          e.key,
          _reachableFrom(a),
        ),
      );
    }
    _clock.start();
  }
  final Map<String, dynamic> level;
  final int levelNumber;
  late final List<String> rows;
  late final UiGridPos startPos, exitPos;
  late UiGridPos player;
  Offset? _livePlayerPosition;
  final itemPositions = <int, UiGridPos>{};
  final ghosts = <_Ghost>[];
  final collected = <int>{};
  final wetUntil = <UiGridPos, int>{};
  final Stopwatch _clock;
  static const patrolIntervalMs = 800;
  static const patrolTravelMs = 360;
  static const alertPreparationMs = 240;
  static const chaseIntervalMs = 430;
  static const chaseTravelMs = 260;
  static const catchDistance = .75;
  static const chaseRadius = 4.0;
  bool get contactDue => active && _inContact(elapsedMs);
  bool get awarenessDue =>
      active &&
      ghosts.any(
        (ghost) => _isPursuing(ghost)
            ? !_withinChaseRadius(ghost, elapsedMs)
            : _seesPlayer(ghost),
      );
  bool get patrolDue =>
      active && ghosts.any((ghost) => elapsedMs >= ghost.nextMoveAt);
  int _base = 0, revision = 0, turn = 0, steps = 0, charges = 3, slowUntil = 0;
  String runId =
      '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 30)}';
  bool? won;
  bool light = false;
  UiDirection facing = UiDirection.down, beamFacing = UiDirection.down;
  UiSprintState sprintState = UiSprintState.ready;
  int get elapsedMs => _base + _clock.elapsedMilliseconds;
  bool get active => won == null && _clock.isRunning;
  void pause() {
    _clock.stop();
  }

  void resume() {
    if (won == null) _clock.start();
  }

  bool _open(UiGridPos p) =>
      p.row >= 1 &&
      p.row <= rows.length &&
      p.col >= 1 &&
      p.col <= rows[p.row - 1].length &&
      rows[p.row - 1][p.col - 1] != '#';
  Iterable<UiGridPos> _ray(UiGridPos p, UiDirection d) sync* {
    for (var n = 0; n < 3; n++) {
      p = _step(p, d);
      if (!_open(p)) break;
      yield p;
    }
  }

  Offset _centre(UiGridPos cell) =>
      Offset(cell.col.toDouble(), cell.row.toDouble());

  void updatePlayerPosition(Offset position) {
    if (!active || !position.isFinite) return;
    if ((position - _centre(player)).distance > 1.05) return;
    if (_open(UiGridPos(position.dy.round(), position.dx.round()))) {
      _livePlayerPosition = position;
    }
  }

  bool _inContact(int ms) {
    final playerPosition = _livePlayerPosition ?? _centre(player);
    return ghosts.any((ghost) {
      final position =
          ghost.motion?.positionAt(ghost.pos, ms) ?? _centre(ghost.pos);
      if ((playerPosition - position).distance > catchDistance) return false;
      // A short contact may cross an aisle corner, but cannot go through a shelf.
      for (final fraction in const [.25, .5, .75]) {
        final between = Offset.lerp(position, playerPosition, fraction)!;
        if (!_open(UiGridPos(between.dy.round(), between.dx.round())))
          return false;
      }
      return true;
    });
  }

  Offset get _playerPosition => _livePlayerPosition ?? _centre(player);
  UiGridPos get _playerCell =>
      UiGridPos(_playerPosition.dy.round(), _playerPosition.dx.round());

  bool _seesPlayer(_Ghost ghost) =>
      _ray(ghost.pos, ghost.facing).contains(_playerCell);

  bool _isPursuing(_Ghost ghost) =>
      ghost.mode == UiGhostMode.alert || ghost.mode == UiGhostMode.chase;

  bool _withinChaseRadius(_Ghost ghost, int now) {
    final from = ghost.motion?.positionAt(ghost.pos, now) ?? _centre(ghost.pos);
    return (_playerPosition - from).distanceSquared <=
        chaseRadius * chaseRadius;
  }

  void _observe(_Ghost ghost, int now) {
    if (_isPursuing(ghost)) {
      if (_withinChaseRadius(ghost, now)) return;
      ghost.mode = UiGhostMode.patrol;
      ghost.waypoint = null;
      ghost.nextMoveAt =
          max(ghost.motion?.endsMs ?? now, now) + patrolIntervalMs;
      revision++;
    } else if (_seesPlayer(ghost)) {
      ghost.mode = UiGhostMode.alert;
      ghost.waypoint = null;
      ghost.nextMoveAt =
          max(ghost.motion?.endsMs ?? now, now) + alertPreparationMs;
      revision++;
    }
  }

  static const _directions = [
    UiDirection.right,
    UiDirection.down,
    UiDirection.left,
    UiDirection.up,
  ];

  List<UiGridPos> _reachableFrom(UiGridPos start) {
    final cells = [start];
    final seen = {start};
    for (var i = 0; i < cells.length; i++) {
      for (final direction in _directions) {
        final next = _step(cells[i], direction);
        if (_open(next) && seen.add(next)) cells.add(next);
      }
    }
    return cells;
  }

  UiGridPos _patrolTarget(_Ghost ghost) {
    final previous = ghost.waypoint;
    if (previous != null && previous != ghost.pos) return previous;

    final seed = int.tryParse(runId.split('-').last) ?? 0;
    final random =
        Random(seed ^ (ghost.ordinal * 65537) ^ (ghost.waypointCount++ * 1009));
    final choices = ghost.reachable.where((cell) => cell != ghost.pos).toList();
    return ghost.waypoint =
        choices.isEmpty ? ghost.pos : choices[random.nextInt(choices.length)];
  }

  UiGridPos _stepToward(UiGridPos from, UiGridPos target) {
    if (from == target) return from;
    final frontier = Queue<UiGridPos>()..add(from);
    final firstStep = <UiGridPos, UiGridPos>{from: from};
    while (frontier.isNotEmpty) {
      final current = frontier.removeFirst();
      for (final direction in _directions) {
        final next = _step(current, direction);
        if (!_open(next) || firstStep.containsKey(next)) continue;
        final first = current == from ? next : firstStep[current]!;
        if (next == target) return first;
        firstStep[next] = first;
        frontier.add(next);
      }
    }
    return from;
  }

  bool _advanceGhost(_Ghost ghost, int beat) {
    final old = ghost.pos;
    if (ghost.mode == UiGhostMode.alert) ghost.mode = UiGhostMode.chase;
    final chasing = ghost.mode == UiGhostMode.chase;
    ghost.nextMoveAt = beat + (chasing ? chaseIntervalMs : patrolIntervalMs);
    final target = chasing ? _playerCell : _patrolTarget(ghost);
    ghost.pos = _stepToward(old, target);
    if (ghost.pos != old) {
      ghost.facing = _direction(old, ghost.pos);
      ghost.steps++;
      ghost.motion =
          GhostMotion(old, beat, chasing ? chaseTravelMs : patrolTravelMs);
      if (ghost.type == UiGhostType.water) wetUntil[old] = beat + 2000;
    }
    _observe(ghost, beat);
    return ghost.pos != old;
  }

  void advancePatrol() {
    if (!active) return;
    final now = elapsedMs;
    while (active) {
      final beat =
          ghosts.fold(now + 1, (time, ghost) => min(time, ghost.nextMoveAt));
      if (beat > now) break;
      if (_inContact(beat)) {
        _finish(false);
        break;
      }
      var moved = false;
      for (final ghost in ghosts) {
        if (ghost.nextMoveAt != beat) continue;
        _observe(ghost, beat);
        if (ghost.nextMoveAt == beat)
          moved = _advanceGhost(ghost, beat) || moved;
      }
      if (moved) turn++;
      revision++;
    }
    if (active && _inContact(now)) _finish(false);
    if (active) {
      for (final ghost in ghosts) {
        _observe(ghost, now);
      }
    }
    wetUntil.removeWhere((_, end) => end <= now);
  }

  void _finish(bool result) {
    won = result;
    pause();
  }

  bool move(UiDirection d) {
    advancePatrol();
    final dest = _step(player, d);
    if (!active || elapsedMs < slowUntil || !_open(dest)) return false;
    final ms = elapsedMs;
    final wet = (wetUntil[dest] ?? 0) > ms;
    final firstSprintStep = sprintState == UiSprintState.armed;
    final fast = firstSprintStep || sprintState == UiSprintState.secondStep;
    if (fast)
      sprintState =
          firstSprintStep ? UiSprintState.secondStep : UiSprintState.used;
    player = dest;
    if (_livePlayerPosition != null &&
        (_livePlayerPosition! - _centre(player)).distance > .35) {
      _livePlayerPosition = _centre(player);
    }
    facing = d;
    beamFacing = d;
    steps++;
    revision++;
    if (_inContact(ms)) _finish(false);
    if (won != false) {
      for (final ghost in ghosts) {
        _observe(ghost, ms);
      }
      final id = int.tryParse(rows[player.row - 1][player.col - 1]);
      if (id != null) collected.add(id);
      if (player == exitPos && collected.length == itemPositions.length)
        _finish(true);
      if (wet) slowUntil = ms + (fast ? 160 : 240);
    }
    return true;
  }

  bool waitTurn() {
    if (!active ||
        elapsedMs < slowUntil ||
        sprintState == UiSprintState.armed ||
        sprintState == UiSprintState.secondStep) return false;
    advancePatrol();
    if (!active) return false;
    slowUntil = ghosts.fold(
      elapsedMs + patrolIntervalMs,
      (time, ghost) => min(time, ghost.nextMoveAt),
    );
    revision++;
    return true;
  }

  bool sprint() {
    if (!active || elapsedMs < slowUntil || sprintState != UiSprintState.ready)
      return false;
    sprintState = UiSprintState.armed;
    revision++;
    return true;
  }

  bool aim(UiDirection d) {
    if (!active || !light) return false;
    beamFacing = d;
    facing = d;
    revision++;
    return true;
  }

  bool toggleLight() {
    if (!active || (!light && charges == 0)) return false;
    if (!light) charges--;
    light = !light;
    revision++;
    return true;
  }

  UiBoardSnapshot get snapshot {
    final ms = elapsedMs;
    final beam = light ? _ray(player, beamFacing).toSet() : <UiGridPos>{};
    final vision = <UiGridPos>{}, rendered = <UiGhostRenderData>[];
    for (final pair in ghosts.asMap().entries) {
      final g = pair.value, phase = (g.steps + g.offset) % 4;
      final reveal = g.type == UiGhostType.invisible && beam.contains(g.pos);
      final visible = g.type != UiGhostType.invisible || phase < 2 || reveal;
      if (visible) vision.addAll(_ray(g.pos, g.facing));
      rendered.add(
        UiGhostRenderData(
          id: 'g${pair.key + 1}',
          type: g.type,
          pos: g.pos,
          facing: g.facing,
          mode: g.mode,
          motion: g.motion,
          phase: phase,
          visible: visible,
          revealedByFlashlight: reveal,
        ),
      );
    }
    final items = [
      for (var id = 1; id <= itemPositions.length; id++)
        UiItemRenderData(
          id: id,
          assetKey: level['items'][id - 1],
          name: level['item_names'][id - 1],
          pos: itemPositions[id]!,
          collected: collected.contains(id),
        ),
    ];
    return UiBoardSnapshot(
      runId: runId,
      revision: revision,
      levelNumber: levelNumber,
      levelTitle: level['title'],
      subtitleTag: levelNumber <= 3
          ? ['Ma thường', 'Ma tàng hình', 'Ma da'][levelNumber - 1]
          : level['title'],
      destination: level['destination'],
      exitAssetKey: level['exit_asset'],
      optimalSteps: level['win_steps'],
      deadlineSeconds: level['deadline_seconds'],
      gridRows: rows,
      startPos: startPos,
      exitPos: exitPos,
      playerPos: player,
      playerFacing: facing,
      items: items,
      ghosts: rendered,
      visionCells: vision,
      flashlightCells: beam,
      puddles: [
        for (final e in wetUntil.entries)
          if (e.value > ms)
            UiPuddleRenderData(pos: e.key, remainingMs: e.value - ms),
      ],
      steps: steps,
      elapsedMs: ms,
      flashlightOn: light,
      flashlightFacing: beamFacing,
      flashlightCharges: charges,
      flashlightMaxCharges: 3,
      sprintState: sprintState,
      slowRemainingMs: max(0, slowUntil - ms),
      isPaused: !_clock.isRunning,
      earlyExitMissingNames: [
        if (player == exitPos)
          for (final item in items)
            if (!item.collected) item.name,
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'runId': runId,
        'levelNumber': levelNumber,
        'revision': revision,
        'turn': turn,
        'steps': steps,
        'elapsed': elapsedMs,
        'pos': _encode(player),
        'facing': facing.name,
        'light': light,
        'beam': beamFacing.name,
        'charges': charges,
        'sprint': sprintState.name,
        'collected': collected.toList(),
        'slow': slowUntil,
        'won': won,
        'water': [
          for (final e in wetUntil.entries)
            if (e.value > elapsedMs) [..._encode(e.key), e.value],
        ],
        'ghosts': [
          for (final g in ghosts)
            {
              'pos': _encode(g.pos),
              'dir': g.facing.name,
              'mode': g.mode.name,
              'steps': g.steps,
              'nextMoveAt': g.nextMoveAt,
              'waypointCount': g.waypointCount,
              if (g.waypoint case final waypoint?)
                'waypoint': _encode(waypoint),
              if (g.motion case final motion? when motion.endsMs > elapsedMs)
                'motion': [
                  _encode(motion.origin),
                  motion.startedMs,
                  motion.durationMs
                ],
            },
        ],
      };
  factory GameSession.restore(
    Map<String, dynamic> level,
    Map<String, dynamic> save, {
    Stopwatch? clock,
  }) {
    final s =
        GameSession.start(level, save['levelNumber'] as int, clock: clock);
    s.pause();
    s._clock.reset();
    s._base = save['elapsed'];
    s.runId = save['runId'];
    s.revision = save['revision'];
    s.steps = save['steps'];
    s.turn = save['turn'];
    s.player = _decode(save['pos']);
    s.facing = UiDirection.values.byName(save['facing']);
    s.light = save['light'];
    s.won = save['won'];
    s.beamFacing = UiDirection.values.byName(save['beam']);
    s.charges = save['charges'];
    s.slowUntil = save['slow'];
    s.sprintState = UiSprintState.values.byName(save['sprint']);
    s.collected.addAll(List<int>.from(save['collected']));
    for (final w in save['water']) {
      s.wetUntil[_decode(w)] = w[2];
    }
    for (final e in s.ghosts.asMap().entries) {
      final g = e.value, data = save['ghosts'][e.key];
      g.pos = data['pos'] == null ? g.route.first : _decode(data['pos']);
      final savedMode = data['mode'] as String?;
      g.mode = switch (savedMode) {
        'alert' => UiGhostMode.alert,
        'chase' => UiGhostMode.chase,
        _ => UiGhostMode.patrol,
      };
      g.steps = data['steps'] as int? ?? s.turn;
      final randomPatrol = data.containsKey('waypointCount');
      final moveAt = data['nextMoveAt'] as int? ?? s._base + patrolIntervalMs;
      g.nextMoveAt = randomPatrol || g.mode != UiGhostMode.patrol
          ? moveAt
          : min(moveAt, s._base + patrolIntervalMs);
      g.waypointCount = data['waypointCount'] as int? ?? 0;
      if (data['waypoint'] case final List waypoint)
        g.waypoint = _decode(waypoint);
      if (data['motion'] case final List motion) {
        g.motion =
            GhostMotion(_decode(motion[0]), motion[1] as int, motion[2] as int);
        g.nextMoveAt = max(g.nextMoveAt, g.motion!.endsMs);
      }
      if (data['dir'] case final String dir)
        g.facing = UiDirection.values.byName(dir);
    }
    return s;
  }
}
