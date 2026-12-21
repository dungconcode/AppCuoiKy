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

void main() {
  testWidgets('full wrong bag plays death before Retry starts a fresh shift',
      (tester) async {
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
}
