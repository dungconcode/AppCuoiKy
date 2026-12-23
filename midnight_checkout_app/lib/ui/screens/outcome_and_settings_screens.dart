import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/ui_models.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/ui_assets.dart';
import '../widgets/camera_fx.dart';
import '../widgets/mc_asset_image.dart';
import '../widgets/mc_glass.dart';

/// The feed drops: "Signal lost" crosses the picture of the encounter.
/// `bg_loss.png` already contains Linh and the ghost.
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

    final titleText = isDemonLoss
        ? tr.demonLossTitle
        : isTwoPhaseGhostLoss
        ? tr.ghostLossTitle
        : tr.caughtTitle;

    final bodyText = isDemonLoss
        ? tr.demonLossBody
        : isTwoPhaseGhostLoss && result.ghostId != null && result.wishId != null
        ? tr.ghostLossNoWish(
            tr.ghostName(result.ghostId!),
            tr.wishName(result.wishId!),
          )
        : tr.caughtStory;

    final dialogueLine = isDemonLoss
        ? '“${tr.customerDemonLine}”'
        : isTwoPhaseGhostLoss && result.ghostId != null
        ? '“${tr.ghostCaughtLine(result.ghostId!)}”'
        : null;

    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: LayoutBuilder(
        builder: (context, screen) => Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: screen.maxHeight * .74,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  McAssetImage(
                    isDemonLoss
                        ? UiAssets.bgCustomerDemonLoss
                        : UiAssets.bgLoss,
                    fit: BoxFit.cover,
                    fallback: const ColoredBox(color: AppColors.tealDark),
                  ),
                  const Opacity(opacity: .13, child: CameraStatic()),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: <double>[0, .2, .62, 1],
                        colors: <Color>[
                          Color(0xB30A1B24),
                          Color(0x000A1B24),
                          Color(0x000A1B24),
                          AppColors.inkDeep,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const CameraScreen(),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                            child: CameraTag(
                              name: 'CAM $camCode',
                              trailing: const CameraClock(),
                            ),
                          ),
                          // Short phones give the space to the buttons.
                          SizedBox(
                            height: math.min(
                              box.maxHeight * .40,
                              math.max(100, box.maxHeight - 440),
                            ),
                          ),
                          SignalBand(text: tr.shiftPhaseGlitch),
                          const Spacer(),
                          const SizedBox(height: 18),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Text(
                                  titleText,
                                  key: const Key('loss_screen_title'),
                                  style: AppTypography.heading(
                                    29,
                                    color: AppColors.paper,
                                  ),
                                ),
                                if (dialogueLine != null) ...<Widget>[
                                  const SizedBox(height: 4),
                                  Text(
                                    dialogueLine,
                                    style: AppTypography.heading(
                                      16,
                                      color: AppColors.gold,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Text(bodyText, style: AppTypography.body(14)),
                                if (isDemonLoss &&
                                    (result.missingSkus.isNotEmpty ||
                                        result
                                            .wrongSkus
                                            .isNotEmpty)) ...<Widget>[
                                  const SizedBox(height: 10),
                                  _LossDetails(result: result, tr: tr),
                                ],
                                const SizedBox(height: 8),
                                Text(
                                  '${tr.shiftTitleLine(result.levelNumber, result.levelTitle)}'
                                  ' · ${formatHudClock(result.elapsedMs)}',
                                  style: AppTypography.metric(
                                    13,
                                    color: AppColors.mutedText,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                McButton(
                                  key: const Key('caught_btn_retry'),
                                  label: tr.btnRetryShift,
                                  iconName: 'restart',
                                  variant: McButtonVariant.primary,
                                  onPressed: onRetry,
                                ),
                                const SizedBox(height: 8),
                                McButton(
                                  key: const Key('caught_btn_levels'),
                                  label: tr.btnBackToLevels,
                                  iconName: 'back',
                                  onPressed: onBackToLevels,
                                ),
                              ],
                            ),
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
      ),
    );
  }
}

class _LossDetails extends StatelessWidget {
  const _LossDetails({required this.result, required this.tr});

