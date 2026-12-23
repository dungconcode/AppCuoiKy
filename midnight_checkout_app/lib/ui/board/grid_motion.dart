import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../models/ui_models.dart';

abstract final class MovementConfig {
  static const walkCellsPerSecond = 4.0;
  static const runCellsPerSecond = 6.0;
  static const deadZone = .15;
  static const axisHysteresis = .15;
  static const runThreshold = .70;
  static const runHysteresis = .04;
  static const minimumTurnOverlap = .60;
  // A one-cell marker overlaps the target lane by (1 - offset).
  static const turnAssistCells = 1 - minimumTurnOverlap;
  static const inputBufferSeconds = .20;
  static const pendingTimeout = 1.0;
  static const colliderFraction = .70;
  static const joystickSizeFraction = .34;
  static const idleOpacity = .9;
  static const activeOpacity = 1.0;
}

extension GridDirection on UiDirection {
  Offset get vector => switch (this) {
    UiDirection.up => const Offset(0, -1),
    UiDirection.down => const Offset(0, 1),
    UiDirection.left => const Offset(-1, 0),
    UiDirection.right => const Offset(1, 0),
  };
  UiDirection get opposite => switch (this) {
    UiDirection.up => UiDirection.down,
    UiDirection.down => UiDirection.up,
    UiDirection.left => UiDirection.right,
    UiDirection.right => UiDirection.left,
  };
  bool get horizontal => this == UiDirection.left || this == UiDirection.right;
}

typedef JoystickInput = ({UiDirection direction, bool run});

class JoystickAxis {
  JoystickInput? value;

  JoystickInput? update(Offset offset) {
    final magnitude = offset.distance;
    if (magnitude < MovementConfig.deadZone) return value = null;
    final x = offset.dx.abs(), y = offset.dy.abs();
    final previous = value;
    var horizontal = x >= y;
    if (previous != null) {
      final priorHorizontal = previous.direction.horizontal;
      final prior = priorHorizontal ? x : y;
      final other = priorHorizontal ? y : x;
      horizontal = other > prior * (1 + MovementConfig.axisHysteresis)
          ? !priorHorizontal
          : priorHorizontal;
    }
    final direction = horizontal
        ? (offset.dx < 0 ? UiDirection.left : UiDirection.right)
        : (offset.dy < 0 ? UiDirection.up : UiDirection.down);
    final wasRunning = previous?.run ?? false;
    final threshold =
        MovementConfig.runThreshold +
        (previous == null
            ? 0
            : wasRunning
            ? -MovementConfig.runHysteresis
            : MovementConfig.runHysteresis);
    return value = (direction: direction, run: magnitude >= threshold);
  }
}

/// Sweeps the player along open centre-to-centre segments. Adjacent valid
/// tiles form a corridor wide enough for the centred collider on either axis.
/// Only arriving at a new centre commits a move to the rules engine.
class GridMotion extends ChangeNotifier {
  GridMotion(
    this.rows,
    this.anchor,
    this.facing,
    this.onArrive, {
    this.onBlocked,
  }) : _confirmed = anchor;
  List<String> rows;
  UiGridPos anchor;
  UiDirection facing;
  ValueChanged<UiDirection> onArrive;
  ValueChanged<UiDirection>? onBlocked;

  UiDirection? _edge;
  JoystickInput? input;
  bool _singleStep = false;
  double _distance = 0;
  double _bufferRemaining = 0;
  UiDirection? _bufferedDirection;
  UiGridPos? _pending;
  UiGridPos _confirmed;
  double _pendingSeconds = 0;
  UiDirection? _reportedBlock;
  bool moving = false;
  double walkCycle = 0;

  Offset get position =>
      Offset(anchor.col.toDouble(), anchor.row.toDouble()) +
      (_edge?.vector ?? Offset.zero) * _distance;

  UiGridPos _step(UiGridPos source, UiDirection direction) => UiGridPos(
    source.row + direction.vector.dy.toInt(),
    source.col + direction.vector.dx.toInt(),
  );

