import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../models/ui_models.dart';
import '../theme/app_theme.dart';
import '../theme/ui_assets.dart';
import 'atlas_cache.dart';

/// Computes the 4-bit neighbor bitmask for a wall/shelf cell at 0-based `(r, c)`.
/// Bit order matches `Assets/10_documents/asset_usage_guide.md`:
/// N = 1, E = 2, S = 4, W = 8.
int computeWallMask(List<String> rows, int r, int c) {
  final n = rows.length;
  bool isWall(int rr, int cc) {
    if (rr < 0 || rr >= n || cc < 0 || cc >= rows[rr].length) return false;
    return rows[rr][cc] == '#';
  }

  var mask = 0;
  if (isWall(r - 1, c)) mask |= 1;
  if (isWall(r, c + 1)) mask |= 2;
  if (isWall(r + 1, c)) mask |= 4;
  if (isWall(r, c - 1)) mask |= 8;
  return mask;
}

/// Paints the edge-to-edge tiled floor shell behind HUD, board, and controls,
/// matching `render_gameplay.py` (`tiled_shell`).
class TiledFloorShellPainter extends CustomPainter {
  const TiledFloorShellPainter({
    required this.gridSize,
    this.atlas,
  });

  final int gridSize;
  final BoardAtlasBundle? atlas;

  @override
  void paint(Canvas canvas, Size size) {
    final safeGrid = gridSize <= 0 ? 9 : gridSize;
    final tileSize = size.width / safeGrid;
    final rowsCount = (size.height / tileSize).ceil() + 1;

    final basicPaint = Paint()..color = const Color(0xFF8EAFAF);
    final variantPaint = Paint()..color = const Color(0xFF85A7A7);
    final groutPaint = Paint()
      ..color = const Color(0xFF638787)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (var r = 0; r < rowsCount; r++) {
      for (var c = 0; c < safeGrid; c++) {
        final rect = Rect.fromLTWH(
          c * tileSize,
          r * tileSize,
          tileSize,
          tileSize,
        );
        final isVariant = ((r * 7 + c * 11) % 7) == 3;
        final img = isVariant ? atlas?.floorVariant : atlas?.floorBasic;
        if (img != null) {
          canvas.drawImageRect(
            img,
            Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
            rect,
            Paint()..filterQuality = FilterQuality.low,
          );
        } else {
          canvas.drawRect(rect, isVariant ? variantPaint : basicPaint);
          canvas.drawRect(rect, groutPaint);
        }
      }
    }

    // Subtle top & bottom ambient vignette so glass HUD & controls remain crisp
    final topGrad = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0x880A232F), Color(0x000A232F)],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.32));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.32),
      Paint()..shader = topGrad,
    );

    final bottomGrad = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0x000A232F), Color(0x550A232F)],
    ).createShader(
      Rect.fromLTWH(0, size.height * 0.72, size.width, size.height * 0.28),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.72, size.width, size.height * 0.28),
      Paint()..shader = bottomGrad,
    );
  }

  @override
  bool shouldRepaint(covariant TiledFloorShellPainter oldDelegate) =>
      oldDelegate.gridSize != gridSize || oldDelegate.atlas != atlas;
}

/// 2.5D orthographic board renderer driven strictly by [UiBoardSnapshot].
/// Never computes rules, AI, or timers.
class MazeBoardPainter extends CustomPainter {
  const MazeBoardPainter({
    required this.snapshot,
    this.atlas,
    this.previousPlayerPos,
    this.moveLerp = 1.0,
    this.playerPosition,
    this.playerFacing,
    this.playerWalkCycle,
    this.victoryProgress,
    this.defeatProgress,
    this.ghostElapsedMs,
    this.ghostIdlePhase = 0,
    this.wallBumpDirection,
    this.wallBumpIntensity = 0.0,
    this.reduceMotion = false,
  });

  final UiBoardSnapshot snapshot;
  final BoardAtlasBundle? atlas;
  final UiGridPos? previousPlayerPos;
  final double moveLerp;
  final Offset? playerPosition;
  final UiDirection? playerFacing;
  final double? playerWalkCycle;
  final double? victoryProgress;
  final double? defeatProgress;
  final int? ghostElapsedMs;
  final double ghostIdlePhase;
  final UiDirection? wallBumpDirection;
  final double wallBumpIntensity;
  final bool reduceMotion;

