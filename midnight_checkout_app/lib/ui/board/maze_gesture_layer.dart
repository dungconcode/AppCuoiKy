import 'package:material_ui/material_ui.dart';

import '../models/ui_models.dart';
import '../theme/app_theme.dart';

/// Resolves a single swipe delta into a [UiDirection] per GDD §6:
/// - Threshold: `24 dp` (`AppTheme.swipeThresholdDp`).
/// - Dominant axis wins; exact diagonal tie (`|dx| == |dy|`) returns `null`.
UiDirection? resolveSwipeDirection(Offset delta, {double threshold = AppTheme.swipeThresholdDp}) {
  final absX = delta.dx.abs();
  final absY = delta.dy.abs();
  if (absX < threshold && absY < threshold) return null;
  if (absX == absY) return null;
  if (absX > absY) {
    return delta.dx > 0 ? UiDirection.right : UiDirection.left;
  }
  return delta.dy > 0 ? UiDirection.down : UiDirection.up;
}

/// Captures single-pointer swipes on the maze board without ever repeating
/// steps on long drags or multi-touch pointers.
class MazeGestureLayer extends StatefulWidget {
  const MazeGestureLayer({
    super.key,
    required this.enabled,
    required this.onSwipeDirection,
    required this.child,
  });

  final bool enabled;
  final ValueChanged<UiDirection> onSwipeDirection;
  final Widget child;

  @override
  State<MazeGestureLayer> createState() => _MazeGestureLayerState();
}

class _MazeGestureLayerState extends State<MazeGestureLayer> {
  int? _activePointer;
  Offset? _downPosition;

  void _reset() {
    _activePointer = null;
    _downPosition = null;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) {
        if (!widget.enabled || _activePointer != null) return;
        _activePointer = event.pointer;
        _downPosition = event.position;
      },
      onPointerUp: (event) {
        if (event.pointer != _activePointer) return;
        final start = _downPosition;
        _reset();
        if (!widget.enabled || start == null) return;
        final dir = resolveSwipeDirection(event.position - start);
        if (dir != null) {
          widget.onSwipeDirection(dir);
        }
      },
      onPointerCancel: (event) {
        if (event.pointer == _activePointer) _reset();
      },
      child: widget.child,
    );
  }
}
