import 'dart:ui';

import '../models/ui_models.dart';

/// Renderer coordinates are +X east and +Z south. Engine cells remain one-based.
List<num> _cell(UiGridPos p) => [p.col - 1, p.row - 1];

UiGridPos? wrongItemReturnTarget(UiBoardSnapshot snapshot) {
  final selected = snapshot.selectedBagSlot;
  return snapshot.phase == UiShiftPhase.normal && selected?.isWrong == true
      ? selected!.originPos
      : null;
}

bool boardUsesFirstPerson(
  UiBoardSnapshot snapshot, {
  required bool requested,
  required bool presentingOutcome,
}) =>
    requested &&
    !presentingOutcome &&
    !snapshot.demonMorphActive &&
    snapshot.phase != UiShiftPhase.liberationPresentation &&
    snapshot.phase != UiShiftPhase.won &&
    snapshot.phase != UiShiftPhase.lostCustomerDemon &&
    snapshot.phase != UiShiftPhase.lostGhostCaught;

enum BoardMotionCue { collect, blocked }

UiDirection directionInCamera(UiDirection input, UiDirection facing) {
  const compass = [
    UiDirection.up,
    UiDirection.right,
    UiDirection.down,
    UiDirection.left,
  ];
  return compass[(compass.indexOf(input) + compass.indexOf(facing)) % 4];
}

Map<String, Object?> board3dFrame({
  required UiBoardSnapshot snapshot,
  required Offset player,
  required UiDirection facing,
  required bool moving,
  required bool running,
  required int ghostElapsedMs,
  required bool firstPerson,
  required bool reduceMotion,
  required bool presentationPaused,
  required int cueSerial,
  double orbitYaw = 0,
  double orbitPitch = 42,
  BoardMotionCue? cue,
  double? victoryProgress,
  double? defeatProgress,
}) {
  final s = snapshot;
  final twoPhase = s.isTwoPhase;
  final normal =
      twoPhase &&
      (s.phase == UiShiftPhase.normal ||
          s.phase == UiShiftPhase.glitchPending ||
          s.demonMorphActive);
  final liberating = s.phase == UiShiftPhase.liberationPresentation;
  final wish = s.wishPocket;
  final returnTarget = wrongItemReturnTarget(s);
  final ghosts = [
    // After saving a legacy run, its g1…gN IDs are local instance IDs.
    for (final (index, ghost) in s.ghosts.indexed)
      {
        'key': ghost.id,
        'model': twoPhase
            ? ghost.id
            : 'ghost0${(s.levelNumber - 1 + index) % 6 + 1}',
        'at': _cell(ghost.pos),
        'facing': ghost.facing.name,
        'clip': ghost.mode.name,
        'opacity':
            ghost.type == UiGhostType.invisible && !ghost.revealedByFlashlight
            ? (ghost.visible ? .34 : .11)
            : 1.0,
        if (ghost.motion case final motion?) ...{
          'from': _cell(motion.origin),
          'moveDuration': motion.durationMs,
          'moveAge': (ghostElapsedMs - motion.startedMs).clamp(
            0,
            motion.durationMs,
          ),
        },
      },
    if (liberating && s.liberationGhostPos != null && s.ghostId != null)
      {
        'key': s.ghostId,
        'model': s.ghostId,
        'at': _cell(s.liberationGhostPos!),
        'facing': (s.liberationGhostFacing ?? UiDirection.down).name,
        'clip': 'liberate',
        'opacity': 1.0,
      },
  ];

  return {
    'run': s.runId,
    'grid': s.gridRows,
    'phase': s.phase.name,
    'haunted': !normal,
    'firstPerson': boardUsesFirstPerson(
      s,
      requested: firstPerson,
      presentingOutcome: defeatProgress != null || victoryProgress != null,
    ),
    'reduced': reduceMotion,
    'orbitYaw': orbitYaw,
    'orbitPitch': orbitPitch,
    'paused':
        presentationPaused ||
        (s.isPaused &&
            !liberating &&
            victoryProgress == null &&
            defeatProgress == null),
    'motionPaused': s.isPaused,
    'start': _cell(s.startPos),
    'exit': _cell(s.exitPos),
    'returnTarget': returnTarget == null ? null : _cell(returnTarget),
    'checkpoints': [
      for (final item in s.items) _cell(item.pos),
      if (wish != null) _cell(wish.pos),
    ],
    'player': {
      'at': [player.dx - 1, player.dy - 1],
      'facing': facing.name,
      'clip': defeatProgress != null
          ? 'caught'
          : liberating
          ? 'handover'
          : moving
          ? (running ? 'run' : 'walk')
          : 'idle',
      'cue': cue?.name,
      'cueSerial': cueSerial,
      'defeatProgress': defeatProgress,
      'victoryProgress': victoryProgress,
    },
    'customer': normal ? s.customerId : null,
    'ghosts': ghosts,
    'items': [
      if (twoPhase)
        for (final item in s.floorItems)
          {'key': item.instanceId, 'model': item.sku, 'at': _cell(item.pos)}
      else
        for (final item in s.items)
          if (!item.collected)
            {
              'key': '${item.id}',
              'model': item.assetKey,
              'at': _cell(item.pos),
            },
      if (wish != null && wish.status == UiWishStatus.empty)
        {'key': wish.wishId, 'model': wish.wishId, 'at': _cell(wish.pos)},
    ],
    'vision': [for (final cell in s.visionCells) _cell(cell)],
    'light': [for (final cell in s.flashlightCells) _cell(cell)],
    'lightFacing': s.flashlightFacing.name,
    'puddles': [for (final puddle in s.puddles) _cell(puddle.pos)],
  };
}
