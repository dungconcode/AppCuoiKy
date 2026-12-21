import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../theme/ui_assets.dart';

/// Parsed entry from `assets/sprites/store_atlas.json`.
class AtlasSpriteEntry {
  const AtlasSpriteEntry({
    required this.rect,
    required this.pivotX,
    required this.pivotY,
  });

  final ui.Rect rect;
  final double pivotX;
  final double pivotY;
}

/// Decoded runtime images for [MazeBoardPainter].
/// Gracefully stays partially or fully null if assets are unavailable (e.g. unit tests).
class BoardAtlasBundle {
  const BoardAtlasBundle({
    this.atlasImage,
    this.sprites = const <String, AtlasSpriteEntry>{},
    this.wallMasks = const <int, ui.Image>{},
    this.floorBasic,
    this.floorVariant,
    this.puddleImage,
    this.shimmerImage,
    this.openPortals = const <String, ui.Image>{},
    this.customers = const <String, ui.Image>{},
    this.twoPhaseGhosts = const <String, ui.Image>{},
    this.wishes = const <String, ui.Image>{},
    this.demonTransform,
    this.linhHandover,
    this.linhDemonRecoil,
    this.lightingNormal,
    this.lightingHaunted,
    this.cctvGlitchAtlas,
    this.demonLungeMatte,
    this.liberationParticlesAtlas,
    this.wishPickupRing,
    this.ghostAlertBurst,
  });

  final ui.Image? atlasImage;
  final Map<String, AtlasSpriteEntry> sprites;
  final Map<int, ui.Image> wallMasks;
  final ui.Image? floorBasic;
  final ui.Image? floorVariant;
  final ui.Image? puddleImage;
  final ui.Image? shimmerImage;
  final Map<String, ui.Image> openPortals;

  // Two-phase runtime sprite sheets & VFX (all optional with vector fallbacks)
  final Map<String, ui.Image> customers;
  final Map<String, ui.Image> twoPhaseGhosts;
  final Map<String, ui.Image> wishes;
  final ui.Image? demonTransform;
  final ui.Image? linhHandover;
  final ui.Image? linhDemonRecoil;
  final ui.Image? lightingNormal;
  final ui.Image? lightingHaunted;
  final ui.Image? cctvGlitchAtlas;
  final ui.Image? demonLungeMatte;
  final ui.Image? liberationParticlesAtlas;
  final ui.Image? wishPickupRing;
  final ui.Image? ghostAlertBurst;

  bool get hasAtlas => atlasImage != null && sprites.isNotEmpty;

  void dispose() {
    for (final image in [
      atlasImage,
      floorBasic,
      floorVariant,
      puddleImage,
      shimmerImage,
      demonTransform,
      linhHandover,
      linhDemonRecoil,
      lightingNormal,
      lightingHaunted,
      cctvGlitchAtlas,
      demonLungeMatte,
      liberationParticlesAtlas,
      wishPickupRing,
      ghostAlertBurst,
      ...wallMasks.values,
      ...openPortals.values,
      ...customers.values,
      ...twoPhaseGhosts.values,
      ...wishes.values,
    ]) {
      image?.dispose();
    }
  }

  static Future<BoardAtlasBundle> load([AssetBundle? bundle]) async {
    final assets = bundle ?? rootBundle;

    Future<ui.Image?> tryLoadImage(String path) async {
      try {
        final data = await assets.load(path);
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        try {
          return (await codec.getNextFrame()).image;
        } finally {
          codec.dispose();
        }
      } catch (_) {
        return null;
      }
    }

    final sprites = <String, AtlasSpriteEntry>{};
    try {
      final rawJson = await assets.loadString(UiAssets.storeAtlasJson);
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        final map = entry.value as Map<String, dynamic>;
        final r = (map['rect'] as List<dynamic>).cast<num>();
        final p = (map['pivot'] as List<dynamic>).cast<num>();
        sprites[entry.key] = AtlasSpriteEntry(
          rect: ui.Rect.fromLTWH(
            r[0].toDouble(),
            r[1].toDouble(),
            r[2].toDouble(),
            r[3].toDouble(),
          ),
          pivotX: p[0].toDouble(),
          pivotY: p[1].toDouble(),
        );
      }
    } catch (_) {
      // Fall back to vector rendering when atlas metadata is absent.
    }

