import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/ui/models/ui_models.dart';
import 'package:midnight_checkout/ui/screens/gameplay_screen.dart';
import 'package:midnight_checkout/ui/screens/outcome_and_settings_screens.dart';
import 'package:midnight_checkout/ui/theme/app_strings.dart';
import 'package:midnight_checkout/ui/theme/app_theme.dart';

UiCallbacks _noopCallbacks({
  ValueChanged<int?>? onSelectBagSlot,
  VoidCallback? onReturnWrongItem,
  VoidCallback? onSkipLiberation,
}) =>
    UiCallbacks(
      onContinueSavedSession: () {},
      onOpenLevelSelect: () {},
      onOpenBestResults: () {},
      onOpenSettings: () {},
      onCloseSettings: () {},
      onBackToMenu: () {},
      onSelectLevel: (_) {},
      onConfirmStartLevel: (_) {},
      onFinishShiftIntro: () {},
      onConfirmReplaceSession: (_) {},
      onCancelOverlay: () {},
      onMove: (_) {},
      onWait: () {},
      onToggleFlashlight: () {},
      onAimFlashlight: (_) {},
      onArmSprint: () {},
      onPause: () {},
      onResume: () {},
      onRequestRestart: () {},
      onConfirmRestart: () {},
      onRequestExitToMenu: () {},
      onConfirmSaveAndExit: () {},
      onRetrySave: () {},
      onPlayNextLevel: () {},
      onReplayCurrentLevel: () {},
      onUpdateSound: (_) {},
      onUpdateVibration: (_) {},
      onUpdateReduceMotion: (_) {},
      onSelectBagSlot: onSelectBagSlot,
      onReturnWrongItem: onReturnWrongItem,
      onSkipLiberation: onSkipLiberation,
    );

UiBoardSnapshot _normalSnapshot({
  UiShiftPhase phase = UiShiftPhase.normal,
  bool isPaused = false,
  List<UiBagSlot> bagSlots = const [],
  int? selectedBagIndex,
  UiWishPocketState? wishPocket,
}) =>
    UiBoardSnapshot(
      runId: 'ui_tp_1',
      revision: 1,
      levelNumber: 1,
      levelTitle: 'The Shadowless Shopper',
      subtitleTag: 'normal',
      destination: 'Checkout counter',
      exitAssetKey: 'register',
      optimalSteps: 52,
      deadlineSeconds: 120,
      gridRows: const [
        '#########',
        '#S.E#...#',
        '#.#.###.#',
        '#1#...#Q#',
        '#.....#2#',
        '#.#.G...#',
        '#.#.#.#.#',
        '#.......#',
        '#########',
      ],
      startPos: const UiGridPos(2, 2),
      exitPos: const UiGridPos(2, 4),
      playerPos: const UiGridPos(2, 3),
      playerFacing: UiDirection.right,
      items: const [
        UiItemRenderData(
            id: 1,
            assetKey: 'bento',
            name: 'bento',
            pos: UiGridPos(4, 2),
            collected: false),
        UiItemRenderData(
            id: 2,
            assetKey: 'water',
            name: 'water',
            pos: UiGridPos(5, 8),
            collected: false),
      ],
      ghosts: const [],
      visionCells: const {},
      flashlightCells: const {},
      puddles: const [],
      steps: 4,
      elapsedMs: 5000,
      flashlightOn: false,
      flashlightFacing: UiDirection.down,
      flashlightCharges: 3,
      flashlightMaxCharges: 3,
      sprintState: UiSprintState.ready,
      slowRemainingMs: 0,
      isPaused: isPaused,
      isTwoPhase: true,
      phase: phase,
      customerId: 'customer01',
      ghostId: 'ghost01',
      bagCapacity: 2,
      bagSlots: bagSlots,
      selectedBagIndex: selectedBagIndex,
      normalOrderSkus: const ['bento', 'water'],
      wishPocket: wishPocket,
    );

