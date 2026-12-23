import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Security-camera effects shared by every screen.
abstract final class CameraFx {
  /// Looping effects never settle, so widget tests switch them off.
  static bool ambient = true;

  /// The shell feeds the in-game "reduce motion" setting into [MediaQuery].
  static bool moves(BuildContext context) =>
      ambient && !MediaQuery.disableAnimationsOf(context);

  static ui.Image? _grain;
  static ui.Image? _lines;

  /// One small tile of grey static, repeated and shifted to fill any area.
  static ui.Image get grain => _grain ??= _record(96, 96, (canvas) {
    final random = math.Random(15);
    final buckets = List.generate(5, (_) => <Offset>[]);
    for (var y = 0; y < 96; y++) {
      for (var x = 0; x < 96; x++) {
        buckets[random.nextInt(5)].add(Offset(x + .5, y + .5));
      }
    }
    const greys = [0xFF0D1F27, 0xFF1D3842, 0xFF35525C, 0xFF6E8D93, 0xFFBFD5D2];
    for (final (i, points) in buckets.indexed) {
      canvas.drawPoints(
        ui.PointMode.points,
        points,
        Paint()
          ..color = Color(greys[i])
          ..strokeWidth = 1,
      );
    }
  });

  static ui.Image get lines => _lines ??= _record(1, 4, (canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 3, 1, 1),
      Paint()..color = const Color(0xFF0A1B24),
    );
  });

  static ui.Image _record(int w, int h, void Function(Canvas) draw) {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder));
    final picture = recorder.endRecording();
    final image = picture.toImageSync(w, h);
    picture.dispose();
    return image;
  }
}

/// Rebuilds its painter a few times per second instead of every frame.
class _Flicker extends StatefulWidget {
  const _Flicker({
    required this.moving,
    required this.interval,
    required this.builder,
  });

  final bool moving;
  final Duration interval;
  final Widget Function(ValueNotifier<int> tick) builder;

  @override
  State<_Flicker> createState() => _FlickerState();
}

class _FlickerState extends State<_Flicker> {
  final _tick = ValueNotifier(0);
  Timer? _timer;

  void _sync() {
    _timer?.cancel();
    _timer = widget.moving
        ? Timer.periodic(widget.interval, (_) => _tick.value++)
        : null;
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _Flicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.moving != widget.moving) _sync();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_tick);
}

/// TV static, used for cameras without a signal and for cuts between feeds.
class CameraStatic extends StatelessWidget {
  const CameraStatic({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: _Flicker(
        moving: CameraFx.moves(context),
        interval: const Duration(milliseconds: 80),
        builder: (tick) => CustomPaint(
          painter: _StaticPainter(tick),
          child: const SizedBox.expand(),
        ),
      ),
    ),
  );
}

class _StaticPainter extends CustomPainter {
  _StaticPainter(this.tick) : super(repaint: tick);

  final ValueNotifier<int> tick;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(tick.value);
    final matrix = Matrix4.identity()
      ..translateByDouble(
        random.nextInt(96) * 2.0,
        random.nextInt(96) * 2.0,
        0,
        1,
      )
      ..scaleByDouble(2, 2, 1, 1);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.ImageShader(
          CameraFx.grain,
          TileMode.repeated,
          TileMode.repeated,
          matrix.storage,
        ),
    );
    // Two brighter tearing bands drift through the noise.
    final band = Paint()..color = const Color(0x40E9F4E9);
    for (var i = 0; i < 2; i++) {
      final y = random.nextDouble() * size.height;
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, 2 + random.nextDouble() * 7),
        band,
      );
    }
  }

  @override
  bool shouldRepaint(_StaticPainter oldDelegate) => tick != oldDelegate.tick;
}

