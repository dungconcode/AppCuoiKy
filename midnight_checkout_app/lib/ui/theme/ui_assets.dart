/// Canonical runtime Flutter asset paths requested from AI A.
/// Every path here maps 1-to-1 to `Assets/<relative>` in the workspace
/// and is documented in `docs/ai_b_handoff.md`.
class UiAssets {
  const UiAssets._();

  // Sprite atlas & metadata
  static const String storeAtlasImage = 'assets/sprites/store_atlas.png';
  static const String storeAtlasJson = 'assets/sprites/store_atlas.json';

  // Backgrounds (full-bleed 9:16; bg_menu, bg_win, bg_loss, bg_manager already include Linh)
  static const String bgMenu = 'assets/backgrounds/bg_menu.png';
  static const String bgWin = 'assets/backgrounds/bg_win.png';
  static const String bgLoss = 'assets/backgrounds/bg_loss.png';
  static const String bgManager = 'assets/backgrounds/bg_manager.png';
  static const String bgSelection = 'assets/backgrounds/bg_selection.png';

  // Logo & badges
  static const String gameLogo = 'assets/ui/logo/game_logo.png';
  static const String managerBadge = 'assets/ui/badges/manager_badge.png';
  static const String managerCertificate = 'assets/ui/panels/manager_certificate.png';

  // Pause dedicated artwork
  static const String pauseGlassFrame = 'assets/ui/panels/pause_glass_frame.png';
  static const String pauseTitlePlate = 'assets/ui/panels/pause_title_plate.png';
  static const String pauseBtnResume = 'assets/ui/buttons/pause_resume.png';
  static const String pauseBtnSecondary = 'assets/ui/buttons/pause_secondary.png';
  static const String pauseBtnLeave = 'assets/ui/buttons/pause_leave.png';

  // Shared UI button surfaces
  static const String btnPrimaryNormal = 'assets/ui/buttons/btn_primary_normal.png';
  static const String btnPrimaryPressed = 'assets/ui/buttons/btn_primary_pressed.png';
  static const String btnPrimaryDisabled = 'assets/ui/buttons/btn_primary_disabled.png';
  static const String btnSecondaryNormal = 'assets/ui/buttons/btn_secondary_normal.png';
  static const String btnSecondaryPressed = 'assets/ui/buttons/btn_secondary_pressed.png';
  static const String btnSecondaryDisabled = 'assets/ui/buttons/btn_secondary_disabled.png';

  // Shared UI panels & controls
  static const String panelPopup = 'assets/ui/panels/popup.png';
  static const String toggleOn = 'assets/ui/controls/toggle_on.png';
  static const String toggleOff = 'assets/ui/controls/toggle_off.png';

  // Environment tiles (128x128)
  static const String floorBasic = 'assets/environment/floors/floor_basic.png';
  static const String floorVariant = 'assets/environment/floors/floor_variant.png';
  static const String floorStart = 'assets/environment/floors/floor_start.png';
  static const String floorCheckpoint = 'assets/environment/floors/floor_checkpoint.png';
  static const String floorExit = 'assets/environment/floors/floor_exit.png';

  static String wallMask(int mask) {
    final clamped = mask & 0x0F;
    final code = clamped.toString().padLeft(2, '0');
    return 'assets/environment/walls/wall_mask_$code.png';
  }

  // Portal open states (outside atlas; locked states are in store_atlas.png)
  static String portalOpen(String exitAssetKey) {
    switch (exitAssetKey) {
      case 'register':
        return 'assets/interactables/portals/register_open.png';
      case 'bell':
        return 'assets/interactables/portals/bell_open.png';
      case 'hatch':
        return 'assets/interactables/portals/hatch_open.png';
      case 'office':
      default:
        return 'assets/interactables/portals/office_locked.png';
    }
  }

  // VFX single-frame sources
  static const String vfxPuddle = 'assets/vfx/interaction/puddle.png';
  static const String vfxInvisibleShimmer = 'assets/vfx/interaction/invisible_shimmer.png';
  static const String vfxFlashlight = 'assets/vfx/interaction/flashlight.png';
  static const String vfxWallHit = 'assets/vfx/interaction/wall_hit.png';
  static const String vfxCollect = 'assets/vfx/checkpoint/collect.png';
  static const String vfxSlow = 'assets/vfx/interaction/slow.png';

  // UI icons
  static String icon(String name) => 'assets/ui/icons/icon_$name.png';

  // Item icons (for order brief & checklist)
  static String itemIcon(String itemKey) =>
      'assets/interactables/checkpoints/item_$itemKey.png';

  /// Atlas key for Linh's 4 facing directions.
  static String playerAtlasKey(String facing) => 'player · $facing';

  /// Atlas key for the 3 ghost archetypes (`ghost_01` normal, `ghost_02` invisible, `ghost_03` water).
  static String ghostAtlasKey(String ghostSpriteId, String facing) =>
      '$ghostSpriteId · $facing';

