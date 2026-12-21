import 'dart:collection';

import '../ui/models/ui_models.dart';

class TwoPhaseItemSpawn {
  const TwoPhaseItemSpawn({
    required this.instanceId,
    required this.sku,
    required this.pos,
    required this.isDecoy,
    this.digit,
  });

  final String instanceId;
  final String sku;
  final UiGridPos pos;
  final bool isDecoy;
  final int? digit;

  factory TwoPhaseItemSpawn.fromJson(
    Map<String, dynamic> raw, {
    required bool isDecoy,
  }) {
    final pos = raw['pos'] as List<dynamic>;
    return TwoPhaseItemSpawn(
      instanceId: raw['instance_id'] as String,
      sku: raw['sku'] as String,
      pos: UiGridPos((pos[0] as num).toInt(), (pos[1] as num).toInt()),
      isDecoy: isDecoy,
      digit: (raw['digit'] as num?)?.toInt(),
    );
  }
}

class TwoPhaseLevelConfig {
  const TwoPhaseLevelConfig({
    required this.id,
    required this.levelNumber,
    required this.title,
    required this.destination,
    required this.exitAssetKey,
    required this.deadlineSeconds,
    required this.parSteps,
    required this.normalBaseline,
    required this.hauntedBaseline,
    required this.mapVersion,
    required this.rulesVersion,
    required this.customerId,
    required this.customerAsset,
    required this.ghostId,
    required this.ghostType,
    required this.ghostAsset,
    required this.wishId,
    required this.wishAsset,
    required this.wishPos,
    required this.startPos,
    required this.exitPos,
    required this.ghostSpawnPos,
    required this.grid,
    required this.normalOrder,
    required this.normalDecoys,
    required this.hauntedOrder,
  });

  final String id;
  final int levelNumber;
  final String title;
  final String destination;
  final String exitAssetKey;
  final int deadlineSeconds;
  final int parSteps;
  final int normalBaseline;
  final int hauntedBaseline;
  final String mapVersion;
  final String rulesVersion;
  final String customerId;
  final String customerAsset;
  final String ghostId;
  final UiGhostType ghostType;
  final String ghostAsset;
  final String wishId;
  final String wishAsset;
  final UiGridPos wishPos;
  final UiGridPos startPos;
  final UiGridPos exitPos;
  final UiGridPos ghostSpawnPos;
  final List<String> grid;
  final List<TwoPhaseItemSpawn> normalOrder;
  final List<TwoPhaseItemSpawn> normalDecoys;
  final List<TwoPhaseItemSpawn> hauntedOrder;

  int get bagCapacity => normalOrder.length;

  List<TwoPhaseItemSpawn> get allNormalSpawns => [
        ...normalOrder,
        ...normalDecoys,
      ];

  bool isWalkable(UiGridPos p) =>
      p.row >= 1 &&
      p.row <= grid.length &&
      p.col >= 1 &&
      p.col <= grid[p.row - 1].length &&
      grid[p.row - 1][p.col - 1] != '#';

