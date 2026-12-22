import 'package:material_ui/material_ui.dart';
import 'models/ui_models.dart';
import 'screens/shift_intro_screen.dart';
import 'shift_floor.dart';
import 'shift_flow.dart';
import 'shift_pages.dart';
import 'store_board.dart';

String _clock(int ms, {bool precise = false}) {
  String two(int n) => n.toString().padLeft(2, '0');
  final basic = '${two(ms ~/ 60000)}:${two(ms ~/ 1000 % 60)}';
  return precise ? '$basic,${(ms % 1000).toString().padLeft(3, '0')}' : basic;
}

class CheckoutView extends StatelessWidget {
  const CheckoutView({
    super.key,
    required this.state,
    required this.actions,
    required this.art,
  });
  final UiAppState state;
  final UiCallbacks actions;
  final BoardArt art;
  Widget _game(UiBoardSnapshot s) {
    Cell cell(UiGridPos pos) => (row: pos.row, col: pos.col);
    final locked = s.isPaused || s.isSlowed;
    void move(AxisDirection dir) =>
        actions.onMove(UiDirection.values.byName(dir.name));
    final items = [...s.items]..sort((a, b) => a.id.compareTo(b.id));
    final painter = StoreBoardPainter(
      art: art,
      rows: s.gridRows,
      itemKeys: items.map((i) => i.assetKey).toList(),
      collected: {
        for (final i in items)
          if (i.collected) i.assetKey,
      },
      exitKey: s.exitAssetKey,
      exitOpen: s.allItemsCollected,
      chilled: s.levelNumber == 2,
      vision: s.visionCells.map(cell).toSet(),
      beam: s.flashlightCells.map(cell).toSet(),
      puddles: {for (final p in s.puddles) cell(p.pos)},
      actors: [
        for (final g in s.ghosts)
          (
            cell: cell(g.pos),
            atlasKey: '${g.type.spriteId} · ${g.facing.atlasFacing}',
            visible: g.visible || g.revealedByFlashlight,
          ),
        (
          cell: cell(s.playerPos),
          atlasKey: 'player · ${s.playerFacing.atlasFacing}',
          visible: true,
        ),
      ],
    );
    final missing = s.earlyExitMissingNames;
    return ShiftFloor(
      title: 'Màn ${s.levelNumber} · ${s.subtitleTag}',
      details:
          '${s.gridSize}×${s.gridSize} · ${items.length} món · ${s.ghosts.length} ma · Tối ưu ${s.optimalSteps} bước',
      order: 'Phiếu đơn · ${s.levelTitle}',
      metrics: _metrics(s),
      banner: missing.isNotEmpty
          ? 'Còn thiếu ${missing.length} món · ${missing.join(', ')}'
          : '${items.map((i) => "${i.collected ? '✓ ' : ''}${i.name}").join(' · ')}  |  ${s.destination}',
      board: Semantics(
        label:
            'Mê cung. Linh ở hàng ${s.playerPos.row}, cột ${s.playerPos.col}',
        child: AnimatedStoreBoard(
          key: ValueKey(s.runId),
          board: painter,
          duration: s.isPaused || state.settings.reduceMotion
              ? Duration.zero
              : Duration(
                  milliseconds: s.isSlowed
                      ? s.slowRemainingMs
                      : s.sprintState == UiSprintState.secondStep
                          ? 80
                          : 120,
                ),
        ),
      ),
      controls: ShiftControls(
        move: locked ? null : move,
        aim: (d) => actions.onAimFlashlight(UiDirection.values.byName(d.name)),
        light: s.canToggleFlashlight ? actions.onToggleFlashlight : null,
        sprint: !locked && s.canArmSprint ? actions.onArmSprint : null,
        waitTurn: !locked && s.canWait ? actions.onWait : null,
        lightCount: s.flashlightCharges,
        sprintCount: s.canArmSprint ? 1 : 0,
        lightOn: s.flashlightOn,
      ),
      move: locked ? null : move,
      pause: actions.onPause,
      settings: actions.onOpenSettings,
    );
  }

  String _metrics(UiBoardSnapshot s) =>
      '${_clock(s.elapsedMs)} · ${s.steps} bước · ${s.collectedCount}/${s.totalItems} món${s.isSlowed ? ' · Chậm' : ''}';