  Rect _cellRect(int row1, int col1, double cellSize) {
    return Rect.fromLTWH(
      (col1 - 1) * cellSize,
      (row1 - 1) * cellSize,
      cellSize,
      cellSize,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = snapshot.gridSize;
    if (n <= 0) return;
    final cellSize = math.min(size.width, size.height) / n;

    // 1. Floor & Wall/Shelf layer
    for (var r = 0; r < n; r++) {
      final rowStr = snapshot.gridRows[r];
      for (var c = 0; c < rowStr.length; c++) {
        final rect =
            Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize);
        _drawFloorCell(canvas, rect, r, c);
        if (rowStr[c] == '#') {
          final mask = computeWallMask(snapshot.gridRows, r, c);
          _drawWallCell(canvas, rect, mask);
          if (mask == 5) {
            final stock =
                snapshot.levelNumber == 2 ? 'stock_chilled_v' : 'stock_dry_v';
            _drawAtlasSprite(canvas, stock, rect);
          }
        }
      }
    }

    // 2. Special floor frames (Start S, Exit E, Uncollected items)
    _drawTileFrame(
      canvas,
      _cellRect(snapshot.startPos.row, snapshot.startPos.col, cellSize),
      AppColors.mint,
    );
    _drawTileFrame(
      canvas,
      _cellRect(snapshot.exitPos.row, snapshot.exitPos.col, cellSize),
      snapshot.allItemsCollected ? AppColors.mint : AppColors.exitAmber,
    );
    for (final item in snapshot.items) {
      if (!item.collected) {
        _drawTileFrame(
          canvas,
          _cellRect(item.pos.row, item.pos.col, cellSize),
          AppColors.gold,
        );
      }
    }

    // 3. Water puddles (strictly below items, portal, and characters per GDD §5)
    for (final puddle in snapshot.puddles) {
      final rect = _cellRect(puddle.pos.row, puddle.pos.col, cellSize);
      _drawPuddle(canvas, rect, puddle.remainingMs);
    }

    // 4. Ghost vision cones (striped purple tiles supplied by engine)
    for (final cell in snapshot.visionCells) {
      final rect = _cellRect(cell.row, cell.col, cellSize);
      _drawVisionTile(canvas, rect);
    }

    // 5. Flashlight beam (warm golden tiles supplied by engine)
    if (snapshot.flashlightOn) {
      for (final cell in snapshot.flashlightCells) {
        final rect = _cellRect(cell.row, cell.col, cellSize);
        canvas.drawRect(rect, Paint()..color = AppColors.flashlightFill);
        canvas.drawRect(
          rect.deflate(1),
          Paint()
            ..color = AppColors.flashlightBorder
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      }
    }

    // 6. Checkpoint / Floor items
    if (snapshot.isTwoPhase) {
      // Highlight selected wrong item's return origin cell (not color alone: dashed ring + arrow)
      final selectedSlot = snapshot.selectedBagSlot;
      if (snapshot.phase == UiShiftPhase.normal &&
          selectedSlot != null &&
          selectedSlot.isWrong) {
        final originRect = _cellRect(
          selectedSlot.originPos.row,
          selectedSlot.originPos.col,
          cellSize,
        );
        _drawReturnOriginMarker(canvas, originRect);
      }
      for (final floorItem in snapshot.floorItems) {
        final rect = _cellRect(floorItem.pos.row, floorItem.pos.col, cellSize);
        _drawFloorSku(canvas, rect, floorItem);
      }
      // Wish item on floor (haunted phase only)
      final wish = snapshot.wishPocket;
      if (wish != null && wish.onFloor) {
        final wishRect = _cellRect(wish.pos.row, wish.pos.col, cellSize);
        _drawWishOnFloor(canvas, wishRect, wish.wishId);
      }
    } else {
      for (final item in snapshot.items) {
        final rect = _cellRect(item.pos.row, item.pos.col, cellSize);
        _drawItem(canvas, rect, item);
      }
    }

    // 7. Exit portal E (+ stationary living customer behind E during Normal phase)
    final exitRect =
        _cellRect(snapshot.exitPos.row, snapshot.exitPos.col, cellSize);
    final defeat = defeatProgress;
    if (defeat != null &&
        snapshot.demonMorphActive &&
        (reduceMotion || defeat >= .12)) {
      _drawDemonLunge(canvas, exitRect, defeat);
    } else if (snapshot.isTwoPhase &&
        (snapshot.phase == UiShiftPhase.normal || snapshot.demonMorphActive) &&
        snapshot.customerId != null) {
      _drawLivingCustomerBehindCounter(
        canvas,
        exitRect,
        snapshot.customerId!,
      );
    }
    _drawExitPortal(canvas, exitRect);

    // 8. Ghosts (or relieved ghost during liberation presentation)
    if (snapshot.isTwoPhase &&
        snapshot.phase == UiShiftPhase.liberationPresentation &&
        snapshot.liberationGhostPos != null &&
        snapshot.ghostId != null) {
      final gRect = _cellRect(
        snapshot.liberationGhostPos!.row,
        snapshot.liberationGhostPos!.col,
        cellSize,
      );
      _drawTwoPhaseGhostSheet(
        canvas,
        gRect,
        snapshot.ghostId!,
        snapshot.liberationGhostFacing ?? UiDirection.down,
        row: 2, // relieved handover pose
        opacity: 0.78,
        alert: false,
      );
      _drawLiberationParticles(canvas, gRect);
    } else {
      for (final ghost in snapshot.ghosts) {
        final ms = ghostElapsedMs ?? snapshot.elapsedMs;
        final motion = ghost.motion;
        final progress = motion?.progressAt(ms) ?? 1.0;
        final end = _cellRect(ghost.pos.row, ghost.pos.col, cellSize);
        final origin = motion?.origin;
        final rect = origin == null
            ? end
            : Rect.lerp(
                _cellRect(origin.row, origin.col, cellSize),
                end,
                progress,
              )!;
        if (snapshot.isTwoPhase && atlas?.twoPhaseGhosts[ghost.id] != null) {
          final isAlert = ghost.mode == UiGhostMode.alert;
          final isChase = ghost.mode == UiGhostMode.chase;
          final sheetRow = (isAlert || isChase) ? 1 : 0;
          final opacity = ghost.visible ? 1.0 : 0.22;
          _drawTwoPhaseGhostSheet(
            canvas,
            rect,
            ghost.id,
            ghost.facing,
            row: sheetRow,
            opacity: opacity,
            alert: isAlert,
          );
        } else {
          _drawGhost(canvas, rect, ghost, progress: progress);
          if (snapshot.isTwoPhase && ghost.mode == UiGhostMode.alert) {
            _drawGhostAlertBurst(canvas, rect);
          }
        }
      }
    }

    // 9. Linh (player) with visual-only step interpolation
    final t = reduceMotion ? 1.0 : moveLerp.clamp(0.0, 1.0);
    final from = previousPlayerPos ?? snapshot.playerPos;
    final interpRow = ui.lerpDouble(
        from.row.toDouble(), snapshot.playerPos.row.toDouble(), t)!;
    final interpCol = ui.lerpDouble(
        from.col.toDouble(), snapshot.playerPos.col.toDouble(), t)!;
    final playerRect = Rect.fromLTWH(
      ((playerPosition?.dx ?? interpCol) - 1) * cellSize,
      ((playerPosition?.dy ?? interpRow) - 1) * cellSize,
      cellSize,
      cellSize,
    );
    _drawPlayer(canvas, playerRect, t);

    // 10. Exit flag overlay on top of E even when Linh stands on E
    _drawExitFlagBadge(canvas, exitRect, snapshot.allItemsCollected);

    // 11. Wall bump flash edge (150 ms)
    if (wallBumpDirection != null && wallBumpIntensity > 0) {
      _drawWallBumpFlash(
          canvas, playerRect, wallBumpDirection!, wallBumpIntensity);
    }

    // 12. Two-phase board-space lighting overlay (normal bright vs haunted dark)
    if (snapshot.isTwoPhase) {
      final boardRect = Rect.fromLTWH(0, 0, cellSize * n, cellSize * n);
      _drawTwoPhaseLighting(canvas, boardRect);
      if (defeatProgress != null &&
          snapshot.phase == UiShiftPhase.lostCustomerDemon) {
        _drawDemonTransformSequence(
          canvas,
          boardRect,
          exitRect,
          playerRect,
          defeatProgress!.clamp(0.0, 1.0),
        );
      }
    }
  }

  void _drawFloorCell(Canvas canvas, Rect rect, int r, int c) {
    final isVariant = ((r * 7 + c * 11) % 7) == 3;
    final img = isVariant ? atlas?.floorVariant : atlas?.floorBasic;
    if (img != null) {
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        rect,
        Paint()..filterQuality = FilterQuality.low,
      );
      return;
    }
    canvas.drawRect(
      rect,
      Paint()
        ..color = isVariant ? const Color(0xFF88A9A8) : const Color(0xFF93B3B1),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..color = const Color(0xFF6B8D8D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
  }

  void _drawWallCell(Canvas canvas, Rect rect, int mask) {
    final img = atlas?.wallMasks[mask];
    if (img != null) {
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        rect,
        Paint()..filterQuality = FilterQuality.low,
      );
      return;
    }
    // 2.5D shelf fallback matching render_base.py wall()
    canvas.drawRect(rect, Paint()..color = const Color(0xFF284852));
    final inner = rect.deflate(rect.width * 0.06);
    canvas.drawRect(inner, Paint()..color = const Color(0xFF1F3C47));

    // Tiny shelf goods rows
    final goodsH = inner.height * 0.24;
    final colors = const <Color>[
      Color(0xFFD1AC62),
      Color(0xFFB98469),
      Color(0xFF79B3A6),
      Color(0xFF97B5BE),
    ];
    for (var row = 0; row < 2; row++) {
      final y = inner.top + inner.height * (row == 0 ? 0.14 : 0.56);
      for (var i = 0; i < 4; i++) {
        final w = inner.width / 4.6;
        final x = inner.left + inner.width * 0.06 + i * (inner.width * 0.23);
        canvas.drawRect(
          Rect.fromLTWH(x, y, w, goodsH),
          Paint()..color = colors[(i + row * 2) % colors.length],
        );
      }
    }

    // Exposed edge rims where neighbor is NOT a wall (N=1, E=2, S=4, W=8)
    final edge = math.max(1.5, rect.width * 0.08);
    if ((mask & 1) == 0) {
      canvas.drawRect(
        Rect.fromLTWH(rect.left, rect.top, rect.width, edge),
        Paint()..color = const Color(0xFF8CA7A5),
      );
    }
    if ((mask & 4) == 0) {
      canvas.drawRect(
        Rect.fromLTWH(
            rect.left, rect.bottom - edge * 1.4, rect.width, edge * 1.4),
        Paint()..color = const Color(0xFF18323E),
      );
    }
    if ((mask & 8) == 0) {
      canvas.drawRect(
        Rect.fromLTWH(rect.left, rect.top, edge, rect.height),
        Paint()..color = const Color(0xFF627F86),
      );
    }
    if ((mask & 2) == 0) {
      canvas.drawRect(
        Rect.fromLTWH(rect.right - edge, rect.top, edge, rect.height),
        Paint()..color = const Color(0xFF1C3641),
      );
    }
  }

  void _drawTileFrame(Canvas canvas, Rect rect, Color color) {
    final inset = rect.deflate(rect.width * 0.09);
    canvas.drawRRect(
      RRect.fromRectAndRadius(inset, Radius.circular(rect.width * 0.12)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, rect.width * 0.05),
    );
  }

  void _drawVisionTile(Canvas canvas, Rect rect) {
    canvas.drawRect(rect, Paint()..color = AppColors.visionFill);
    canvas.save();
    canvas.clipRect(rect);
    final stripePaint = Paint()
      ..color = AppColors.visionStripe
      ..strokeWidth = math.max(1.2, rect.width * 0.08);
    final step = math.max(4.0, rect.width * 0.24);
    for (var offset = -rect.height;
        offset < rect.width + rect.height;
        offset += step) {
      canvas.drawLine(
        Offset(rect.left + offset, rect.top),
        Offset(rect.left + offset + rect.height, rect.bottom),
        stripePaint,
      );
    }
    canvas.restore();
  }

  void _drawPuddle(Canvas canvas, Rect rect, int remainingMs) {
    final opacity = (remainingMs / 2000.0).clamp(0.35, 1.0);
    final img = atlas?.puddleImage;
    if (img != null) {
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        rect.deflate(rect.width * 0.08),
        Paint()..color = Colors.white.withValues(alpha: opacity),
      );
      return;
    }
    final oval = Rect.fromCenter(
      center: rect.center.translate(0, rect.height * 0.1),
      width: rect.width * 0.72,
      height: rect.height * 0.42,
    );
    canvas.drawOval(
      oval,
      Paint()..color = AppColors.puddleFill.withValues(alpha: opacity),
    );
    canvas.drawOval(
      oval,
      Paint()
        ..color = AppColors.puddleRim.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  void _drawItem(Canvas canvas, Rect rect, UiItemRenderData item) {
    if (item.collected) {
      // Subtle collected check dot so player sees visited shelf
      final dot = Paint()..color = AppColors.mint.withValues(alpha: 0.45);
      canvas.drawCircle(rect.center, rect.width * 0.12, dot);
      return;
    }

    final drawn = _drawAtlasSprite(canvas, item.assetKey, rect, scale: 0.76);
    if (!drawn) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.deflate(rect.width * 0.22),
          Radius.circular(rect.width * 0.14),
        ),
        Paint()..color = AppColors.goldLight,
      );
    }

