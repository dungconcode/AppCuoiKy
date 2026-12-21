import 'package:midnight_checkout/ui/models/ui_models.dart';

/// Pure test-only fixtures matching `Assets/11_source_files/preview_levels.json`.
/// Never imported by production `lib/` code.
class UiTestFixtures {
  const UiTestFixtures._();

  static const List<String> level1Rows = <String>[
    '#########',
    '#S.E#...#',
    '#.#.###.#',
    '#1#...#.#',
    '#.###.#2#',
    '#...#...#',
    '#.#.#.#.#',
    '#.#.....#',
    '#########',
  ];

  static const List<String> level6Rows = <String>[
    '###################',
    '#S..#...#......3..#',
    '###.#.#.#.#.###.#.#',
    '#...#.#.#2..6...#1#',
    '#.###.#.#.#.#5###.#',
    '#.#...#.#.#.#.....#',
    '#.#.###.#.#.#######',
    '#..4..#.#.#...#...#',
    '#####.#.#.###.#.#.#',
    '#...#...#.#...#.#.#',
    '#.###.#.###.###.#.#',
    '#...#.....#.....#.#',
    '#.#.#####.#####.#.#',
    '#.#.....#.#...#.#.#',
    '#.#####.#.#.#.#.#.#',
    '#.#...#...#E#.#.#.#',
    '#.#.#.#.#.#7#.###.#',
    '#...#.......#.....#',
    '###################',
  ];

  static const UiSettingsData defaultSettings = UiSettingsData(
    soundEnabled: true,
    vibrationEnabled: true,
    reduceMotion: false,
  );

  static List<UiLevelSummary> sixLevels() {
    return const <UiLevelSummary>[
      UiLevelSummary(
        levelNumber: 1,
        title: 'Khách không có bóng',
        destination: 'Quầy thu ngân',
        exitAssetKey: 'register',
        gridSize: 9,
        gridRows: level1Rows,
        itemAssetKeys: <String>['bento', 'water'],
        itemNames: <String>['Hộp cơm', 'Chai nước'],
        ghostCount: 1,
        optimalSteps: 32,
        deadlineSeconds: 90,
        unlocked: true,
        completed: true,
        bestStars: 3,
        record: UiLevelRecord(bestSteps: 32, bestElapsedMs: 59850),
      ),
      UiLevelSummary(
        levelNumber: 2,
        title: 'Tiếng chuông tủ lạnh',
        destination: 'Chuông nhận hàng số 2',
        exitAssetKey: 'bell',
        gridSize: 11,
        gridRows: level1Rows,
        itemAssetKeys: <String>['milk', 'battery', 'bread'],
        itemNames: <String>['Sữa', 'Pin', 'Bánh mì'],
        ghostCount: 2,
        optimalSteps: 45,
        deadlineSeconds: 120,
        unlocked: true,
        completed: false,
      ),
      UiLevelSummary(
        levelNumber: 3,
        title: 'Người nhận mang tên Linh',
        destination: 'Cửa nhận hàng phía sau',
        exitAssetKey: 'hatch',
        gridSize: 13,
        gridRows: level1Rows,
        itemAssetKeys: <String>['noodles', 'tissues', 'flashlight', 'water'],
        itemNames: <String>['Mì ly', 'Khăn giấy', 'Đèn pin', 'Nước suối'],
        ghostCount: 3,
        optimalSteps: 58,
        deadlineSeconds: 150,
        unlocked: false,
        completed: false,
      ),
      UiLevelSummary(
        levelNumber: 4,
        title: 'Kiểm kho lúc 03:00',
        destination: 'Chuông kiểm kho',
        exitAssetKey: 'bell',
        gridSize: 15,
        gridRows: level1Rows,
        itemAssetKeys: <String>[
          'bento',
          'milk',
          'battery',
          'noodles',
          'tissues'
        ],
        itemNames: <String>['Hộp cơm', 'Sữa', 'Pin', 'Mì ly', 'Khăn giấy'],
        ghostCount: 4,
        optimalSteps: 71,
        deadlineSeconds: 200,
        unlocked: false,
        completed: false,
      ),
      UiLevelSummary(
        levelNumber: 5,
        title: 'Chuyến giao cuối cùng',
        destination: 'Cửa xuất hàng cuối',
        exitAssetKey: 'hatch',
        gridSize: 17,
        gridRows: level1Rows,
        itemAssetKeys: <String>[
          'water',
          'bread',
          'battery',
          'flashlight',
          'milk',
          'noodles',
        ],
        itemNames: <String>[
          'Nước suối',
          'Bánh mì',
          'Pin',
          'Đèn pin',
          'Sữa',
          'Mì ly',
        ],
        ghostCount: 5,
        optimalSteps: 105,
        deadlineSeconds: 270,
        unlocked: false,
        completed: false,
      ),
      UiLevelSummary(
        levelNumber: 6,
        title: 'Chìa khóa quản lý',
        destination: 'Văn phòng quản lý',
        exitAssetKey: 'office',
        gridSize: 19,
        gridRows: level6Rows,
        itemAssetKeys: <String>[
          'bento',
          'water',
          'milk',
          'battery',
          'bread',
          'noodles',
          'manager_key',
        ],
        itemNames: <String>[
          'Hộp cơm',
          'Chai nước',
          'Sữa',
          'Pin',
          'Bánh mì',
          'Mì ly',
          'Chìa khóa quản lý',
        ],
        ghostCount: 7,
        optimalSteps: 146,
        deadlineSeconds: 360,
        unlocked: false,
        completed: false,
      ),
    ];
  }

