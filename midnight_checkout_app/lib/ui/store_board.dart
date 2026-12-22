import 'dart:convert';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

const artRoot = 'assets/';
typedef Cell = ({int row, int col});
typedef BoardActor = ({Cell cell, String atlasKey, bool visible});

class BoardArt {
  BoardArt._(this.images, this.regions);
  final Map<String, ui.Image> images;
  final Map<String, dynamic> regions;

  static Future<BoardArt> load(AssetBundle bundle) async {
    const atlas = 'sprites/store_atlas';
    final regions =
        jsonDecode(await bundle.loadString('$artRoot$atlas.json'))
            as Map<String, dynamic>;
    final images = <String, ui.Image>{};
    try {
      for (final name in [
        atlas,
        for (final type in ['basic', 'variant', 'checkpoint', 'exit', 'start'])
          'environment/floors/floor_$type',
        for (int i = 0; i < 16; i++)
          'environment/walls/wall_mask_${i.toString().padLeft(2, '0')}',
        'vfx/interaction/invisible_shimmer',
        'vfx/interaction/puddle',
        for (final exit in ['register', 'hatch', 'bell'])
          'interactables/portals/${exit}_open',
        'ui/icons/icon_flag',
        'ui/icons/icon_check',
      ]) {
        final bytes = await bundle.load('$artRoot$name.png');
        final codec = await ui.instantiateImageCodec(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        );
        try {
          images[name] = (await codec.getNextFrame()).image;
        } finally {
          codec.dispose();
        }
      }
      return BoardArt._(images, regions);
    } catch (_) {
      for (final image in images.values) {
        image.dispose();
      }
      rethrow;
    }
  }

  void dispose() {
    for (final image in images.values) {
      image.dispose();
    }
  }
}

class StoreBoardPainter extends CustomPainter {
  const StoreBoardPainter({
    required this.art,
    required this.rows,
    required this.itemKeys,
    required this.collected,
    required this.exitKey,
    required this.actors,
    required this.vision,
    required this.beam,
    required this.puddles,
    required this.exitOpen,
    required this.chilled,
  });
  final BoardArt art;
  final List<String> rows, itemKeys;
  final Set<String> collected;
  final String exitKey;
  final List<BoardActor> actors;
  final Set<Cell> vision, beam, puddles;
  final bool chilled, exitOpen;

  @override
  void paint(Canvas canvas, Size size) => paintFrame(canvas, size, actors, 1);

  void paintFrame(
    Canvas canvas,
    Size size,
    List<BoardActor> previous,
    double progress,
  ) {
    final q = size.shortestSide / rows.length;
    final brush = Paint()..filterQuality = FilterQuality.medium;
    Rect tile(Cell p) => Rect.fromLTWH((p.col - 1) * q, (p.row - 1) * q, q, q);
    bool wall(int r, int c) =>
        r >= 0 &&
        r < rows.length &&
        c >= 0 &&
        c < rows[r].length &&
        rows[r][c] == '#';
    void draw(String key, Rect dst) {
      final image = art.images[key]!;
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        dst,
        brush,
      );
    }

    void sprite(String key, Rect dst, {bool actor = false}) {
      final entry = art.regions[key] as Map;
      final rect = (entry['rect'] as List).cast<num>();
      final pivot = (entry['pivot'] as List).cast<num>();
      final src = Rect.fromLTWH(
        rect[0].toDouble(),
        rect[1].toDouble(),
        rect[2].toDouble(),
        rect[3].toDouble(),
      );
      if (actor) {
        final w = dst.width, h = w * src.height / src.width;
        dst = Rect.fromLTWH(
          dst.center.dx - w * pivot[0],
          dst.bottom - h * pivot[1],
          w,
          h,
        );
      }
      canvas.drawImageRect(art.images['sprites/store_atlas']!, src, dst, brush);
    }

