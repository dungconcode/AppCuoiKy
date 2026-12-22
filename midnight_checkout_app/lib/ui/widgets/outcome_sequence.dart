import 'package:material_ui/material_ui.dart';

/// Plays the final board animation before showing the committed result.
class OutcomeSequence extends StatefulWidget {
  const OutcomeSequence({
    super.key,
    required this.board,
    required this.result,
    required this.reduceMotion,
    required this.defeated,
  });

  final Widget Function(Animation<double> animation) board;
  final Widget result;
  final bool reduceMotion;
  final bool defeated;

  static const boardDuration = Duration(milliseconds: 900);
  static const popupDuration = Duration(milliseconds: 300);

  @override
  State<OutcomeSequence> createState() => _OutcomeSequenceState();
}

class _OutcomeSequenceState extends State<OutcomeSequence>
    with SingleTickerProviderStateMixin {
  static const _popupStart = .75;

  bool get _skipAnimation => widget.reduceMotion && !widget.defeated;

  late final AnimationController _timeline = AnimationController(
    vsync: this,
    value: _skipAnimation ? 1 : 0,
    duration: widget.reduceMotion && widget.defeated
        ? const Duration(milliseconds: 400)
        : OutcomeSequence.boardDuration + OutcomeSequence.popupDuration,
  );
  late final Animation<double> _boardProgress = _timeline.drive(
    CurveTween(curve: const Interval(0, _popupStart)),
  );
  late final Animation<double> _scale = _timeline.drive(
    CurveTween(
        curve: const Interval(_popupStart, 1, curve: Curves.easeOutCubic)),
  );

  @override
  void initState() {
    super.initState();
    if (!_skipAnimation) _timeline.forward();
  }

  @override
  void didUpdateWidget(covariant OutcomeSequence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_skipAnimation) _timeline.value = 1;
  }

  @override
  void dispose() {
    _timeline.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _timeline,
      child: ExcludeSemantics(
          child: IgnorePointer(child: widget.board(_boardProgress))),
      builder: (context, board) {
        final show = _timeline.value >= _popupStart;
        final interactive = _timeline.value == 1;
        return Stack(
          fit: StackFit.expand,
          children: [
            board!,
            if (show) ...[
              ModalBarrier(
                dismissible: false,
                color: const Color(0xff080f18)
                    .withValues(alpha: .66 * _scale.value),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(maxWidth: 450, maxHeight: 840),
                      child: Transform.scale(
                        key: Key(widget.defeated
                            ? 'loss_popup_scale'
                            : 'win_popup_scale'),
                        scale: widget.reduceMotion ? 1 : _scale.value,
                        child: ExcludeSemantics(
                          excluding: !interactive,
                          child: IgnorePointer(
                            ignoring: !interactive,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: widget.result,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
