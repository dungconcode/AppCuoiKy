import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

/// 1-based grid coordinate `(row, col)` matching GDD §6 & §9.
@immutable
class UiGridPos {
  const UiGridPos(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is UiGridPos && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => '($row, $col)';
}

enum UiDirection { up, down, left, right }

extension UiDirectionMeta on UiDirection {
  /// Atlas suffix used in `store_atlas.json`.
  String get atlasFacing {
    switch (this) {
      case UiDirection.up:
        return 'back';
      case UiDirection.down:
        return 'front';
      case UiDirection.left:
        return 'left';
      case UiDirection.right:
        return 'right';
    }
  }

  String get viLabel {
    switch (this) {
      case UiDirection.up:
        return 'Lên';
      case UiDirection.down:
        return 'Xuống';
      case UiDirection.left:
        return 'Trái';
      case UiDirection.right:
        return 'Phải';
    }
  }
}

enum UiGhostType { normal, invisible, water }

extension UiGhostTypeMeta on UiGhostType {
  String get spriteId {
    switch (this) {
      case UiGhostType.normal:
        return 'ghost_01';
      case UiGhostType.invisible:
        return 'ghost_02';
      case UiGhostType.water:
        return 'ghost_03';
    }
  }
}

enum UiGhostMode { patrol, alert, chase, returning }

enum UiSprintState { ready, armed, secondStep, used }

/// Authoritative two-phase shift state (GDD §2).
enum UiShiftPhase {
  normal,
  glitchPending,
  haunted,
  liberationPresentation,
  won,
  lostCustomerDemon,
  lostGhostCaught,
}

enum UiLossKind {
  legacyGhostCaught,
  customerDemon,
  ghostCaught,
}

enum UiWishStatus { empty, carried, liberated }

/// Typed localized notice key so UI derives text from IDs/args at render time.
enum UiNoticeKind {
  none,
  wrongPickup,
  bagFull,
  itemReturned,
  returnSelectWrongItem,
  returnNotAtOrigin,
  returnAtOrigin,
  livingOrderAccepted,
  normalCheckoutIncomplete,
  hauntedCheckoutRearm,
  hauntedCheckoutMissing,
  wishFound,
  ghostAlert,
  wallBump,
}

@immutable
class UiNoticeMessage {
  const UiNoticeMessage({
    required this.kind,
    this.sku,
    this.pos,
    this.missingSkus = const <String>[],
    this.wrongSkus = const <String>[],
    this.ghostId,
  });

  final UiNoticeKind kind;
  final String? sku;
  final UiGridPos? pos;
  final List<String> missingSkus;
  final List<String> wrongSkus;
  final String? ghostId;
}

@immutable
class UiBagSlot {
  const UiBagSlot({
    required this.instanceId,
    required this.sku,
    required this.isWrong,
    required this.originPos,
  });

  final String instanceId;
  final String sku;
  final bool isWrong;
  final UiGridPos originPos;
}

@immutable
class UiFloorItem {
  const UiFloorItem({
    required this.instanceId,
    required this.sku,
    required this.pos,
    required this.isDecoy,
    this.digit,
    this.pickedUp = false,
  });

  final String instanceId;
  final String sku;
  final UiGridPos pos;
  final bool isDecoy;
  final int? digit;
  final bool pickedUp;
}

@immutable
class UiWishPocketState {
  const UiWishPocketState({
    required this.wishId,
    required this.pos,
    required this.status,
  });

  final String wishId;
  final UiGridPos pos;
  final UiWishStatus status;

  bool get onFloor => status == UiWishStatus.empty;
  bool get carried => status == UiWishStatus.carried;
  bool get liberated => status == UiWishStatus.liberated;
}

enum UiScreenRoute {
  splash,
  mainMenu,
  levelSelect,
  bestResults,
  orderBrief,
  shiftIntro,
  gameplay,
  caught,
  levelComplete,
  promotion,
  settings,
}

enum UiOverlayKind {
  none,
  pause,
  confirmRestart,
  confirmExit,
  confirmReplaceSession,
  continueSavedSession,
  saveError,
}

@immutable
class UiItemRenderData {
  const UiItemRenderData({
    required this.id,
    required this.assetKey,
    required this.name,
    required this.pos,
    required this.collected,
  });

