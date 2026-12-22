import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/ui_models.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/ui_assets.dart';
import 'mc_glass.dart';

/// Phase badge (NORMAL SHIFT / SIGNAL LOST / HAUNTED SHIFT) with pictogram + fallback.
class TwoPhaseBadge extends StatelessWidget {
  const TwoPhaseBadge({
    super.key,
    required this.phase,
    required this.language,
  });

  final UiShiftPhase phase;
  final UiLanguage language;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    final isNormal = phase == UiShiftPhase.normal;
    final isGlitch = phase == UiShiftPhase.glitchPending;
    final iconPath = isNormal
        ? UiAssets.iconPhaseNormal
        : isGlitch
            ? UiAssets.iconPhaseGlitch
            : UiAssets.iconPhaseHaunted;
    final accent = isNormal
        ? const Color(0xFF7DE8E0)
        : isGlitch
            ? const Color(0xFFF5B749)
            : const Color(0xFFC59CFF);
    final fallbackIcon = isNormal
        ? Icons.storefront_rounded
        : isGlitch
            ? Icons.tv_off_rounded
            : Icons.visibility_rounded;

    return Semantics(
      label: tr.phaseLabel(phase),
      child: Container(
        key: const Key('two_phase_badge'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.glassFill.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: accent.withValues(alpha: 0.85), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(
              iconPath,
              width: 14,
              height: 14,
              errorBuilder: (_, __, ___) =>
                  Icon(fallbackIcon, size: 14, color: accent),
            ),
            const SizedBox(width: 5),
            Text(
              tr.phaseLabel(phase),
              style: AppTypography.heading(10, color: accent),
            ),
          ],
        ),
      ),
    );
  }
}

/// Separate Wish Pocket HUD pill for Haunted Shift.
class TwoPhaseWishPocketPill extends StatelessWidget {
  const TwoPhaseWishPocketPill({
    super.key,
    required this.wish,
    required this.ghostAlertOrChase,
    required this.language,
  });

  final UiWishPocketState wish;
  final bool ghostAlertOrChase;
  final UiLanguage language;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    final label = switch (wish.status) {
      UiWishStatus.empty => tr.wishPocketEmpty,
      UiWishStatus.carried => tr.wishPocketHeld(tr.wishName(wish.wishId)),
      UiWishStatus.liberated => tr.wishPocketLiberated,
    };
    final rim = switch (wish.status) {
      UiWishStatus.empty => AppColors.glassRim,
      UiWishStatus.carried => const Color(0xFFF5B749),
      UiWishStatus.liberated => AppColors.mint,
    };