  bool _open(UiGridPos source, UiDirection direction) {
    final dest = _step(source, direction);
    // The orthogonal sweep has constant clearance from the side walls.
    assert(
      MovementConfig.colliderFraction > 0 &&
          MovementConfig.colliderFraction <= 1,
    );
    return dest.row >= 1 &&
        dest.row <= rows.length &&
        dest.col >= 1 &&
        dest.col <= rows[dest.row - 1].length &&
        rows[dest.row - 1][dest.col - 1] != '#';
  }

  void steer(JoystickInput? next, {bool singleStep = false}) {
    if (input?.direction != next?.direction) _reportedBlock = null;
    input = next;
    _singleStep = singleStep;
    _bufferedDirection = next?.direction;
    _bufferRemaining = next == null ? 0 : MovementConfig.inputBufferSeconds;
    if (next == null && moving) {
      moving = false;
      notifyListeners();
    }
  }

  void reconcile(
    UiGridPos position,
    UiDirection direction, {
    bool reset = false,
  }) {
    _confirmed = position;
    if (!reset && position == _pending) {
      _pending = null;
      return;
    }
    if (!reset && anchor == position) return;
    anchor = position;
    facing = direction;
    _pending = null;
    _edge = null;
    _distance = 0;
    walkCycle = 0;
    steer(null);
  }

  void advance(double seconds, {bool sprint = false}) {
    final desired = input;
    if (desired == null || seconds <= 0) return;
    if (_pending == null) {
      _pendingSeconds = 0;
    } else if ((_pendingSeconds += seconds) > MovementConfig.pendingTimeout) {
      // The rules never confirmed the last step (for example it landed while a
      // cutscene locked input). Go back to the confirmed cell instead of
      // waiting at the tile edge forever.
      final keep = input, single = _singleStep;
      reconcile(_confirmed, facing, reset: true);
      _pendingSeconds = 0;
      steer(keep, singleStep: single);
      notifyListeners();
    }
    final wasMoving = moving;
    final before = position;
    final previousFacing = facing;
    _bufferRemaining = math.max(0, _bufferRemaining - seconds);
    // A held direction renews the buffer. Release clears it immediately.
    if (_bufferedDirection == desired.direction && _bufferRemaining == 0) {
      _bufferRemaining = MovementConfig.inputBufferSeconds;
    }
    var budget =
        seconds *
        (sprint || desired.run
            ? MovementConfig.runCellsPerSecond
            : MovementConfig.walkCellsPerSecond);
    while (budget > .000001 && input != null) {
      var edge = _edge;
      if (edge == null) {
        final preferred = _bufferRemaining > 0
            ? _bufferedDirection!
            : desired.direction;
        facing = preferred;
        if (!_open(anchor, preferred)) {
          if (_pending == null && _reportedBlock != preferred) {
            _reportedBlock = preferred;
            onBlocked?.call(preferred);
            if (_singleStep) steer(null);
          }
          break;
        }
        _reportedBlock = null;
        edge = preferred;
        _edge = edge;
      }
      final back = edge.opposite;
      final perpendicular = desired.direction.horizontal != edge.horizontal;
      final nextCell = _step(anchor, edge);
      final nearPreviousTurn =
          perpendicular &&
          _distance <= MovementConfig.turnAssistCells + 1e-7 &&
          _open(anchor, desired.direction);
      final nearNextTurn =
          perpendicular &&
          1 - _distance <= MovementConfig.turnAssistCells + 1e-7 &&
          _open(nextCell, desired.direction);
      if (perpendicular && !nearPreviousTurn && !nearNextTurn) {
        facing = desired.direction;
        break;
      }
      final backwards = desired.direction == back || nearPreviousTurn;
      facing = backwards ? back : edge;
      final remaining = backwards ? _distance : 1 - _distance;
      final limit = _pending != null && !backwards
          ? math.max(0.0, remaining - .0001)
          : remaining;
      final delta = math.min(limit, budget);
      _distance += backwards ? -delta : delta;
      budget -= delta;
      if (delta > 0) walkCycle = (walkCycle + delta) % 1;
      if (remaining - delta > .000001) break;
      _edge = null;
      _distance = 0;
      if (backwards) continue;
      anchor = nextCell;
      _pending = nextCell;
      _pendingSeconds = 0;
      onArrive(edge);
      if (_singleStep) steer(null);
    }
    moving = before != position && input != null;
    if (before != position || moving != wasMoving || previousFacing != facing) {
      notifyListeners();
    }
  }
}