  /// 1-based item ID (1..7).
  final int id;

  /// Asset key matching `preview_levels.json` `items` (e.g. `bento`, `manager_key`).
  final String assetKey;

  /// Vietnamese display name (e.g. `Hộp cơm`, `Chìa khóa quản lý`).
  final String name;

  /// 1-based grid position.
  final UiGridPos pos;
  final bool collected;
}

@immutable
class GhostMotion {
  const GhostMotion(this.origin, this.startedMs, this.durationMs);

  final UiGridPos origin;
  final int startedMs, durationMs;
  int get endsMs => startedMs + durationMs;

  double progressAt(int ms) => ((ms - startedMs) / durationMs).clamp(0.0, 1.0);

  Offset positionAt(UiGridPos destination, int ms) => Offset.lerp(
        Offset(origin.col.toDouble(), origin.row.toDouble()),
        Offset(destination.col.toDouble(), destination.row.toDouble()),
        progressAt(ms),
      )!;
}

@immutable
class UiGhostRenderData {
  const UiGhostRenderData({
    required this.id,
    required this.type,
    required this.pos,
    required this.facing,
    required this.mode,
    required this.visible,
    required this.revealedByFlashlight,
    this.phase = 0,
    this.motion,
  });

  final String id;
  final UiGhostType type;
  final UiGridPos pos;
  final UiDirection facing;
  final UiGhostMode mode;

  /// Whether the ghost is currently visible (naturally or revealed by flashlight).
  final bool visible;

  /// True if an invisible ghost is currently revealed specifically by the flashlight beam.
  final bool revealedByFlashlight;
  final int phase;
  final GhostMotion? motion;
}

@immutable
class UiPuddleRenderData {
  const UiPuddleRenderData({
    required this.pos,
    required this.remainingMs,
  });

  final UiGridPos pos;
  final int remainingMs;
}

@immutable
class UiBoardSnapshot {
  const UiBoardSnapshot({
    required this.runId,
    required this.revision,
    required this.levelNumber,
    required this.levelTitle,
    required this.subtitleTag,
    required this.destination,
    required this.exitAssetKey,
    required this.optimalSteps,
    required this.deadlineSeconds,
    required this.gridRows,
    required this.startPos,
    required this.exitPos,
    required this.playerPos,
    required this.playerFacing,
    required this.items,
    required this.ghosts,
    required this.visionCells,
    required this.flashlightCells,
    required this.puddles,
    required this.steps,
    required this.elapsedMs,
    required this.flashlightOn,
    required this.flashlightFacing,
    required this.flashlightCharges,
    required this.flashlightMaxCharges,
    required this.sprintState,
    required this.slowRemainingMs,
    required this.isPaused,
    this.earlyExitMissingNames = const <String>[],
    this.isTwoPhase = false,
    this.phase = UiShiftPhase.haunted,
    this.normalSteps = 0,
    this.hauntedSteps = 0,
    this.normalElapsedMs = 0,
    this.hauntedElapsedMs = 0,
    this.parSteps = 0,
    this.customerId,
    this.ghostId,
    this.bagCapacity = 0,
    this.bagSlots = const <UiBagSlot>[],
    this.selectedBagIndex,
    this.normalOrderSkus = const <String>[],
    this.floorItems = const <UiFloorItem>[],
    this.wishPocket,
    this.hauntedCheckoutArmed = true,
    this.notice,
    this.liberationGhostPos,
    this.liberationGhostFacing,
    this.demonMorphActive = false,
    this.earlyExitMissingSkus = const <String>[],
  });

  final String runId;
  final int revision;

  /// 1..6.
  final int levelNumber;
  final String levelTitle;

  /// Short subtitle for the HUD header, e.g. `Ma thường`, `Ma tàng hình`, `Ma da`, or level title.
  final String subtitleTag;
  final String destination;
  final String exitAssetKey;
  final int optimalSteps;
  final int deadlineSeconds;

  /// Raw grid rows (`#` for wall/shelf, others for walkable floor).
  final List<String> gridRows;
  final UiGridPos startPos;
  final UiGridPos exitPos;
  final UiGridPos playerPos;
  final UiDirection playerFacing;

