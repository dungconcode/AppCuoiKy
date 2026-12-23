import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import '../ui/models/ui_models.dart';
import 'contract.dart';
import 'engine.dart';
import 'two_phase_config.dart';
import 'two_phase_engine.dart';

class StoreGamePort implements GamePort {
  static const defaults = UiSettingsData(
    soundEnabled: true,
    vibrationEnabled: true,
    reduceMotion: false,
  );

  @override
  final ValueNotifier<AppView> view = ValueNotifier<AppView>(
    const AppView(route: UiScreenRoute.splash, levels: [], settings: defaults),
  );
  final events = StreamController<GameFeedback>.broadcast();
  @override
  Stream<GameFeedback> get feedback => events.stream;

  late Database db;
  List<Map<String, dynamic>> maps = [];
  TwoPhaseLevelPack? twoPhasePack;
  Map<String, dynamic> records = {};
  UiSettingsData prefs = defaults;

  // At most one active session: two-phase (rules 3.0) or legacy (rules <= 2.0).
  TwoPhaseSession? twoPhaseGame;
  GameSession? game;

  int selected = 1;
  UiScreenRoute route = UiScreenRoute.mainMenu,
      settingsOrigin = UiScreenRoute.mainMenu;
  UiOverlayKind overlay = UiOverlayKind.none;
  UiResultSummary? result;
  UiBoardSnapshot? victorySnapshot;
  UiBoardSnapshot? defeatSnapshot;
  UiPromotionData? promotion;
  String? error;
  Future<void> tail = Future.value();
  Timer? timer;
  bool ready = false, tickPending = false, _boundaryQueued = false;
  GameCommand? failedCommand;
  UiOverlayKind failedOverlay = UiOverlayKind.none;
  bool failedWhileRunning = false;

  static const rulesVersion = '3.0';
  static const legacyRulesVersion = '2.0';

  String key(int n, [String version = rulesVersion]) {
    if (version == rulesVersion && twoPhasePack != null) {
      return '$n/${twoPhasePack!.mapVersion}/$version';
    }
    return '$n/${maps[n - 1]['map_version']}/$version';
  }

  Map<String, dynamic>? record(int n) =>
      records[key(n, rulesVersion)] as Map<String, dynamic>?;

  Map<String, dynamic>? legacyRecord(int n) {
    for (final v in const ['2.0', '1.9', '1.8', '1.7', '1.6', '1.5']) {
      final r = records[key(n, v)] as Map<String, dynamic>?;
      if (r != null) return r;
    }
    return null;
  }

  String? _legacyRecordVersion(int n) {
    for (final v in const ['2.0', '1.9', '1.8', '1.7', '1.6', '1.5']) {
      if (records[key(n, v)] != null) return v;
    }
    return null;
  }

  Map<String, dynamic>? progression(int n) => record(n) ?? legacyRecord(n);

  int get _levelCount => twoPhasePack?.levels.length ?? maps.length;

  bool allowed(int n) =>
      n >= 1 && n <= _levelCount && (n == 1 || progression(n - 1) != null);

  bool get _hasActiveGame => twoPhaseGame != null || game != null;
  UiBoardSnapshot? get _activeSnapshot =>
      twoPhaseGame?.snapshot ?? game?.snapshot;

  void _pauseActive() {
    twoPhaseGame?.pause();
    game?.pause();
  }

  void _resumeActive() {
    twoPhaseGame?.resume();
    game?.resume();
  }