  static TwoPhaseLevelConfig parse(
    Map<String, dynamic> raw, {
    required String mapVersion,
    required String rulesVersion,
  }) {
    final grid = List<String>.from(raw['grid'] as List<dynamic>);
    UiGridPos? sPos;
    UiGridPos? ePos;
    UiGridPos? gPos;
    UiGridPos? qPos;
    for (var r = 0; r < grid.length; r++) {
      for (var c = 0; c < grid[r].length; c++) {
        final ch = grid[r][c];
        final pos = UiGridPos(r + 1, c + 1);
        if (ch == 'S') sPos = pos;
        if (ch == 'E') ePos = pos;
        if (ch == 'G') gPos = pos;
        if (ch == 'Q') qPos = pos;
      }
    }
    if (sPos == null || ePos == null || gPos == null || qPos == null) {
      throw StateError(
        'Level ${raw['id']} missing required S/E/G/Q markers in grid.',
      );
    }
    final wishPosRaw = raw['wish_pos'] as List<dynamic>;
    final wishPos = UiGridPos(
      (wishPosRaw[0] as num).toInt(),
      (wishPosRaw[1] as num).toInt(),
    );
    final normalOrder = [
      for (final item in raw['normal_order'] as List<dynamic>)
        TwoPhaseItemSpawn.fromJson(item as Map<String, dynamic>, isDecoy: false),
    ];
    final normalDecoys = [
      for (final item in raw['normal_decoys'] as List<dynamic>)
        TwoPhaseItemSpawn.fromJson(item as Map<String, dynamic>, isDecoy: true),
    ];
    final hauntedOrder = [
      for (final item in raw['haunted_order'] as List<dynamic>)
        TwoPhaseItemSpawn.fromJson(item as Map<String, dynamic>, isDecoy: false),
    ];
    return TwoPhaseLevelConfig(
      id: raw['id'] as String,
      levelNumber: (raw['levelNumber'] as num).toInt(),
      title: raw['title'] as String,
      destination: raw['destination'] as String,
      exitAssetKey: raw['exit'] as String,
      deadlineSeconds: (raw['deadline'] as num).toInt(),
      parSteps: (raw['par_steps'] as num).toInt(),
      normalBaseline: (raw['normal_baseline'] as num).toInt(),
      hauntedBaseline: (raw['haunted_baseline'] as num).toInt(),
      mapVersion: mapVersion,
      rulesVersion: rulesVersion,
      customerId: raw['customer_id'] as String,
      customerAsset: raw['customer_asset'] as String,
      ghostId: raw['ghost_id'] as String,
      ghostType: UiGhostType.values.byName(raw['ghost_type'] as String),
      ghostAsset: raw['ghost_asset'] as String,
      wishId: raw['wish_id'] as String,
      wishAsset: raw['wish_asset'] as String,
      wishPos: wishPos,
      startPos: sPos,
      exitPos: ePos,
      ghostSpawnPos: gPos,
      grid: grid,
      normalOrder: normalOrder,
      normalDecoys: normalDecoys,
      hauntedOrder: hauntedOrder,
    );
  }

  /// Validates coordinates, walkability, unique markers, stable IDs, non-overlapping
  /// spawn sets within each phase, and reachability. Throws [StateError] on error.
  void validate() {
    if (grid.length != 9 || grid.any((row) => row.length != 9)) {
      throw StateError('$id: expected 9x9 grid');
    }
    var sCount = 0, eCount = 0, gCount = 0, qCount = 0;
    for (var r = 0; r < grid.length; r++) {
      for (var c = 0; c < grid[r].length; c++) {
        switch (grid[r][c]) {
          case 'S':
            sCount++;
          case 'E':
            eCount++;
          case 'G':
            gCount++;
          case 'Q':
            qCount++;
        }
      }
    }
    if (sCount != 1 || eCount != 1 || gCount != 1 || qCount != 1) {
      throw StateError(
        '$id: expected exactly 1 S/E/G/Q (got S=$sCount E=$eCount G=$gCount Q=$qCount)',
      );
    }
    if (wishPos != _findChar('Q')) {
      throw StateError('$id: wish_pos $wishPos does not match Q cell');
    }
    if (normalOrder.isEmpty || hauntedOrder.isEmpty) {
      throw StateError('$id: normalOrder and hauntedOrder must be non-empty');
    }

    // Check unique instance IDs across the level.
    final allIds = <String>{};
    for (final spawn in [...allNormalSpawns, ...hauntedOrder]) {
      if (spawn.instanceId.isEmpty || !allIds.add(spawn.instanceId)) {
        throw StateError('$id: duplicate or empty instanceId ${spawn.instanceId}');
      }
      if (!isWalkable(spawn.pos)) {
        throw StateError('$id: spawn ${spawn.instanceId} at ${spawn.pos} is not walkable');
      }
      if (spawn.pos == startPos || spawn.pos == exitPos) {
        throw StateError('$id: spawn ${spawn.instanceId} overlaps S or E');
      }
    }

    // Phase 1 positions must be pairwise distinct.
    final p1Positions = <UiGridPos>{};
    for (final spawn in allNormalSpawns) {
      if (!p1Positions.add(spawn.pos)) {
        throw StateError('$id: duplicate Phase 1 spawn cell ${spawn.pos}');
      }
    }

    // Phase 2 positions (haunted items + wish Q) must be pairwise distinct.
    final p2Positions = <UiGridPos>{wishPos};
    for (final spawn in hauntedOrder) {
      if (!p2Positions.add(spawn.pos)) {
        throw StateError('$id: duplicate Phase 2 spawn cell ${spawn.pos}');
      }
    }

    // Numbered cells must match digit metadata.
    for (final spawn in [...normalOrder, ...hauntedOrder]) {
      if (spawn.digit != null) {
        final ch = grid[spawn.pos.row - 1][spawn.pos.col - 1];
        if (ch != '${spawn.digit}') {
          throw StateError(
            '$id: spawn ${spawn.instanceId} expected digit ${spawn.digit} at ${spawn.pos}, found $ch',
          );
        }
      }
    }

    // Validate BFS reachability from S to all Phase 1 targets, E, Q, G, and Phase 2 targets.
    final reachable = _bfsReachable(startPos, blocked: const {});
    for (final target in [
      exitPos,
      wishPos,
      ghostSpawnPos,
      ...allNormalSpawns.map((s) => s.pos),
      ...hauntedOrder.map((s) => s.pos),
    ]) {
      if (!reachable.contains(target)) {
        throw StateError('$id: target $target is not reachable from S');
      }
    }

    // Validate clean Phase 1 reachability avoiding decoys and E until exact.
    final decoyCells = normalDecoys.map((d) => d.pos).toSet();
    final cleanNormalReach = _bfsReachable(startPos, blocked: {...decoyCells, exitPos});
    for (final item in normalOrder) {
      if (!cleanNormalReach.contains(item.pos)) {
        throw StateError(
          '$id: normal item ${item.instanceId} at ${item.pos} unreachable without stepping on decoys/E',
        );
      }
    }
    final cleanNormalToExit = _bfsReachable(startPos, blocked: decoyCells);
    if (!cleanNormalToExit.contains(exitPos)) {
      throw StateError('$id: E unreachable in Phase 1 without stepping on decoys');
    }
  }

