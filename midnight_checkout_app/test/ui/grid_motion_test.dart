import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/ui/board/grid_motion.dart';
import 'package:midnight_checkout/ui/models/ui_models.dart';

void main() {
  const right = (direction: UiDirection.right, run: false);
  const left = (direction: UiDirection.left, run: false);
  const up = (direction: UiDirection.up, run: false);
  const track = ['#############', '#...........#', '#############'];

  GridMotion motion(
      List<String> rows, UiGridPos start, List<UiDirection> moves) {
    late final GridMotion player;
    player = GridMotion(rows, start, UiDirection.right, (direction) {
      moves.add(direction);
      player.reconcile(player.anchor, direction);
    });
    return player;
  }

  test('Hold crosses ten centres at the same speed at 30, 60 and 120 FPS', () {
    for (final fps in [30, 60, 120]) {
      final moves = <UiDirection>[];
      final player = motion(track, const UiGridPos(2, 2), moves);
      player.steer(right);
      for (var i = 0; i < (fps * 2.5).round(); i++) {
        player.advance(1 / fps);
      }
      expect(player.position.dx, closeTo(12, 1e-7));
      expect(moves, hasLength(10));
      player.dispose();
    }
  });

  test('A step the rules never confirm returns to the last confirmed cell', () {
    var accept = false;
    var commits = 0;
    late final GridMotion player;
    player = GridMotion(track, const UiGridPos(2, 2), UiDirection.right, (d) {
      commits++;
      if (accept) player.reconcile(player.anchor, d);
    });
    player.steer(right);
    for (var i = 0; i < 60; i++) {
      player.advance(1 / 60);
    }
    expect(commits, 1, reason: 'Must not run ahead of the rules');
    accept = true;
    for (var i = 0; i < 90; i++) {
      player.advance(1 / 60);
    }
    expect(commits, greaterThan(2), reason: 'Movement must recover');
    player.dispose();
  });

  test('Release preserves a fractional location and opposite input reverses it',
      () {
    final moves = <UiDirection>[];
    final player = motion(track, const UiGridPos(2, 4), moves);
    player.steer(right);
    player.advance(.1);
    expect(player.position.dx, closeTo(4.4, 1e-7));
    player.steer(null);
    player.advance(1);
    expect(player.position.dx, closeTo(4.4, 1e-7));
    expect(player.moving, isFalse);
    player.steer(left);
    player.advance(.05);
    expect(player.position.dx, closeTo(4.2, 1e-7));
    expect(player.facing, UiDirection.left);
    expect(moves, isEmpty);
    player.dispose();
  });

  test('Corner assist enters the requested corridor after early or late input',
      () {
    for (final offset in [-.2, .15]) {
      final moves = <UiDirection>[];
      final player = motion(['#######', '####.##', '#.....#', '#######'],
          const UiGridPos(3, 4), moves);
      player.steer(right);
      player.advance((1 + offset) / MovementConfig.walkCellsPerSecond);
      expect(player.position.dx, closeTo(5 + offset, 1e-7));
      player.steer(up);
      player.advance(.1);
      expect(player.position.dx, closeTo(5, 1e-7));
      expect(player.position.dy, lessThan(3));
      player.advance(.3);
      expect(player.position, const Offset(5, 2));
      expect(moves, [UiDirection.right, UiDirection.up]);
      player.dispose();
    }
  });

  test('A large frame and repeated input cannot cross a shelf', () {
    final moves = <UiDirection>[];
    final player =
        motion(['######', '#..#.#', '######'], const UiGridPos(2, 2), moves);
    player.steer((direction: UiDirection.right, run: true));
    player.advance(2);
    expect(player.position, const Offset(3, 2));
    player.advance(2);
    expect(player.position, const Offset(3, 2));
    expect(player.moving, isFalse);
    expect(moves, [UiDirection.right]);
    player.dispose();
  });

  test('A 60% overlap aligns down into the open lane before turning right', () {
    const down = (direction: UiDirection.down, run: false);
    for (final overlap in [.59, .60, .72]) {
      final moves = <UiDirection>[];
      final player = motion(
        ['######', '##.###', '##...#', '##.###', '######'],
        const UiGridPos(2, 3),
        moves,
      );
      player.steer(down);
      player.advance(overlap / MovementConfig.walkCellsPerSecond);
      final before = player.position;
      player.steer(right);
      player.advance(.2);

      if (overlap < MovementConfig.minimumTurnOverlap) {
        expect(player.position, before);
        expect(player.facing, UiDirection.right);
        expect(player.moving, isFalse);
        expect(moves, isEmpty);
      } else {
        expect(player.position.dy, 3);
        expect(player.position.dx, greaterThan(3));
        expect(moves, [UiDirection.down]);
      }
      player.dispose();
    }
  });

  test('A blocked sideways input stops and faces the shelf', () {
    final moves = <UiDirection>[];
    final player = motion(
      ['#####', '##.##', '##.##', '##.##', '##.##', '#####'],
      const UiGridPos(4, 3),
      moves,
    );
    player.steer(up);
    player.advance(.1);
    final between = player.position;
    player.steer(right);
    player.advance(.5);
    expect(player.position, between);
    expect(player.facing, UiDirection.right);
    expect(player.moving, isFalse);
    expect(moves, isEmpty);

    player.steer(up);
    player.advance(.15);
    final centre = player.position;
    expect(centre, const Offset(3, 3));
    player.steer(left);
    player.advance(.5);
    expect(player.position, centre);
    expect(player.facing, UiDirection.left);
    expect(player.moving, isFalse);
    expect(moves, [UiDirection.up]);
    player.dispose();
  });

  test(
      'Joystick clamps intent to one axis and applies dead zone and hysteresis',
      () {
    final axis = JoystickAxis();
    expect(axis.update(const Offset(.05, .05)), isNull);
    expect(axis.update(const Offset(.48, -.47)), right);
    expect(axis.update(const Offset(.48, -.52))?.direction, UiDirection.right);
    expect(axis.update(const Offset(.36, -.64))?.direction, UiDirection.up);
    expect(axis.update(const Offset(0, -.82))?.run, isTrue);
    expect(axis.update(const Offset(0, -.68))?.run, isTrue);
    expect(axis.update(const Offset(0, -.60))?.run, isFalse);
  });
}
