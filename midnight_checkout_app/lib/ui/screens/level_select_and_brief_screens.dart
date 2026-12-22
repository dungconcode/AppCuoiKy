import 'package:material_ui/material_ui.dart';

import '../models/ui_models.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/ui_assets.dart';
import '../widgets/mc_asset_image.dart';
import '../widgets/mc_glass.dart';

/// Order Brief screen matching `Assets/01_screen_mockups/order_brief.png`.
class OrderBriefScreen extends StatelessWidget {
  const OrderBriefScreen({
    super.key,
    required this.level,
    required this.onStartShift,
    required this.onBack,
    this.language = UiLanguage.en,
  });

  final UiLevelSummary level;
  final VoidCallback onStartShift;
  final VoidCallback onBack;
  final UiLanguage language;

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(language);
    final title = tr.localizeLevelTitle(level.levelNumber, level.title);
    final destination = tr.localizeDestination(level.destination);
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                tr.orderBriefTag(level.levelNumber),
                style: AppTypography.heading(12, color: AppColors.mint),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: AppTypography.heading(26, color: AppColors.light),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.receiptPaper,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF93B3A8),
                      width: 1.6,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (level.isTwoPhase) ...<Widget>[
                        Text(
                          tr.livingOrderTitle.toUpperCase(),
                          style: AppTypography.heading(
                            12,
                            color: AppColors.receiptBrown,
                          ),
                        ),
                        if (level.customerId != null) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            '${tr.customerName(level.customerId!)}: “${tr.customerOrderLine(tr.localizeSkuList(level.normalItemSkus))}”',
                            style: AppTypography.body(13, color: AppColors.ink),
                          ),
                        ],
                        const SizedBox(height: 10),
                      ],
                      Container(
                        height: 2,
                        color: const Color(0xFF9AB4AA),
                        margin: const EdgeInsets.only(bottom: 14),
                      ),
                      Expanded(
                        child: ListView.separated(
                          itemCount: level.isTwoPhase
                              ? level.normalItemSkus.length
                              : level.itemNames.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, i) {
                            final key = level.isTwoPhase
                                ? level.normalItemSkus[i]
                                : (i < level.itemAssetKeys.length
                                    ? level.itemAssetKeys[i]
                                    : 'bento');
                            final label = level.isTwoPhase
                                ? tr.livingOrderLine(tr.skuName(key), 1)
                                : tr.localizeItemName(level.itemNames[i]);
                            return Row(
                              children: <Widget>[
                                McAssetImage(
                                  UiAssets.itemIcon(key),
                                  width: 44,
                                  height: 44,
                                  fallback: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.goldLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${i + 1}',
                                      style: AppTypography.heading(
                                        18,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    label,
                                    style: AppTypography.heading(
                                      18,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (level.isTwoPhase) ...<Widget>[
                        Container(
                          key: const Key('normal_order_warning_box'),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0x22B45309),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFB45309),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Icon(
                                Icons.warning_amber_rounded,
                                size: 20,
                                color: Color(0xFF92400E),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  tr.normalOrderWarning,
                                  style: AppTypography.heading(
                                    12,
                                    color: const Color(0xFF78350F),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        tr.deliverDeadlineLine(
                          destination,
                          level.deadlineSeconds,
                        ),
                        style: AppTypography.heading(14, color: AppColors.ink),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              McButton(
                key: const Key('order_brief_btn_start'),
                label: tr.btnStartShift,
                iconName: 'play',
                variant: McButtonVariant.primary,
                onPressed: onStartShift,
              ),
              const SizedBox(height: 10),
              McButton(
                key: const Key('order_brief_btn_back'),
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