  UiGridPos _findChar(String target) {
    for (var r = 0; r < grid.length; r++) {
      for (var c = 0; c < grid[r].length; c++) {
        if (grid[r][c] == target) return UiGridPos(r + 1, c + 1);
      }
    }
    throw StateError('$id: $target not found');
  }

  Set<UiGridPos> _bfsReachable(
    UiGridPos start, {
    required Set<UiGridPos> blocked,
  }) {
    final visited = <UiGridPos>{start};
    final queue = Queue<UiGridPos>()..add(start);
    const dirs = [
      UiGridPos(-1, 0),
      UiGridPos(1, 0),
      UiGridPos(0, -1),
      UiGridPos(0, 1),
    ];
    while (queue.isNotEmpty) {
      final cur = queue.removeFirst();
      for (final d in dirs) {
        final next = UiGridPos(cur.row + d.row, cur.col + d.col);
        if (!isWalkable(next) || blocked.contains(next) || !visited.add(next)) {
          continue;
        }
        queue.add(next);
      }
    }
    return visited;
  }
}

class TwoPhaseLevelPack {
  const TwoPhaseLevelPack({
    required this.mapVersion,
    required this.rulesVersion,
    required this.levels,
  });

  final String mapVersion;
  final String rulesVersion;
  final List<TwoPhaseLevelConfig> levels;

  static TwoPhaseLevelPack parseAndValidate(Map<String, dynamic> raw) {
    final mapVersion = raw['map_version'] as String;
    final rulesVersion = raw['rules_version'] as String;
    final levels = [
      for (final item in raw['levels'] as List<dynamic>)
        TwoPhaseLevelConfig.parse(
          item as Map<String, dynamic>,
          mapVersion: mapVersion,
          rulesVersion: rulesVersion,
        ),
    ];
    for (final level in levels) {
      level.validate();
    }
    return TwoPhaseLevelPack(
      mapVersion: mapVersion,
      rulesVersion: rulesVersion,
      levels: levels,
    );
  }
}
