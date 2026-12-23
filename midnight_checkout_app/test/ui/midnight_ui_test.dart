import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/ui/board/maze_board_painter.dart';
import 'package:midnight_checkout/ui/board/atlas_cache.dart';
import 'package:midnight_checkout/ui/board/maze_gesture_layer.dart';
import 'package:midnight_checkout/ui/board_3d/maze_board_3d.dart';
import 'package:midnight_checkout/ui/midnight_shell.dart';
import 'package:midnight_checkout/ui/models/ui_models.dart';
import 'package:midnight_checkout/ui/screens/gameplay_screen.dart';
import 'package:midnight_checkout/ui/theme/app_theme.dart';

import 'ui_fixtures.dart';

void main() {
  Widget wrap(
    WidgetTester tester,
    UiAppState state,
    RecordingUiCallbacks spy, {
    Size surfaceSize = const Size(360, 640),
  }) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = surfaceSize;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    return MaterialApp(
      theme: AppTheme.build(),
      home: MediaQuery(
        data: MediaQueryData(
          size: surfaceSize,
          padding: const EdgeInsets.only(top: 24, bottom: 16),
        ),
        child: MidnightShell(
          state: state,
          callbacks: spy.build(),
          preloadedAtlas: const BoardAtlasBundle(),
        ),
      ),
    );
  }

  testWidgets('Android Back leaves each screen instead of closing the app', (
    tester,
  ) async {
    final spy = RecordingUiCallbacks();
    Future<void> back(UiScreenRoute route, UiOverlayKind overlay) async {
      await tester.pumpWidget(
        wrap(
          tester,
          UiAppState(
            route: route,
            overlay: overlay,
            levels: UiTestFixtures.sixLevels(),
            settings: UiTestFixtures.defaultSettings,
            activeSnapshot: UiTestFixtures.level1Snapshot(),
          ),
          spy,
        ),
      );
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump();
    }

    await back(UiScreenRoute.levelSelect, UiOverlayKind.none);
    await back(UiScreenRoute.settings, UiOverlayKind.none);
    await back(UiScreenRoute.gameplay, UiOverlayKind.none);
    await back(UiScreenRoute.gameplay, UiOverlayKind.pause);
    await back(UiScreenRoute.gameplay, UiOverlayKind.confirmExit);
    expect(spy.events, [
      'backToMenu',
      'closeSettings',
      'pause',
      'resume',
      'cancelOverlay',
    ]);
  });

  testWidgets('3D cover blocks taps until fade ends and can retry a failure', (
    tester,
  ) async {
    var taps = 0;
    var retries = 0;
    Widget screen(Board3dLoad status, {bool reduced = false}) => MaterialApp(
      home: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
            ),
            Board3dLoadingOverlay(
              status: status,
              reduceMotion: reduced,
              language: UiLanguage.en,
              onRetry: () => retries++,
            ),
          ],
        ),
      ),
    );
    const position = Offset(16, 16);

    await tester.pumpWidget(screen(Board3dLoad.loading));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tapAt(position);
    expect(taps, 0);

    await tester.pumpWidget(screen(Board3dLoad.presented));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tapAt(position);
    expect(taps, 0);
    await tester.pumpAndSettle();
    await tester.tapAt(position);
    expect(taps, 1);

    await tester.pumpWidget(screen(Board3dLoad.failed));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tapAt(position);
    expect(taps, 1);
    await tester.tap(find.text('Reload 3D'));
    expect(retries, 1);

    await tester.pumpWidget(screen(Board3dLoad.loading, reduced: true));
    await tester.pumpWidget(screen(Board3dLoad.presented, reduced: true));
    await tester.tapAt(position);
    expect(taps, 2);
  });

  group('Wall bitmask & swipe geometry', () {
    test('computeWallMask encodes N=1, E=2, S=4, W=8', () {
      const grid = <String>['###', '###', '###'];
      expect(computeWallMask(grid, 1, 1), 15); // N+E+S+W
      expect(computeWallMask(grid, 0, 0), 6); // E+S
      expect(computeWallMask(grid, 2, 2), 9); // N+W
    });

    test(
      'resolveSwipeDirection honors 24 dp threshold and diagonal tie-break',
      () {
        expect(resolveSwipeDirection(const Offset(23, 0)), isNull);
        expect(resolveSwipeDirection(const Offset(24, 0)), UiDirection.right);
        expect(resolveSwipeDirection(const Offset(-30, 5)), UiDirection.left);
        expect(resolveSwipeDirection(const Offset(4, -28)), UiDirection.up);
        expect(resolveSwipeDirection(const Offset(4, 28)), UiDirection.down);
        expect(resolveSwipeDirection(const Offset(30, 30)), isNull);
      },
    );
  });

  group('Menu & Level Selection', () {
    testWidgets('MainMenu shows saved session and dispatches Chơi tiếp', (
      tester,
    ) async {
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
      expect(find.text('Shift 1, 1/2 items collected'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      await tester.tap(find.byKey(const Key('menu_btn_primary')));
      expect(spy.events, contains('continueSavedSession'));
    });

    testWidgets('Locked level shows unlock requirement and does not open', (
      tester,
    ) async {
      final spy = RecordingUiCallbacks();
      final state = UiAppState(
        route: UiScreenRoute.levelSelect,
        levels: UiTestFixtures.sixLevels(),
        settings: UiTestFixtures.defaultSettings,
      );

      await tester.pumpWidget(wrap(tester, state, spy));
      expect(find.text('CAM 01'), findsOneWidget);
      expect(find.text('CAM 02'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('level_card_3')),
          matching: find.text('No signal yet'),
        ),
        findsOneWidget,
      );
      expect(find.text('No signal yet'), findsNWidgets(4));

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
    testWidgets(
      'adjusting the 3D camera rotates the view without moving Linh',
      (tester) async {
        final spy = RecordingUiCallbacks();
        await tester.pumpWidget(
          wrap(
            tester,
            UiAppState(
              route: UiScreenRoute.gameplay,
              levels: UiTestFixtures.sixLevels(),
              settings: UiTestFixtures.defaultSettings,
              activeSnapshot: UiTestFixtures.level1Snapshot(),
            ),
            spy,
          ),
        );
        final board = find.byType(MazeBoard3d);
        final adjust = find.byKey(const Key('board_camera_adjust'));
        await tester.tap(adjust);
        await tester.pump();
        await tester.drag(
          find.byKey(const Key('board_camera_drag')),
          const Offset(75, -65),
        );
        await tester.pump();
        final frame = tester.widget<MazeBoard3d>(board).frame;
        expect(frame['orbitYaw'], isNot(0));
        expect(frame['orbitPitch'], greaterThan(42));
        expect(spy.events, isEmpty);

        await tester.tap(find.byKey(const Key('board_camera_reset')));
        await tester.pump();
        final reset = tester.widget<MazeBoard3d>(board).frame;
        expect(reset['orbitYaw'], 0);
        expect(reset['orbitPitch'], 42);
        await tester.tap(adjust);
        await tester.pump();
        expect(find.byKey(const Key('board_camera_reset')), findsNothing);
      },
    );

    testWidgets(
      '3D camera switch keeps the board and rotates first-person input',
      (tester) async {
        final spy = RecordingUiCallbacks();
        await tester.pumpWidget(
          wrap(
            tester,
            UiAppState(
              route: UiScreenRoute.gameplay,
              levels: UiTestFixtures.sixLevels(),
              settings: UiTestFixtures.defaultSettings,
              activeSnapshot: UiTestFixtures.level1Snapshot(flashlightOn: true),
            ),
            spy,
          ),
        );
        final board = find.byType(MazeBoard3d);
        final gestures = find.byKey(const Key('maze_gesture_layer'));
        final viewport = tester.getSize(board);
        expect(viewport, tester.getSize(gestures));
        expect(viewport.width, 360);
        expect(viewport.height, isNot(viewport.width));
        final fallback = tester.getSize(
          find.byKey(const Key('maze_board_canvas')),
        );
        expect(fallback.width, fallback.height);
        final initial = tester.widget<MazeBoard3d>(board).frame;
        expect(initial['firstPerson'], isFalse);
        final minimap = find.byKey(const Key('first_person_minimap'));
        expect(minimap, findsNothing);
        expect(initial['light'], [
          [1, 4],
          [1, 5],
        ]);
        expect(find.byKey(const Key('maze_board_canvas')), findsOneWidget);

        await tester.tap(find.byKey(const Key('hud_camera_3d_toggle')));
        await tester.pump();
        final switched = tester.widget<MazeBoard3d>(board).frame;
        expect(switched['firstPerson'], isTrue);
        expect(switched['run'], initial['run']);
        expect(switched['grid'], initial['grid']);
        expect(minimap, findsOneWidget);
        expect(tester.getSize(minimap), const Size.square(86));

        // Swiping over the minimap still sends a move to the same engine.
        await tester.dragFrom(tester.getCenter(minimap), const Offset(0, 50));
        await tester.pump();
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 40));
        }
        expect(spy.events, ['move:up']);
        await tester.tap(find.byKey(const Key('hud_camera_3d_toggle')));
        await tester.pump();
        expect(minimap, findsNothing);
      },
    );

    for (final language in UiLanguage.values) {
      testWidgets('camera pill fits on a 320 dp HUD in ${language.name}', (
        tester,
      ) async {
        await tester.pumpWidget(
          wrap(
            tester,
            UiAppState(
              route: UiScreenRoute.gameplay,
              levels: UiTestFixtures.sixLevels(),
              settings: UiSettingsData(
                soundEnabled: false,
                vibrationEnabled: false,
                reduceMotion: true,
                language: language,
              ),
              activeSnapshot: UiTestFixtures.level1Snapshot(),
            ),
            RecordingUiCallbacks(),
            surfaceSize: const Size(320, 640),
          ),
        );
        final toggle = find.byKey(const Key('hud_camera_3d_toggle'));
        final hint = find.text(
          language == UiLanguage.en
              ? 'Tap to change view'
              : 'Bấm để đổi góc nhìn',
        );
        expect(hint, findsOneWidget);
        expect(
          tester.getTopLeft(hint).dy,
          greaterThan(tester.getBottomLeft(toggle).dy),
        );
        expect(
          find.descendant(of: toggle, matching: find.text('3P')),
          findsOneWidget,
        );
        final metrics = find.byKey(const Key('hud_metric_items'));
        expect(
          tester.getCenter(toggle).dy,
          moreOrLessEquals(tester.getCenter(metrics).dy, epsilon: 3),
        );
        await tester.tap(toggle);
        await tester.pump();
        expect(hint, findsOneWidget);
        expect(
          find.descendant(of: toggle, matching: find.text('1P')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Small screen 360x640 fits 19x19 board and 48 dp targets', (
      tester,
    ) async {
      final spy = RecordingUiCallbacks();
      final state = UiAppState(
        route: UiScreenRoute.gameplay,
        levels: UiTestFixtures.sixLevels(),
        settings: UiTestFixtures.defaultSettings,
        activeSnapshot: UiTestFixtures.level6Snapshot(),
      );

      await tester.pumpWidget(
        wrap(tester, state, spy, surfaceSize: const Size(360, 640)),
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('hud_metric_clock')), findsOneWidget);
      expect(find.byKey(const Key('hud_metric_steps')), findsOneWidget);
      expect(find.byKey(const Key('hud_metric_items')), findsOneWidget);

      final dpadSize = tester.getSize(
        find.byKey(const Key('virtual_joystick')),
      );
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
      testWidgets('Joystick and actions fit ${size.width} ? ${size.height}', (
        tester,
      ) async {
        final spy = RecordingUiCallbacks();
        await tester.pumpWidget(
          wrap(
            tester,
            UiAppState(
              route: UiScreenRoute.gameplay,
              levels: UiTestFixtures.sixLevels(),
              settings: UiTestFixtures.defaultSettings,
              activeSnapshot: UiTestFixtures.level6Snapshot(),
            ),
            spy,
            surfaceSize: size,
          ),
        );
        final joystick = tester.getRect(
          find.byKey(const Key('virtual_joystick')),
        );
        final wait = tester.getRect(find.byKey(const Key('btn_wait')));
        expect(joystick.width, closeTo(joystick.height, .01));
        expect(joystick.overlaps(wait), isFalse);
        expect(wait.right, lessThanOrEqualTo(size.width));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Dragging outside the joystick keeps motion until release', (
      tester,
    ) async {
      final spy = RecordingUiCallbacks();
      await tester.pumpWidget(
        wrap(
          tester,
          UiAppState(
            route: UiScreenRoute.gameplay,
            levels: UiTestFixtures.sixLevels(),
            settings: UiTestFixtures.defaultSettings,
            activeSnapshot: UiTestFixtures.level1Snapshot(),
          ),
          spy,
        ),
      );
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
      },
    );

    testWidgets('Hold flashlight + joystick aims without moving', (
      tester,
    ) async {
      final spy = RecordingUiCallbacks();
      final state = UiAppState(
        route: UiScreenRoute.gameplay,
        levels: UiTestFixtures.sixLevels(),
        settings: UiTestFixtures.defaultSettings,
        activeSnapshot: UiTestFixtures.level1Snapshot(),
      );

      await tester.pumpWidget(wrap(tester, state, spy));
      final flashCenter = tester.getCenter(
        find.byKey(const Key('btn_flashlight')),
      );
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

    testWidgets('Disabled states honor 0 flashlight charges and armed sprint', (
      tester,
    ) async {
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
    testWidgets('Pause overlay shows frozen HUD stats and dispatches Resume', (
      tester,
    ) async {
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
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('00:12'), findsWidgets);
      expect(find.text('2 steps'), findsOneWidget);
      expect(find.text('1/2 items'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pause_btn_resume')));
      expect(spy.events, contains('resume'));
    });

    testWidgets('Victory plays on the board before the popup scales in', (
      tester,
    ) async {
      final spy = RecordingUiCallbacks();
      final finalBoard = UiTestFixtures.level1Snapshot(paused: true);
      const next = Key('win_btn_next');
      const popup = Key('win_popup_scale');
      await tester.pumpWidget(
        wrap(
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
          surfaceSize: const Size(320, 568),
        ),
      );
      expect(find.byKey(popup), findsNothing);
      await tester.pump(const Duration(milliseconds: 450));
      final board =
          tester
                  .widget<CustomPaint>(
                    find.byKey(const Key('maze_board_canvas')),
                  )
                  .painter!
              as MazeBoardPainter;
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

    testWidgets('Promotion screen displays real 6/6, 7/7, and total time', (
      tester,
    ) async {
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
      expect(find.textContaining('Congratulations'), findsOneWidget);
      expect(find.text('6/6 shifts'), findsOneWidget);
      expect(find.text('18:42,650'), findsOneWidget);
      expect(find.text('Night manager'), findsOneWidget);
      expect(find.text('7/7 items'), findsOneWidget);
    });

    testWidgets(
      'Settings toggles and language selector dispatch typed callbacks',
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
      },
    );
  });
}
