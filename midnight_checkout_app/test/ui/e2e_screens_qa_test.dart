import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/ui/models/ui_models.dart';
import 'package:midnight_checkout/ui/screens/gameplay_screen.dart';
import 'package:midnight_checkout/ui/screens/level_select_and_brief_screens.dart';
import 'package:midnight_checkout/ui/screens/level_select_screen.dart';
import 'package:midnight_checkout/ui/widgets/pause_and_modals.dart';
import 'package:midnight_checkout/ui/widgets/two_phase_hud.dart';
import 'package:midnight_checkout/ui/theme/app_strings.dart';
import 'package:midnight_checkout/ui/theme/app_theme.dart';

UiCallbacks _cb({
  VoidCallback? onArmSprint,
  VoidCallback? onToggleFlashlight,
  VoidCallback? onCompleteGlitch,
  VoidCallback? onCompleteLiberation,
  VoidCallback? onSkipLiberation,
}) => UiCallbacks(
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
  onToggleFlashlight: onToggleFlashlight ?? () {},
  onAimFlashlight: (_) {},
  onArmSprint: onArmSprint ?? () {},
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
  onCompleteGlitchTransition: onCompleteGlitch,
  onCompleteLiberation: onCompleteLiberation,
  onSkipLiberation: onSkipLiberation,
);

