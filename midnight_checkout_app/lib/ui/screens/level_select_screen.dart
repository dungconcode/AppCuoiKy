import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/ui_models.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/ui_assets.dart';
import '../widgets/mc_asset_image.dart';

const _ink = Color(0xff09141d);
const _teal = Color(0xff8ae1de);
const _violet = Color(0xffad8ad8);
const _brass = Color(0xffe9b477);
const _text = Color(0xffe1ebe9);
const _muted = Color(0xffabbbbc);
const _bodyFont = 'Creepster';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({
    super.key,
    required this.levels,
    required this.isRecordsView,
    required this.onSelectLevel,
    required this.onBackToMenu,
    this.onSettings,
    this.reduceMotion = false,
    this.language = UiLanguage.en,
  });

  final List<UiLevelSummary> levels;
  final bool isRecordsView, reduceMotion;
  final ValueChanged<int> onSelectLevel;
  final VoidCallback onBackToMenu;
  final VoidCallback? onSettings;
  final UiLanguage language;

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  int? _lockedLevelNumber;

  @override
  Widget build(BuildContext context) {
    final next = widget.levels
        .where((level) => level.unlocked && !level.completed)
        .firstOrNull;
    return Scaffold(
      backgroundColor: _ink,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const McAssetImage(UiAssets.bgSelection, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
                gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x9a08131b), Color(0xd509141d)],
            )),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    IconButton(
                      key: const Key('level_select_btn_menu'),
                      onPressed: widget.onBackToMenu,
                      tooltip: AppStrings.of(widget.language).btnBackToMenu,
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: _teal, size: 20),
                    ),
                    Expanded(
                        child: CustomPaint(
                      foregroundPainter: const _TitleScratches(),
                      child: Text(
                        (widget.isRecordsView
                                ? AppStrings.of(widget.language)
                                    .personalRecordsTitle
                                : AppStrings.of(widget.language)
                                    .selectShiftTitle)
                            .toUpperCase(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFor(widget.language),
                          fontSize: widget.language == UiLanguage.vi ? 26 : 30,
                          height: 1.05,
                          letterSpacing: .8,
                          color: _teal,
                          shadows: const [
                            Shadow(color: Color(0xab1ec6cc), blurRadius: 13)
                          ],
                        ),
                      ),
                    )),
                    if (widget.onSettings != null)
                      IconButton(
                        onPressed: widget.onSettings,
                        tooltip: AppStrings.of(widget.language).btnSettings,
                        icon: const Icon(Icons.settings_outlined, color: _teal),
                      )
                    else
                      const SizedBox(width: 48),
                  ]),
                  const SizedBox(height: 3),
                  const Text('Midnight Checkout',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: _bodyFont, fontSize: 15, color: _muted)),
                  if (_lockedLevelNumber != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(3, 6, 3, 3),
                      child: Semantics(
                          liveRegion: true,
                          child: Text(
                            AppStrings.of(widget.language)
                                .lockedNotice(_lockedLevelNumber!),
                            key: const Key('locked_level_notice'),
                            style: TextStyle(
                                fontFamily:
                                    AppTypography.fontFor(widget.language),
                                fontSize: 14,
                                color: _brass),
                          )),
                    ),
                  const SizedBox(height: 10),
                  Expanded(
                      child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 8),
                    itemCount: widget.levels.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final level = widget.levels[index];
                      return _LevelCard(
                        key: Key('level_card_${level.levelNumber}'),
                        level: level,
                        highlighted: level == next,
                        reduceMotion: widget.reduceMotion ||
                            MediaQuery.disableAnimationsOf(context),
                        language: widget.language,
                        onTap: () {
                          if (!level.unlocked) {
                            setState(() => _lockedLevelNumber = level.levelNumber);
                          } else if (!widget.isRecordsView) {
                            widget.onSelectLevel(level.levelNumber);
                          }
                        },
                      );
                    },
                  )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatefulWidget {
  const _LevelCard({
    super.key,
    required this.level,
    required this.highlighted,
    required this.reduceMotion,
    required this.onTap,
    this.language = UiLanguage.en,
  });

  final UiLevelSummary level;
  final bool highlighted, reduceMotion;
  final VoidCallback onTap;
  final UiLanguage language;

  @override
  State<_LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<_LevelCard> {
  bool _hover = false, _pressed = false, _focus = false;

  @override
  Widget build(BuildContext context) {
    final level = widget.level;
    final unlocked = level.unlocked;
    final interactiveGlow = unlocked && (_hover || _pressed || _focus);
    final lit = interactiveGlow || widget.highlighted;
    final tr = AppStrings.of(widget.language);
    final code = level.levelNumber.toString().padLeft(2, '0');
    final status =
        tr.shiftStatusTag(level.levelNumber, level.completed, unlocked);
    final localizedTitle =
        tr.localizeLevelTitle(level.levelNumber, level.title);
    final localizedDest = tr.localizeDestination(level.destination);
    final record = level.record;
    final recordLine = !unlocked
        ? tr.unlockRequirement(level.levelNumber - 1)
        : record == null
            ? tr.noRecordYet
            : '${tr.stepsLabel(record.bestSteps)} · ${formatReceiptClock(record.bestElapsedMs)}';
    final stars = (level.bestStars ?? 0).clamp(0, 3);
    final radius = BorderRadius.circular(12);

    return Semantics(
      button: true,
      label: '$status, ${level.title}',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: interactiveGlow ? 1 : 0),
        duration: widget.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        builder: (context, interaction, content) {
          final pulse = widget.reduceMotion
              ? interaction
              : interaction +
                  math.sin(interaction * math.pi * 7).abs() *
                      .32 *
                      (1 - interaction);
          final rim = !unlocked
              ? const Color(0xff655048)
              : lit
                  ? Color.lerp(const Color(0xff68b5be), _teal, pulse)!
                  : const Color(0xff426067);
          final shade =
              unlocked ? const Color(0xf0192b35) : const Color(0xf0131c26);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: shade,
              borderRadius: radius,
              boxShadow: [
                const BoxShadow(
                    color: Color(0x90000000),
                    blurRadius: 12,
                    offset: Offset(0, 4)),
                if (lit)
                  BoxShadow(
                      color: _teal.withValues(alpha: .19 + .18 * pulse),
                      blurRadius: 9 + 8 * pulse),
              ],
            ),
            child: ClipRRect(
                borderRadius: radius,
                child: CustomPaint(
                  foregroundPainter: _CardFinish(rim, !unlocked, pulse),
                  child: content,
                )),
          );
        },
        child: Stack(children: [
          Row(children: [
            Expanded(
                flex: 35,
                child: AspectRatio(
                  aspectRatio: 1.24,
                  child: Stack(fit: StackFit.expand, children: [
                    McAssetImage(
                      'assets/ui/shift_cards/shift_$code.jpg',
                      fit: BoxFit.cover,
                      fallback: const ColoredBox(color: _ink),
                    ),
                    DecoratedBox(
                        decoration: BoxDecoration(
                            gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        unlocked
                            ? const Color(0x24162a35)
                            : const Color(0xad15101a)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ))),
                    if (!unlocked) ...[
                      const CustomPaint(painter: _LockedFog()),
                      const Positioned(
                        right: 8,
                        bottom: 7,
                        child: McIcon('lock', size: 22, color: _brass),
                      ),
                    ],
                  ]),
                )),
            Expanded(
                flex: 65,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(9, 7, 7, 7),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(status,
                            style: TextStyle(
                              fontFamily: AppTypography.fontFor(widget.language),
                              fontSize: 12,
                              height: 1.05,
                              letterSpacing: .8,
                              color: unlocked ? _teal : _brass,
                              shadows: const [
                                Shadow(
                                    color: Color(0x74754639),
                                    offset: Offset(1, 1),
                                    blurRadius: 2)
                              ],
                            )),
                        const SizedBox(height: 3),
                        Text(localizedTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontFamily:
                                    AppTypography.fontFor(widget.language),
                                fontSize:
                                    widget.language == UiLanguage.vi ? 19 : 21,
                                height: .97,
                                color: _text)),
                        const SizedBox(height: 3),
                        Text(recordLine,
                            style: TextStyle(
                                fontFamily:
                                    AppTypography.fontFor(widget.language),
                                fontSize: 13,
                                height: 1.1,
                                color: _muted)),
                        Text(localizedDest,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontFamily:
                                    AppTypography.fontFor(widget.language),
                                fontSize: 12,
                                color: _muted)),
                        if (unlocked)
                          Semantics(
                            label: level.bestStars == null
                                ? 'Chưa có số sao'
                                : '$stars trên 3 sao',
                            child: ExcludeSemantics(
                                child: Row(children: [
                              for (var i = 0; i < 3; i++)
                                Icon(
                                    i < stars
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    key: Key(
                                        'shift_${level.levelNumber}_star_$i'),
                                    size: 18,
                                    color: i < stars
                                        ? _brass
                                        : const Color(0xff7e9197),
                                    shadows: i < stars
                                        ? const [
                                            Shadow(
                                                color: Color(0xaaffaa52),
                                                blurRadius: 8)
                                          ]
                                        : null),
                            ])),
                          ),
                      ]),
                )),
          ]),
          Positioned.fill(
              child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: widget.onTap,
              onHover: (value) => setState(() => _hover = value),
              onHighlightChanged: (value) => setState(() => _pressed = value),
              onFocusChange: (value) => setState(() => _focus = value),
              splashColor: const Color(0x227ad7d6),
              highlightColor: Colors.transparent,
            ),
          )),
        ]),
      ),
    );
  }
}