  static UiBoardSnapshot level1Snapshot({
    int steps = 2,
    int elapsedMs = 12000,
    bool paused = false,
    bool item1Collected = true,
    List<String> earlyExitMissingNames = const <String>[],
    bool flashlightOn = false,
    int flashlightCharges = 3,
    UiSprintState sprintState = UiSprintState.ready,
    int slowRemainingMs = 0,
  }) {
    return UiBoardSnapshot(
      runId: 'run-test-001',
      revision: 4,
      levelNumber: 1,
      levelTitle: 'Khách không có bóng',
      subtitleTag: 'Ma thường',
      destination: 'Quầy thu ngân',
      exitAssetKey: 'register',
      optimalSteps: 32,
      deadlineSeconds: 90,
      gridRows: level1Rows,
      startPos: const UiGridPos(2, 2),
      exitPos: const UiGridPos(2, 4),
      playerPos: earlyExitMissingNames.isNotEmpty
          ? const UiGridPos(2, 4)
          : const UiGridPos(4, 2),
      playerFacing: UiDirection.down,
      items: <UiItemRenderData>[
        UiItemRenderData(
          id: 1,
          assetKey: 'bento',
          name: 'Hộp cơm',
          pos: const UiGridPos(4, 2),
          collected: item1Collected,
        ),
        const UiItemRenderData(
          id: 2,
          assetKey: 'water',
          name: 'Chai nước',
          pos: UiGridPos(5, 8),
          collected: false,
        ),
      ],
      ghosts: const <UiGhostRenderData>[
        UiGhostRenderData(
          id: 'G1',
          type: UiGhostType.normal,
          pos: UiGridPos(4, 6),
          facing: UiDirection.down,
          mode: UiGhostMode.patrol,
          visible: true,
          revealedByFlashlight: false,
        ),
      ],
      visionCells: <UiGridPos>{
        UiGridPos(5, 6),
        UiGridPos(6, 6),
        UiGridPos(7, 6),
      },
      flashlightCells: flashlightOn
          ? <UiGridPos>{UiGridPos(5, 2), UiGridPos(6, 2)}
          : <UiGridPos>{},
      puddles: slowRemainingMs > 0
          ? <UiPuddleRenderData>[
              UiPuddleRenderData(
                pos: const UiGridPos(4, 2),
                remainingMs: slowRemainingMs,
              ),
            ]
          : const <UiPuddleRenderData>[],
      steps: steps,
      elapsedMs: elapsedMs,
      flashlightOn: flashlightOn,
      flashlightFacing: UiDirection.down,
      flashlightCharges: flashlightCharges,
      flashlightMaxCharges: 3,
      sprintState: sprintState,
      slowRemainingMs: slowRemainingMs,
      isPaused: paused,
      earlyExitMissingNames: earlyExitMissingNames,
    );
  }