void main() {
  testWidgets('LevelSelect locked notice updates live when switching EN -> VI', (
    tester,
  ) async {
    final levels = [
      const UiLevelSummary(
        levelNumber: 1,
        title: 'The Shadowless Shopper',
        destination: 'Checkout counter',
        exitAssetKey: 'register',
        gridSize: 9,
        gridRows: [],
        itemAssetKeys: ['bento', 'water'],
        itemNames: ['bento', 'water'],
        ghostCount: 1,
        optimalSteps: 52,
        deadlineSeconds: 120,
        unlocked: true,
        completed: false,
        isTwoPhase: true,
      ),
      const UiLevelSummary(
        levelNumber: 2,
        title: 'The Freezer Bell',
        destination: 'Checkout counter',
        exitAssetKey: 'register',
        gridSize: 9,
        gridRows: [],
        itemAssetKeys: ['milk', 'battery', 'bread'],
        itemNames: ['milk', 'battery', 'bread'],
        ghostCount: 1,
        optimalSteps: 68,
        deadlineSeconds: 150,
        unlocked: false,
        completed: false,
        isTwoPhase: true,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(language: UiLanguage.en),
        home: LevelSelectScreen(
          levels: levels,
          isRecordsView: false,
          onSelectLevel: (_) {},
          onBackToMenu: () {},
          language: UiLanguage.en,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('level_card_2')));
    await tester.pump();
    expect(
      find.text('Shift 2 is locked · Complete Shift 1 to unlock.'),
      findsOneWidget,
    );

    // Switch live to Vietnamese -> locked notice must re-localize immediately!
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(language: UiLanguage.vi),
        home: LevelSelectScreen(
          levels: levels,
          isRecordsView: false,
          onSelectLevel: (_) {},
          onBackToMenu: () {},
          language: UiLanguage.vi,
        ),
      ),
    );
    await tester.pump();
    expect(
      find.text(AppStrings.of(UiLanguage.vi).lockedNotice(2)),
      findsOneWidget,
    );

    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final lang in UiLanguage.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: LevelSelectScreen(
            levels: levels,
            isRecordsView: true,
            onSelectLevel: (_) {},
            onBackToMenu: () {},
            language: lang,
          ),
        ),
      );
      await tester.pump();
      expect(find.text(AppStrings.of(lang).rankingRule), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'OrderBriefScreen shows Customer order and normalOrderWarning with icon',
    (tester) async {
      const level = UiLevelSummary(
        levelNumber: 2,
        title: 'The Freezer Bell',
        destination: 'Checkout counter',
        exitAssetKey: 'register',
        gridSize: 9,
        gridRows: [],
        itemAssetKeys: ['milk', 'battery', 'bread'],
        itemNames: ['milk', 'battery', 'bread'],
        ghostCount: 1,
        optimalSteps: 68,
        deadlineSeconds: 150,
        unlocked: true,
        completed: false,
        isTwoPhase: true,
        normalItemSkus: ['milk', 'battery', 'bread'],
        customerId: 'customer02',
      );
      var started = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(language: UiLanguage.en),
          home: OrderBriefScreen(
            level: level,
            onStartShift: () => started = true,
            onBack: () {},
            language: UiLanguage.en,
          ),
        ),
      );
      expect(find.byKey(const Key('normal_order_warning_box')), findsOneWidget);
      expect(
        find.text(
          'Entering checkout submits your bag. Bring exactly what the customer ordered.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('order_brief_btn_start')));
      await tester.pump();
      expect(started, isTrue);
    },
  );

  testWidgets(
    'Normal Shift disables Sprint & Flashlight; PauseOverlay shows bag slots 1/2',
    (tester) async {
      var sprintTapped = false;
      const snap = UiBoardSnapshot(
        runId: 'qa_normal',
        revision: 1,
        levelNumber: 1,
        levelTitle: 'The Shadowless Shopper',
        subtitleTag: 'normal',
        destination: 'Checkout counter',
        exitAssetKey: 'register',
        optimalSteps: 52,
        deadlineSeconds: 120,
        gridRows: [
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
        startPos: UiGridPos(2, 2),
        exitPos: UiGridPos(2, 4),
        playerPos: UiGridPos(2, 3),
        playerFacing: UiDirection.right,
        items: [
          UiItemRenderData(
            id: 1,
            assetKey: 'bento',
            name: 'bento',
            pos: UiGridPos(4, 2),
            collected: false,
          ),
          UiItemRenderData(
            id: 2,
            assetKey: 'water',
            name: 'water',
            pos: UiGridPos(5, 8),
            collected: false,
          ),
        ],
        ghosts: [],
        visionCells: {},
        flashlightCells: {},
        puddles: [],
        steps: 1,
        elapsedMs: 2000,
        flashlightOn: false,
        flashlightFacing: UiDirection.down,
        flashlightCharges: 3,
        flashlightMaxCharges: 3,
        sprintState: UiSprintState.ready,
        slowRemainingMs: 0,
        isPaused: false,
        isTwoPhase: true,
        phase: UiShiftPhase.normal,
        bagCapacity: 2,
        bagSlots: [
          UiBagSlot(
            instanceId: 's1_d_1',
            sku: 'milk',
            isWrong: true,
            originPos: UiGridPos(2, 3),
          ),
        ],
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
            atlas: null,
            callbacks: _cb(onArmSprint: () => sprintTapped = true),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('btn_sprint')));
      await tester.pump();
      expect(
        sprintTapped,
        isFalse,
        reason: 'Sprint must be disabled during Normal Shift',
      );

      // PauseOverlay should report 1/2 items (reflecting decoy occupying bag slot)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(language: UiLanguage.en),
          home: Scaffold(
            body: PauseOverlay(
              snapshot: snap,
              onResume: () {},
              onRestart: () {},
              onSettings: () {},
              onExitToMenu: () {},
              language: UiLanguage.en,
            ),
          ),
        ),
      );
      expect(find.text('1/2 items'), findsOneWidget);
    },
  );

  testWidgets(
    'Glitch & Liberation overlays pause timers when paused and resume cleanly without soft-lock',
    (tester) async {
      var glitchDone = false;
      await tester.pumpWidget(
        MaterialApp(
          home: TwoPhaseGlitchOverlay(
            reduceMotion: true,
            paused: true,
            language: UiLanguage.en,
            onComplete: () => glitchDone = true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        glitchDone,
        isFalse,
        reason: 'Glitch timer must not fire while paused',
      );

      // Unpause -> should complete cleanly after 1500ms
      await tester.pumpWidget(
        MaterialApp(
          home: TwoPhaseGlitchOverlay(
            reduceMotion: true,
            paused: false,
            language: UiLanguage.en,
            onComplete: () => glitchDone = true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1499));
      expect(glitchDone, isFalse);
      await tester.pump(const Duration(milliseconds: 1));
      expect(glitchDone, isTrue);

      var libDone = false;
      await tester.pumpWidget(
        MaterialApp(
          home: TwoPhaseLiberationOverlay(
            ghostId: 'ghost01',
            reduceMotion: true,
            paused: true,
            language: UiLanguage.en,
            onComplete: () => libDone = true,
            onSkip: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(
        libDone,
        isFalse,
        reason: 'Liberation timer must not fire while paused',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TwoPhaseLiberationOverlay(
            ghostId: 'ghost01',
            reduceMotion: true,
            paused: false,
            language: UiLanguage.en,
            onComplete: () => libDone = true,
            onSkip: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1999));
      expect(libDone, isFalse);
      await tester.pump(const Duration(milliseconds: 1));
      expect(libDone, isTrue);
    },
  );

  testWidgets('glitch Skip finishes once and cancels the automatic timer', (
    tester,
  ) async {
    var completions = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TwoPhaseGlitchOverlay(
            reduceMotion: false,
            language: UiLanguage.vi,
            onComplete: () => completions++,
          ),
        ),
      ),
    );
    final skip = find.byKey(const Key('btn_skip_glitch'));
    expect(
      find.descendant(
        of: skip,
        matching: find.text(AppStrings.of(UiLanguage.vi).liberationSkip),
      ),
      findsOneWidget,
    );
    await tester.tap(skip);
    await tester.pump(const Duration(seconds: 4));
    expect(completions, 1);
  });

  testWidgets('the full liberation caption remains visible for 4.5 seconds',
      (tester) async {
    var completions = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: TwoPhaseLiberationOverlay(
          ghostId: 'ghost01',
          reduceMotion: false,
          language: UiLanguage.en,
          onComplete: () => completions++,
          onSkip: () => completions++,
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 4499));
    expect(completions, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(completions, 1);
  });
}