  final List<UiItemRenderData> items;
  final List<UiGhostRenderData> ghosts;

  /// 1-based cells supplied by engine for ghost vision cones.
  final Set<UiGridPos> visionCells;

  /// 1-based cells supplied by engine for active flashlight beam.
  final Set<UiGridPos> flashlightCells;
  final List<UiPuddleRenderData> puddles;

  final int steps;
  final int elapsedMs;
  final bool flashlightOn;
  final UiDirection flashlightFacing;
  final int flashlightCharges;
  final int flashlightMaxCharges;
  final UiSprintState sprintState;
  final int slowRemainingMs;
  final bool isPaused;

  /// Non-empty when Linh is standing on E early without all required items.
  final List<String> earlyExitMissingNames;

  // Two-phase shift fields
  final bool isTwoPhase;
  final UiShiftPhase phase;
  final int normalSteps;
  final int hauntedSteps;
  final int normalElapsedMs;
  final int hauntedElapsedMs;
  final int parSteps;
  final String? customerId;
  final String? ghostId;
  final int bagCapacity;
  final List<UiBagSlot> bagSlots;
  final int? selectedBagIndex;
  final List<String> normalOrderSkus;
  final List<UiFloorItem> floorItems;
  final UiWishPocketState? wishPocket;
  final bool hauntedCheckoutArmed;
  final UiNoticeMessage? notice;
  final UiGridPos? liberationGhostPos;
  final UiDirection? liberationGhostFacing;
  final bool demonMorphActive;
  final List<String> earlyExitMissingSkus;

  UiBagSlot? get selectedBagSlot => selectedBagIndex != null &&
          selectedBagIndex! >= 0 &&
          selectedBagIndex! < bagSlots.length
      ? bagSlots[selectedBagIndex!]
      : null;

  bool get canReturnSelectedWrongItem {
    final slot = selectedBagSlot;
    return isTwoPhase &&
        phase == UiShiftPhase.normal &&
        slot != null &&
        slot.isWrong &&
        slot.originPos == playerPos;
  }

  bool get inputLocked =>
      isPaused ||
      phase == UiShiftPhase.glitchPending ||
      phase == UiShiftPhase.liberationPresentation ||
      phase == UiShiftPhase.won ||
      phase == UiShiftPhase.lostCustomerDemon ||
      phase == UiShiftPhase.lostGhostCaught ||
      demonMorphActive;

  int get gridSize => gridRows.length;
  int get collectedCount => items.where((i) => i.collected).length;
  int get totalItems => items.length;
  bool get allItemsCollected => collectedCount == totalItems && totalItems > 0;
  bool get isSlowed => slowRemainingMs > 0;
  bool get canToggleFlashlight => flashlightOn || flashlightCharges > 0;
  bool get canArmSprint => sprintState == UiSprintState.ready;
  bool get canWait =>
      sprintState != UiSprintState.armed &&
      sprintState != UiSprintState.secondStep;
}

@immutable
class UiLevelRecord {
  const UiLevelRecord({
    required this.bestSteps,
    required this.bestElapsedMs,
    this.mapVersion = '',
    this.rulesVersion = '',
    this.bestStars,
  });

  final int bestSteps;
  final int bestElapsedMs;
  final String mapVersion;
  final String rulesVersion;
  final int? bestStars;
}

@immutable
class UiLevelSummary {
  const UiLevelSummary({
    required this.levelNumber,
    required this.title,
    required this.destination,
    required this.exitAssetKey,
    required this.gridSize,
    required this.gridRows,
    required this.itemAssetKeys,
    required this.itemNames,
    required this.ghostCount,
    required this.optimalSteps,
    required this.deadlineSeconds,
    required this.unlocked,
    required this.completed,
    this.record,
    this.bestStars,
    this.isTwoPhase = false,
    this.normalItemSkus = const <String>[],
    this.hauntedItemSkus = const <String>[],
    this.customerId,
    this.ghostId,
    this.wishId,
    this.parSteps = 0,
  });