class _TitleScratches extends CustomPainter {
  const _TitleScratches();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x6c0a2832)
      ..strokeWidth = .8;
    for (var i = 0; i < 9; i++) {
      final x = size.width * (.11 + i * .098);
      final y = size.height * (.34 + (i * 13 % 27) / 100);
      canvas.drawLine(Offset(x, y), Offset(x + 4 + i % 3, y - 2), paint);
    }
  }

  @override
  bool shouldRepaint(_TitleScratches oldDelegate) => false;
}

class _CardFinish extends CustomPainter {
  const _CardFinish(this.rim, this.locked, this.energy);
  final Color rim;
  final bool locked;
  final double energy;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).deflate(.8);
    canvas.drawRRect(
        RRect.fromRectAndRadius(bounds, const Radius.circular(11)),
        Paint()
          ..color = rim
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke);
    final rust = Paint()
      ..strokeWidth = 1
      ..color = const Color(0x92775448);
    for (var i = 0; i < 12; i++) {
      final x = 10 + (i * 37 % 103) / 103 * (size.width - 20);
      final y = i.isEven ? 2.8 : size.height - 3;
      canvas.drawLine(Offset(x, y), Offset(x + 1 + i % 4, y + 1.4), rust);
    }
    if (locked || energy <= 0) return;
    final trace = Paint()
      ..color = _violet.withValues(alpha: .8 * energy)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
        Path()
          ..moveTo(size.width - 58, 2)
          ..lineTo(size.width - 37, 2)
          ..lineTo(size.width - 33, 5)
          ..lineTo(size.width - 26, 2)
          ..lineTo(size.width - 15, 2),
        trace);
  }

  @override
  bool shouldRepaint(_CardFinish oldDelegate) =>
      rim != oldDelegate.rim ||
      locked != oldDelegate.locked ||
      energy != oldDelegate.energy;
}

class _LockedFog extends CustomPainter {
  const _LockedFog();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
        rect,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(.90, .95),
            radius: 1.05,
            colors: [Color(0xd20a0a12), Color(0x52735b80), Colors.transparent],
          ).createShader(rect));
    final chain = Paint()
      ..color = const Color(0x815f544a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.save();
    canvas.translate(size.width * .14, size.height * .79);
    canvas.rotate(-.45);
    for (var i = 0; i < 14; i++) {
      canvas.drawOval(
          Rect.fromLTWH(i * 8.0, i.isEven ? 0 : 2, 11, i.isEven ? 7 : 3),
          chain);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LockedFog oldDelegate) => false;
}
