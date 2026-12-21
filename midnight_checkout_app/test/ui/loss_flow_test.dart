import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/game/contract.dart';
import 'package:midnight_checkout/game/port.dart';
import 'package:midnight_checkout/game/two_phase_config.dart';
import 'package:midnight_checkout/ui/board/maze_board_painter.dart';
import 'package:midnight_checkout/ui/midnight_app.dart';
import 'package:midnight_checkout/ui/models/ui_models.dart';
import 'package:sqflite/sqflite.dart';

class _TestDatabase implements Database {
  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) async =>
      1;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<StoreGamePort> _startShift(WidgetTester tester) async {
  final port = StoreGamePort()
    ..twoPhasePack = TwoPhaseLevelPack.parseAndValidate(
      jsonDecode(File('assets/data/two_phase_levels.json').readAsStringSync())
          as Map<String, dynamic>,
    )
    ..maps = (jsonDecode(
      File('assets/data/preview_levels.json').readAsStringSync(),
    ) as List)
        .cast<Map<String, dynamic>>()
    ..db = _TestDatabase()
    ..ready = true;
  addTearDown(port.events.close);
  await tester.binding.setSurfaceSize(const Size(360, 780));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await port.dispatch(const StartLevelCommand(1));
  return port;
}

Future<void> _deliverCorrectOrder(StoreGamePort port) async {
  for (final step in 'DDDRRRRDRRUDLLLLUUUU'.split('')) {
    await port.dispatch(MoveCommand(switch (step) {
      'D' => UiDirection.down,
      'R' => UiDirection.right,
      'L' => UiDirection.left,
      _ => UiDirection.up,
    }));
  }
  expect(port.view.value.activeSnapshot!.phase, UiShiftPhase.glitchPending);
}

void main() {
  testWidgets('full wrong bag plays death before Retry starts a fresh shift',
      (tester) async {
    final port = await _startShift(tester);
    final firstRun = port.view.value.activeSnapshot!.runId;
    // Pick up milk, return via spawn to get bento, then submit both at E.
    for (final direction in [
      UiDirection.right,
      UiDirection.left,
      UiDirection.down,
      UiDirection.down,
      UiDirection.up,
      UiDirection.up,
      UiDirection.right,
    ]) {
      await port.dispatch(MoveCommand(direction));
    }
    expect(port.view.value.activeSnapshot!.bagSlots, hasLength(2));
    await tester.pumpWidget(MidnightApp(port: port));
    await port.dispatch(const MoveCommand(UiDirection.right));
    expect(port.view.value.lastResult!.lossKind, UiLossKind.customerDemon);
    expect(port.view.value.lastResult!.missingSkus, ['water']);
    expect(port.view.value.lastResult!.wrongSkus, ['milk']);

    const retry = Key('caught_btn_retry');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    final painter = tester
        .widget<CustomPaint>(find.byKey(const Key('maze_board_canvas')))
        .painter! as MazeBoardPainter;
    expect(painter.defeatProgress, closeTo(.5, .01));
    expect(find.byKey(retry), findsNothing);
    await tester.pump(const Duration(milliseconds: 750));
    expect(find.byKey(const Key('loss_popup_scale')), findsOneWidget);
    await tester.ensureVisible(find.byKey(retry));
    await tester.tap(find.byKey(retry));
    await port.tail;
    await tester.pump();
    final fresh = port.view.value.activeSnapshot!;
    expect(port.view.value.route, UiScreenRoute.gameplay);
    expect(fresh.runId, isNot(firstRun));
    expect(fresh.phase, UiShiftPhase.normal);
    expect(fresh.bagSlots, isEmpty);
    expect(fresh.steps, 0);
    expect(find.byKey(retry), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Signal Lost pauses the game clock and then gives control back',
      (tester) async {
    final port = await _startShift(tester);
    final runId = port.view.value.activeSnapshot!.runId;
    await tester.pumpWidget(MidnightApp(port: port));
    await _deliverCorrectOrder(port);
    const glitchKey = Key('two_phase_glitch_overlay');
    await tester.pump();
    expect(find.byKey(glitchKey), findsOneWidget);
    final pending = port.view.value.activeSnapshot!;
    expect(pending.isPaused, isTrue);
    expect(pending.inputLocked, isTrue);
    await tester.pump(const Duration(milliseconds: 900));
    expect(port.view.value.activeSnapshot!.elapsedMs, pending.elapsedMs);
    await tester.pump(const Duration(milliseconds: 100));
    await port.tail;
    await tester.pump();
    final haunted = port.view.value.activeSnapshot!;
    expect(find.byKey(glitchKey), findsNothing);
    expect(haunted.phase, UiShiftPhase.haunted);
    expect(haunted.runId, runId);
    expect(haunted.playerPos, pending.playerPos);
    expect(haunted.ghosts, hasLength(1));
    expect(haunted.inputLocked, isFalse);
    await port.dispatch(const MoveCommand(UiDirection.down));
    expect(port.view.value.activeSnapshot!.hauntedSteps, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a pause racing the transition leaves the haunted run resumable',
      (tester) async {
    final port = await _startShift(tester);
    await _deliverCorrectOrder(port);
    await port.dispatch(const AppBackgroundedCommand());
    await port.dispatch(const CompleteGlitchTransitionCommand());
    final paused = port.view.value.activeSnapshot!;
    expect(port.view.value.overlay, UiOverlayKind.pause);
    expect(paused.phase, UiShiftPhase.haunted);
    expect(paused.inputLocked, isTrue);
    await port.dispatch(const ResumeCommand());
    expect(port.view.value.activeSnapshot!.inputLocked, isFalse);
  });
}