    return Semantics(
      label: label,
      child: GlassSurface(
        key: const Key('two_phase_wish_pocket'),
        borderRadius: 10,
        fillOpacity: 0.65,
        rimColor: rim,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 22,
              height: 22,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Image.asset(
                    UiAssets.slotWish,
                    width: 22,
                    height: 22,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: rim, width: 1.4),
                      ),
                    ),
                  ),
                  if (wish.carried)
                    Image.asset(
                      UiAssets.wishSprite(wish.wishId),
                      width: 16,
                      height: 16,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.auto_awesome,
                        size: 13,
                        color: Color(0xFFFFD873),
                      ),
                    )
                  else if (wish.liberated)
                    const Icon(Icons.check, size: 13, color: AppColors.mint),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.heading(11, color: AppColors.light),
                  ),
                  if (wish.carried && ghostAlertOrChase)
                    Text(
                      tr.wishHandOverHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(10,
                          color: const Color(0xFFFFE1A8)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Normal-shift Carry Bag strip with tappable slots, Wrong Item badge, and Return button.
class TwoPhaseBagDeck extends StatelessWidget {
  const TwoPhaseBagDeck({
    super.key,
    required this.snapshot,
    required this.language,
    required this.onSelectSlot,
    required this.onReturnWrongItem,
  });

  final UiBoardSnapshot snapshot;
  final UiLanguage language;
  final ValueChanged<int?> onSelectSlot;
  final VoidCallback onReturnWrongItem;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    final selected = snapshot.selectedBagSlot;
    final canReturn = snapshot.canReturnSelectedWrongItem;

    return GlassSurface(
      key: const Key('two_phase_bag_deck'),
      borderRadius: 14,
      fillOpacity: 0.72,
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Image.asset(
                    UiAssets.iconBagCapacity,
                    width: 15,
                    height: 15,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.shopping_bag_outlined,
                      size: 15,
                      color: AppColors.mint,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    tr.bagCapacity(
                        snapshot.bagSlots.length, snapshot.bagCapacity),
                    style: AppTypography.heading(11, color: AppColors.light),
                  ),
                ],
              ),
              if (selected != null)
                Text(
                  tr.bagSelectedItem(tr.skuName(selected.sku)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(11,
                      color: selected.isWrong
                          ? const Color(0xFFFFD180)
                          : AppColors.mint),
                ),
              // Return wrong item button (explicit action per GDD §2)
              Semantics(
                button: true,
                enabled: !snapshot.inputLocked,
                label: tr.returnWrongItem,
                child: InkWell(
                  key: const Key('btn_return_wrong_item'),
                  onTap: snapshot.inputLocked ? null : onReturnWrongItem,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 36),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: canReturn
                          ? const Color(0xFF8C5319)
                          : AppColors.glassFill.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: canReturn
                            ? const Color(0xFFFFC978)
                            : AppColors.glassRim.withValues(alpha: 0.5),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Image.asset(
                          UiAssets.iconReturnItem,
                          width: 15,
                          height: 15,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.undo_rounded,
                            size: 15,
                            color: canReturn
                                ? AppColors.light
                                : AppColors.mutedText,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          tr.returnWrongItem,
                          style: AppTypography.heading(
                            11,
                            color: canReturn
                                ? AppColors.light
                                : AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (var i = 0; i < snapshot.bagCapacity; i++)
                _BagSlotChip(
                  index: i,
                  slot: i < snapshot.bagSlots.length
                      ? snapshot.bagSlots[i]
                      : null,
                  selected: snapshot.selectedBagIndex == i,
                  language: language,
                  onTap: snapshot.inputLocked || i >= snapshot.bagSlots.length
                      ? null
                      : () => onSelectSlot(
                            snapshot.selectedBagIndex == i ? null : i,
                          ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BagSlotChip extends StatelessWidget {
  const _BagSlotChip({
    required this.index,
    required this.slot,
    required this.selected,
    required this.language,
    required this.onTap,
  });

  final int index;
  final UiBagSlot? slot;
  final bool selected;
  final UiLanguage language;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    final isWrong = slot?.isWrong == true;
    final label = slot == null ? tr.bagEmptySlot : tr.skuName(slot!.sku);
    final borderColor = selected
        ? const Color(0xFF5CE1E6)
        : isWrong
            ? const Color(0xFFF5A623)
            : slot != null
                ? AppColors.glassRim
                : AppColors.glassRim.withValues(alpha: 0.35);

    return Semantics(
      button: slot != null,
      selected: selected,
      label: isWrong ? '$label, ${tr.bagWrongBadge}' : label,
      child: InkWell(
        key: Key('bag_slot_$index'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: slot == null
                ? const Color(0x550C1720)
                : isWrong
                    ? const Color(0x883D240B)
                    : const Color(0x88142E38),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: borderColor,
              width: selected ? 2.0 : 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (slot != null) ...<Widget>[
                Image.asset(
                  UiAssets.itemIcon(slot!.sku),
                  width: 18,
                  height: 18,
                  errorBuilder: (_, __, ___) => Icon(
                    isWrong ? Icons.warning_amber_rounded : Icons.inventory_2,
                    size: 16,
                    color: isWrong ? const Color(0xFFFFC978) : AppColors.mint,
                  ),
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: AppTypography.body(
                  11,
                  color: slot == null ? AppColors.mutedText : AppColors.light,
                ),
              ),
              if (isWrong) ...<Widget>[
                const SizedBox(width: 5),
                Image.asset(
                  UiAssets.iconWrongItem,
                  width: 13,
                  height: 13,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.cancel_outlined,
                    size: 13,
                    color: Color(0xFFFFC978),
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  tr.bagWrongBadge,
                  style:
                      AppTypography.heading(10, color: const Color(0xFFFFC978)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 3.2 s (1.5 s reduced motion) CCTV glitch transition overlay.
/// Slices the 2x2 `cctv_glitch_atlas.png` frame-by-frame and pauses cleanly if an overlay opens.
class TwoPhaseGlitchOverlay extends StatefulWidget {
  const TwoPhaseGlitchOverlay({
    super.key,
    required this.reduceMotion,
    required this.language,
    required this.onComplete,
    this.paused = false,
  });

  final bool reduceMotion;
  final UiLanguage language;
  final VoidCallback onComplete;
  final bool paused;

  @override
  State<TwoPhaseGlitchOverlay> createState() => _TwoPhaseGlitchOverlayState();
}

class _TwoPhaseGlitchOverlayState extends State<TwoPhaseGlitchOverlay> {
  Timer? _frameTimer;
  Timer? _doneTimer;
  final Stopwatch _elapsed = Stopwatch();
  int _frame = 0;
  bool _completed = false;

  int get _totalMs => widget.reduceMotion ? 1500 : 3200;

  @override
  void initState() {
    super.initState();
    _syncTimers();
  }

  @override
  void didUpdateWidget(covariant TwoPhaseGlitchOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.paused != widget.paused ||
        oldWidget.reduceMotion != widget.reduceMotion) {
      _syncTimers();
    }
  }

  void _syncTimers() {
    if (_completed) return;
    _frameTimer?.cancel();
    _doneTimer?.cancel();
    if (widget.paused) {
      _elapsed.stop();
      return;
    }
    _elapsed.start();
    final remaining =
        (_totalMs - _elapsed.elapsedMilliseconds).clamp(0, _totalMs);
    _doneTimer = Timer(Duration(milliseconds: remaining), _finish);
    if (!widget.reduceMotion) {
      _frameTimer = Timer.periodic(const Duration(milliseconds: 220), (_) {
        if (!mounted || widget.paused) return;
        setState(() => _frame = (_frame + 1) % 4);
      });
    }
  }

  void _finish() {
    if (!mounted || _completed || widget.paused) return;
    _completed = true;
    _frameTimer?.cancel();
    _doneTimer?.cancel();
    widget.onComplete();
  }

  @override
  void dispose() {
    _frameTimer?.cancel();
    _doneTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(widget.language);
    final alignX = _frame % 2 == 0 ? -1.0 : 1.0;
    final alignY = _frame < 2 ? -1.0 : 1.0;
    return AbsorbPointer(
      absorbing: widget.paused,
      child: Container(
        key: const Key('two_phase_glitch_overlay'),
        color: const Color(0xDD070D16),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (!widget.reduceMotion)
              Opacity(
                opacity: 0.62,
                child: ClipRect(
                  child: Align(
                    alignment: Alignment(alignX, alignY),
                    widthFactor: 0.5,
                    heightFactor: 0.5,
                    child: FractionallySizedBox(
                      widthFactor: 2.0,
                      heightFactor: 2.0,
                      child: Image.asset(
                        UiAssets.cctvGlitchAtlas,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GlassSurface(
                  borderRadius: 16,
                  fillOpacity: 0.85,
                  rimColor: const Color(0xFF9F7CE8),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TwoPhaseBadge(
                        phase: UiShiftPhase.glitchPending,
                        language: widget.language,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        tr.glitchCaption,
                        textAlign: TextAlign.center,
                        style: AppTypography.body(14, color: AppColors.light),
                      ),
                      TextButton(
                        key: const Key('btn_skip_glitch'),
                        onPressed: _completed ? null : _finish,
                        child: Text(tr.liberationSkip),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 4.5 s (2.0 s reduced motion) Ghost Liberation caption with Skip.
/// Pauses its auto-complete timer if an overlay opens so it can never soft-lock.
class TwoPhaseLiberationOverlay extends StatefulWidget {
  const TwoPhaseLiberationOverlay({
    super.key,
    required this.ghostId,
    required this.reduceMotion,
    required this.language,
    required this.onComplete,
    required this.onSkip,
    this.paused = false,
  });

  final String ghostId;
  final bool reduceMotion;
  final UiLanguage language;
  final VoidCallback onComplete;
  final VoidCallback onSkip;
  final bool paused;

  @override
  State<TwoPhaseLiberationOverlay> createState() =>
      _TwoPhaseLiberationOverlayState();
}

class _TwoPhaseLiberationOverlayState extends State<TwoPhaseLiberationOverlay> {
  Timer? _timer;
  final Stopwatch _elapsed = Stopwatch();
  bool _completed = false;

  int get _totalMs => widget.reduceMotion ? 2000 : 4500;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant TwoPhaseLiberationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.paused != widget.paused ||
        oldWidget.reduceMotion != widget.reduceMotion) {
      _syncTimer();
    }
  }

  void _syncTimer() {
    if (_completed) return;
    if (widget.paused) {
      _elapsed.stop();
      _timer?.cancel();
      return;
    }
    _elapsed.start();
    final remaining =
        (_totalMs - _elapsed.elapsedMilliseconds).clamp(0, _totalMs);
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: remaining), () {
      if (mounted && !_completed && !widget.paused) {
        _completed = true;
        widget.onComplete();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _skip() {
    if (_completed || widget.paused) return;
    _completed = true;
    _timer?.cancel();
    widget.onSkip();
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(widget.language);
    return Container(
      key: const Key('two_phase_liberation_overlay'),
      color: const Color(0xAA0A1020),
      alignment: Alignment.bottomCenter,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      child: GlassSurface(
        borderRadius: 18,
        fillOpacity: 0.9,
        rimColor: const Color(0xFFE9D28A),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    tr.liberationTitle,
                    style: AppTypography.heading(16,
                        color: const Color(0xFFFFE59A)),
                  ),
                ),
                TextButton(
                  key: const Key('btn_skip_liberation'),
                  onPressed: widget.paused || _completed ? null : _skip,
                  child: Text(
                    tr.liberationSkip,
                    style: AppTypography.heading(13, color: AppColors.mint),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${tr.ghostName(widget.ghostId)}:',
              style: AppTypography.heading(13, color: const Color(0xFFC59CFF)),
            ),
            const SizedBox(height: 4),
            Text(
              tr.ghostLiberatedLine(widget.ghostId),
              style: AppTypography.body(14, color: AppColors.light),
            ),
          ],
        ),
      ),
    );
  }
}
