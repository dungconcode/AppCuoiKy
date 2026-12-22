import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../models/ui_models.dart';
import 'board_3d_frame.dart';

class FirstPersonMinimap extends CustomPainter {
  const FirstPersonMinimap({
    required this.snapshot,
    required this.player,
    required this.facing,
  });

  static const extent = 86.0;
  static const inset = 8.0;

  final UiBoardSnapshot snapshot;
  final Offset player;
  final UiDirection facing;

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 5.0;
    final rows = snapshot.gridRows;
    final columns = rows.fold(0, (width, row) => math.max(width, row.length));
    if (columns == 0) return;
    final tile =
        (size.shortestSide - padding * 2) / math.max(rows.length, columns);
    final origin = Offset(
      (size.width - columns * tile) / 2,
      (size.height - rows.length * tile) / 2,
    );
    final paint = Paint();
    final shell = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(11),
    );
    canvas.drawRRect(shell, paint..color = const Color(0xEB0D2029));
    canvas.drawRRect(
      shell.deflate(.5),
      paint
        ..style = PaintingStyle.stroke
        ..color = const Color(0xA670C6B4),
    );
    paint.style = PaintingStyle.fill;

    for (var row = 0; row < rows.length; row++) {
      for (var col = 0; col < rows[row].length; col++) {
        canvas.drawRect(
          Rect.fromLTWH(
            origin.dx + col * tile,
            origin.dy + row * tile,
            tile,
            tile,
          ).deflate(.3),
          paint
            ..color = rows[row][col] == '#'
                ? const Color(0xFF405764)
                : const Color(0xFF192F39),
        );
      }
    }

    Offset center(UiGridPos pos) =>
        origin + Offset((pos.col - .5) * tile, (pos.row - .5) * tile);
    void dot(UiGridPos pos, Color color, double radius) {
      canvas.drawCircle(center(pos), tile * radius, paint..color = color);
    }

    canvas.drawRect(
      Rect.fromCenter(
        center: center(snapshot.exitPos),
        width: tile * .75,
        height: tile * .75,
      ),
      paint..color = const Color(0xFF5EF1CB),
    );
    final items = snapshot.isTwoPhase
        ? snapshot.floorItems.map((item) => item.pos)
        : snapshot.items
              .where((item) => !item.collected)
              .map((item) => item.pos);
    for (final pos in items) {
      dot(pos, const Color(0xFFFFDC79), .21);
    }
    if (snapshot.wishPocket case final wish?) {
      if (wish.status == UiWishStatus.empty) {
        dot(wish.pos, const Color(0xFFFFDC79), .21);
      }
    }
    if (wrongItemReturnTarget(snapshot) case final target?) {
      dot(target, const Color(0xFFFF994E), .35);
    }
    for (final ghost in snapshot.ghosts) {
      if (ghost.visible || ghost.revealedByFlashlight) {
        dot(
          ghost.pos,
          ghost.mode == UiGhostMode.chase
              ? const Color(0xFFFF767C)
              : const Color(0xFFCA91FF),
          .29,
        );
      }
    }

    final position = origin + (player - const Offset(.5, .5)) * tile;
    final rotation = switch (facing) {
      UiDirection.up => 0.0,
      UiDirection.right => math.pi / 2,
      UiDirection.down => math.pi,
      UiDirection.left => -math.pi / 2,
    };
    final half = math.max(2.5, tile * .46);
    final arrow = Path()
      ..moveTo(0, -half)
      ..lineTo(half * .72, half)
      ..lineTo(0, half * .60)
      ..lineTo(-half * .72, half)
      ..close();
    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(rotation);
    canvas.drawPath(
      arrow,
      paint
        ..color = const Color(0xFF0D2029)
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      arrow,
      paint
        ..style = PaintingStyle.fill
        ..color = const Color(0xFFF7FFFD),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(FirstPersonMinimap oldDelegate) =>
      oldDelegate.snapshot != snapshot ||
      oldDelegate.player != player ||
      oldDelegate.facing != facing;
}