    // Decode base environment + atlas + portals + two-phase sheets concurrently
    // to eliminate cold-start frame drops from 48 sequential awaits.
    final coreFutures = Future.wait<ui.Image?>([
      tryLoadImage(UiAssets.storeAtlasImage),
      tryLoadImage(UiAssets.floorBasic),
      tryLoadImage(UiAssets.floorVariant),
      tryLoadImage(UiAssets.vfxPuddle),
      tryLoadImage(UiAssets.vfxInvisibleShimmer),
      tryLoadImage(UiAssets.demonCounterTransform),
      tryLoadImage(UiAssets.linhHandover),
      tryLoadImage(UiAssets.linhDemonRecoil),
      tryLoadImage(UiAssets.lightingNormal),
      tryLoadImage(UiAssets.lightingHaunted),
      tryLoadImage(UiAssets.cctvGlitchAtlas),
      tryLoadImage(UiAssets.demonLungeMatte),
      tryLoadImage(UiAssets.liberationParticlesAtlas),
      tryLoadImage(UiAssets.wishPickupRing),
      tryLoadImage(UiAssets.ghostAlertBurst),
    ]);

    const portalKeys = <String>['register', 'bell', 'hatch', 'office'];
    const customerIds = <String>[
      'customer01', 'customer02', 'customer03',
      'customer04', 'customer05', 'customer06',
    ];
    const ghostIds = <String>[
      'ghost01', 'ghost02', 'ghost03',
      'ghost04', 'ghost05', 'ghost06',
    ];
    const wishIds = <String>[
      'wishLighter', 'wishSealedWater', 'wishTowel',
      'wishRaincoat', 'wishGiftNoodles', 'wishDeskKey',
    ];

    final wallFutures = Future.wait<ui.Image?>([
      for (var mask = 0; mask < 16; mask++)
        tryLoadImage(UiAssets.wallMask(mask)),
    ]);
    final portalFutures = Future.wait<ui.Image?>([
      for (final key in portalKeys) tryLoadImage(UiAssets.portalOpen(key)),
    ]);
    final customerFutures = Future.wait<ui.Image?>([
      for (final id in customerIds) tryLoadImage(UiAssets.customerSheet(id)),
    ]);
    final ghostFutures = Future.wait<ui.Image?>([
      for (final id in ghostIds) tryLoadImage(UiAssets.twoPhaseGhostSheet(id)),
    ]);
    final wishFutures = Future.wait<ui.Image?>([
      for (final id in wishIds) tryLoadImage(UiAssets.wishSprite(id)),
    ]);

    final core = await coreFutures;
    final wallImgs = await wallFutures;
    final portalImgs = await portalFutures;
    final customerImgs = await customerFutures;
    final ghostImgs = await ghostFutures;
    final wishImgs = await wishFutures;

    final wallMasks = <int, ui.Image>{
      for (var mask = 0; mask < 16; mask++)
        if (wallImgs[mask] != null) mask: wallImgs[mask]!,
    };
    final openPortals = <String, ui.Image>{
      for (var i = 0; i < portalKeys.length; i++)
        if (portalImgs[i] != null) portalKeys[i]: portalImgs[i]!,
    };
    final customers = <String, ui.Image>{
      for (var i = 0; i < customerIds.length; i++)
        if (customerImgs[i] != null) customerIds[i]: customerImgs[i]!,
    };
    final twoPhaseGhosts = <String, ui.Image>{
      for (var i = 0; i < ghostIds.length; i++)
        if (ghostImgs[i] != null) ghostIds[i]: ghostImgs[i]!,
    };
    final wishes = <String, ui.Image>{
      for (var i = 0; i < wishIds.length; i++)
        if (wishImgs[i] != null) wishIds[i]: wishImgs[i]!,
    };

    return BoardAtlasBundle(
      atlasImage: core[0],
      sprites: sprites,
      wallMasks: wallMasks,
      floorBasic: core[1],
      floorVariant: core[2],
      puddleImage: core[3],
      shimmerImage: core[4],
      openPortals: openPortals,
      customers: customers,
      twoPhaseGhosts: twoPhaseGhosts,
      wishes: wishes,
      demonTransform: core[5],
      linhHandover: core[6],
      linhDemonRecoil: core[7],
      lightingNormal: core[8],
      lightingHaunted: core[9],
      cctvGlitchAtlas: core[10],
      demonLungeMatte: core[11],
      liberationParticlesAtlas: core[12],
      wishPickupRing: core[13],
      ghostAlertBurst: core[14],
    );
  }
}
