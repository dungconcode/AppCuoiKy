import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class ShiftControls extends StatefulWidget {
  const ShiftControls({
    super.key,
    required this.move,
    required this.aim,
    required this.light,
    required this.sprint,
    required this.waitTurn,
    required this.lightCount,
    required this.sprintCount,
    required this.lightOn,
  });
  final ValueChanged<AxisDirection>? move, aim;
  final VoidCallback? light, sprint, waitTurn;
  final int lightCount, sprintCount;
  final bool lightOn;
  @override
  State<ShiftControls> createState() => _ShiftControlsState();
}

class _ShiftControlsState extends State<ShiftControls> {
  bool holding = false;
  Widget direction(AxisDirection dir, IconData icon, String label) {
    final callback = holding ? widget.aim : widget.move;
    return IconButton(
      tooltip: holding ? 'Ngắm $label' : 'Đi $label',
      onPressed: callback == null ? null : () => callback(dir),
      icon: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final light = widget.light;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 144,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              direction(AxisDirection.up, Icons.arrow_upward, 'lên'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  direction(AxisDirection.left, Icons.arrow_back, 'trái'),
                  direction(AxisDirection.right, Icons.arrow_forward, 'phải'),
                ],
              ),
              direction(AxisDirection.down, Icons.arrow_downward, 'xuống'),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              button: true,
              label: 'Đèn pin ${widget.lightCount}/3',
              onTap: light,
              child: GestureDetector(
                excludeFromSemantics: true,
                onTap: light,
                onLongPressStart: widget.lightOn
                    ? (_) => setState(() => holding = true)
                    : null,
                onLongPressEnd: (_) => setState(() => holding = false),
                onLongPressCancel: () => setState(() => holding = false),
                child: _power(
                  Icons.flashlight_on,
                  'Đèn pin',
                  '${widget.lightCount}/3',
                  light != null,
                ),
              ),
            ),
            Semantics(
              button: true,
              enabled: widget.sprint != null,
              child: InkWell(
                onTap: widget.sprint,
                child: _power(
                  Icons.bolt,
                  'Tăng tốc',
                  '${widget.sprintCount}',
                  widget.sprint != null,
                ),
              ),
            ),
            Semantics(
              button: true,
              enabled: widget.waitTurn != null,
              child: InkWell(
                onTap: widget.waitTurn,
                child: _power(
                  Icons.hourglass_empty,
                  'Chờ',
                  '∞',
                  widget.waitTurn != null,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _power(IconData icon, String label, String count, bool enabled) =>
      Opacity(
        opacity: enabled ? 1 : .5,
        child: Container(
          width: 52,
          padding: const EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xad294b55),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
              Text(count),
            ],
          ),
        ),
      );
}

class ShiftFloor extends StatefulWidget {
  const ShiftFloor({
    super.key,
    required this.title,
    required this.details,
    required this.order,
    required this.metrics,
    required this.banner,
    required this.board,
    required this.controls,
    required this.move,
    required this.pause,
    required this.settings,
  });
  final String title, details, order, metrics, banner;
  final Widget board, controls;
  final ValueChanged<AxisDirection>? move;
  final VoidCallback pause, settings;
  @override
  State<ShiftFloor> createState() => _ShiftFloorState();
}

class _ShiftFloorState extends State<ShiftFloor> {
  Offset drag = Offset.zero;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      image: DecorationImage(
        image: AssetImage('assets/environment/floors/floor_basic.png'),
        repeat: ImageRepeat.repeat,
        scale: 4,
      ),
    ),
    child: SafeArea(
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  margin: const EdgeInsets.all(6),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xd133525b),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Cài đặt',
                            onPressed: widget.settings,
                            icon: const Icon(Icons.settings),
                          ),
                          IconButton(
                            tooltip: 'Tạm dừng',
                            onPressed: widget.pause,
                            icon: const Icon(Icons.pause),
                          ),
                        ],
                      ),
                      Text(widget.details),
                      Text(widget.order),
                      Text(widget.metrics),
                    ],
                  ),
                ),
                SizedBox.square(
                  dimension: math.min(box.maxWidth, box.maxHeight * .60),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (_) => drag = Offset.zero,
                    onPanUpdate: (e) => drag += e.delta,
                    onPanEnd: (_) {
                      if (drag.distance < 16) return;
                      widget.move?.call(
                        drag.dx.abs() > drag.dy.abs()
                            ? (drag.dx > 0
                                  ? AxisDirection.right
                                  : AxisDirection.left)
                            : (drag.dy > 0
                                  ? AxisDirection.down
                                  : AxisDirection.up),
                      );
                    },
                    child: widget.board,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(6),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xe12c4c55),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(widget.banner),
                ),
                SizedBox(width: double.infinity, child: widget.controls),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
