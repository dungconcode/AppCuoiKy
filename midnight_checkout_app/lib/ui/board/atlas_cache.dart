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

    final atlasImage = await tryLoadImage(UiAssets.storeAtlasImage);
    final floorBasic = await tryLoadImage(UiAssets.floorBasic);
    final floorVariant = await tryLoadImage(UiAssets.floorVariant);
    final puddleImage = await tryLoadImage(UiAssets.vfxPuddle);
    final shimmerImage = await tryLoadImage(UiAssets.vfxInvisibleShimmer);

    final wallMasks = <int, ui.Image>{};
    for (var mask = 0; mask < 16; mask++) {
      final img = await tryLoadImage(UiAssets.wallMask(mask));
      if (img != null) wallMasks[mask] = img;
    }

    final openPortals = <String, ui.Image>{};
    for (final key in const <String>['register', 'bell', 'hatch', 'office']) {
      final img = await tryLoadImage(UiAssets.portalOpen(key));
      if (img != null) openPortals[key] = img;
    }

    final customers = <String, ui.Image>{};
    for (final id in const [
      'customer01',
      'customer02',
      'customer03',
      'customer04',
      'customer05',
      'customer06',
    ]) {
      final img = await tryLoadImage(UiAssets.customerSheet(id));
      if (img != null) customers[id] = img;
    }

    final twoPhaseGhosts = <String, ui.Image>{};
    for (final id in const [
      'ghost01',
      'ghost02',
      'ghost03',
      'ghost04',
      'ghost05',
      'ghost06',
    ]) {
      final img = await tryLoadImage(UiAssets.twoPhaseGhostSheet(id));
      if (img != null) twoPhaseGhosts[id] = img;
    }

    final wishes = <String, ui.Image>{};
    for (final id in const [
      'wishLighter',
      'wishSealedWater',
      'wishTowel',
      'wishRaincoat',
      'wishGiftNoodles',
      'wishDeskKey',
    ]) {
      final img = await tryLoadImage(UiAssets.wishSprite(id));
      if (img != null) wishes[id] = img;
    }

    return BoardAtlasBundle(
      atlasImage: atlasImage,
      sprites: sprites,
      wallMasks: wallMasks,
      floorBasic: floorBasic,
      floorVariant: floorVariant,
      puddleImage: puddleImage,
      shimmerImage: shimmerImage,
      openPortals: openPortals,
      customers: customers,
      twoPhaseGhosts: twoPhaseGhosts,
      wishes: wishes,
      demonTransform: await tryLoadImage(UiAssets.demonCounterTransform),
      linhHandover: await tryLoadImage(UiAssets.linhHandover),
      linhDemonRecoil: await tryLoadImage(UiAssets.linhDemonRecoil),
      lightingNormal: await tryLoadImage(UiAssets.lightingNormal),
      lightingHaunted: await tryLoadImage(UiAssets.lightingHaunted),
      cctvGlitchAtlas: await tryLoadImage(UiAssets.cctvGlitchAtlas),
      demonLungeMatte: await tryLoadImage(UiAssets.demonLungeMatte),
      liberationParticlesAtlas:
          await tryLoadImage(UiAssets.liberationParticlesAtlas),
      wishPickupRing: await tryLoadImage(UiAssets.wishPickupRing),
      ghostAlertBurst: await tryLoadImage(UiAssets.ghostAlertBurst),
    );
  }
}