  Widget _page() {
    final a = actions,
        s = state,
        level = s.selectedLevel,
        result = s.lastResult,
        promo = s.promotion;
    switch (s.route) {
      case UiScreenRoute.splash:
        return ScenePage(
          scene: 'selection',
          align: MainAxisAlignment.center,
          children: [
            Image.asset('assets/ui/logo/game_logo.png', height: 128),
            Text(s.splashStatusText, textAlign: TextAlign.center),
            LinearProgressIndicator(value: s.splashProgress),
          ],
        );
      case UiScreenRoute.mainMenu:
        final saved = s.savedSessionBrief;
        return CheckoutMenu(
          play: a.onOpenLevelSelect,
          resume: saved == null ? null : a.onContinueSavedSession,
          summary: saved == null
              ? null
              : 'Ca ${saved.levelNumber} · ${saved.steps} bước · ${_clock(saved.elapsedMs)}',
          records: a.onOpenBestResults,
          settings: a.onOpenSettings,
        );
      case UiScreenRoute.bestResults:
      case UiScreenRoute.levelSelect:
        final records = s.route == UiScreenRoute.bestResults;
        return ShiftCatalogue(
          records: records,
          close: a.onBackToMenu,
          cards: [
            for (final l in s.levels)
              ShiftCard(
                number: l.levelNumber,
                title: l.title,
                destination: l.destination,
                completed: l.completed,
                unlocked: l.unlocked,
                record: l.record == null
                    ? null
                    : '${l.record!.bestSteps} bước · ${_clock(l.record!.bestElapsedMs, precise: true)}',
                thumbnail: CustomPaint(
                  painter: StoreBoardPainter(
                    art: art,
                    rows: l.gridRows,
                    itemKeys: l.itemAssetKeys,
                    collected: const {},
                    exitKey: l.exitAssetKey,
                    exitOpen: false,
                    actors: const [],
                    vision: const {},
                    beam: const {},
                    puddles: const {},
                    chilled: l.levelNumber == 2,
                  ),
                ),
                select: records ? null : () => a.onSelectLevel(l.levelNumber),
              ),
          ],
        );
      case UiScreenRoute.orderBrief:
        if (level != null)
          return OrderBrief(
            title: level.title,
            items: level.itemNames,
            delivery:
                'Giao tại ${level.destination} · Hẹn ${level.deadlineSeconds} giây',
            start: () => a.onConfirmStartLevel(level.levelNumber),
            back: a.onOpenLevelSelect,
          );
        break;
      case UiScreenRoute.shiftIntro:
        return ShiftIntroScreen(
          language: s.settings.language,
          reduceMotion: s.settings.reduceMotion,
          enabled: s.overlay == UiOverlayKind.none,
          onFinish: a.onFinishShiftIntro,
          onBack: a.onOpenLevelSelect,
        );
      case UiScreenRoute.gameplay:
        if (s.activeSnapshot != null) return _game(s.activeSnapshot!);
        break;
      case UiScreenRoute.settings:
        return ShiftSettings(
          sound: s.settings.soundEnabled,
          vibration: s.settings.vibrationEnabled,
          reduceMotion: s.settings.reduceMotion,
          onSound: a.onUpdateSound,
          onVibration: a.onUpdateVibration,
          onMotion: a.onUpdateReduceMotion,
          close: a.onCloseSettings,
        );
      case UiScreenRoute.caught:
      case UiScreenRoute.levelComplete:
        if (result != null)
          return CheckoutResult(
            scene: result.won ? 'win' : 'loss',
            heading: result.won ? 'Đã giao đủ đơn' : 'Linh bị giữ lại',
            lines: [
              result.levelTitle,
              '${result.steps} bước · ${_clock(result.elapsedMs, precise: true)}',
              '${result.collectedItems}/${result.totalItems} món',
              if (result.isNewRecord) 'Kỷ lục cá nhân mới',
            ],
            actions: [
              if (result.won && result.hasNextLevel)
                ArtButton('Ca tiếp theo', a.onPlayNextLevel, primary: true),
              ArtButton('Chơi lại', a.onReplayCurrentLevel),
              ArtButton('Về chọn ca', a.onOpenLevelSelect),
            ],
          );
        break;
      case UiScreenRoute.promotion:
        if (promo != null)
          return CheckoutResult(
            scene: 'manager',
            heading: 'Chúc mừng quản lý mới!',
            lines: [
              '${promo.completedShifts}/${promo.totalShifts} ca',
              '${promo.finalOrderCollected}/${promo.finalOrderTotal} món',
              'Tổng thời gian · ${_clock(promo.totalFirstClearMs, precise: true)}',
              promo.titleRole,
            ],
            actions: [
              ArtButton('Về menu chính', a.onBackToMenu, primary: true),
              ArtButton('Thành tích', a.onOpenBestResults),
            ],
          );
        break;
    }
    return ScenePage(
      scene: 'selection',
      title: 'Thiếu dữ liệu ca',
      children: [ArtButton('Về menu', a.onBackToMenu)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = _page(), a = actions, s = state, snap = s.activeSnapshot;
    if (s.overlay == UiOverlayKind.none) return Scaffold(body: page);
    if (s.overlay == UiOverlayKind.pause && snap != null)
      return Scaffold(
        body: ShiftPause(
          backdrop: page,
          metrics: 'Ca ${snap.levelNumber} · ${_metrics(snap)}',
          resume: a.onResume,
          restart: a.onRequestRestart,
          settings: a.onOpenSettings,
          leave: a.onRequestExitToMenu,
        ),
      );
    final (title, button, callback) = switch (s.overlay) {
      UiOverlayKind.confirmRestart => (
          'Bắt đầu lại ca?',
          'Chơi lại',
          a.onConfirmRestart,
        ),
      UiOverlayKind.confirmExit => (
          'Về menu chính?',
          'Lưu và thoát',
          a.onConfirmSaveAndExit,
        ),
      UiOverlayKind.confirmReplaceSession => (
          'Thay phiên đã lưu?',
          'Bắt đầu ca',
          () {
            final n = s.pendingReplaceLevelNumber;
            if (n != null) a.onConfirmReplaceSession(n);
          },
        ),
      UiOverlayKind.continueSavedSession => (
          'Tiếp tục phiên đã lưu?',
          'Tiếp tục',
          a.onContinueSavedSession,
        ),
      _ => ('Chưa lưu được lượt', 'Thử lưu lại', a.onRetrySave),
    };
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(child: IgnorePointer(child: page)),
          const ModalBarrier(dismissible: false, color: Colors.black54),
          Center(
            child: ShiftDialog(
              title: title,
              message: s.errorMessage ??
                  s.savedSessionBrief?.levelTitle ??
                  snap?.levelTitle ??
                  '',
              confirm: ArtButton(button, callback, primary: true),
              cancel: ArtButton('Quay lại', a.onCancelOverlay),
            ),
          ),
        ],
      ),
    );
  }
}
