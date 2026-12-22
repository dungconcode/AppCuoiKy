import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

import '../board/grid_motion.dart';
import '../models/ui_models.dart';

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

  Widget _asset(String name) => Image.asset(
        'assets/ui/joystick/joystick_$name.png',
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        filterQuality: FilterQuality.medium,
      );

  @override
  Widget build(BuildContext context) {
    final d = widget.diameter, active = _pointer != null;
    final controls = <(UiDirection, Alignment)>[
      (UiDirection.up, const Alignment(0, -.80)),
      (UiDirection.right, const Alignment(.80, 0)),
      (UiDirection.down, const Alignment(0, .80)),
      (UiDirection.left, const Alignment(-.80, 0)),
    ];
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
                  _asset('base'),
                  if (active) _asset('glow'),
                  for (var i = 0; i < controls.length; i++)
                    Align(
                        alignment: controls[i].$2,
                        child: RotatedBox(
                          quarterTurns: i,
                          child: SizedBox.square(
                              dimension: d * .26,
                              child: _asset(
                                _axis.value?.direction == controls[i].$1
                                    ? 'arrow_active'
                                    : 'arrow',
                              )),
                        )),
                  AnimatedPositioned(
                    duration: active
                        ? Duration.zero
                        : const Duration(milliseconds: 100),
                    curve: Curves.easeOut,
                    left: d * (.28 + _offset.dx * .29),
                    top: d * (.28 + _offset.dy * .29),
                    width: d * .44,
                    height: d * .44,
                    child: _asset('knob'),
                  ),
                ],
              )),
        ),
      ),
    );
  }
}
