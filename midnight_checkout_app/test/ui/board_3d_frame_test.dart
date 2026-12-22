import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/game/two_phase_config.dart';
import 'package:midnight_checkout/game/two_phase_engine.dart';
import 'package:midnight_checkout/ui/board_3d/board_3d_frame.dart';
import 'package:midnight_checkout/ui/models/ui_models.dart';

Object? _returnTarget(TwoPhaseSession session, {bool firstPerson = false}) {
  final snapshot = session.snapshot;
  final pos = snapshot.playerPos;
  return board3dFrame(
    snapshot: snapshot,
    player: Offset(pos.col.toDouble(), pos.row.toDouble()),
    facing: snapshot.playerFacing,
    moving: false,
    running: false,
    ghostElapsedMs: 0,
    firstPerson: firstPerson,
    reduceMotion: false,
    presentationPaused: false,
    cueSerial: 0,
  )['returnTarget'];
}

void main() {
  late TwoPhaseSession session;
  setUp(() {
    final pack = TwoPhaseLevelPack.parseAndValidate(
      jsonDecode(File('assets/data/two_phase_levels.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    session = TwoPhaseSession.start(pack.levels.first);
  });

  test('selected wrong item points to its original cell in both cameras', () {
    expect(_returnTarget(session), isNull);
    expect(session.move(UiDirection.right), isTrue);
    expect(_returnTarget(session), isNull);
    expect(session.selectBagSlot(0), isTrue);
    expect(session.move(UiDirection.left), isTrue);
    expect(session.snapshot.playerPos, const UiGridPos(2, 2));
    expect(_returnTarget(session), [2, 1]);
    expect(_returnTarget(session, firstPerson: true), [2, 1]);
  });

  test(
    'selecting the correct item, deselecting or returning clears the target',
    () {
      expect(session.move(UiDirection.right), isTrue);
      expect(session.move(UiDirection.left), isTrue);
      expect(session.move(UiDirection.down), isTrue);
      expect(session.move(UiDirection.down), isTrue);
      expect(session.selectBagSlot(1), isTrue);
      expect(session.snapshot.selectedBagSlot!.isWrong, isFalse);
      expect(_returnTarget(session), isNull);
      expect(session.selectBagSlot(0), isTrue);
      expect(_returnTarget(session), [2, 1]);
      expect(session.selectBagSlot(null), isTrue);
      expect(_returnTarget(session), isNull);

      expect(session.move(UiDirection.up), isTrue);
      expect(session.move(UiDirection.up), isTrue);
      expect(session.move(UiDirection.right), isTrue);
      expect(session.selectBagSlot(0), isTrue);
      expect(session.returnWrongItem(), isTrue);
      expect(_returnTarget(session), isNull);
    },
  );

  test('phase boundary ignores a stale wrong-item selection in a snapshot', () {
    expect(session.move(UiDirection.right), isTrue);
    expect(session.selectBagSlot(0), isTrue);
    session.phase = UiShiftPhase.glitchPending;
    expect(session.snapshot.selectedBagSlot!.isWrong, isTrue);
    expect(_returnTarget(session), isNull);
    session.phase = UiShiftPhase.haunted;
    expect(_returnTarget(session), isNull);
  });
}