  // Two-Phase Shift runtime asset paths (Phase-3/Assets-Two-Phase-Shift.md)
  static const String bgCustomerDemonLoss =
      'assets/backgrounds/two_phase/bg_customer_demon_loss.png';
  static const String demonCounterTransform =
      'assets/characters/two_phase/demon/demon_counter_transform.png';
  static const String linhHandover =
      'assets/characters/two_phase/player/linh_handover.png';
  static const String linhDemonRecoil =
      'assets/characters/two_phase/player/linh_demon_recoil.png';

  static const String lightingNormal =
      'assets/vfx/two_phase/lighting_normal.png';
  static const String lightingHaunted =
      'assets/vfx/two_phase/lighting_haunted.png';
  static const String cctvGlitchAtlas =
      'assets/vfx/two_phase/cctv_glitch_atlas.png';
  static const String demonLungeMatte =
      'assets/vfx/two_phase/demon_lunge_matte.png';
  static const String liberationParticlesAtlas =
      'assets/vfx/two_phase/liberation_particles_atlas.png';
  static const String wishPickupRing =
      'assets/vfx/two_phase/wish_pickup_ring.png';
  static const String ghostAlertBurst =
      'assets/vfx/two_phase/ghost_alert_burst.png';

  static const String slotBagEmpty = 'assets/ui/two_phase/slot_bag_empty.png';
  static const String slotBagFilled = 'assets/ui/two_phase/slot_bag_filled.png';
  static const String slotBagWrong = 'assets/ui/two_phase/slot_bag_wrong.png';
  static const String slotBagSelected =
      'assets/ui/two_phase/slot_bag_selected.png';
  static const String slotWish = 'assets/ui/two_phase/slot_wish.png';
  static const String buttonReturnIdle =
      'assets/ui/two_phase/button_return_idle.png';
  static const String buttonReturnPressed =
      'assets/ui/two_phase/button_return_pressed.png';
  static const String buttonReturnDisabled =
      'assets/ui/two_phase/button_return_disabled.png';

  static const String iconReturnItem =
      'assets/ui/two_phase/icon_return_item.png';
  static const String iconBagCapacity =
      'assets/ui/two_phase/icon_bag_capacity.png';
  static const String iconWrongItem = 'assets/ui/two_phase/icon_wrong_item.png';
  static const String iconPhaseNormal =
      'assets/ui/two_phase/icon_phase_normal.png';
  static const String iconPhaseHaunted =
      'assets/ui/two_phase/icon_phase_haunted.png';
  static const String iconPhaseGlitch =
      'assets/ui/two_phase/icon_phase_glitch.png';
  static const String iconStarEarned =
      'assets/ui/two_phase/icon_star_earned.png';
  static const String iconStarEmpty = 'assets/ui/two_phase/icon_star_empty.png';
  static const String iconCriterionMet =
      'assets/ui/two_phase/icon_criterion_met.png';
  static const String iconCriterionPending =
      'assets/ui/two_phase/icon_criterion_pending.png';

  static String customerSheet(String customerId) => switch (customerId) {
        'customer01' =>
          'assets/characters/two_phase/customers/customer_01_night_guard.png',
        'customer02' =>
          'assets/characters/two_phase/customers/customer_02_commuter.png',
        'customer03' =>
          'assets/characters/two_phase/customers/customer_03_rain_courier.png',
        'customer04' =>
          'assets/characters/two_phase/customers/customer_04_stock_clerk.png',
        'customer05' =>
          'assets/characters/two_phase/customers/customer_05_truck_driver.png',
        'customer06' =>
          'assets/characters/two_phase/customers/customer_06_office_visitor.png',
        _ =>
          'assets/characters/two_phase/customers/customer_01_night_guard.png',
      };

  static String twoPhaseGhostSheet(String ghostId) => switch (ghostId) {
        'ghost01' => 'assets/characters/two_phase/ghosts/ghost_01_uncle_tu.png',
        'ghost02' => 'assets/characters/two_phase/ghosts/ghost_02_mai.png',
        'ghost03' => 'assets/characters/two_phase/ghosts/ghost_03_hue.png',
        'ghost04' =>
          'assets/characters/two_phase/ghosts/ghost_04_madam_van.png',
        'ghost05' => 'assets/characters/two_phase/ghosts/ghost_05_khai.png',
        'ghost06' => 'assets/characters/two_phase/ghosts/ghost_06_mr_lam.png',
        _ => 'assets/characters/two_phase/ghosts/ghost_01_uncle_tu.png',
      };

  static String wishSprite(String wishId) => switch (wishId) {
        'wishLighter' =>
          'assets/interactables/two_phase/wishes/wish_01_brass_lighter.png',
        'wishSealedWater' =>
          'assets/interactables/two_phase/wishes/wish_02_sealed_water_bottle.png',
        'wishTowel' =>
          'assets/interactables/two_phase/wishes/wish_03_folded_towel.png',
        'wishRaincoat' =>
          'assets/interactables/two_phase/wishes/wish_04_old_raincoat.png',
        'wishGiftNoodles' =>
          'assets/interactables/two_phase/wishes/wish_05_gift_noodles.png',
        'wishDeskKey' =>
          'assets/interactables/two_phase/wishes/wish_06_brass_desk_key.png',
        _ => 'assets/interactables/two_phase/wishes/wish_01_brass_lighter.png',
      };
}