  Future<void> load() async {
    try {
      maps = (jsonDecode(
        await rootBundle.loadString('assets/data/preview_levels.json'),
      ) as List)
          .cast<Map<String, dynamic>>();
      final tpRaw = jsonDecode(
        await rootBundle.loadString('assets/data/two_phase_levels.json'),
      ) as Map<String, dynamic>;
      twoPhasePack = TwoPhaseLevelPack.parseAndValidate(tpRaw);

      db = await openDatabase(
        '${await getDatabasesPath()}/midnight_checkout.sqlite',
        version: 1,
        onCreate: (db, _) => db.execute(
          'CREATE TABLE store (id INTEGER PRIMARY KEY, payload TEXT NOT NULL)',
        ),
      );
      final rows = await db.query('store', where: 'id = 1');
      if (rows.isNotEmpty) {
        _restore(jsonDecode(rows.first['payload'] as String));
      }

      // If cold restore resolved a pending exact delivery on a liberated ghost,
      // finalize the victory transaction once without replaying cinematics.
      if (twoPhaseGame != null && twoPhaseGame!.won == true) {
        _finishTwoPhase(true);
        await db.insert(
          'store',
          {'id': 1, 'payload': jsonEncode(_pack())},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } else if (_hasActiveGame) {
        _pauseActive();
        route = UiScreenRoute.mainMenu;
        overlay = UiOverlayKind.none;
      } else {
        overlay = UiOverlayKind.none;
      }

      error = null;
      ready = true;
      timer?.cancel();
      timer = Timer.periodic(const Duration(milliseconds: 40), (_) {
        if (!_hasActiveGame ||
            route != UiScreenRoute.gameplay ||
            overlay != UiOverlayKind.none ||
            tickPending) return;

        if (twoPhaseGame != null) {
          final tp = twoPhaseGame!;
          if (tp.phase != UiShiftPhase.normal &&
              tp.phase != UiShiftPhase.haunted) {
            return;
          }
          final current = tp.snapshot, previous = view.value.activeSnapshot;
          if (previous != null &&
              !tp.patrolDue &&
              !tp.contactDue &&
              !tp.awarenessDue &&
              current.elapsedMs ~/ 1000 == previous.elapsedMs ~/ 1000 &&
              current.isSlowed == previous.isSlowed &&
              current.notice == previous.notice &&
              current.puddles.length == previous.puddles.length) {
            return;
          }
          tickPending = true;
          tail = tail.then((_) => _apply(null)).whenComplete(() {
            tickPending = false;
          });
          return;
        }

        final current = game!.snapshot, previous = view.value.activeSnapshot;
        if (previous != null &&
            !game!.patrolDue &&
            !game!.contactDue &&
            !game!.awarenessDue &&
            current.elapsedMs ~/ 1000 == previous.elapsedMs ~/ 1000 &&
            current.isSlowed == previous.isSlowed &&
            current.puddles.length == previous.puddles.length) return;
        tickPending = true;
        tail = tail.then((_) => _apply(null)).whenComplete(() {
          tickPending = false;
        });
      });
    } catch (e) {
      error = 'Failed to load store data: $e';
      overlay = UiOverlayKind.saveError;
    }
    _publish();
  }

  Map<String, dynamic> _pack() => {
        'records': records,
        'sound': prefs.soundEnabled,
        'vibration': prefs.vibrationEnabled,
        'motion': prefs.reduceMotion,
        'language': prefs.language.name,
        'game': twoPhaseGame?.toJson() ?? game?.toJson(),
        'receipt': _receipt(),
        'receiptRoute': route.name,
      };

  Map<String, dynamic>? _receipt() {
    final r = result;
    if (r == null) return null;
    return {
      'run': r.runId,
      'n': r.levelNumber,
      'won': r.won,
      'steps': r.steps,
      'ms': r.elapsedMs,
      'items': r.collectedItems,
      'totalItems': r.totalItems,
      'new': r.isNewRecord,
      'unlock': r.unlockedNextLevel,
      'oldSteps': r.previousRecord?.bestSteps,
      'oldMs': r.previousRecord?.bestElapsedMs,
      'oldRules': r.previousRecord?.rulesVersion,
      'oldStars': r.previousRecord?.bestStars,
      'twoPhase': r.isTwoPhase,
      'lossKind': r.lossKind.name,
      'stars': r.stars,
      'bestStars': r.bestStars,
      'normalSteps': r.normalSteps,
      'hauntedSteps': r.hauntedSteps,
      'normalMs': r.normalElapsedMs,
      'hauntedMs': r.hauntedElapsedMs,
      'parSteps': r.parSteps,
      'liberated': r.ghostLiberated,
      'ghostId': r.ghostId,
      'wishId': r.wishId,
      'missingSkus': r.missingSkus,
      'wrongSkus': r.wrongSkus,
      'rulesVersion': r.rulesVersion,
    };
  }

  void _restoreReceipt(Map<String, dynamic>? r, String? receiptRoute) {
    result = null;
    victorySnapshot = null;
    defeatSnapshot = null;
    promotion = null;
    route = UiScreenRoute.mainMenu;
    if (r == null) return;
    final n = r['n'] as int;
    final isTp = r['twoPhase'] == true && twoPhasePack != null;
    final m = maps[n - 1];
    final tpLevel = isTp ? twoPhasePack!.levels[n - 1] : null;
    result = UiResultSummary(
      runId: r['run'] as String,
      levelNumber: n,
      levelTitle: tpLevel?.title ?? (m['title'] as String),
      destination: tpLevel?.destination ?? (m['destination'] as String),
      won: r['won'] as bool,
      steps: (r['steps'] as num).toInt(),
      elapsedMs: (r['ms'] as num).toInt(),
      collectedItems: (r['items'] as num).toInt(),
      totalItems: (r['totalItems'] as num?)?.toInt() ??
          tpLevel?.hauntedOrder.length ??
          (m['items'] as List).length,
      onTime: (r['ms'] as num).toInt() <=
          ((tpLevel?.deadlineSeconds ?? (m['deadline_seconds'] as int)) * 1000),
      isNewRecord: r['new'] as bool,
      unlockedNextLevel: r['unlock'] as bool,
      previousRecord: r['oldMs'] == null
          ? null
          : UiLevelRecord(
              bestSteps: (r['oldSteps'] as num).toInt(),
              bestElapsedMs: (r['oldMs'] as num).toInt(),
              mapVersion: tpLevel?.mapVersion ?? (m['map_version'] as String),
              rulesVersion: (r['oldRules'] as String?) ?? '1.5',
              bestStars: (r['oldStars'] as num?)?.toInt(),
            ),
      hasNextLevel: n < _levelCount,
      isTwoPhase: isTp,
      lossKind: r['lossKind'] != null
          ? UiLossKind.values.byName(r['lossKind'] as String)
          : UiLossKind.legacyGhostCaught,
      stars: (r['stars'] as num?)?.toInt(),
      bestStars: (r['bestStars'] as num?)?.toInt(),
      normalSteps: (r['normalSteps'] as num?)?.toInt() ?? 0,
      hauntedSteps: (r['hauntedSteps'] as num?)?.toInt() ?? 0,
      normalElapsedMs: (r['normalMs'] as num?)?.toInt() ?? 0,
      hauntedElapsedMs: (r['hauntedMs'] as num?)?.toInt() ?? 0,
      parSteps: (r['parSteps'] as num?)?.toInt() ?? tpLevel?.parSteps ?? 0,
      ghostLiberated: r['liberated'] == true,
      ghostId: r['ghostId'] as String?,
      wishId: r['wishId'] as String?,
      missingSkus:
          (r['missingSkus'] as List<dynamic>? ?? const []).cast<String>(),
      wrongSkus: (r['wrongSkus'] as List<dynamic>? ?? const []).cast<String>(),
      rulesVersion: (r['rulesVersion'] as String?) ?? '',
    );
    if (receiptRoute == UiScreenRoute.levelComplete.name && result!.won) {
      route = UiScreenRoute.levelComplete;
    }
    if (receiptRoute == UiScreenRoute.caught.name && !result!.won) {
      route = UiScreenRoute.caught;
    }
    if (receiptRoute == UiScreenRoute.promotion.name &&
        n == _levelCount &&
        result!.won) {
      promotion = _promotion(result!);
      route = UiScreenRoute.promotion;
    }
  }

  UiPromotionData _promotion(UiResultSummary receipt) => UiPromotionData(
        completedShifts: _levelCount,
        totalShifts: _levelCount,
        totalFirstClearMs: [
          for (int i = 1; i <= _levelCount; i++)
            (progression(i)?['first'] as num?)?.toInt() ?? 0,
        ].reduce((a, b) => a + b),
        titleRole: 'Quản lý đêm',
        finalOrderCollected: receipt.collectedItems,
        finalOrderTotal: receipt.totalItems,
      );

  void _restore(Map<String, dynamic> data) {
    records = Map<String, dynamic>.from(
      data['records'] as Map<String, dynamic>? ?? {},
    );
    prefs = UiSettingsData(
      soundEnabled: data['sound'] as bool? ?? true,
      vibrationEnabled: data['vibration'] as bool? ?? true,
      reduceMotion: data['motion'] as bool? ?? false,
      language: data['language'] == 'vi' ? UiLanguage.vi : UiLanguage.en,
    );
    _restoreReceipt(
      data['receipt'] as Map<String, dynamic>?,
      data['receiptRoute'] as String?,
    );
    final save = data['game'] as Map<String, dynamic>?;
    twoPhaseGame = null;
    game = null;
    if (save != null) {
      final lvl = (save['levelNumber'] as num).toInt();
      if (save['twoPhase'] == true && twoPhasePack != null) {
        twoPhaseGame = TwoPhaseSession.restore(
          twoPhasePack!.levels[lvl - 1],
          save,
        );
      } else {
        game = GameSession.restore(maps[lvl - 1], save);
      }
    }
  }

  UiLevelRecord? _best(int n) {
    final r = record(n);
    if (r != null && twoPhasePack != null) {
      return UiLevelRecord(
        bestSteps: (r['steps'] as num).toInt(),
        bestElapsedMs: (r['ms'] as num).toInt(),
        mapVersion: twoPhasePack!.mapVersion,
        rulesVersion: rulesVersion,
        bestStars: (r['stars'] as num?)?.toInt(),
      );
    }
    final legacy = legacyRecord(n);
    if (legacy != null) {
      return UiLevelRecord(
        bestSteps: (legacy['steps'] as num).toInt(),
        bestElapsedMs: (legacy['ms'] as num).toInt(),
        mapVersion: maps[n - 1]['map_version'] as String,
        rulesVersion: _legacyRecordVersion(n) ?? legacyRulesVersion,
        bestStars: null, // Never fabricate stars for legacy records.
      );
    }
    return null;
  }

  UiLevelSummary _summary(int n) {
    if (twoPhasePack != null) {
      final tp = twoPhasePack!.levels[n - 1];
      final rec = _best(n);
      return UiLevelSummary(
        levelNumber: n,
        title: tp.title,
        destination: tp.destination,
        exitAssetKey: tp.exitAssetKey,
        gridSize: tp.grid.length,
        gridRows: tp.grid,
        itemAssetKeys: [for (final i in tp.normalOrder) i.sku],
        itemNames: [for (final i in tp.normalOrder) i.sku],
        ghostCount: 1,
        optimalSteps: tp.parSteps,
        deadlineSeconds: tp.deadlineSeconds,
        unlocked: allowed(n),
        completed: progression(n) != null,
        record: rec,
        bestStars: rec?.bestStars,
        isTwoPhase: true,
        normalItemSkus: [for (final i in tp.normalOrder) i.sku],
        hauntedItemSkus: [for (final i in tp.hauntedOrder) i.sku],
        customerId: tp.customerId,
        ghostId: tp.ghostId,
        wishId: tp.wishId,
        parSteps: tp.parSteps,
      );
    }
    final m = maps[n - 1], rows = (m['rows'] as List).cast<String>();
    return UiLevelSummary(
      levelNumber: n,
      title: m['title'] as String,
      destination: m['destination'] as String,
      exitAssetKey: m['exit_asset'] as String,
      gridSize: rows.length,
      gridRows: rows,
      itemAssetKeys: (m['items'] as List).cast<String>(),
      itemNames: (m['item_names'] as List).cast<String>(),
      ghostCount: (m['patrols'] as List).length,
      optimalSteps: m['win_steps'] as int,
      deadlineSeconds: m['deadline_seconds'] as int,
      unlocked: allowed(n),
      completed: progression(n) != null,
      record: _best(n),
      bestStars: record(n)?['stars'] as int?,
    );
  }

  void _publish() {
    final s = _activeSnapshot;
    view.value = AppView(
      route: route,
      overlay: overlay,
      levels: [for (int n = 1; n <= _levelCount; n++) _summary(n)],
      settings: prefs,
      selectedLevelNumber: selected,
      activeSnapshot: s,
      victorySnapshot: victorySnapshot,
      defeatSnapshot: defeatSnapshot,
      lastResult: result,
      promotion: promotion,
      errorMessage: error,
      pendingReplaceLevelNumber: selected,
      savedSessionBrief: s == null
          ? null
          : UiSavedSessionBrief(
              runId: s.runId,
              levelNumber: s.levelNumber,
              levelTitle: s.levelTitle,
              steps: s.steps,
              elapsedMs: s.elapsedMs,
              collectedItems: s.collectedCount,
              totalItems: s.totalItems,
              playerPos: s.playerPos,
            ),
    );
  }

  @override
  void updatePlayerPosition(String runId, Offset position) {
    if (route != UiScreenRoute.gameplay || overlay != UiOverlayKind.none) {
      return;
    }
    if (twoPhaseGame?.runId == runId) {
      twoPhaseGame!.updatePlayerPosition(position);
      if (!_boundaryQueued &&
          (twoPhaseGame!.won != null ||
              twoPhaseGame!.phase == UiShiftPhase.liberationPresentation)) {
        // This runs once per frame, so queue the phase change only once.
        _boundaryQueued = true;
        tail = tail
            .then((_) => _apply(null))
            .whenComplete(() => _boundaryQueued = false);
      }
      return;
    }
    if (game?.runId == runId) {
      game!.updatePlayerPosition(position);
    }
  }

  @override
  Future<void> dispatch(GameCommand command) =>
      tail = tail.then((_) => _apply(command));

  Future<void> _apply(GameCommand? cmd) async {
    if (!ready) {
      if (cmd is RetrySaveCommand) await load();
      return;
    }
    if (cmd is RetrySaveCommand) {
      cmd = failedCommand;
      error = null;
      overlay = failedOverlay;
      if (failedWhileRunning) _resumeActive();
    }
    if (cmd == null &&
        (overlay != UiOverlayKind.none || route != UiScreenRoute.gameplay)) {
      return;
    }
    final backup = jsonEncode(_pack()),
        oldRoute = route,
        oldResult = result,
        oldVictorySnapshot = victorySnapshot,
        oldDefeatSnapshot = defeatSnapshot,
        oldPromotion = promotion,
        oldOverlay = overlay,
        oldSelected = selected,
        wasRunning = _activeSnapshot?.isPaused == false;
    GameFeedback? event;
    try {
      if (twoPhaseGame != null &&
          route == UiScreenRoute.gameplay &&
          overlay == UiOverlayKind.none) {
        final tp = twoPhaseGame!;
        final beforePhase = tp.phase;
        tp.advancePatrol();
        if (tp.phase == UiShiftPhase.liberationPresentation &&
            beforePhase != UiShiftPhase.liberationPresentation) {
          event = const GameFeedback(kind: UiFeedbackKind.ghostLiberated);
        }
        if (tp.won != null) _finishTwoPhase(tp.won!);
      } else if (game != null &&
          route == UiScreenRoute.gameplay &&
          overlay == UiOverlayKind.none) {
        game!.advancePatrol();
        if (game!.won == false) _finishLegacy(false);
      }

      if (cmd != null) {
        event = _handle(cmd) ?? event;
      }

      // Show the result first. Waiting for storage here made every step hitch.
      final payload = jsonEncode(_pack());
      _publish();
      if (event != null) {
        events.add(event);
        if (prefs.vibrationEnabled) unawaited(HapticFeedback.selectionClick());
      }
      await db.insert(
        'store',
        {'id': 1, 'payload': payload},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      _restore(jsonDecode(backup));
      route = oldRoute;
      result = oldResult;
      victorySnapshot = oldVictorySnapshot;
      defeatSnapshot = oldDefeatSnapshot;
      promotion = oldPromotion;
      failedCommand = cmd;
      failedOverlay = oldOverlay;
      failedWhileRunning = wasRunning;
      selected = oldSelected;
      overlay = UiOverlayKind.saveError;
      error = 'Failed to save progress: $e';
      _publish();
    }
  }

  void _start(int n) {
    if (!allowed(n)) return;
    selected = n;
    game = null;
    if (twoPhasePack != null) {
      twoPhaseGame = TwoPhaseSession.start(twoPhasePack!.levels[n - 1]);
    } else {
      twoPhaseGame = null;
      game = GameSession.start(maps[n - 1], n);
    }
    route = UiScreenRoute.gameplay;
    overlay = UiOverlayKind.none;
    result = null;
    victorySnapshot = null;
    defeatSnapshot = null;
    promotion = null;
  }

  void _finishTwoPhase(bool won) {
    final tp = twoPhaseGame!;
    tp.pause();
    final s = tp.snapshot;
    final n = s.levelNumber;
    final oldV3 = record(n);
    final oldBest = _best(n);
    final earnedStars = tp.stars;
    victorySnapshot = won ? s : null;
    defeatSnapshot = won ? null : s;

    bool better = false;
    if (won) {
      if (oldV3 == null) {
        better = true;
      } else {
        final oldStars = (oldV3['stars'] as num?)?.toInt() ?? 0;
        final oldSteps = (oldV3['steps'] as num).toInt();
        final oldMs = (oldV3['ms'] as num).toInt();
        if (earnedStars > oldStars ||
            (earnedStars == oldStars && tp.totalSteps < oldSteps) ||
            (earnedStars == oldStars &&
                tp.totalSteps == oldSteps &&
                tp.totalElapsedMs < oldMs)) {
          better = true;
        }
      }
    }

    final firstClear = progression(n);
    if (better) {
      records[key(n, rulesVersion)] = {
        'stars': earnedStars,
        'steps': tp.totalSteps,
        'ms': tp.totalElapsedMs,
        'first': firstClear?['first'] ?? tp.totalElapsedMs,
      };
    }

    final bestStarsAfter =
        (record(n)?['stars'] as num?)?.toInt() ?? (won ? earnedStars : null);

    result = UiResultSummary(
      runId: s.runId,
      levelNumber: n,
      levelTitle: s.levelTitle,
      destination: s.destination,
      won: won,
      steps: tp.totalSteps,
      elapsedMs: tp.totalElapsedMs,
      collectedItems: tp.hauntedCollected.length,
      totalItems: tp.config.hauntedOrder.length,
      onTime: tp.totalElapsedMs <= tp.config.deadlineSeconds * 1000,
      isNewRecord: better,
      unlockedNextLevel: won && firstClear == null && n < _levelCount,
      previousRecord: oldBest,
      hasNextLevel: n < _levelCount,
      isTwoPhase: true,
      lossKind: won ? UiLossKind.ghostCaught : tp.lossKind,
      stars: earnedStars,
      bestStars: bestStarsAfter,
      normalSteps: tp.normalSteps,
      hauntedSteps: tp.hauntedSteps,
      normalElapsedMs: tp.normalElapsedMs,
      hauntedElapsedMs: tp.hauntedElapsedMs,
      parSteps: tp.config.parSteps,
      ghostLiberated: tp.ghostLiberated,
      ghostId: tp.config.ghostId,
      wishId: tp.config.wishId,
      missingSkus: tp.lastMissingSkus,
      wrongSkus: tp.lastWrongSkus,
      rulesVersion: rulesVersion,
    );

    route = won ? UiScreenRoute.levelComplete : UiScreenRoute.caught;
    if (won &&
        n == _levelCount &&
        tp.hauntedCollected.length == tp.config.hauntedOrder.length) {
      promotion = _promotion(result!);
      route = UiScreenRoute.promotion;
    }
    twoPhaseGame = null;
    selected = n;
  }

  void _finishLegacy(bool won) {
    game!.pause();
    final s = game!.snapshot, n = s.levelNumber;
    final oldRaw = records[key(n, legacyRulesVersion)] as Map<String, dynamic>?;
    final old = oldRaw == null
        ? null
        : UiLevelRecord(
            bestSteps: (oldRaw['steps'] as num).toInt(),
            bestElapsedMs: (oldRaw['ms'] as num).toInt(),
            mapVersion: maps[n - 1]['map_version'] as String,
            rulesVersion: legacyRulesVersion,
            bestStars: null,
          );
    victorySnapshot = won ? s : null;
    defeatSnapshot = won ? null : s;
    final better = won &&
        (old == null ||
            s.steps < old.bestSteps ||
            (s.steps == old.bestSteps && s.elapsedMs < old.bestElapsedMs));
    final firstClear = progression(n);
    if (better) {
      records[key(n, legacyRulesVersion)] = {
        'steps': s.steps,
        'ms': s.elapsedMs,
        'first': firstClear?['first'] ?? s.elapsedMs,
      };
    }
    result = UiResultSummary(
      runId: s.runId,
      levelNumber: n,
      levelTitle: s.levelTitle,
      destination: s.destination,
      won: won,
      steps: s.steps,
      elapsedMs: s.elapsedMs,
      collectedItems: s.collectedCount,
      totalItems: s.totalItems,
      onTime: s.elapsedMs <= s.deadlineSeconds * 1000,
      isNewRecord: better,
      unlockedNextLevel: won && firstClear == null && n < _levelCount,
      previousRecord: old,
      hasNextLevel: n < _levelCount,
      isTwoPhase: false,
      stars: null, // Never fabricate stars on legacy results.
      rulesVersion: legacyRulesVersion,
    );
    route = won ? UiScreenRoute.levelComplete : UiScreenRoute.caught;
    if (won && n == _levelCount) {
      promotion = _promotion(result!);
      route = UiScreenRoute.promotion;
    }
    game = null;
    selected = n;
  }

  GameFeedback? _handle(GameCommand c) {
    switch (c) {
      case OpenLevelSelectCommand():
        route = UiScreenRoute.levelSelect;
      case OpenBestResultsCommand():
        route = UiScreenRoute.bestResults;
      case SelectLevelCommand(:final level):
        if (allowed(level)) {
          selected = level;
          overlay = UiOverlayKind.none;
          route =
              level == 1 ? UiScreenRoute.shiftIntro : UiScreenRoute.orderBrief;
        }
      case FinishShiftIntroCommand():
        if (route == UiScreenRoute.shiftIntro &&
            overlay == UiOverlayKind.none &&
            selected == 1 &&
            allowed(1)) {
          if (!_hasActiveGame) {
            _start(1);
          } else {
            overlay = UiOverlayKind.confirmReplaceSession;
          }
        }
      case StartLevelCommand(:final level):
        if (!allowed(level) || route == UiScreenRoute.shiftIntro) return null;
        if (!_hasActiveGame) {
          _start(level);
        } else {
          selected = level;
          overlay = UiOverlayKind.confirmReplaceSession;
        }
      case ConfirmReplaceSessionCommand(:final level):
        if (overlay == UiOverlayKind.confirmReplaceSession &&
            selected == level &&
            allowed(level)) {
          _start(level);
        }
      case AppBackgroundedCommand() || PauseCommand():
        _pauseActive();
        if (route == UiScreenRoute.gameplay && overlay == UiOverlayKind.none) {
          overlay = UiOverlayKind.pause;
        }
      case AppForegroundedCommand():
        break;
      case ResumeCommand():
        if (_hasActiveGame &&
            (overlay == UiOverlayKind.pause ||
                overlay == UiOverlayKind.continueSavedSession)) {
          route = UiScreenRoute.gameplay;
          overlay = UiOverlayKind.none;
          selected = _activeSnapshot!.levelNumber;
          _resumeActive();
        }
      case ContinueSavedSessionCommand():
        if (_hasActiveGame) overlay = UiOverlayKind.continueSavedSession;
      case OpenSettingsCommand():
        settingsOrigin = route;
        _pauseActive();
        route = UiScreenRoute.settings;
        overlay = UiOverlayKind.none;
      case CloseSettingsCommand():
        route = settingsOrigin;
        overlay = route == UiScreenRoute.gameplay
            ? UiOverlayKind.pause
            : UiOverlayKind.none;
      case UpdateSettingsCommand():
        prefs = UiSettingsData(
          soundEnabled: c.soundEnabled ?? prefs.soundEnabled,
          vibrationEnabled: c.vibrationEnabled ?? prefs.vibrationEnabled,
          reduceMotion: c.reduceMotion ?? prefs.reduceMotion,
          language: c.language ?? prefs.language,
        );
      case RequestRestartCommand():
        _pauseActive();
        overlay = UiOverlayKind.confirmRestart;
      case ConfirmRestartCommand():
        if (_hasActiveGame && overlay == UiOverlayKind.confirmRestart) {
          _start(_activeSnapshot!.levelNumber);
        }
      case RequestExitToMenuCommand():
        _pauseActive();
        overlay = UiOverlayKind.confirmExit;
      case BackToMenuCommand() || SaveAndExitToMenuCommand():
        _pauseActive();
        route = UiScreenRoute.mainMenu;
        overlay = UiOverlayKind.none;
      case CancelOverlayCommand():
        if (route == UiScreenRoute.shiftIntro &&
            overlay == UiOverlayKind.confirmReplaceSession) {
          route = UiScreenRoute.levelSelect;
        }
        overlay = route == UiScreenRoute.gameplay
            ? UiOverlayKind.pause
            : UiOverlayKind.none;
      case PlayNextLevelCommand():
        if (result != null && allowed(result!.levelNumber + 1)) {
          selected = result!.levelNumber + 1;
          route = UiScreenRoute.orderBrief;
        }
      case ReplayCurrentLevelCommand():
        if (result != null) _start(result!.levelNumber);
      case RetrySaveCommand():
        break;
      case CompleteGlitchTransitionCommand() ||
            CompleteLiberationCommand() ||
            SkipLiberationCommand():
        // A presentation can finish on the same frame the app is paused.
        // Commit the boundary but leave the next phase paused in that case.
        final tp = twoPhaseGame;
        if (tp != null &&
            route == UiScreenRoute.gameplay &&
            (overlay == UiOverlayKind.none || overlay == UiOverlayKind.pause)) {
          return _handleTwoPhaseGameplay(tp, c);
        }
      default:
        if (route != UiScreenRoute.gameplay || overlay != UiOverlayKind.none) {
          return null;
        }
        if (twoPhaseGame != null) {
          return _handleTwoPhaseGameplay(twoPhaseGame!, c);
        }
        if (game != null) {
          return _handleLegacyGameplay(game!, c);
        }
    }
    return null;
  }

  GameFeedback? _handleTwoPhaseGameplay(TwoPhaseSession tp, GameCommand c) {
    final before = tp.snapshot;
    GameFeedback? event;
    switch (c) {
      case MoveCommand(:final direction):
        if (!tp.move(direction) && !before.isSlowed && !before.inputLocked) {
          event = GameFeedback(
            kind: UiFeedbackKind.wallBump,
            direction: direction,
          );
        }
      case SelectBagSlotCommand(:final slotIndex):
        tp.selectBagSlot(slotIndex);
      case ReturnWrongItemCommand():
        if (tp.returnWrongItem()) {
          event = const GameFeedback(kind: UiFeedbackKind.itemReturned);
        }
      case CompleteGlitchTransitionCommand():
        tp.completeGlitchTransition(keepPaused: overlay == UiOverlayKind.pause);
      case CompleteLiberationCommand() || SkipLiberationCommand():
        tp.completeLiberation(keepPaused: overlay == UiOverlayKind.pause);
      case WaitCommand():
        tp.waitTurn();
      case ArmSprintCommand():
        tp.sprint();
      case AimFlashlightCommand(:final direction):
        tp.aim(direction);
      case ToggleFlashlightCommand():
        tp.toggleLight();
      default:
        break;
    }

    final after = tp.snapshot;
    if (before.phase == UiShiftPhase.normal &&
        after.phase == UiShiftPhase.glitchPending) {
      event = const GameFeedback(kind: UiFeedbackKind.glitchStarted);
    } else if (after.phase == UiShiftPhase.lostCustomerDemon) {
      event = const GameFeedback(kind: UiFeedbackKind.demonRejected);
    } else if (before.phase != UiShiftPhase.liberationPresentation &&
        after.phase == UiShiftPhase.liberationPresentation) {
      event = const GameFeedback(kind: UiFeedbackKind.ghostLiberated);
    } else if (after.notice?.kind == UiNoticeKind.wrongPickup &&
        after.bagSlots.length > before.bagSlots.length) {
      event = const GameFeedback(kind: UiFeedbackKind.wrongItemPicked);
    } else if (after.notice?.kind == UiNoticeKind.bagFull &&
        after.notice != before.notice) {
      event = const GameFeedback(kind: UiFeedbackKind.bagFull);
    } else if (after.wishPocket?.carried == true &&
        before.wishPocket?.carried != true) {
      event = const GameFeedback(kind: UiFeedbackKind.wishCollected);
    } else if (after.collectedCount > before.collectedCount) {
      event = const GameFeedback(kind: UiFeedbackKind.itemCollected);
    } else if ((after.notice?.kind == UiNoticeKind.normalCheckoutIncomplete ||
            after.notice?.kind == UiNoticeKind.hauntedCheckoutMissing) &&
        before.notice != after.notice) {
      event = const GameFeedback(kind: UiFeedbackKind.earlyExitMissing);
    }

    if (tp.won != null) {
      _finishTwoPhase(tp.won!);
      overlay = UiOverlayKind.none;
    }
    return event;
  }

  GameFeedback? _handleLegacyGameplay(GameSession g, GameCommand c) {
    final before = g.snapshot;
    GameFeedback? event;
    if (c is MoveCommand) {
      if (!g.move(c.direction) && !before.isSlowed) {
        event = GameFeedback(
          kind: UiFeedbackKind.wallBump,
          direction: c.direction,
        );
      }
    } else if (c is WaitCommand) {
      g.waitTurn();
    } else if (c is ArmSprintCommand) {
      g.sprint();
    } else if (c is AimFlashlightCommand) {
      g.aim(c.direction);
    } else if (c is ToggleFlashlightCommand) {
      g.toggleLight();
    }
    final after = g.snapshot;
    if (after.collectedCount > before.collectedCount) {
      event = const GameFeedback(kind: UiFeedbackKind.itemCollected);
    }
    if (after.earlyExitMissingNames.isNotEmpty &&
        before.playerPos != after.playerPos) {
      event = const GameFeedback(kind: UiFeedbackKind.earlyExitMissing);
    }
    if (g.won != null) _finishLegacy(g.won!);
    return event;
  }
}