    Rect? exit;
    for (var r = 0; r < rows.length; r++) {
      for (var c = 0; c < rows[r].length; c++) {
        final p = (row: r + 1, col: c + 1), ch = rows[r][c];
        final dst = tile(p), item = int.tryParse(ch);
        final floor = switch (ch) {
          'S' => 'start',
          'E' => 'exit',
          _ when item != null => 'checkpoint',
          _ => 'basic',
        };
        draw('environment/floors/floor_$floor', dst);
        if (ch == '#') {
          final mask =
              (wall(r - 1, c) ? 1 : 0) +
              (wall(r, c + 1) ? 2 : 0) +
              (wall(r + 1, c) ? 4 : 0) +
              (wall(r, c - 1) ? 8 : 0);
          draw(
            'environment/walls/wall_mask_${mask.toString().padLeft(2, '0')}',
            dst,
          );
          if (mask == 5) sprite('stock_${chilled ? 'chilled' : 'dry'}_v', dst);
        }
        if (puddles.contains(p)) draw('vfx/interaction/puddle', dst);
        if (vision.contains(p))
          canvas.drawRect(dst, Paint()..color = const Color(0x66794499));
        if (beam.contains(p))
          canvas.drawRect(dst, Paint()..color = const Color(0x66ffe59a));
        if (item != null) {
          final key = itemKeys[item - 1];
          if (collected.contains(key)) {
            draw('ui/icons/icon_check', dst.deflate(q * .13));
          } else {
            sprite(key, dst.deflate(q * .09));
            final label = TextPainter(
              text: TextSpan(
                text: ch,
                style: TextStyle(
                  fontSize: q * .26,
                  color: Colors.black,
                  backgroundColor: Colors.amber,
                ),
              ),
              textDirection: TextDirection.ltr,
            )..layout();
            label.paint(canvas, dst.topRight - Offset(label.width, 0));
          }
        }
        if (ch == 'E') {
          exit = dst;
          if (exitOpen && exitKey != 'office') {
            draw('interactables/portals/${exitKey}_open', dst);
          } else {
            sprite(exitKey, dst);
          }
        }
      }
    }
    for (var i = 0; i < actors.length; i++) {
      final actor = actors[i];
      final end = tile(actor.cell);
      final dst = i < previous.length
          ? Rect.lerp(tile(previous[i].cell), end, progress)!
          : end;
      if (actor.visible) {
        sprite(actor.atlasKey, dst, actor: true);
      } else {
        draw('vfx/interaction/invisible_shimmer', dst);
      }
    }
    if (exit != null)
      draw(
        'ui/icons/icon_flag',
        Rect.fromLTWH(exit.right - q * .46, exit.top, q * .46, q * .46),
      );
  }

  @override
  bool shouldRepaint(StoreBoardPainter old) =>
      old.art != art ||
      old.rows != rows ||
      old.actors != actors ||
      old.collected != collected ||
      old.vision != vision ||
      old.beam != beam ||
      old.puddles != puddles ||
      old.exitKey != exitKey ||
      old.itemKeys != itemKeys ||
      old.chilled != chilled ||
      old.exitOpen != exitOpen;
}

// Only committed cell changes trigger interpolation. HUD clock updates can
// rebuild this widget without restarting a step or dispatching another turn.
class AnimatedStoreBoard extends StatefulWidget {
  const AnimatedStoreBoard({
    super.key,
    required this.board,
    required this.duration,
  });
  final StoreBoardPainter board;
  final Duration duration;
  @override
  State<AnimatedStoreBoard> createState() => _AnimatedStoreBoardState();
}

class _AnimatedStoreBoardState extends State<AnimatedStoreBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController progress = AnimationController(
    vsync: this,
    value: 1,
  );
  late List<BoardActor> previous = widget.board.actors;
  @override
  void didUpdateWidget(AnimatedStoreBoard old) {
    super.didUpdateWidget(old);
    final before = old.board.actors, after = widget.board.actors;
    if (widget.duration == Duration.zero || before.length != after.length) {
      previous = after;
      progress.value = 1;
    } else if (List.generate(
      after.length,
      (i) => before[i].cell != after[i].cell,
    ).contains(true)) {
      previous = before;
      progress.duration = widget.duration;
      progress.forward(from: 0);
    }
  }

  @override
  void dispose() {
    progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _BoardFrame(widget.board, previous, progress));
}

class _BoardFrame extends CustomPainter {
  _BoardFrame(this.board, this.previous, this.progress)
    : super(repaint: progress);
  final StoreBoardPainter board;
  final List<BoardActor> previous;
  final Animation<double> progress;
  @override
  void paint(Canvas canvas, Size size) =>
      board.paintFrame(canvas, size, previous, progress.value);
  @override
  bool shouldRepaint(_BoardFrame old) =>
      board.shouldRepaint(old.board) || previous != old.previous;
}
