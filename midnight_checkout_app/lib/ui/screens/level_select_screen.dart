import 'package:material_ui/material_ui.dart';

import '../models/ui_models.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/camera_fx.dart';
import '../widgets/mc_asset_image.dart';

/// The monitor wall: one camera per shift, static where there is no signal.
class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({
    super.key,
    required this.levels,
    required this.isRecordsView,
    required this.onSelectLevel,
    required this.onBackToMenu,
    this.onSettings,
    this.language = UiLanguage.en,
  });

  final List<UiLevelSummary> levels;
  final bool isRecordsView;
  final ValueChanged<int> onSelectLevel;
  final VoidCallback onBackToMenu;
  final VoidCallback? onSettings;
  final UiLanguage language;

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  int? _lockedLevelNumber;

  void _open(UiLevelSummary level) {
    if (!level.unlocked) {
      setState(() => _lockedLevelNumber = level.levelNumber);
    } else if (!widget.isRecordsView) {
      widget.onSelectLevel(level.levelNumber);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppStrings.of(widget.language);
    final next = widget.levels
        .where((level) => level.unlocked && !level.completed)
        .firstOrNull;
    final locked = _lockedLevelNumber;
    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('level_select_btn_menu'),
                    onPressed: widget.onBackToMenu,
                    tooltip: tr.btnBackToMenu,
                    icon: const McIcon('back', color: AppColors.paper),
                  ),
                  const Expanded(
                    child: CameraTag(name: 'CAM ALL', trailing: CameraClock()),
                  ),
                  if (widget.onSettings != null)
                    IconButton(
                      onPressed: widget.onSettings,
                      tooltip: tr.btnSettings,
                      icon: const McIcon('settings', color: AppColors.paper),
                    )
                  else
                    const SizedBox(width: 16),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isRecordsView
                        ? tr.personalRecordsTitle
                        : tr.selectShiftTitle,
                    style: AppTypography.heading(24, color: AppColors.paper),
                  ),
                  if (widget.isRecordsView)
                    Text(
                      tr.rankingRule,
                      key: const Key('records_ranking_rule'),
                      style: AppTypography.body(12, color: AppColors.mutedText),
                    ),
                  if (locked != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        tr.lockedNotice(locked),
                        key: const Key('locked_level_notice'),
                        style: AppTypography.body(14, color: AppColors.gold),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  const gap = 10.0;
                  final columns = box.maxWidth >= 640 ? 3 : 2;
                  final rows = (widget.levels.length / columns).ceil();
                  // Fill the wall when the feeds fit, scroll when they do not.
                  final height = rows == 0
                      ? 168.0
                      : ((box.maxHeight - 14 - gap * (rows - 1)) / rows).clamp(
                          168.0,
                          280.0,
                        );
                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: gap,
                      crossAxisSpacing: gap,
                      mainAxisExtent: height,
                    ),
                    itemCount: widget.levels.length,
                    itemBuilder: (context, index) {
                      final level = widget.levels[index];
                      return _CameraFeed(
                        key: Key('level_card_${level.levelNumber}'),
                        level: level,
                        highlighted: level == next,
                        showRecord: widget.isRecordsView,
                        tr: tr,
                        onTap: () => _open(level),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraFeed extends StatelessWidget {
  const _CameraFeed({
    super.key,
    required this.level,
    required this.highlighted,
    required this.showRecord,
    required this.tr,
    required this.onTap,
  });

  final UiLevelSummary level;
  final bool highlighted, showRecord;
  final AppStrings tr;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final code = level.levelNumber.toString().padLeft(2, '0');
    final title = tr.localizeLevelTitle(level.levelNumber, level.title);
    final live = level.unlocked;
    final ink = live ? AppColors.paper : AppColors.mutedText;
    final record = level.record;
    final stars = (level.bestStars ?? 0).clamp(0, 3);
    final note = !live
        ? tr.noSignal
        : !showRecord
        ? null
        : record == null
        ? tr.noRecordYet
        : '${tr.stepsLabel(record.bestSteps)}, '
              '${formatReceiptClock(record.bestElapsedMs)}';

    return Semantics(
      button: true,
      label:
          '${tr.shiftStatusTag(level.levelNumber, level.completed, live)}, '
          '$title',
      child: ColoredBox(
        color: AppColors.inkDeep,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (live) ...[
              McAssetImage(
                'assets/ui/shift_cards/shift_$code.jpg',
                fit: BoxFit.cover,
                fallback: const ColoredBox(color: AppColors.tealDark),
              ),
              const CameraScreen(rolling: false),
            ] else
              const Opacity(opacity: .30, child: CameraStatic()),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, .32, .5, 1],
                  colors: [
                    Color(0x990A1B24),
                    Color(0x000A1B24),
                    Color(0x330A1B24),
                    Color(0xF20A1B24),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(
                  color: highlighted ? AppColors.mint : AppColors.line,
                  width: highlighted ? 3 : 1.5,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CAM $code',
                    style: AppTypography.metric(13, color: ink),
                  ),
                  const Spacer(),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.heading(16, color: ink),
                  ),
                  const SizedBox(height: 4),
                  if (note != null)
                    Text(
                      note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(12, color: AppColors.mutedText),
                    ),
                  if (live)
                    Semantics(
                      label: tr.starOutcome(stars),
                      child: ExcludeSemantics(
                        child: Row(
                          children: [
                            for (var i = 0; i < 3; i++)
                              Icon(
                                i < stars
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                key: Key('shift_${level.levelNumber}_star_$i'),
                                size: 19,
                                color: i < stars
                                    ? AppColors.gold
                                    : AppColors.mutedText,
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                splashColor: AppColors.mint.withValues(alpha: .18),
                highlightColor: AppColors.mint.withValues(alpha: .10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
