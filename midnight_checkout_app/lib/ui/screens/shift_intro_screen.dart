import 'package:material_ui/material_ui.dart';

import '../models/ui_models.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';

class ShiftIntroScreen extends StatefulWidget {
  const ShiftIntroScreen({
    super.key,
    required this.language,
    required this.reduceMotion,
    required this.enabled,
    required this.onFinish,
    required this.onBack,
  });

  final UiLanguage language;
  final bool reduceMotion;
  final bool enabled;
  final VoidCallback onFinish;
  final VoidCallback onBack;

  static const slideDuration = Duration(seconds: 9);
  static const panelAssets = [
    'assets/story/shift_01/panel_01.png',
    'assets/story/shift_01/panel_02.png',
    'assets/story/shift_01/panel_03.png',
    'assets/story/shift_01/panel_04.png',
  ];

  @override
  State<ShiftIntroScreen> createState() => _ShiftIntroScreenState();
}

class _ShiftIntroScreenState extends State<ShiftIntroScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _slideClock;
  int _panel = 0;
  bool _leaving = false;

  bool get _lastPanel => _panel == ShiftIntroScreen.panelAssets.length - 1;
  bool get _canAdvance => widget.enabled && !_leaving;
  bool get _foreground {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  @override
  void initState() {
    super.initState();
    _slideClock = AnimationController(
      vsync: this,
      duration: ShiftIntroScreen.slideDuration,
    )..addStatusListener(_onClock);
    WidgetsBinding.instance.addObserver(this);
    _syncPlayback();
  }

  @override
  void didUpdateWidget(covariant ShiftIntroScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.enabled && widget.enabled) {
      _leaving = false;
    }
    if (oldWidget.enabled != widget.enabled) _syncPlayback();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _syncPlayback();

  void _syncPlayback() {
    if (_canAdvance && _foreground) {
      if (!_slideClock.isAnimating) _slideClock.forward();
    } else {
      _slideClock.stop();
    }
  }

  void _onClock(AnimationStatus status) {
    if (status == AnimationStatus.completed) _advance();
  }

  void _advance() {
    if (!_canAdvance || !_foreground) return;
    if (_lastPanel) {
      _finish(widget.onFinish);
    } else {
      setState(() => _panel++);
      _slideClock.forward(from: 0);
    }
  }

  void _finish(VoidCallback callback) {
    if (!_canAdvance || !_foreground) return;
    setState(() => _leaving = true);
    _slideClock.stop();
    callback();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _slideClock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(widget.language);
    final panels = tr.shiftIntroPanels;
    final copy = panels[_panel];
    final scene = ShiftIntroScreen.panelAssets[_panel];
    final reduceMotion =
        widget.reduceMotion || MediaQuery.disableAnimationsOf(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _finish(widget.onBack);
      },
      child: Scaffold(
        backgroundColor: AppColors.inkDeep,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 10, 4),
                child: Row(children: [
                  Expanded(
                    child: Text(tr.shiftIntroHeader,
                        style: AppTypography.heading(13,
                            color: AppColors.mintSoft)),
                  ),
                  TextButton(
                    key: const Key('shift_intro_skip'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.goldLight,
                      minimumSize: const Size(88, 48),
                    ),
                    onPressed:
                        _canAdvance ? () => _finish(widget.onFinish) : null,
                    child: Text(tr.shiftIntroSkip),
                  ),
                ]),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: _canAdvance ? _advance : null,
                  child: AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 460),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeIn,
                    layoutBuilder: (current, previous) => Stack(
                      fit: StackFit.expand,
                      children: [
                        for (final old in previous)
                          ExcludeSemantics(child: IgnorePointer(child: old)),
                        if (current != null) current,
                      ],
                    ),
                    child: _StoryPanel(
                      key: ValueKey(_panel),
                      asset: scene,
                      title: copy.title,
                      caption: copy.caption,
                      dialogue: copy.dialogue,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 10, 4),
                child: Row(children: [
                  Semantics(
                    label: tr.shiftIntroProgress(_panel + 1, panels.length),
                    child: ExcludeSemantics(
                      child: Row(children: [
                        for (var i = 0; i < panels.length; i++)
                          Container(
                            margin: const EdgeInsets.only(right: 6),
                            width: 14,
                            height: 3,
                            decoration: BoxDecoration(
                              color: i == _panel
                                  ? AppColors.mint
                                  : AppColors.mutedText,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ]),
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    flex: 4,
                    child: TextButton(
                      key: const Key('shift_intro_next'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.mintSoft,
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: _canAdvance ? _advance : null,
                      child: Text(
                          _lastPanel ? tr.shiftIntroStart : tr.shiftIntroNext,
                          textAlign: TextAlign.end),
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryPanel extends StatelessWidget {
  const _StoryPanel({
    super.key,
    required this.asset,
    required this.title,
    required this.caption,
    required this.dialogue,
  });

  final String asset, title, caption;
  final String? dialogue;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
        builder: (context, constraints) => Stack(
              fit: StackFit.expand,
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, -.25),
                      radius: 1.2,
                      colors: [Color(0xff274657), Color(0xff0a161e)],
                    ),
                  ),
                ),
                Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  excludeFromSemantics: true,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * .72,
                      maxWidth: 560,
                    ),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                          color: Color(0xf40d1d27),
                          border: Border(
                              top: BorderSide(color: Color(0xff41676f)))),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 15, 20, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Semantics(
                                header: true,
                                child: Text(title,
                                    style: AppTypography.heading(25,
                                        color: AppColors.mintSoft))),
                            const SizedBox(height: 8),
                            Text(caption,
                                style: AppTypography.body(16,
                                    color: AppColors.light)),
                            if (dialogue != null) ...[
                              const SizedBox(height: 10),
                              Text(dialogue!,
                                  style: AppTypography.heading(16,
                                      color: AppColors.goldLight)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ));
  }
}