void main() {
  testWidgets('Fresh English default & live Vietnamese switch on Normal Shift HUD (atlas null fallback)', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final snap = _normalSnapshot(
      isPaused: true,
      bagSlots: const [
        UiBagSlot(
          instanceId: 's1_d_1',
          sku: 'milk',
          isWrong: true,
          originPos: UiGridPos(2, 3),
        ),
      ],
      selectedBagIndex: 0,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(language: UiLanguage.en),
        home: GameplayScreen(
          snapshot: snap,
          settings: const UiSettingsData(
            soundEnabled: true,
            vibrationEnabled: true,
            reduceMotion: false,
            language: UiLanguage.en,
          ),
          atlas: null, // Verify vector fallback without images
          callbacks: _noopCallbacks(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('NORMAL SHIFT'), findsOneWidget);
    expect(find.text('Bag 1/2'), findsOneWidget);
    expect(find.text('Wrong item'), findsOneWidget);
    expect(find.text('Return wrong item'), findsOneWidget);

    // Switch live to Vietnamese while mounted
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(language: UiLanguage.vi),
        home: GameplayScreen(
          snapshot: snap,
          settings: const UiSettingsData(
            soundEnabled: true,
            vibrationEnabled: true,
            reduceMotion: false,
            language: UiLanguage.vi,
          ),
          atlas: null,
          callbacks: _noopCallbacks(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('CA BÌNH THƯỜNG'), findsOneWidget);
    expect(find.text('Giỏ 1/2'), findsOneWidget);
    expect(find.text('Sai món'), findsOneWidget);
    expect(find.text('Trả món sai'), findsOneWidget);
  });

  testWidgets('Liberation overlay displays ghost dialogue and Skip dispatches callback', (tester) async {
    var skipped = false;
    final snap = _normalSnapshot(
      phase: UiShiftPhase.liberationPresentation,
      wishPocket: const UiWishPocketState(
        wishId: 'wishLighter',
        pos: UiGridPos(4, 8),
        status: UiWishStatus.liberated,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(language: UiLanguage.en),
        home: GameplayScreen(
          snapshot: snap,
          settings: const UiSettingsData(
            soundEnabled: true,
            vibrationEnabled: true,
            reduceMotion: true,
            language: UiLanguage.en,
          ),
          atlas: null,
          callbacks: _noopCallbacks(onSkipLiberation: () => skipped = true),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('GHOST LIBERATED'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_skip_liberation')));
    await tester.pump();
    expect(skipped, isTrue);
  });

  testWidgets('Demon Loss and 3-Star Victory screens render EN/VI cleanly on narrow 320x568 viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const demonResult = UiResultSummary(
      runId: 'r_demon',
      levelNumber: 1,
      levelTitle: 'The Shadowless Shopper',
      destination: 'Checkout counter',
      won: false,
      steps: 12,
      elapsedMs: 14500,
      collectedItems: 0,
      totalItems: 2,
      onTime: true,
      isNewRecord: false,
      unlockedNextLevel: false,
      isTwoPhase: true,
      lossKind: UiLossKind.customerDemon,
      stars: 0,
      missingSkus: ['bento'],
      wrongSkus: ['milk'],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(language: UiLanguage.en),
        home: CaughtScreen(
          result: demonResult,
          onRetry: () {},
          onBackToLevels: () {},
          language: UiLanguage.en,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('THE CUSTOMER WAS A DEMON'), findsOneWidget);
    expect(find.text('Missing: Bento Box'), findsOneWidget);
    expect(find.text('Wrong items: Milk'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Switch to Vietnamese on outcome screen
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(language: UiLanguage.vi),
        home: CaughtScreen(
          result: demonResult,
          onRetry: () {},
          onBackToLevels: () {},
          language: UiLanguage.vi,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('VỊ KHÁCH LÀ QUỶ'), findsOneWidget);
    expect(find.text('Còn thiếu: Hộp cơm'), findsOneWidget);
    expect(find.text('Sai món: Sữa'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 3-Star Victory Screen in VI on narrow 320x568
    const winResult = UiResultSummary(
      runId: 'r_win',
      levelNumber: 1,
      levelTitle: 'The Shadowless Shopper',
      destination: 'Checkout counter',
      won: true,
      steps: 48,
      elapsedMs: 42300,
      collectedItems: 2,
      totalItems: 2,
      onTime: true,
      isNewRecord: true,
      unlockedNextLevel: true,
      hasNextLevel: true,
      isTwoPhase: true,
      stars: 3,
      bestStars: 3,
      normalSteps: 20,
      hauntedSteps: 28,
      parSteps: 52,
      ghostLiberated: true,
      ghostId: 'ghost01',
      wishId: 'wishLighter',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(language: UiLanguage.vi),
        home: LevelCompleteScreen(
          result: winResult,
          onNextLevel: () {},
          onReplay: () {},
          onBackToMenu: () {},
          language: UiLanguage.vi,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('HOÀN THÀNH XUẤT SẮC!'), findsOneWidget);
    expect(find.text('3/3 sao'), findsOneWidget);
    expect(find.text(AppStrings.of(UiLanguage.vi).rankingRule), findsOneWidget);
    expect(find.text('Ca thường 20 + Ca ma 28 = 48 bước'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