  static UiBoardSnapshot level6Snapshot() {
    return UiBoardSnapshot(
      runId: 'run-test-ca6',
      revision: 1,
      levelNumber: 6,
      levelTitle: 'Chìa khóa quản lý',
      subtitleTag: 'Chìa khóa quản lý',
      destination: 'Văn phòng quản lý',
      exitAssetKey: 'office',
      optimalSteps: 146,
      deadlineSeconds: 360,
      gridRows: level6Rows,
      startPos: const UiGridPos(2, 2),
      exitPos: const UiGridPos(16, 12),
      playerPos: const UiGridPos(2, 3),
      playerFacing: UiDirection.right,
      items: const <UiItemRenderData>[
        UiItemRenderData(
          id: 7,
          assetKey: 'manager_key',
          name: 'Chìa khóa quản lý',
          pos: UiGridPos(17, 12),
          collected: false,
        ),
      ],
      ghosts: const <UiGhostRenderData>[
        UiGhostRenderData(
          id: 'G2',
          type: UiGhostType.invisible,
          pos: UiGridPos(3, 8),
          facing: UiDirection.down,
          mode: UiGhostMode.patrol,
          visible: false,
          revealedByFlashlight: false,
          phase: 2,
        ),
        UiGhostRenderData(
          id: 'G1',
          type: UiGhostType.water,
          pos: UiGridPos(5, 10),
          facing: UiDirection.down,
          mode: UiGhostMode.patrol,
          visible: true,
          revealedByFlashlight: false,
        ),
      ],
      visionCells: <UiGridPos>{UiGridPos(6, 10), UiGridPos(7, 10)},
      flashlightCells: <UiGridPos>{},
      puddles: const <UiPuddleRenderData>[
        UiPuddleRenderData(pos: UiGridPos(4, 10), remainingMs: 1400),
      ],
      steps: 1,
      elapsedMs: 2000,
      flashlightOn: false,
      flashlightFacing: UiDirection.down,
      flashlightCharges: 3,
      flashlightMaxCharges: 3,
      sprintState: UiSprintState.ready,
      slowRemainingMs: 0,
      isPaused: false,
    );
  }
}

class RecordingUiCallbacks {
  final List<String> events = <String>[];

  UiCallbacks build() {
    return UiCallbacks(
      onFinishShiftIntro: () => events.add('finishShiftIntro'),
      onContinueSavedSession: () => events.add('continueSavedSession'),
      onOpenLevelSelect: () => events.add('openLevelSelect'),
      onOpenBestResults: () => events.add('openBestResults'),
      onOpenSettings: () => events.add('openSettings'),
      onCloseSettings: () => events.add('closeSettings'),
      onBackToMenu: () => events.add('backToMenu'),
      onSelectLevel: (n) => events.add('selectLevel:$n'),
      onConfirmStartLevel: (n) => events.add('startLevel:$n'),
      onConfirmReplaceSession: (n) => events.add('replaceSession:$n'),
      onCancelOverlay: () => events.add('cancelOverlay'),
      onMove: (d) => events.add('move:${d.name}'),
      onWait: () => events.add('wait'),
      onToggleFlashlight: () => events.add('toggleFlashlight'),
      onAimFlashlight: (d) => events.add('aimFlashlight:${d.name}'),
      onArmSprint: () => events.add('armSprint'),
      onPause: () => events.add('pause'),
      onResume: () => events.add('resume'),
      onRequestRestart: () => events.add('requestRestart'),
      onConfirmRestart: () => events.add('confirmRestart'),
      onRequestExitToMenu: () => events.add('requestExitToMenu'),
      onConfirmSaveAndExit: () => events.add('confirmSaveAndExit'),
      onRetrySave: () => events.add('retrySave'),
      onPlayNextLevel: () => events.add('playNextLevel'),
      onReplayCurrentLevel: () => events.add('replayCurrentLevel'),
      onUpdateSound: (v) => events.add('sound:$v'),
      onUpdateVibration: (v) => events.add('vibration:$v'),
      onUpdateReduceMotion: (v) => events.add('reduceMotion:$v'),
      onUpdateLanguage: (lang) => events.add('language:${lang.name}'),
    );
  }
}
