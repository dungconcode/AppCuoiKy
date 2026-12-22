import 'package:material_ui/material_ui.dart';

import '../models/ui_models.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/ui_assets.dart';
import '../widgets/mc_asset_image.dart';
import '../widgets/mc_glass.dart';

/// Caught (loss) screen matching `Assets/01_screen_mockups/caught.png`.
/// Uses `bg_loss.png` (which already contains Linh + ghost; no duplicate character).
class CaughtScreen extends StatelessWidget {
  const CaughtScreen({
    super.key,
    required this.result,
    required this.onRetry,
    required this.onBackToLevels,
    this.language = UiLanguage.en,
  });

  final UiResultSummary result;
  final VoidCallback onRetry;
  final VoidCallback onBackToLevels;
  final UiLanguage language;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    final isDemonLoss = result.lossKind == UiLossKind.customerDemon;
    final isTwoPhaseGhostLoss = result.lossKind == UiLossKind.ghostCaught;
    final camCode = result.levelNumber.toString().padLeft(2, '0');
    final dest = tr.localizeDestination(result.destination).toUpperCase();

    final titleText = isDemonLoss
        ? tr.demonLossTitle
        : isTwoPhaseGhostLoss
            ? tr.ghostLossTitle
            : tr.caughtTitle;

    final bodyText = isDemonLoss
        ? tr.demonLossBody
        : isTwoPhaseGhostLoss &&
                result.ghostId != null &&
                result.wishId != null
            ? tr.ghostLossNoWish(
                tr.ghostName(result.ghostId!),
                tr.wishName(result.wishId!),
              )
            : tr.caughtStory;