  final int levelNumber;
  final String title;
  final String destination;
  final String exitAssetKey;
  final int gridSize;
  final List<String> gridRows;
  final List<String> itemAssetKeys;
  final List<String> itemNames;
  final int ghostCount;
  final int optimalSteps;
  final int deadlineSeconds;
  final bool unlocked;
  final bool completed;
  final UiLevelRecord? record;
  final int? bestStars;
  final bool isTwoPhase;
  final List<String> normalItemSkus;
  final List<String> hauntedItemSkus;
  final String? customerId;
  final String? ghostId;
  final String? wishId;
  final int parSteps;
}

@immutable
class UiResultSummary {
  const UiResultSummary({
    required this.runId,
    required this.levelNumber,
    required this.levelTitle,
    required this.destination,
    required this.won,
    required this.steps,
    required this.elapsedMs,
    required this.collectedItems,
    required this.totalItems,
    required this.onTime,
    required this.isNewRecord,
    required this.unlockedNextLevel,
    this.previousRecord,
    this.hasNextLevel = false,
    this.isTwoPhase = false,
    this.lossKind = UiLossKind.legacyGhostCaught,
    this.stars,
    this.bestStars,
    this.normalSteps = 0,
    this.hauntedSteps = 0,
    this.normalElapsedMs = 0,
    this.hauntedElapsedMs = 0,
    this.parSteps = 0,
    this.ghostLiberated = false,
    this.ghostId,
    this.wishId,
    this.missingSkus = const <String>[],
    this.wrongSkus = const <String>[],
    this.rulesVersion = '',
  });

  final String runId;
  final int levelNumber;
  final String levelTitle;
  final String destination;
  final bool won;
  final int steps;
  final int elapsedMs;
  final int collectedItems;
  final int totalItems;
  final bool onTime;
  final bool isNewRecord;
  final bool unlockedNextLevel;
  final UiLevelRecord? previousRecord;
  final bool hasNextLevel;
  final bool isTwoPhase;
  final UiLossKind lossKind;
  final int? stars;
  final int? bestStars;
  final int normalSteps;
  final int hauntedSteps;
  final int normalElapsedMs;
  final int hauntedElapsedMs;
  final int parSteps;
  final bool ghostLiberated;
  final String? ghostId;
  final String? wishId;
  final List<String> missingSkus;
  final List<String> wrongSkus;
  final String rulesVersion;
}

@immutable
class UiPromotionData {
  const UiPromotionData({
    required this.completedShifts,
    required this.totalShifts,
    required this.totalFirstClearMs,
    required this.titleRole,
    required this.finalOrderCollected,
    required this.finalOrderTotal,
  });

  final int completedShifts;
  final int totalShifts;
  final int totalFirstClearMs;
  final String titleRole;
  final int finalOrderCollected;
  final int finalOrderTotal;
}

enum UiLanguage { en, vi }

@immutable
class UiSettingsData {
  const UiSettingsData({
    required this.soundEnabled,
    required this.vibrationEnabled,
    required this.reduceMotion,
    this.language = UiLanguage.en,
  });

  final bool soundEnabled;
  final bool vibrationEnabled;
  final bool reduceMotion;
  final UiLanguage language;
}

@immutable
class UiSavedSessionBrief {
  const UiSavedSessionBrief({
    required this.runId,
    required this.levelNumber,
    required this.levelTitle,
    required this.steps,
    required this.elapsedMs,
    required this.collectedItems,
    required this.totalItems,
    required this.playerPos,
  });

  final String runId;
  final int levelNumber;
  final String levelTitle;
  final int steps;
  final int elapsedMs;
  final int collectedItems;
  final int totalItems;
  final UiGridPos playerPos;
}

@immutable
class UiAppState {
  const UiAppState({
    required this.route,
    required this.levels,
    required this.settings,
    this.overlay = UiOverlayKind.none,
    this.selectedLevelNumber,
    this.activeSnapshot,
    this.victorySnapshot,
    this.defeatSnapshot,
    this.savedSessionBrief,
    this.lastResult,
    this.promotion,
    this.errorMessage,
    this.pendingReplaceLevelNumber,
    this.splashProgress = 0.65,
    this.splashStatusText = 'Đang đọc phiên đã lưu...',
  });