/// Scan lines and a slow bright band rolling down the picture.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, this.rolling = true});

  final bool rolling;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with SingleTickerProviderStateMixin {
  late final _roll = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    if (!widget.rolling || !CameraFx.moves(context)) {
      _roll.stop();
    } else if (!_roll.isAnimating) {
      _roll.repeat();
    }
  }

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(child: CustomPaint(painter: _ScanLines())),
        if (widget.rolling && CameraFx.moves(context))
          LayoutBuilder(
            builder: (context, box) => AnimatedBuilder(
              animation: _roll,
              builder: (_, child) => Transform.translate(
                offset: Offset(0, (box.maxHeight + 120) * _roll.value - 120),
                child: child,
              ),
              child: const Align(
                alignment: Alignment.topCenter,
                child: RepaintBoundary(
                  child: SizedBox(
                    width: double.infinity,
                    height: 120,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x00E9F4E9),
                            Color(0x17E9F4E9),
                            Color(0x00E9F4E9),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _ScanLines extends CustomPainter {
  const _ScanLines();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..color = const Color(0x2E000000)
      ..shader = ui.ImageShader(
        CameraFx.lines,
        TileMode.repeated,
        TileMode.repeated,
        Matrix4.identity().storage,
      ),
  );

  @override
  bool shouldRepaint(_ScanLines oldDelegate) => false;
}

/// "● CAM 01" with an optional clock on the other side.
class CameraTag extends StatelessWidget {
  const CameraTag({
    super.key,
    required this.name,
    this.trailing,
    this.size = 14,
  });

  final String name;
  final Widget? trailing;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _Flicker(
        moving: CameraFx.moves(context),
        interval: const Duration(milliseconds: 700),
        builder: (tick) => ValueListenableBuilder(
          valueListenable: tick,
          builder: (_, value, __) => Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.dangerRed.withValues(
                alpha: value.isEven ? 1 : .25,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 7),
      Expanded(
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.metric(size, color: AppColors.paper),
        ),
      ),
      if (trailing != null) trailing!,
    ],
  );
}

/// The store clock, stuck in the small hours and still counting.
class CameraClock extends StatelessWidget {
  const CameraClock({super.key});

  static final _since = Stopwatch()..start();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: _Flicker(
      moving: CameraFx.moves(context),
      interval: const Duration(seconds: 1),
      builder: (tick) => ValueListenableBuilder(
        valueListenable: tick,
        builder: (_, __, ___) {
          final t = 2 * 3600 + 47 * 60 + 13 + _since.elapsed.inSeconds;
          String two(int n) => '${n % 60}'.padLeft(2, '0');
          return Text(
            '0${t ~/ 3600 % 6}:${two(t ~/ 60)}:${two(t)}',
            style: AppTypography.metric(14, color: AppColors.paper),
          );
        },
      ),
    ),
  );
}

/// Viewfinder corners around the live picture.
class CameraBrackets extends CustomPainter {
  const CameraBrackets({this.color = AppColors.paper, this.inset = 6});

  final Color color;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(inset);
    final pen = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    const l = 24.0;
    for (final (corner, dx, dy) in [
      (r.topLeft, l, l),
      (r.topRight, -l, l),
      (r.bottomLeft, l, -l),
      (r.bottomRight, -l, -l),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx + dx, corner.dy)
          ..lineTo(corner.dx, corner.dy)
          ..lineTo(corner.dx, corner.dy + dy),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(CameraBrackets oldDelegate) =>
      color != oldDelegate.color || inset != oldDelegate.inset;
}

/// Game title that loses sync for a moment every few seconds.
class GlitchText extends StatefulWidget {
  const GlitchText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  State<GlitchText> createState() => _GlitchTextState();
}

class _GlitchTextState extends State<GlitchText> {
  final _random = math.Random();
  Timer? _timer;
  double _split = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (!CameraFx.moves(context)) {
      _split = 0;
      return;
    }
    _timer = Timer(Duration(milliseconds: 2600 + _random.nextInt(4200)), () {
      var beat = 0;
      _timer = Timer.periodic(const Duration(milliseconds: 55), (timer) {
        final done = ++beat > 5;
        setState(() => _split = done ? 0 : 2 + _random.nextDouble() * 5);
        if (done) _schedule();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = Text(widget.text, style: widget.style);
    if (_split == 0) return label;
    Widget ghost(Color color, double dx) => ExcludeSemantics(
      child: Transform.translate(
        offset: Offset(dx, 0),
        child: Text(widget.text, style: widget.style.copyWith(color: color)),
      ),
    );
    return Stack(
      children: [
        ghost(AppColors.dangerRed, -_split),
        ghost(const Color(0xFF5CE1E6), _split),
        Transform.translate(offset: Offset(_split * .3, 0), child: label),
      ],
    );
  }
}

/// The paper-white bar that crosses the picture when a feed drops.
class SignalBand extends StatefulWidget {
  const SignalBand({super.key, required this.text});

  final String text;

  @override
  State<SignalBand> createState() => _SignalBandState();
}

class _SignalBandState extends State<SignalBand>
    with SingleTickerProviderStateMixin {
  late final _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_in.isCompleted || _in.isAnimating) return;
    if (CameraFx.moves(context)) {
      _in.forward();
    } else {
      _in.value = 1;
    }
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _in,
    builder: (_, child) {
      final left = 1 - _in.value;
      return Transform.translate(
        offset: Offset(math.sin(_in.value * 47) * 26 * left, 0),
        child: Transform.scale(scaleY: 1 + left * 1.6, child: child),
      );
    },
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(
          top: BorderSide(color: AppColors.dangerRed, width: 6),
          bottom: BorderSide(color: AppColors.mint, width: 6),
        ),
      ),
      child: Text(
        widget.text,
        textAlign: TextAlign.center,
        style: AppTypography.heading(28, color: AppColors.inkDeep),
      ),
    ),
  );
}

/// A burst of static whenever [feed] changes, like switching cameras.
class CameraCut extends StatefulWidget {
  const CameraCut({super.key, required this.feed, required this.child});

  final Object feed;
  final Widget child;

  @override
  State<CameraCut> createState() => _CameraCutState();
}

class _CameraCutState extends State<CameraCut>
    with SingleTickerProviderStateMixin {
  late final _cut = AnimationController(
    vsync: this,
    value: 1,
    duration: const Duration(milliseconds: 300),
  );

  @override
  void didUpdateWidget(covariant CameraCut oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feed != widget.feed && CameraFx.moves(context)) {
      _cut.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _cut.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.child,
      AnimatedBuilder(
        animation: _cut,
        child: const CameraStatic(),
        builder: (_, child) => _cut.value == 1
            ? const SizedBox.shrink()
            : IgnorePointer(
                child: Opacity(
                  opacity: 1 - Curves.easeIn.transform(_cut.value),
                  child: child,
                ),
              ),
      ),
    ],
  );
}