    final dialogueLine = isDemonLoss
        ? '“${tr.customerDemonLine}”'
        : isTwoPhaseGhostLoss && result.ghostId != null
            ? '${tr.ghostName(result.ghostId!)}: “${tr.ghostCaughtLine(result.ghostId!)}”'
            : null;

    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          McAssetImage(
            isDemonLoss ? UiAssets.bgCustomerDemonLoss : UiAssets.bgLoss,
            fit: BoxFit.cover,
            fallback: const DecoratedBox(
              decoration: BoxDecoration(color: Color(0xFF0A171E)),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: <double>[0.0, 0.45, 0.72, 1.0],
                colors: <Color>[
                  Color(0x66061218),
                  Color(0x00061218),
                  Color(0xB808181F),
                  Color(0xEB08181F),
                ],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 32).clamp(0, double.infinity),
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                  Text(
                    'CAM $camCode  /  $dest',
                    style: AppTypography.heading(12, color: AppColors.paperWarm),
                  ),
                  const SizedBox(height: 6),
                  const Divider(color: Color(0xFF789095), height: 1),
                  const SizedBox(height: 12),
                  // CCTV viewfinder frame
                  Expanded(
                    flex: 5,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFA4B5B3),
                          width: 1.5,
                        ),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Stack(
                        children: <Widget>[
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.dangerRed,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                tr.recLabel,
                                style: AppTypography.heading(
                                  11,
                                  color: AppColors.dangerText,
                                ),
                              ),
                            ],
                          ),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Text(
                              formatHudClock(result.elapsedMs),
                              style: AppTypography.metric(
                                13,
                                color: AppColors.paperWarm,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    titleText,
                    key: const Key('loss_screen_title'),
                    textAlign: TextAlign.center,
                    style: AppTypography.heading(
                      28,
                      color: isDemonLoss
                          ? const Color(0xFFFF8E8E)
                          : AppColors.ghostSoft,
                    ),
                  ),
                  if (dialogueLine != null) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(
                      dialogueLine,
                      textAlign: TextAlign.center,
                      style: AppTypography.heading(
                        13,
                        color: const Color(0xFFFFE1A8),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    bodyText,
                    textAlign: TextAlign.center,
                    style: AppTypography.body(13, color: AppColors.secondaryText),
                  ),
                  if (isDemonLoss &&
                      (result.missingSkus.isNotEmpty ||
                          result.wrongSkus.isNotEmpty)) ...<Widget>[
                    const SizedBox(height: 10),
                    GlassSurface(
                      key: const Key('demon_discrepancy_card'),
                      borderRadius: 12,
                      fillOpacity: 0.72,
                      rimColor: AppColors.dangerRed,
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (result.missingSkus.isNotEmpty)
                            Text(
                              tr.demonLossMissing(
                                tr.localizeSkuList(result.missingSkus),
                              ),
                              style: AppTypography.body(
                                12,
                                color: const Color(0xFFFFD180),
                              ),
                            ),
                          if (result.wrongSkus.isNotEmpty)
                            Text(
                              tr.demonLossWrong(
                                tr.localizeSkuList(result.wrongSkus),
                              ),
                              style: AppTypography.body(
                                12,
                                color: const Color(0xFFFFA5A5),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  const Divider(color: Color(0xFF66848C), height: 1),
                  const SizedBox(height: 12),
                  Text(
                    tr.shiftTitleLine(result.levelNumber, result.levelTitle),
                    textAlign: TextAlign.center,
                    style: AppTypography.heading(15, color: AppColors.paperWarm),
                  ),
                  const SizedBox(height: 16),
                  McButton(
                    key: const Key('caught_btn_retry'),
                    label: tr.btnRetryShift,
                    iconName: 'restart',
                    variant: McButtonVariant.primary,
                    onPressed: onRetry,
                  ),
                  const SizedBox(height: 10),
                  McButton(
                    key: const Key('caught_btn_levels'),
                    label: tr.btnBackToLevels,
                    iconName: 'back',
                    variant: McButtonVariant.secondary,
                    onPressed: onBackToLevels,
                  ),
                ],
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
}

/// Level Complete screen matching `Assets/01_screen_mockups/level_complete.png`.
/// Uses `bg_win.png` (already includes Linh; no duplicate character).
class LevelCompleteScreen extends StatelessWidget {
  const LevelCompleteScreen({
    super.key,
    required this.result,
    required this.onNextLevel,
    required this.onReplay,
    required this.onBackToMenu,
    this.language = UiLanguage.en,
  });

  final UiResultSummary result;
  final VoidCallback onNextLevel;
  final VoidCallback onReplay;
  final VoidCallback onBackToMenu;
  final UiLanguage language;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    final caCode = result.levelNumber.toString().padLeft(2, '0');
    final deadlineTag = result.onTime ? tr.onTimeTag : tr.lateTag;
    final unlockTag = result.unlockedNextLevel
        ? tr.unlockedShiftTag(result.levelNumber + 1)
        : '';
    final localizedTitle =
        tr.localizeLevelTitle(result.levelNumber, result.levelTitle);
    final shiftWord = tr.isEn ? 'SHIFT' : 'CA';

    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const McAssetImage(
            UiAssets.bgWin,
            fit: BoxFit.cover,
            fallback: DecoratedBox(
              decoration: BoxDecoration(color: Color(0xFF102A34)),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: <double>[0.0, 0.45, 0.72, 1.0],
                colors: <Color>[
                  Color(0x7008181F),
                  Color(0x0008181F),
                  Color(0x9908181F),
                  Color(0xDC08181F),
                ],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 32).clamp(0, double.infinity),
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                  Text(
                    '$shiftWord $caCode  /  ${localizedTitle.toUpperCase()}',
                    style: AppTypography.heading(12, color: AppColors.mintSoft),
                  ),
                  const SizedBox(height: 6),
                  const Divider(color: Color(0xFF668D8F), height: 1),
                  const SizedBox(height: 12),
                  Text(
                    result.isTwoPhase && result.stars == 3
                        ? tr.starThreeTitle
                        : tr.winTitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.heading(30, color: AppColors.goldTitle),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr.rankingRule,
                    key: const Key('win_ranking_rule'),
                    textAlign: TextAlign.center,
                    style: AppTypography.body(12),
                  ),
                  if (result.isTwoPhase && result.stars != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Row(
                      key: const Key('win_stars_row'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        for (var s = 1; s <= 3; s++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Image.asset(
                              s <= result.stars!
                                  ? UiAssets.iconStarEarned
                                  : UiAssets.iconStarEmpty,
                              width: 34,
                              height: 34,
                              errorBuilder: (_, __, ___) => Icon(
                                s <= result.stars!
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: 34,
                                color: s <= result.stars!
                                    ? AppColors.goldLight
                                    : AppColors.mutedText,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr.starOutcome(result.stars!),
                      textAlign: TextAlign.center,
                      style: AppTypography.heading(
                        15,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    '$deadlineTag$unlockTag',
                    textAlign: TextAlign.center,
                    style: AppTypography.heading(14, color: AppColors.mintSoft),
                  ),
                  const Spacer(),
                  // Sawtooth receipt card
                  ClipPath(
                    clipper: const ReceiptEdgeClipper(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.receiptPaper,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(18),
                        ),
                        border: Border.all(
                          color: AppColors.receiptBorder,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (result.isNewRecord)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              color: AppColors.receiptHeader,
                              child: Row(
                                children: <Widget>[
                                  const McIcon(
                                    'trophy',
                                    size: 26,
                                    color: AppColors.gold,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      tr.newPersonalRecord,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.heading(
                                        14,
                                        color: AppColors.receiptBrown,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                            child: Column(
                              children: <Widget>[
                                _ReceiptRow(
                                  label: tr.rowTime,
                                  value: formatReceiptClock(result.elapsedMs),
                                ),
                                const Divider(color: AppColors.receiptDivider),
                                _ReceiptRow(
                                  label: tr.rowSteps,
                                  value: '${result.steps}',
                                ),
                                const Divider(color: AppColors.receiptDivider),
                                _ReceiptRow(
                                  label: tr.rowItemsDelivered,
                                  value:
                                      '${result.collectedItems}/${result.totalItems}',
                                ),
                                if (result.isTwoPhase) ...<Widget>[
                                  const Divider(color: AppColors.receiptDivider),
                                  _CriterionRow(
                                    label: tr.starCheckoutCondition,
                                    met: result.won,
                                    tr: tr,
                                  ),
                                  const SizedBox(height: 4),
                                  _CriterionRow(
                                    label: tr.starLiberationCondition,
                                    met: result.ghostLiberated,
                                    tr: tr,
                                  ),
                                  const SizedBox(height: 4),
                                  _CriterionRow(
                                    label: tr.starParCondition(result.parSteps),
                                    met: result.steps <= result.parSteps,
                                    tr: tr,
                                  ),
                                  const SizedBox(height: 6),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      tr.starBreakdown(
                                        result.normalSteps,
                                        result.hauntedSteps,
                                        result.steps,
                                      ),
                                      style: AppTypography.body(
                                        12,
                                        color: AppColors.receiptBrown,
                                      ),
                                    ),
                                  ),
                                  if (result.ghostLiberated &&
                                      result.steps > result.parSteps) ...<Widget>[
                                    const SizedBox(height: 2),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        tr.starParExceeded(
                                          result.steps - result.parSteps,
                                        ),
                                        style: AppTypography.body(
                                          12,
                                          color: const Color(0xFF92400E),
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (result.bestStars != null) ...<Widget>[
                                    const SizedBox(height: 2),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        tr.starBest(result.bestStars!),
                                        style: AppTypography.heading(
                                          12,
                                          color: AppColors.receiptBrown,
                                        ),
                                      ),
                                    ),
                                  ],
                                ] else if (result.stars == null) ...<Widget>[
                                  const SizedBox(height: 6),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      tr.starNoRating,
                                      style: AppTypography.body(
                                        12,
                                        color: AppColors.receiptMuted,
                                      ),
                                    ),
                                  ),
                                ],
                                if (result.previousRecord != null) ...<Widget>[
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      tr.previousBestLine(
                                        result.previousRecord!.bestSteps,
                                        formatReceiptClock(
                                          result.previousRecord!.bestElapsedMs,
                                        ),
                                      ),
                                      style: AppTypography.body(
                                        12,
                                        color: AppColors.receiptMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (result.hasNextLevel) ...<Widget>[
                    McButton(
                      key: const Key('win_btn_next'),
                      label: tr.btnNextShift,
                      iconName: 'next',
                      variant: McButtonVariant.primary,
                      onPressed: onNextLevel,
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: McButton(
                          key: const Key('win_btn_replay'),
                          label: tr.btnRestart,
                          iconName: 'restart',
                          variant: McButtonVariant.secondary,
                          onPressed: onReplay,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: McButton(
                          key: const Key('win_btn_menu'),
                          label: tr.btnBackToMenu,
                          iconName: 'home',
                          variant: McButtonVariant.secondary,
                          onPressed: onBackToMenu,
                        ),
                      ),
                    ],
                  ),
                ],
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
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(15, color: AppColors.receiptLabel),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: AppTypography.metric(16, color: AppColors.inkResult),
          ),
        ],
      ),
    );
  }
}

/// Ca 6 Promotion screen matching `Assets/01_screen_mockups/all_levels_completed.png`.
/// Uses `bg_manager.png` (which already includes Manager Linh in suit; no duplicate Linh).
class PromotionScreen extends StatelessWidget {
  const PromotionScreen({
    super.key,
    required this.promotion,
    required this.onBackToMenu,
    required this.onReplayShift,
    required this.onOpenRecords,
    this.language = UiLanguage.en,
  });

  final UiPromotionData promotion;
  final VoidCallback onBackToMenu;
  final VoidCallback onReplayShift;
  final VoidCallback onOpenRecords;
  final UiLanguage language;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const McAssetImage(
            UiAssets.bgManager,
            fit: BoxFit.cover,
            fallback: DecoratedBox(
              decoration: BoxDecoration(color: Color(0xFF0A1D26)),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: <double>[0.0, 0.28, 0.55, 0.85, 1.0],
                colors: <Color>[
                  Color(0x9006141B),
                  Color(0x2206141B),
                  Color(0x0006141B),
                  Color(0xAA06141B),
                  Color(0xDC06141B),
                ],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 32).clamp(0, double.infinity),
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                  Text(
                    tr.promoTopTag,
                    textAlign: TextAlign.center,
                    style: AppTypography.heading(12, color: AppColors.mintSoft),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr.promoTitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.heading(30, color: AppColors.goldBright),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr.promoSubtitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.heading(14, color: AppColors.mintSoft),
                  ),
                  const Spacer(),
                  // Certificate card
                  ClipPath(
                    clipper: const ReceiptEdgeClipper(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.certPaper,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        border: Border.all(
                          color: AppColors.certBorder,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            color: AppColors.certHeader,
                            child: Row(
                              children: <Widget>[
                                McAssetImage(
                                  UiAssets.managerBadge,
                                  width: 28,
                                  height: 28,
                                  fallback: const McIcon(
                                    'trophy',
                                    size: 24,
                                    color: AppColors.goldBright,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    tr.promoCertHeader,
                                    style: AppTypography.heading(
                                      14,
                                      color: AppColors.goldBright,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                            child: Column(
                              children: <Widget>[
                                _CertRow(
                                  label: tr.promoRowShifts,
                                  value: tr.promoShiftsVal(
                                    promotion.completedShifts,
                                    promotion.totalShifts,
                                  ),
                                ),
                                const Divider(color: Color(0xFFC9B795)),
                                _CertRow(
                                  label: tr.promoRowTime,
                                  value: formatReceiptClock(
                                    promotion.totalFirstClearMs,
                                  ),
                                ),
                                const Divider(color: Color(0xFFC9B795)),
                                _CertRow(
                                  label: tr.promoRowRole,
                                  value: tr.promoRoleVal(promotion.titleRole),
                                ),
                                const Divider(color: Color(0xFFC9B795)),
                                _CertRow(
                                  label: tr.promoRowFinalOrder,
                                  value: tr.promoFinalOrderVal(
                                    promotion.finalOrderCollected,
                                    promotion.finalOrderTotal,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  tr.promoFooterNote,
                                  style: AppTypography.body(
                                    11,
                                    color: AppColors.certSubtle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  McButton(
                    key: const Key('promo_btn_menu'),
                    label: tr.btnBackToMenuFull,
                    iconName: 'home',
                    variant: McButtonVariant.primary,
                    onPressed: onBackToMenu,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: McButton(
                          key: const Key('promo_btn_replay'),
                          label: tr.btnReplayShift,
                          iconName: 'restart',
                          variant: McButtonVariant.secondary,
                          onPressed: onReplayShift,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: McButton(
                          key: const Key('promo_btn_records'),
                          label: tr.btnAchievements,
                          iconName: 'trophy',
                          variant: McButtonVariant.secondary,
                          onPressed: onOpenRecords,
                        ),
                      ),
                    ],
                  ),
                ],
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
}

class _CertRow extends StatelessWidget {
  const _CertRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(13, color: AppColors.inkCert),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: AppTypography.metric(13, color: AppColors.inkCert),
          ),
        ],
      ),
    );
  }
}

/// Settings screen matching `Assets/01_screen_mockups/settings.png`,
/// extended with English / Tiếng Việt language switcher (English default).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.onToggleSound,
    required this.onToggleVibration,
    required this.onToggleReduceMotion,
    required this.onBack,
    this.onChangeLanguage,
  });

  final UiSettingsData settings;
  final ValueChanged<bool> onToggleSound;
  final ValueChanged<bool> onToggleVibration;
  final ValueChanged<bool> onToggleReduceMotion;
  final VoidCallback onBack;
  final ValueChanged<UiLanguage>? onChangeLanguage;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(settings.language);
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                tr.settingsTag,
                style: AppTypography.heading(12, color: AppColors.mint),
              ),
              const SizedBox(height: 4),
              Text(
                tr.settingsTitle,
                style: AppTypography.heading(28, color: AppColors.light),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: <Widget>[
                    // Language selector card (English default / Tiếng Việt)
                    _LanguageSelectorCard(
                      key: const Key('settings_language'),
                      title: tr.settingsLanguage,
                      subtitle: tr.settingsLanguageSub,
                      current: settings.language,
                      onChanged: onChangeLanguage,
                    ),
                    const SizedBox(height: 12),
                    _SettingsToggleCard(
                      key: const Key('settings_sound'),
                      iconName:
                          settings.soundEnabled ? 'sound_on' : 'sound_off',
                      title: tr.settingsSound,
                      subtitle: tr.settingsSoundSub,
                      value: settings.soundEnabled,
                      onChanged: onToggleSound,
                    ),
                    const SizedBox(height: 12),
                    _SettingsToggleCard(
                      key: const Key('settings_vibration'),
                      iconName: settings.vibrationEnabled
                          ? 'vibration_on'
                          : 'vibration_off',
                      title: tr.settingsVibration,
                      subtitle: tr.settingsVibrationSub,
                      value: settings.vibrationEnabled,
                      onChanged: onToggleVibration,
                    ),
                    const SizedBox(height: 12),
                    _SettingsToggleCard(
                      key: const Key('settings_reduce_motion'),
                      iconName: 'motion',
                      title: tr.settingsReduceMotion,
                      subtitle: tr.settingsReduceMotionSub,
                      value: settings.reduceMotion,
                      onChanged: onToggleReduceMotion,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xCC1C3A46),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF6B9BA4)),
                      ),
                      child: Row(
                        children: <Widget>[
                          const McIcon('up', size: 24, color: AppColors.light),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  tr.settingsControls,
                                  style: AppTypography.heading(
                                    16,
                                    color: AppColors.light,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  tr.settingsControlsSub,
                                  style: AppTypography.body(
                                    13,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              McButton(
                key: const Key('settings_btn_back'),
                label: tr.btnBack,
                iconName: 'back',
                variant: McButtonVariant.secondary,
                onPressed: onBack,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageSelectorCard extends StatelessWidget {
  const _LanguageSelectorCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.current,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final UiLanguage current;
  final ValueChanged<UiLanguage>? onChanged;

  Widget _pill(UiLanguage lang, String label, Key key) {
    final selected = current == lang;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: key,
            onTap: onChanged == null ? null : () => onChanged!(lang),
            borderRadius: BorderRadius.circular(10),
            child: Ink(
              height: 44,
              decoration: BoxDecoration(
                color: selected ? AppColors.mint : const Color(0xFF16303B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected
                      ? const Color(0xFFB3F7E1)
                      : const Color(0xFF567D84),
                  width: 1.4,
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: AppTypography.heading(
                    14,
                    color: selected ? AppColors.ink : AppColors.paperWarm,
                  ).copyWith(fontFamily: AppTypography.fontFor(lang)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: const Color(0xCC1C3A46),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF6B9BA4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.language_rounded, size: 24, color: AppColors.light),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppTypography.heading(16, color: AppColors.light),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.body(
                        13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _pill(UiLanguage.en, 'English', const Key('lang_btn_en')),
              const SizedBox(width: 10),
              _pill(UiLanguage.vi, 'Tiếng Việt', const Key('lang_btn_vi')),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsToggleCard extends StatelessWidget {
  const _SettingsToggleCard({
    super.key,
    required this.iconName,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String iconName;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xCC1C3A46),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF6B9BA4)),
      ),
      child: Row(
        children: <Widget>[
          McIcon(iconName, size: 24, color: AppColors.light),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTypography.heading(16, color: AppColors.light),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.body(13, color: AppColors.secondaryText),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.mint,
            activeThumbColor: AppColors.light,
            inactiveTrackColor: const Color(0xFF47646D),
            inactiveThumbColor: AppColors.paperWarm,
          ),
        ],
      ),
    );
  }
}

class _CriterionRow extends StatelessWidget {
  const _CriterionRow({
    required this.label,
    required this.met,
    required this.tr,
  });

  final String label;
  final bool met;
  final AppStrings tr;

  @override
  Widget build(BuildContext context) {
    final status = met ? tr.starConditionMet : tr.starConditionNotMet;
    return Row(
      children: <Widget>[
        Image.asset(
          met ? UiAssets.iconCriterionMet : UiAssets.iconCriterionPending,
          width: 16,
          height: 16,
          errorBuilder: (_, __, ___) => Icon(
            met ? Icons.check_circle_outline : Icons.radio_button_unchecked,
            size: 16,
            color: met ? const Color(0xFF1F7A5C) : AppColors.receiptMuted,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: AppTypography.body(12, color: AppColors.ink),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          status,
          style: AppTypography.heading(
            11,
            color: met ? const Color(0xFF1F7A5C) : AppColors.receiptMuted,
          ),
        ),
      ],
    );
  }
}