  final UiScreenRoute route;
  final UiOverlayKind overlay;
  final List<UiLevelSummary> levels;
  final UiSettingsData settings;
  final int? selectedLevelNumber;
  final UiBoardSnapshot? activeSnapshot;
  final UiBoardSnapshot? victorySnapshot;
  final UiBoardSnapshot? defeatSnapshot;
  final UiSavedSessionBrief? savedSessionBrief;
  final UiResultSummary? lastResult;
  final UiPromotionData? promotion;
  final String? errorMessage;
  final int? pendingReplaceLevelNumber;
  final double splashProgress;
  final String splashStatusText;

  UiLevelSummary? get selectedLevel {
    if (selectedLevelNumber == null) return null;
    for (final level in levels) {
      if (level.levelNumber == selectedLevelNumber) return level;
    }
    return null;
  }
}

/// One-shot visual feedback triggered by engine after transaction commit.
enum UiFeedbackKind {
  wallBump,
  itemCollected,
  ghostAlert,
  earlyExitMissing,
  saveError,
  wrongItemPicked,
  bagFull,
  itemReturned,
  glitchStarted,
  wishCollected,
  ghostLiberated,
  demonRejected,
}

@immutable
class UiFeedbackEvent {
  const UiFeedbackEvent({
    required this.kind,
    this.direction,
    this.message,
    this.itemId,
  });

  final UiFeedbackKind kind;
  final UiDirection? direction;
  final String? message;
  final int? itemId;
}

/// Typed UI action callbacks consumed by screens and wired to `GamePort` by `MidnightApp`.
class UiCallbacks {
  const UiCallbacks({
    required this.onContinueSavedSession,
    required this.onOpenLevelSelect,
    required this.onOpenBestResults,
    required this.onOpenSettings,
    required this.onCloseSettings,
    required this.onBackToMenu,
    required this.onSelectLevel,
    required this.onConfirmStartLevel,
    required this.onFinishShiftIntro,
    required this.onConfirmReplaceSession,
    required this.onCancelOverlay,
    required this.onMove,
    this.onPlayerPosition,
    required this.onWait,
    required this.onToggleFlashlight,
    required this.onAimFlashlight,
    required this.onArmSprint,
    required this.onPause,
    required this.onResume,
    required this.onRequestRestart,
    required this.onConfirmRestart,
    required this.onRequestExitToMenu,
    required this.onConfirmSaveAndExit,
    required this.onRetrySave,
    required this.onPlayNextLevel,
    required this.onReplayCurrentLevel,
    required this.onUpdateSound,
    required this.onUpdateVibration,
    required this.onUpdateReduceMotion,
    this.onUpdateLanguage,
    this.onSelectBagSlot,
    this.onReturnWrongItem,
    this.onCompleteGlitchTransition,
    this.onCompleteLiberation,
    this.onSkipLiberation,
  });

  final VoidCallback onContinueSavedSession;
  final VoidCallback onOpenLevelSelect;
  final VoidCallback onOpenBestResults;
  final VoidCallback onOpenSettings;
  final VoidCallback onCloseSettings;
  final VoidCallback onBackToMenu;
  final ValueChanged<int> onSelectLevel;
  final ValueChanged<int> onConfirmStartLevel;
  final VoidCallback onFinishShiftIntro;
  final ValueChanged<int> onConfirmReplaceSession;
  final VoidCallback onCancelOverlay;
  final ValueChanged<UiDirection> onMove;
  final void Function(String runId, Offset position)? onPlayerPosition;
  final VoidCallback onWait;
  final VoidCallback onToggleFlashlight;
  final ValueChanged<UiDirection> onAimFlashlight;
  final VoidCallback onArmSprint;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onRequestRestart;
  final VoidCallback onConfirmRestart;
  final VoidCallback onRequestExitToMenu;
  final VoidCallback onConfirmSaveAndExit;
  final VoidCallback onRetrySave;
  final VoidCallback onPlayNextLevel;
  final VoidCallback onReplayCurrentLevel;
  final ValueChanged<bool> onUpdateSound;
  final ValueChanged<bool> onUpdateVibration;
  final ValueChanged<bool> onUpdateReduceMotion;
  final ValueChanged<UiLanguage>? onUpdateLanguage;
  final ValueChanged<int?>? onSelectBagSlot;
  final VoidCallback? onReturnWrongItem;
  final VoidCallback? onCompleteGlitchTransition;
  final VoidCallback? onCompleteLiberation;
  final VoidCallback? onSkipLiberation;
}
