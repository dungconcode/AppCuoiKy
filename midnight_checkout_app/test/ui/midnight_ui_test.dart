import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/ui/board/maze_board_painter.dart';
import 'package:midnight_checkout/ui/board/atlas_cache.dart';
import 'package:midnight_checkout/ui/board/maze_gesture_layer.dart';
import 'package:midnight_checkout/ui/midnight_shell.dart';
import 'package:midnight_checkout/ui/models/ui_models.dart';
import 'package:midnight_checkout/ui/theme/app_theme.dart';

import 'ui_fixtures.dart';

void main() {
  Widget wrap(WidgetTester tester, UiAppState state, RecordingUiCallbacks spy,
      {Size surfaceSize = const Size(360, 640)}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = surfaceSize;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    return MaterialApp(
      theme: AppTheme.build(),
      home: MediaQuery(
        data: MediaQueryData(
            size: surfaceSize,
            padding: const EdgeInsets.only(top: 24, bottom: 16)),
        child: MidnightShell(
            state: state,
            callbacks: spy.build(),
            preloadedAtlas: const BoardAtlasBundle()),
      ),
    );
  }

  group('Wall bitmask & swipe geometry', () {
    test('computeWallMask encodes N=1, E=2, S=4, W=8', () {
      const grid = <String>[
        '###',
        '###',
        '###',
      ];
      expect(computeWallMask(grid, 1, 1), 15); // N+E+S+W
      expect(computeWallMask(grid, 0, 0), 6); // E+S
      expect(computeWallMask(grid, 2, 2), 9); // N+W
    });

    test('resolveSwipeDirection honors 24 dp threshold and diagonal tie-break',
        () {
      expect(resolveSwipeDirection(const Offset(23, 0)), isNull);
      expect(resolveSwipeDirection(const Offset(24, 0)), UiDirection.right);
      expect(resolveSwipeDirection(const Offset(-30, 5)), UiDirection.left);
      expect(resolveSwipeDirection(const Offset(4, -28)), UiDirection.up);
      expect(resolveSwipeDirection(const Offset(4, 28)), UiDirection.down);
      expect(resolveSwipeDirection(const Offset(30, 30)), isNull);
    });
  });

  group('Menu & Level Selection', () {
    testWidgets('MainMenu shows saved session and dispatches Chơi tiếp',
        (tester) async {
      final spy = RecordingUiCallbacks();
      final state = UiAppState(
        route: UiScreenRoute.mainMenu,
        levels: UiTestFixtures.sixLevels(),
        settings: UiTestFixtures.defaultSettings,
        savedSessionBrief: const UiSavedSessionBrief(
          runId: 'run-1',
          levelNumber: 1,
          levelTitle: 'Khách không có bóng',
          steps: 2,
          elapsedMs: 12000,
          collectedItems: 1,
          totalItems: 2,
          playerPos: UiGridPos(4, 2),
        ),
      );

      await tester.pumpWidget(wrap(tester, state, spy));
      expect(find.text('Saved shift · Shift 1 · 1/2 items'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      await tester.tap(find.byKey(const Key('menu_btn_primary')));
      expect(spy.events, contains('continueSavedSession'));
    });

    testWidgets('Locked level shows unlock requirement and does not open',
        (tester) async {
      final spy = RecordingUiCallbacks();
      final state = UiAppState(
        route: UiScreenRoute.levelSelect,
        levels: UiTestFixtures.sixLevels(),
        settings: UiTestFixtures.defaultSettings,
      );

      await tester.pumpWidget(wrap(tester, state, spy));
      expect(find.text('SHIFT 01 / COMPLETED'), findsOneWidget);
      expect(find.text('SHIFT 02 / UNLOCKED'), findsOneWidget);
      expect(find.text('SHIFT 03 / LOCKED'), findsOneWidget);

      for (var i = 0; i < 3; i++) {
        final earned = tester.widget<Icon>(find.byKey(Key('shift_1_star_$i')));
        final empty = tester.widget<Icon>(find.byKey(Key('shift_2_star_$i')));
        expect(earned.icon, Icons.star_rounded);
        expect(empty.icon, Icons.star_border_rounded);
      }
      await tester.tap(find.byKey(const Key('level_card_3')));
      await tester.pump();
      expect(find.byKey(const Key('locked_level_notice')), findsOneWidget);
      expect(spy.events, isEmpty);

      await tester.tap(find.byKey(const Key('level_card_1')));
      expect(spy.events, contains('selectLevel:1'));
    });
  });

  group('Gameplay HUD, Board, Early Exit, Controls & Gestures', () {
    testWidgets('Small screen 360x640 fits 19x19 board and 48 dp targets',
        (tester) async {
      final spy = RecordingUiCallbacks();
      final state = UiAppState(
        route: UiScreenRoute.gameplay,
        levels: UiTestFixtures.sixLevels(),
        settings: UiTestFixtures.defaultSettings,
        activeSnapshot: UiTestFixtures.level6Snapshot(),
      );

      await tester.pumpWidget(
          wrap(tester, state, spy, surfaceSize: const Size(360, 640)));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('hud_metric_clock')), findsOneWidget);
      expect(find.byKey(const Key('hud_metric_steps')), findsOneWidget);
      expect(find.byKey(const Key('hud_metric_items')), findsOneWidget);

      final dpadSize =
          tester.getSize(find.byKey(const Key('virtual_joystick')));
      expect(dpadSize.width, greaterThanOrEqualTo(48));
      expect(dpadSize.height, greaterThanOrEqualTo(48));
    });

    for (final size in const [
      Size(320, 568),
      Size(360, 720),
      Size(390, 845),
      Size(360, 800),
      Size(800, 1200),
    ]) {
      testWidgets('Joystick and actions fit ${size.width} ? ${size.height}',
          (tester) async {
        final spy = RecordingUiCallbacks();
        await tester.pumpWidget(wrap(
            tester,
            UiAppState(
              route: UiScreenRoute.gameplay,
              levels: UiTestFixtures.sixLevels(),
              settings: UiTestFixtures.defaultSettings,
              activeSnapshot: UiTestFixtures.level6Snapshot(),
            ),
            spy,
            surfaceSize: size));
        final joystick =
            tester.getRect(find.byKey(const Key('virtual_joystick')));
        final wait = tester.getRect(find.byKey(const Key('btn_wait')));
        expect(joystick.width, closeTo(joystick.height, .01));
        expect(joystick.overlaps(wait), isFalse);
        expect(wait.right, lessThanOrEqualTo(size.width));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Dragging outside the joystick keeps motion until release',
        (tester) async {
      final spy = RecordingUiCallbacks();
      await tester.pumpWidget(wrap(
          tester,
          UiAppState(
            route: UiScreenRoute.gameplay,
            levels: UiTestFixtures.sixLevels(),
            settings: UiTestFixtures.defaultSettings,
            activeSnapshot: UiTestFixtures.level1Snapshot(),
          ),
          spy));
      final joystick = find.byKey(const Key('virtual_joystick'));
      final centre = tester.getCenter(joystick);
      final finger = await tester.startGesture(centre);
      await finger.moveTo(centre - const Offset(90, 100));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final maze = find.byKey(const Key('maze_board_canvas'));
      final moving =
          tester.widget<CustomPaint>(maze).painter! as MazeBoardPainter;
      expect(moving.playerPosition!.dy, closeTo(3.4, .05));
      expect(spy.events, isEmpty);
      await finger.up();
      await tester.pump(const Duration(milliseconds: 300));
      final stopped =
          tester.widget<CustomPaint>(maze).painter! as MazeBoardPainter;
      expect(stopped.playerPosition, moving.playerPosition);
      expect(stopped.playerWalkCycle, isNull);
      expect(spy.events, isEmpty);
    });

    testWidgets(
        'Early exit banner displays exact missing items and never blocks',
        (tester) async {
      final spy = RecordingUiCallbacks();
      final state = UiAppState(
        route: UiScreenRoute.gameplay,
        levels: UiTestFixtures.sixLevels(),
        settings: UiTestFixtures.defaultSettings,
        activeSnapshot: UiTestFixtures.level1Snapshot(
          item1Collected: false,
          earlyExitMissingNames: const <String>['Hộp cơm', 'Chai nước'],
        ),
      );

      await tester.pumpWidget(wrap(tester, state, spy));
      expect(
        find.text('Missing 2 items · Bento Box, Water Bottle'),
        findsOneWidget,
      );

      // Verify movement still works while banner is displayed
      final joystick = find.byKey(const Key('virtual_joystick'));
      final left = tester.getCenter(joystick) - const Offset(45, 0);
      final input = await tester.startGesture(left);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await input.up();
      expect(spy.events, contains('move:left'));
    });

    testWidgets('Hold flashlight + joystick aims without moving',
        (tester) async {
      final spy = RecordingUiCallbacks();
      final state = UiAppState(
        route: UiScreenRoute.gameplay,
        levels: UiTestFixtures.sixLevels(),
        settings: UiTestFixtures.defaultSettings,
        activeSnapshot: UiTestFixtures.level1Snapshot(),
      );

      await tester.pumpWidget(wrap(tester, state, spy));
      final flashCenter =
          tester.getCenter(find.byKey(const Key('btn_flashlight')));
      final gesture = await tester.startGesture(flashCenter);
      await tester.pump();

      final right =
          tester.getCenter(find.byKey(const Key('virtual_joystick'))) +
              const Offset(45, 0);
      final joystick = await tester.startGesture(right, pointer: 2);
      await tester.pump();
      await joystick.up();
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(spy.events, equals(<String>['aimFlashlight:right']));
    });

    testWidgets('Disabled states honor 0 flashlight charges and armed sprint',
        (tester) async {
      final spy = RecordingUiCallbacks();
      final state = UiAppState(
        route: UiScreenRoute.gameplay,
        levels: UiTestFixtures.sixLevels(),
        settings: UiTestFixtures.defaultSettings,
        activeSnapshot: UiTestFixtures.level1Snapshot(
          flashlightOn: false,
          flashlightCharges: 0,
          sprintState: UiSprintState.armed,
          slowRemainingMs: 700,
        ),
      );

      await tester.pumpWidget(wrap(tester, state, spy));
      expect(find.byKey(const Key('slow_status_badge')), findsOneWidget);

      await tester.tap(find.byKey(const Key('btn_wait')));
      await tester.tap(find.byKey(const Key('btn_sprint')));
      await tester.tap(find.byKey(const Key('btn_flashlight')));
      expect(spy.events, isEmpty);
    });
  });

  group('Pause, Modals, Outcomes & Settings', () {
    testWidgets('Pause overlay shows frozen HUD stats and dispatches Resume',
        (tester) async {
      final spy = RecordingUiCallbacks();
      final state = UiAppState(
        route: UiScreenRoute.gameplay,
        overlay: UiOverlayKind.pause,
        levels: UiTestFixtures.sixLevels(),
        settings: UiTestFixtures.defaultSettings,
        activeSnapshot: UiTestFixtures.level1Snapshot(
          steps: 2,
          elapsedMs: 12000,
          paused: true,
        ),
      );

      await tester.pumpWidget(wrap(tester, state, spy));
      expect(find.text('PAUSED'), findsOneWidget);
      expect(find.text('00:12'), findsWidgets);
      expect(find.text('2 steps'), findsOneWidget);
      expect(find.text('1/2 items'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pause_btn_resume')));
      expect(spy.events, contains('resume'));
    });

    testWidgets('Victory plays on the board before the popup scales in',
        (tester) async {
      final spy = RecordingUiCallbacks();
      final finalBoard = UiTestFixtures.level1Snapshot(paused: true);
      const next = Key('win_btn_next');
      const popup = Key('win_popup_scale');
      await tester.pumpWidget(wrap(
          tester,
          UiAppState(
            route: UiScreenRoute.levelComplete,
            levels: UiTestFixtures.sixLevels(),
            settings: UiTestFixtures.defaultSettings,
            victorySnapshot: finalBoard,
            lastResult: UiResultSummary(
              runId: finalBoard.runId,
              levelNumber: 1,
              levelTitle: finalBoard.levelTitle,
              destination: finalBoard.destination,
              won: true,
              steps: 32,
              elapsedMs: 42000,
              collectedItems: 2,
              totalItems: 2,
              onTime: true,
              isNewRecord: true,
              unlockedNextLevel: true,
              hasNextLevel: true,
            ),
          ),
          spy,
          surfaceSize: const Size(320, 568)));
      expect(find.byKey(popup), findsNothing);
      await tester.pump(const Duration(milliseconds: 450));
      final board = tester
          .widget<CustomPaint>(
            find.byKey(const Key('maze_board_canvas')),
          )
          .painter! as MazeBoardPainter;
      expect(board.victoryProgress, closeTo(.5, .01));
      expect(find.byKey(next), findsNothing);
      await tester.pump(const Duration(milliseconds: 450));
      double scale() =>
          tester.widget<Transform>(find.byKey(popup)).transform.entry(0, 0);
      expect(scale(), closeTo(0, .01));
      await tester.pump(const Duration(milliseconds: 150));
      expect(scale(), inExclusiveRange(0.0, 1.0));
      expect(find.byKey(next).hitTestable(), findsNothing);
      await tester.pump(const Duration(milliseconds: 150));
      expect(scale(), closeTo(1, .01));
      await tester.ensureVisible(find.byKey(next));
      await tester.pump();
      await tester.tap(find.byKey(next));
      expect(spy.events, contains('playNextLevel'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Promotion screen displays real 6/6, 7/7, and total time',
        (tester) async {
      final spy = RecordingUiCallbacks();
      final state = UiAppState(
        route: UiScreenRoute.promotion,
        levels: UiTestFixtures.sixLevels(),
        settings: UiTestFixtures.defaultSettings,
        promotion: const UiPromotionData(
          completedShifts: 6,
          totalShifts: 6,
          totalFirstClearMs: 1122650, // 18:42,650
          titleRole: 'Quản lý đêm',
          finalOrderCollected: 7,
          finalOrderTotal: 7,
        ),
      );

      await tester.pumpWidget(wrap(tester, state, spy));
      expect(find.textContaining('CONGRATULATIONS'), findsOneWidget);
      expect(find.text('6 / 6 SHIFTS'), findsOneWidget);
      expect(find.text('18:42,650'), findsOneWidget);
      expect(find.text('NIGHT MANAGER'), findsOneWidget);
      expect(find.text('7 / 7 ITEMS'), findsOneWidget);
    });

    testWidgets('Settings toggles and language selector dispatch typed callbacks',
        (tester) async {
      final spy = RecordingUiCallbacks();
      final state = UiAppState(
        route: UiScreenRoute.settings,
        levels: UiTestFixtures.sixLevels(),
        settings: UiTestFixtures.defaultSettings,
      );

      await tester.pumpWidget(wrap(tester, state, spy));
      expect(find.text('Settings'), findsOneWidget);
      await tester.tap(find.byKey(const Key('lang_btn_vi')));
      expect(spy.events, contains('language:vi'));

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('settings_reduce_motion')),
          matching: find.byType(Switch),
        ),
      );
      expect(spy.events, contains('reduceMotion:true'));
    });
  });
}
