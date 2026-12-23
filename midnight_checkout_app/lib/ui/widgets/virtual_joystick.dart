import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

import '../board/grid_motion.dart';
import '../models/ui_models.dart';
import '../theme/app_theme.dart';
import 'mc_asset_image.dart';

class VirtualJoystick extends StatefulWidget {
  const VirtualJoystick({
    super.key,
    required this.diameter,
    required this.enabled,
    required this.aiming,
    required this.onInput,
    required this.onPulse,
  });
  final double diameter;
  final bool enabled, aiming;
  final ValueChanged<JoystickInput?> onInput;
  final ValueChanged<UiDirection> onPulse;

  @override
  State<VirtualJoystick> createState() => _VirtualJoystickState();
}

class _VirtualJoystickState extends State<VirtualJoystick> {
  final _axis = JoystickAxis();
  Offset _offset = Offset.zero;
  int? _pointer;

  void _update(PointerEvent event) {
    final middle = Offset(widget.diameter / 2, widget.diameter / 2);
    final raw = (event.localPosition - middle) / (widget.diameter * .32);
    final clamped = raw.distance > 1 ? raw / raw.distance : raw;
    final previous = _axis.value;
    final next = _axis.update(clamped);
    setState(() => _offset = clamped);
    if (next != previous) widget.onInput(next);
  }

  void _release() {
    _pointer = null;
    _axis.value = null;
    setState(() => _offset = Offset.zero);
    widget.onInput(null);
  }

  @override
  void didUpdateWidget(covariant VirtualJoystick oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _pointer != null) {
      _pointer = null;
      _axis.value = null;
      _offset = Offset.zero;
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.diameter, active = _pointer != null;
    // Square keys around a square knob that follows the thumb.
    final cell = d * .32, gap = d * .02;
    const keys = <(UiDirection, String, int, int)>[
      (UiDirection.up, 'up', 1, 0),
      (UiDirection.right, 'right', 2, 1),
      (UiDirection.down, 'down', 1, 2),
      (UiDirection.left, 'left', 0, 1),
    ];
    final held = _axis.value?.direction;
    return Semantics(
      label: widget.aiming ? 'Joystick ngắm đèn' : 'Joystick di chuyển',
      enabled: widget.enabled,
      customSemanticsActions: {
        if (widget.enabled)
          for (final direction in UiDirection.values)
            CustomSemanticsAction(label: 'Đi ${direction.viLabel}'): () =>
                widget.onPulse(direction),
      },
      child: Listener(
        key: const Key('virtual_joystick'),
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          if (!widget.enabled || _pointer != null) return;
          _pointer = event.pointer;
          _update(event);
        },
        onPointerMove: (event) {
          if (widget.enabled && event.pointer == _pointer) _update(event);
        },
        onPointerUp: (event) {
          if (event.pointer == _pointer) _release();
        },
        onPointerCancel: (event) {
          if (event.pointer == _pointer) _release();
        },
        child: AnimatedOpacity(
          opacity: widget.enabled
              ? (active
                    ? MovementConfig.activeOpacity
                    : MovementConfig.idleOpacity)
              : .42,
          duration: const Duration(milliseconds: 100),
          child: SizedBox.square(
            dimension: d,
            child: Stack(
              clipBehavior: Clip.none,
              fit: StackFit.expand,
              children: [
                for (final (direction, icon, col, row) in keys)
                  Positioned(
                    left: col * (cell + gap),
                    top: row * (cell + gap),
                    width: cell,
                    height: cell,
                    child: ColoredBox(
                      color: held == direction
                          ? AppColors.mint
                          : AppColors.teal,
                      child: Center(
                        child: McIcon(
                          icon,
                          size: cell * .5,
                          color: held == direction
                              ? AppColors.inkDeep
                              : AppColors.paper,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: cell + gap,
                  top: cell + gap,
                  width: cell,
                  height: cell,
                  child: const ColoredBox(color: AppColors.tealDark),
                ),
                AnimatedPositioned(
                  duration: active
                      ? Duration.zero
                      : const Duration(milliseconds: 100),
                  curve: Curves.easeOut,
                  left: d * (.39 + _offset.dx * .24),
                  top: d * (.39 + _offset.dy * .24),
                  width: d * .22,
                  height: d * .22,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.aiming ? AppColors.gold : AppColors.paper,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