    // Numbered gold ID badge at top-right (1..7)
    final badgeSize = math.max(12.0, rect.width * 0.34);
    final badgeRect = Rect.fromLTWH(
      rect.right - badgeSize - 1,
      rect.top + 1,
      badgeSize,
      badgeSize,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(badgeRect, Radius.circular(badgeSize * 0.24)),
      Paint()..color = AppColors.gold,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: '${item.id}',
        style: TextStyle(
          color: AppColors.ink,
          fontSize: math.max(8.0, badgeSize * 0.68),
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        badgeRect.center.dx - tp.width / 2,
        badgeRect.center.dy - tp.height / 2,
      ),
    );
  }

  void _drawExitPortal(Canvas canvas, Rect rect) {
    if (snapshot.allItemsCollected) {
      final openImg = atlas?.openPortals[snapshot.exitAssetKey];
      if (openImg != null) {
        canvas.drawImageRect(
          openImg,
          Rect.fromLTWH(
              0, 0, openImg.width.toDouble(), openImg.height.toDouble()),
          rect.deflate(rect.width * 0.08),
          Paint()..filterQuality = FilterQuality.medium,
        );
        return;
      }
    }
    final drawn =
        _drawAtlasSprite(canvas, snapshot.exitAssetKey, rect, scale: 0.86);
    if (!drawn) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.deflate(rect.width * 0.16),
          Radius.circular(rect.width * 0.14),
        ),
        Paint()
          ..color = snapshot.allItemsCollected
              ? AppColors.mint
              : const Color(0xFF335562),
      );
    }
  }

  void _drawExitFlagBadge(Canvas canvas, Rect rect, bool ready) {
    final flagSize = math.max(9.0, rect.width * 0.24);
    final origin = Offset(rect.right - flagSize - 2, rect.top + 2);
    final polePaint = Paint()
      ..color = ready ? AppColors.mint : AppColors.gold
      ..strokeWidth = 1.6;
    canvas.drawLine(
      origin,
      origin.translate(0, flagSize),
      polePaint,
    );
    final flag = Path()
      ..moveTo(origin.dx, origin.dy)
      ..lineTo(origin.dx + flagSize * 0.85, origin.dy + flagSize * 0.28)
      ..lineTo(origin.dx, origin.dy + flagSize * 0.56)
      ..close();
    canvas.drawPath(
      flag,
      Paint()..color = ready ? AppColors.mint : AppColors.gold,
    );
  }

  void _drawGhost(
    Canvas canvas,
    Rect rect,
    UiGhostRenderData ghost, {
    required double progress,
  }) {
    if (ghost.type == UiGhostType.invisible && !ghost.visible) {
      // Shimmer ring when invisible & not lit by flashlight
      final shimmer = atlas?.shimmerImage;
      if (shimmer != null) {
        canvas.drawImageRect(
          shimmer,
          Rect.fromLTWH(
              0, 0, shimmer.width.toDouble(), shimmer.height.toDouble()),
          rect.deflate(rect.width * 0.1),
          Paint()..color = Colors.white.withValues(alpha: 0.72),
        );
      } else {
        canvas.drawCircle(
          rect.center,
          rect.width * 0.3,
          Paint()
            ..color = AppColors.ghostPurple.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      }
      return;
    }

    final key = '${ghost.type.spriteId} · ${ghost.facing.atlasFacing}';
    final animate = !reduceMotion && !snapshot.isPaused;
    final walking = progress < 1;
    final walkPhase =
        animate && walking ? math.sin(progress * math.pi * 2) : 0.0;
    final hover = animate && !walking
        ? -rect.height *
            .12 *
            (.5 - .5 * math.cos(ghostIdlePhase * math.pi * 2))
        : 0.0;
    final drawn = _drawAtlasSprite(canvas, key, rect.shift(Offset(0, hover)),
        scale: 1.06, walkStride: walkPhase, walkFacing: ghost.facing);
    if (!drawn) {
      canvas.drawCircle(
        rect.center,
        rect.width * 0.34,
        Paint()..color = AppColors.ghostPurple.withValues(alpha: 0.88),
      );
    }

    if (ghost.mode == UiGhostMode.alert || ghost.mode == UiGhostMode.chase) {
      final preparing = ghost.mode == UiGhostMode.alert;
      final center =
          Offset(rect.center.dx, rect.top + hover + rect.height * .07);
      final height = math.max(12.0, rect.height * (preparing ? .39 : .30));
      final marker = RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: height * .68, height: height),
        Radius.circular(height * .20),
      );
      canvas.drawRRect(marker, Paint()..color = const Color(0xff582942));
      canvas.drawRRect(
          marker,
          Paint()
            ..color = preparing ? AppColors.goldLight : AppColors.dangerRed
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2);
      final ink = Paint()
        ..color = preparing ? AppColors.goldLight : Colors.white;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: center.translate(0, -height * .10),
              width: height * .16,
              height: height * .39),
          Radius.circular(height * .06),
        ),
        ink,
      );
      canvas.drawCircle(center.translate(0, height * .25), height * .085, ink);
    }
  }

  void _drawPlayer(Canvas canvas, Rect rect, double progress) {
    if (defeatProgress case final defeat?) {
      _drawPlayerDefeat(canvas, rect, defeat);
      return;
    }
    // Ground indicator ring under Linh's feet (GDD §3)
    _drawTileFrame(canvas, rect, AppColors.playerHighlight);

    final victory = victoryProgress ?? 0;
    final celebrating = victory > 0 && victory < 1;
    final bounce = celebrating ? math.sin(victory * math.pi * 2).abs() : 0.0;
    final facing =
        celebrating ? UiDirection.down : playerFacing ?? snapshot.playerFacing;
    final key = UiAssets.playerAtlasKey(facing.atlasFacing);
    final walk = playerPosition == null
        ? (progress > 0 && progress < 1 ? progress : null)
        : playerWalkCycle;
    final stride =
        walk == null || reduceMotion ? 0.0 : math.sin(walk * math.pi * 2);
    final idle = walk == null && !snapshot.isPaused && !reduceMotion;
    final breath =
        idle ? .5 - .5 * math.cos(ghostIdlePhase * math.pi * 2) : 0.0;
    final body =
        rect.shift(Offset(0, -rect.height * (.024 * breath + .43 * bounce)));
    final drawn = _drawAtlasSprite(canvas, key, body,
        scale: .96,
        verticalStretch: 1 + .045 * breath,
        walkStride: stride,
        walkFacing: facing);
    if (!drawn) {
      canvas.drawCircle(
        rect.center,
        rect.width * 0.34,
        Paint()..color = AppColors.mint,
      );
    }
    if (celebrating) _drawVictorySparks(canvas, rect, victory);
  }

  void _drawPlayerDefeat(Canvas canvas, Rect tile, double progress) {
    final recoil = reduceMotion
        ? 1.0
        : const Interval(.12, .44, curve: Curves.easeOut).transform(progress);
    final fall = reduceMotion
        ? 1.0
        : const Interval(.36, .80, curve: Curves.easeInOut).transform(progress);
    final facing = playerFacing ?? snapshot.playerFacing;
    final direction = facing == UiDirection.left ? 1.0 : -1.0;
    final tileAtImpact = tile.shift(Offset(
      direction * tile.width * .26 * recoil,
      tile.height * .18 * fall,
    ));
    final pivot = tileAtImpact.center.translate(0, tileAtImpact.height * .25);
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(direction * math.pi * .48 * fall);
    canvas.translate(-pivot.dx, -pivot.dy);
    final sheet = atlas?.linhDemonRecoil;
    if (sheet != null && recoil > 0) {
      _drawSheetFrame(canvas, sheet, 2, 1, recoil < .58 ? 0 : 1,
          tileAtImpact.inflate(tile.width * .08));
    } else if (!_drawAtlasSprite(
      canvas,
      UiAssets.playerAtlasKey(facing.atlasFacing),
      tileAtImpact,
      scale: .96,
    )) {
      canvas.drawOval(tileAtImpact.deflate(tile.width * .28),
          Paint()..color = AppColors.mint);
    }
    canvas.restore();
  }

  void _drawDemonLunge(Canvas canvas, Rect tile, double progress) {
    final morph = reduceMotion
        ? 1.0
        : const Interval(.12, .75, curve: Curves.easeIn).transform(progress);
    final lunge = reduceMotion
        ? 0.0
        : const Interval(.55, .88, curve: Curves.easeIn).transform(progress);
    final body = tile
        .shift(Offset(0, tile.height * (-.42 + .63 * lunge)))
        .inflate(tile.width * (.15 + .75 * lunge));
    final sheet = atlas?.demonTransform;
    if (sheet != null) {
      _drawSheetFrame(canvas, sheet, 4, 2, (morph * 7).round(), body);
      return;
    }
    final center = body.center;
    canvas.drawOval(
        body.deflate(body.width * .17), Paint()..color = AppColors.inkDeep);
    final eyes = Paint()..color = const Color(0xffc0a4ff);
    for (final offset in [-.12, .12]) {
      canvas.drawCircle(
          center.translate(offset * body.width, -body.height * .1),
          body.width * .047,
          eyes);
    }
  }

  void _drawSheetFrame(Canvas canvas, ui.Image image, int columns, int rows,
      int frame, Rect target) {
    final width = image.width / columns;
    final height = image.height / rows;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(
          frame % columns * width, frame ~/ columns * height, width, height),
      target,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  void _drawVictorySparks(Canvas canvas, Rect tile, double progress) {
    final origin = tile.center.translate(0, -tile.height * .23);
    final fade = math.sin(progress * math.pi);
    final paint = Paint();
    for (var i = 0; i < 9; i++) {
      final angle = i * math.pi * 2 / 9;
      final radius = tile.width * (.20 + .88 * progress);
      final center = origin + Offset(math.cos(angle), math.sin(angle)) * radius;
      final size = math.max(2.0, tile.width * (.08 + (i % 3) * .016)) * fade;
      paint.color = (i.isEven ? AppColors.goldLight : AppColors.mintSoft)
          .withValues(alpha: fade);
      canvas.drawPath(
          Path()
            ..moveTo(center.dx, center.dy - size)
            ..lineTo(center.dx + size * .35, center.dy - size * .28)
            ..lineTo(center.dx + size, center.dy)
            ..lineTo(center.dx + size * .35, center.dy + size * .28)
            ..lineTo(center.dx, center.dy + size)
            ..lineTo(center.dx - size * .35, center.dy + size * .28)
            ..lineTo(center.dx - size, center.dy)
            ..lineTo(center.dx - size * .35, center.dy - size * .28)
            ..close(),
          paint);
    }
  }

  bool _drawAtlasSprite(
    Canvas canvas,
    String key,
    Rect cellRect, {
    double scale = 1.0,
    double verticalStretch = 1,
    double walkStride = 0,
    UiDirection? walkFacing,
  }) {
    final image = atlas?.atlasImage;
    final entry = atlas?.sprites[key];
    if (image == null || entry == null) return false;

    final drawW = cellRect.width * scale;
    final drawH = cellRect.height * scale * verticalStretch;
    final anchorX = cellRect.left + cellRect.width * 0.5;
    final anchorY = cellRect.top + cellRect.height * entry.pivotY;
    final dst = Rect.fromLTWH(
      anchorX - drawW * entry.pivotX,
      anchorY - drawH * entry.pivotY,
      drawW,
      drawH,
    );
    final paint = Paint()..filterQuality = FilterQuality.medium;
    if (walkStride == 0) {
      canvas.drawImageRect(image, entry.rect, dst, paint);
    } else {
      final facing = walkFacing ?? snapshot.playerFacing;
      final side = facing == UiDirection.left || facing == UiDirection.right;
      final split = entry.pivotY - .15;
      final bob = -drawH * .045 * walkStride.abs();
      Rect slice(Rect area, double left, double top, double width,
              double height) =>
          Rect.fromLTWH(
              area.left + left * area.width,
              area.top + top * area.height,
              width * area.width,
              height * area.height);
      for (var leg = 0; leg < 2; leg++) {
        final stride = leg == 0 ? walkStride : -walkStride;
        final x = side ? drawW * .11 * stride : drawW * .025 * stride;
        final y = bob - drawH * .095 * math.max(0.0, stride);
        canvas.drawImageRect(
            image,
            slice(entry.rect, leg * .5, split, .5, 1 - split),
            slice(dst, leg * .5, split, .5, 1 - split).shift(Offset(x, y)),
            paint);
      }
      canvas.drawImageRect(image, slice(entry.rect, 0, 0, 1, split + .045),
          slice(dst, 0, 0, 1, split + .045).shift(Offset(0, bob)), paint);
    }
    return true;
  }

  void _drawWallBumpFlash(
    Canvas canvas,
    Rect cellRect,
    UiDirection dir,
    double intensity,
  ) {
    final paint = Paint()
      ..color =
          AppColors.wallHitFlash.withValues(alpha: intensity.clamp(0.0, 1.0))
      ..strokeWidth = math.max(3.0, cellRect.width * 0.12)
      ..strokeCap = StrokeCap.round;

    switch (dir) {
      case UiDirection.up:
        canvas.drawLine(cellRect.topLeft, cellRect.topRight, paint);
      case UiDirection.down:
        canvas.drawLine(cellRect.bottomLeft, cellRect.bottomRight, paint);
      case UiDirection.left:
        canvas.drawLine(cellRect.topLeft, cellRect.bottomLeft, paint);
      case UiDirection.right:
        canvas.drawLine(cellRect.topRight, cellRect.bottomRight, paint);
    }
  }

  // =========================================================================
  // Two-Phase Shift Helpers (with full vector fallbacks when art is absent)
  // =========================================================================

  void _drawFloorSku(Canvas canvas, Rect rect, UiFloorItem item) {
    _drawTileFrame(canvas, rect, AppColors.gold);
    final drawn = _drawAtlasSprite(canvas, item.sku, rect, scale: 0.78);
    if (!drawn) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(rect.width * 0.22),
            Radius.circular(rect.width * 0.14)),
        Paint()..color = AppColors.gold,
      );
    }
  }

  void _drawReturnOriginMarker(Canvas canvas, Rect rect) {
    final center = rect.center;
    final radius = rect.width * 0.42;
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = const Color(0x33F2A93B),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFF2A93B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    // Small return arrow glyph so cue is not color-only.
    final arrow = Path()
      ..moveTo(center.dx - radius * 0.3, center.dy)
      ..lineTo(center.dx + radius * 0.3, center.dy)
      ..moveTo(center.dx - radius * 0.05, center.dy - radius * 0.25)
      ..lineTo(center.dx - radius * 0.3, center.dy)
      ..lineTo(center.dx - radius * 0.05, center.dy + radius * 0.25);
    canvas.drawPath(
      arrow,
      Paint()
        ..color = const Color(0xFFFFE1A8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawWishOnFloor(Canvas canvas, Rect rect, String wishId) {
    final ring = atlas?.wishPickupRing;
    if (ring != null) {
      canvas.drawImageRect(
        ring,
        Rect.fromLTWH(0, 0, ring.width.toDouble(), ring.height.toDouble()),
        rect.inflate(rect.width * 0.06),
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      canvas.drawCircle(
        rect.center,
        rect.width * 0.42,
        Paint()
          ..color = const Color(0xFFF5B749)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }
    final wishImg = atlas?.wishes[wishId];
    if (wishImg != null) {
      canvas.drawImageRect(
        wishImg,
        Rect.fromLTWH(
            0, 0, wishImg.width.toDouble(), wishImg.height.toDouble()),
        rect.deflate(rect.width * 0.1),
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      final c = rect.center;
      final r = rect.width * 0.24;
      final diamond = Path()
        ..moveTo(c.dx, c.dy - r)
        ..lineTo(c.dx + r, c.dy)
        ..lineTo(c.dx, c.dy + r)
        ..lineTo(c.dx - r, c.dy)
        ..close();
      canvas.drawPath(diamond, Paint()..color = const Color(0xFFFFD873));
    }
  }

  void _drawLivingCustomerBehindCounter(
    Canvas canvas,
    Rect exitRect,
    String customerId,
  ) {
    // Positioned behind E (above counter top) without occupying a walkable cell.
    final dst = exitRect.shift(Offset(0, -exitRect.height * 0.46));
    final sheet = atlas?.customers[customerId];
    if (sheet != null) {
      final frame = (!reduceMotion && ghostIdlePhase >= 0.5) ? 1 : 0;
      final cellW = sheet.width / 2.0;
      final src = Rect.fromLTWH(
        frame * cellW,
        0,
        cellW,
        sheet.height.toDouble(),
      );
      canvas.drawImageRect(
        sheet,
        src,
        dst.inflate(exitRect.width * 0.14),
        Paint()..filterQuality = FilterQuality.medium,
      );
      return;
    }
    // Vector fallback silhouette
    canvas.drawCircle(
      dst.center,
      exitRect.width * 0.28,
      Paint()..color = const Color(0xFF3E6375),
    );
    canvas.drawCircle(
      dst.center,
      exitRect.width * 0.28,
      Paint()
        ..color = const Color(0xFFD6EEF2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  void _drawTwoPhaseGhostSheet(
    Canvas canvas,
    Rect rect,
    String ghostId,
    UiDirection facing, {
    required int row,
    required double opacity,
    required bool alert,
  }) {
    final sheet = atlas?.twoPhaseGhosts[ghostId];
    if (sheet != null) {
      final col = switch (facing) {
        UiDirection.down => 0,
        UiDirection.up => 1,
        UiDirection.left => 2,
        UiDirection.right => 3,
      };
      final cellW = sheet.width / 4.0;
      final cellH = sheet.height / 3.0;
      final src = Rect.fromLTWH(col * cellW, row * cellH, cellW, cellH);
      final bob = reduceMotion
          ? 0.0
          : math.sin(ghostIdlePhase * math.pi * 2) * rect.height * 0.04;
      final dst = rect
          .inflate(rect.width * 0.14)
          .shift(Offset(0, bob - rect.height * 0.1));
      canvas.drawImageRect(
        sheet,
        src,
        dst,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(255, 255, 255, opacity.clamp(0.0, 1.0)),
      );
    } else {
      canvas.drawCircle(
        rect.center,
        rect.width * 0.34,
        Paint()
          ..color = const Color(0xFF9F7CE8)
              .withValues(alpha: opacity.clamp(0.0, 1.0)),
      );
    }
    if (alert) {
      _drawGhostAlertBurst(canvas, rect);
    }
  }

  void _drawGhostAlertBurst(Canvas canvas, Rect rect) {
    final badgeRect = Rect.fromCenter(
      center: Offset(rect.center.dx, rect.top - rect.height * 0.12),
      width: rect.width * 0.52,
      height: rect.width * 0.52,
    );
    final burst = atlas?.ghostAlertBurst;
    if (burst != null) {
      canvas.drawImageRect(
        burst,
        Rect.fromLTWH(0, 0, burst.width.toDouble(), burst.height.toDouble()),
        badgeRect,
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      canvas.drawCircle(
        badgeRect.center,
        badgeRect.width * 0.45,
        Paint()..color = const Color(0xCCF2A93B),
      );
    }
    final tp = TextPainter(
      text: TextSpan(
        text: '!',
        style: TextStyle(
          color: const Color(0xFF0A141A),
          fontSize: badgeRect.width * 0.62,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        badgeRect.center.dx - tp.width / 2,
        badgeRect.center.dy - tp.height / 2,
      ),
    );
  }

  void _drawLiberationParticles(Canvas canvas, Rect rect) {
    final particles = atlas?.liberationParticlesAtlas;
    if (particles != null) {
      final frame = ((ghostIdlePhase * 4).floor()).clamp(0, 3);
      final cellW = particles.width / 4.0;
      canvas.drawImageRect(
        particles,
        Rect.fromLTWH(frame * cellW, 0, cellW, particles.height.toDouble()),
        rect.inflate(rect.width * 0.35),
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      canvas.drawCircle(
        rect.center,
        rect.width * 0.48,
        Paint()
          ..color = const Color(0x88E5F7FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }
  }

  void _drawTwoPhaseLighting(Canvas canvas, Rect boardRect) {
    if (snapshot.phase == UiShiftPhase.normal || snapshot.demonMorphActive) {
      final img = atlas?.lightingNormal;
      if (img != null) {
        canvas.drawImageRect(
          img,
          Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
          boardRect,
          Paint()
            ..filterQuality = FilterQuality.low
            ..color = const Color.fromRGBO(255, 255, 255, 0.38),
        );
      } else {
        canvas.drawRect(
          boardRect,
          Paint()..color = const Color(0x16EAF9FF),
        );
      }
    } else {
      final img = atlas?.lightingHaunted;
      if (img != null) {
        canvas.drawImageRect(
          img,
          Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
          boardRect,
          Paint()
            ..filterQuality = FilterQuality.low
            ..color = const Color.fromRGBO(255, 255, 255, 0.65),
        );
      } else {
        final grad = const RadialGradient(
          colors: <Color>[Color(0x0007121E), Color(0x66120B24)],
        ).createShader(boardRect);
        canvas.drawRect(boardRect, Paint()..shader = grad);
      }
    }
  }

  void _drawDemonTransformSequence(
    Canvas canvas,
    Rect boardRect,
    Rect exitRect,
    Rect playerRect,
    double progress,
  ) {
    // 8-frame demon_counter_transform.png (4x2 of 256x256) behind E.
    final demonSheet = atlas?.demonTransform;
    final demonDst = exitRect
        .shift(Offset(0, -exitRect.height * 0.42))
        .inflate(exitRect.width * (0.2 + 0.35 * progress));
    if (demonSheet != null) {
      final frame = (progress * 8).floor().clamp(0, 7);
      final col = frame % 4;
      final row = frame ~/ 4;
      final cellW = demonSheet.width / 4.0;
      final cellH = demonSheet.height / 2.0;
      canvas.drawImageRect(
        demonSheet,
        Rect.fromLTWH(col * cellW, row * cellH, cellW, cellH),
        demonDst,
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      canvas.drawCircle(
        demonDst.center,
        demonDst.width * 0.36,
        Paint()..color = const Color(0xCC2B0B2E),
      );
    }

    // 2-frame linh_demon_recoil.png (2x1 of 256x256) recoiling at Linh's cell.
    final recoilSheet = atlas?.linhDemonRecoil;
    if (recoilSheet != null) {
      final rFrame = progress < 0.45 ? 0 : 1;
      final cellW = recoilSheet.width / 2.0;
      canvas.drawImageRect(
        recoilSheet,
        Rect.fromLTWH(rFrame * cellW, 0, cellW, recoilSheet.height.toDouble()),
        playerRect.inflate(playerRect.width * 0.12),
        Paint()..filterQuality = FilterQuality.medium,
      );
    }

    // Final silhouette lunge matte sweeping over board (0.55..1.0).
    if (progress > 0.5) {
      final lungeAlpha = ((progress - 0.5) * 2.0).clamp(0.0, 1.0);
      final matte = atlas?.demonLungeMatte;
      if (matte != null) {
        canvas.drawImageRect(
          matte,
          Rect.fromLTWH(0, 0, matte.width.toDouble(), matte.height.toDouble()),
          boardRect,
          Paint()
            ..filterQuality = FilterQuality.medium
            ..color = Color.fromRGBO(255, 255, 255, lungeAlpha),
        );
      } else {
        canvas.drawRect(
          boardRect,
          Paint()
            ..color = const Color(0xFF0A0514)
                .withValues(alpha: lungeAlpha * 0.85),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant MazeBoardPainter oldDelegate) {
    return oldDelegate.snapshot != snapshot ||
        oldDelegate.atlas != atlas ||
        oldDelegate.moveLerp != moveLerp ||
        oldDelegate.playerPosition != playerPosition ||
        oldDelegate.playerFacing != playerFacing ||
        oldDelegate.playerWalkCycle != playerWalkCycle ||
        oldDelegate.victoryProgress != victoryProgress ||
        oldDelegate.defeatProgress != defeatProgress ||
        oldDelegate.ghostElapsedMs != ghostElapsedMs ||
        oldDelegate.ghostIdlePhase != ghostIdlePhase ||
        oldDelegate.wallBumpDirection != wallBumpDirection ||
        oldDelegate.wallBumpIntensity != wallBumpIntensity ||
        oldDelegate.reduceMotion != reduceMotion;
  }
}