  final UiResultSummary result;
  final AppStrings tr;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('demon_discrepancy_card'),
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
    decoration: const BoxDecoration(
      color: AppColors.tealDark,
      border: Border(left: BorderSide(color: AppColors.dangerRed, width: 4)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (result.missingSkus.isNotEmpty)
          Text(
            tr.demonLossMissing(tr.localizeSkuList(result.missingSkus)),
            style: AppTypography.body(14, color: AppColors.gold),
          ),
        if (result.wrongSkus.isNotEmpty)
          Text(
            tr.demonLossWrong(tr.localizeSkuList(result.wrongSkus)),
            style: AppTypography.body(14, color: AppColors.dangerText),
          ),
      ],
    ),
  );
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
    final localizedTitle = tr.localizeLevelTitle(
      result.levelNumber,
      result.levelTitle,
    );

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
                stops: <double>[0.0, 0.24, 0.40, 0.72, 1.0],
                colors: <Color>[
                  Color(0xE60A1B24),
                  Color(0xB30A1B24),
                  Color(0x000A1B24),
                  Color(0x990A1B24),
                  Color(0xDC0A1B24),
                ],
              ),
            ),
          ),
          const CameraScreen(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 32).clamp(
                      0,
                      double.infinity,
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        CameraTag(
                          name: 'CAM $caCode',
                          trailing: const CameraClock(),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          result.isTwoPhase && result.stars == 3
                              ? tr.starThreeTitle
                              : tr.winTitle,
                          style: AppTypography.heading(
                            31,
                            color: AppColors.mint,
                          ),
                        ),
                        Text(
                          localizedTitle,
                          style: AppTypography.heading(
                            16,
                            color: AppColors.paper,
                          ),
                        ),
                        if (result.isTwoPhase &&
                            result.stars != null) ...<Widget>[
                          const SizedBox(height: 6),
                          Row(
                            key: const Key('win_stars_row'),
                            children: <Widget>[
                              for (var s = 1; s <= 3; s++)
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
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
                              const SizedBox(width: 6),
                              Text(
                                tr.starOutcome(result.stars!),
                                style: AppTypography.heading(
                                  20,
                                  color: AppColors.gold,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          '$deadlineTag$unlockTag',
                          style: AppTypography.heading(
                            14,
                            color: AppColors.paper,
                          ),
                        ),
                        const Spacer(),
                        // Sawtooth receipt card
                        ClipPath(
                          clipper: const ReceiptEdgeClipper(),
                          child: Container(
                            color: AppColors.paper,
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
                                    color: AppColors.gold,
                                    child: Row(
                                      children: <Widget>[
                                        const McIcon(
                                          'trophy',
                                          size: 24,
                                          color: AppColors.inkDeep,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            tr.newPersonalRecord,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.heading(
                                              16,
                                              color: AppColors.inkDeep,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    14,
                                    16,
                                    20,
                                  ),
                                  child: Column(
                                    children: <Widget>[
                                      _ReceiptRow(
                                        label: tr.rowTime,
                                        value: formatReceiptClock(
                                          result.elapsedMs,
                                        ),
                                      ),
                                      const Divider(
                                        color: AppColors.receiptDivider,
                                      ),
                                      _ReceiptRow(
                                        label: tr.rowSteps,
                                        value: '${result.steps}',
                                      ),
                                      const Divider(
                                        color: AppColors.receiptDivider,
                                      ),
                                      _ReceiptRow(
                                        label: tr.rowItemsDelivered,
                                        value:
                                            '${result.collectedItems}/${result.totalItems}',
                                      ),
                                      if (result.isTwoPhase) ...<Widget>[
                                        const Divider(
                                          color: AppColors.receiptDivider,
                                        ),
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
                                          label: tr.starParCondition(
                                            result.parSteps,
                                          ),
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
                                            result.steps >
                                                result.parSteps) ...<Widget>[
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
                                        if (result.bestStars !=
                                            null) ...<Widget>[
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
                                      ] else if (result.stars ==
                                          null) ...<Widget>[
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
                                      const SizedBox(height: 6),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          tr.rankingRule,
                                          key: const Key('win_ranking_rule'),
                                          style: AppTypography.body(
                                            11,
                                            color: AppColors.receiptMuted,
                                          ),
                                        ),
                                      ),
                                      if (result.previousRecord !=
                                          null) ...<Widget>[
                                        const SizedBox(height: 8),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            tr.previousBestLine(
                                              result.previousRecord!.bestSteps,
                                              formatReceiptClock(
                                                result
                                                    .previousRecord!
                                                    .bestElapsedMs,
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
                                onPressed: onReplay,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: McButton(
                                key: const Key('win_btn_menu'),
                                label: tr.btnBackToMenu,
                                iconName: 'home',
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
          const CameraScreen(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 32).clamp(
                      0,
                      double.infinity,
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const CameraTag(
                          name: 'CAM ALL',
                          trailing: CameraClock(),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          tr.promoTitle,
                          style: AppTypography.heading(
                            31,
                            color: AppColors.gold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr.promoTopTag,
                          style: AppTypography.heading(
                            15,
                            color: AppColors.paper,
                          ),
                        ),
                        Text(
                          tr.promoSubtitle,
                          style: AppTypography.heading(
                            14,
                            color: AppColors.mint,
                          ),
                        ),
                        const Spacer(),
                        // Certificate card
                        ClipPath(
                          clipper: const ReceiptEdgeClipper(),
                          child: Container(
                            color: AppColors.paper,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  color: AppColors.gold,
                                  child: Row(
                                    children: <Widget>[
                                      McAssetImage(
                                        UiAssets.managerBadge,
                                        width: 28,
                                        height: 28,
                                        fallback: const McIcon(
                                          'trophy',
                                          size: 24,
                                          color: AppColors.inkDeep,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          tr.promoCertHeader,
                                          style: AppTypography.heading(
                                            16,
                                            color: AppColors.inkDeep,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    12,
                                    16,
                                    18,
                                  ),
                                  child: Column(
                                    children: <Widget>[
                                      _CertRow(
                                        label: tr.promoRowShifts,
                                        value: tr.promoShiftsVal(
                                          promotion.completedShifts,
                                          promotion.totalShifts,
                                        ),
                                      ),
                                      const Divider(
                                        color: AppColors.receiptDivider,
                                      ),
                                      _CertRow(
                                        label: tr.promoRowTime,
                                        value: formatReceiptClock(
                                          promotion.totalFirstClearMs,
                                        ),
                                      ),
                                      const Divider(
                                        color: AppColors.receiptDivider,
                                      ),
                                      _CertRow(
                                        label: tr.promoRowRole,
                                        value: tr.promoRoleVal(
                                          promotion.titleRole,
                                        ),
                                      ),
                                      const Divider(
                                        color: AppColors.receiptDivider,
                                      ),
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
                                onPressed: onReplayShift,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: McButton(
                                key: const Key('promo_btn_records'),
                                label: tr.btnAchievements,
                                iconName: 'trophy',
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

/// Settings, including the English / Tiếng Việt switcher (English default).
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
    Widget toggle(
      String id,
      String icon,
      String title,
      String subtitle,
      bool value,
      ValueChanged<bool> onChanged,
    ) => _SettingsRow(
      key: Key('settings_$id'),
      icon: McIcon(icon, size: 22, color: AppColors.mint),
      title: title,
      subtitle: subtitle,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: AppColors.mint,
        activeThumbColor: AppColors.inkDeep,
        inactiveTrackColor: AppColors.tealDark,
        inactiveThumbColor: AppColors.mutedText,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const CameraScreen(rolling: false),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const CameraTag(name: 'CAM 00', trailing: CameraClock()),
                  const SizedBox(height: 14),
                  Text(
                    tr.settingsTitle,
                    style: AppTypography.heading(28, color: AppColors.paper),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView(
                      children: <Widget>[
                        _SettingsRow(
                          key: const Key('settings_language'),
                          icon: const Icon(
                            Icons.language_rounded,
                            size: 22,
                            color: AppColors.mint,
                          ),
                          title: tr.settingsLanguage,
                          subtitle: tr.settingsLanguageSub,
                          below: Row(
                            children: <Widget>[
                              _languageButton(UiLanguage.en, 'English'),
                              const SizedBox(width: 8),
                              _languageButton(UiLanguage.vi, 'Tiếng Việt'),
                            ],
                          ),
                        ),
                        toggle(
                          'sound',
                          settings.soundEnabled ? 'sound_on' : 'sound_off',
                          tr.settingsSound,
                          tr.settingsSoundSub,
                          settings.soundEnabled,
                          onToggleSound,
                        ),
                        toggle(
                          'vibration',
                          settings.vibrationEnabled
                              ? 'vibration_on'
                              : 'vibration_off',
                          tr.settingsVibration,
                          tr.settingsVibrationSub,
                          settings.vibrationEnabled,
                          onToggleVibration,
                        ),
                        toggle(
                          'reduce_motion',
                          'motion',
                          tr.settingsReduceMotion,
                          tr.settingsReduceMotionSub,
                          settings.reduceMotion,
                          onToggleReduceMotion,
                        ),
                        _SettingsRow(
                          icon: const McIcon(
                            'up',
                            size: 22,
                            color: AppColors.mint,
                          ),
                          title: tr.settingsControls,
                          subtitle: tr.settingsControlsSub,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  McButton(
                    key: const Key('settings_btn_back'),
                    label: tr.btnBack,
                    iconName: 'back',
                    onPressed: onBack,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _languageButton(UiLanguage lang, String label) {
    final selected = settings.language == lang;
    final change = onChangeLanguage;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: selected ? AppColors.mint : AppColors.inkDeep,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: selected ? AppColors.mint : AppColors.line,
              width: 1.5,
            ),
          ),
          child: InkWell(
            key: Key('lang_btn_${lang.name}'),
            onTap: change == null ? null : () => change(lang),
            child: SizedBox(
              height: AppTheme.minTouchTarget,
              child: Center(
                child: Text(
                  label,
                  style: AppTypography.heading(
                    15,
                    color: selected ? AppColors.inkDeep : AppColors.paper,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.below,
  });

  final Widget icon;
  final String title, subtitle;
  final Widget? trailing, below;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
    color: AppColors.tealDark,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            icon,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTypography.heading(17, color: AppColors.paper),
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.body(13, color: AppColors.mutedText),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        if (below != null) ...<Widget>[const SizedBox(height: 12), below!],
      ],
    ),
  );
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
