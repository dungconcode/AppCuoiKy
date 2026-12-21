# Midnight Checkout · Two-Phase Shift asset checklist

**Deliverables are PNG.** Source paths below are under `Assets/`. Keep the listed runtime folder and filename under `midnight_checkout_app/assets/` when packaging. The phase folders are additions to the existing character, interactable, VFX, UI and background trees. Every asset has **zero baked-in text**, including labels, signage, numbers, timecodes, stamps, score values and decorative writing. Keep the existing approved Linh/store visual identity.

## Characters and contact animation

| Exact new filename | Authoring folder → runtime folder | Canvas and layout | Purpose |
|---|---|---|---|
| `customer_01_night_guard.png` | `02_characters/two_phase/customers/` → `characters/two_phase/customers/` | 512×256, 2:1 RGBA; two 256×256 cells | Guard, neutral upright and breathing pose |
| `customer_02_commuter.png` | same | same | Commuter, neutral and breathing |
| `customer_03_rain_courier.png` | same | same | Rain courier, neutral and breathing |
| `customer_04_stock_clerk.png` | same | same | Stock clerk, neutral and breathing |
| `customer_05_truck_driver.png` | same | same | Truck driver, neutral and breathing |
| `customer_06_office_visitor.png` | same | same | Office visitor, neutral and breathing |
| `demon_counter_transform.png` | `02_characters/two_phase/demon/` → `characters/two_phase/demon/` | 1024×512, 2:1 RGBA; 4×2 grid, 256×256 per cell | Shared eight-frame morph and lunge; starts as the abstract silhouette common to the six customers |
| `ghost_01_uncle_tu.png` | `02_characters/two_phase/ghosts/` → `characters/two_phase/ghosts/` | 1024×768, 4:3 RGBA; 4×3 grid, 256×256 per cell | Guard apparition, regular |
| `ghost_02_mai.png` | same | same | Freezer clerk, invisible archetype |
| `ghost_03_hue.png` | same | same | Wet receiving clerk, wet-trail archetype |
| `ghost_04_madam_van.png` | same | same | Stocktake supervisor, regular |
| `ghost_05_khai.png` | same | same | Delivery driver, invisible archetype |
| `ghost_06_mr_lam.png` | same | same | Manager apparition, regular |
| `linh_handover.png` | `02_characters/two_phase/player/` → `characters/two_phase/player/` | 768×256, 3:1 RGBA; three 256×256 cells | Front three-quarter present, reach, recover poses. Hands empty so the wish sprite can be composited. |
| `linh_demon_recoil.png` | same | 512×256, 2:1 RGBA; two 256×256 cells | Flinch and step back before the silhouette occludes her. |

**Sheet contract.** Read left to right, then top to bottom. Ghost columns **front, back, left, right**. Ghost rows **idle/roam, alert/chase, relieved handover**. Use existing motion interpolation between cells; fade the relieved pose at liberation. Peg the feet or hovering ground anchor of every character cell at normalized **(0.5, 0.82)**. Preserve transparent margins, keep body/scale stable and prevent overlap between cells. Use two-state customer idle files at a fixed point behind E. Existing four-direction Linh sprites remain in `assets/sprites/store_atlas.png`; the two new Linh sheets handle story beats only. Existing ghost shimmer and wet-trail effects remain available. Ghost art should be visible in the source PNG even for invisible archetypes; runtime visibility controls whether to draw the sprite.

## Physical products, decoys and wishes

Use one world sprite per SKU in both phases. A bottle that is requested in one shift and a decoy in another must look identical. Existing atlas entries are reused for all ordinary and decoy goods; table entries below are **exact atlas keys**, not a request to export duplicate decoy sprites. The runtime atlas and JSON metadata are `assets/sprites/store_atlas.png` and `assets/sprites/store_atlas.json`; source counterparts are `Assets/08_sprite_sheets/store_atlas.png` and `store_atlas.json`.

| SKU or prop | Atlas entry | Roles retained |
|---|---|---|
| Bento Box | `bento` | Requested and decoy |
| Bottled Water | `water` | Requested and decoy |
| Milk | `milk` | Requested and decoy |
| Batteries | `battery` | Requested and decoy |
| Bread | `bread` | Requested and decoy |
| Cup Noodles | `noodles` | Requested and decoy |
| Tissues | `tissues` | Requested and decoy |
| Flashlight | `flashlight` | Requested and decoy |
| Manager’s Key | `manager_key` | Haunted cargo, Shift 6 |
| Checkout counter | `register` | E, same prop in both phases |

Each new wish uses **256×256 px, 1:1 RGBA**, centered footprint with clear silhouette and transparent margins. Folder `04_interactables/two_phase/wishes/` → `interactables/two_phase/wishes/`.

| Exact filename | Visual identity |
|---|---|
| `wish_01_brass_lighter.png` | Worn brass flip-top lighter, chipped corner, faint warm edge. Use scratches instead of engraving a number. |
| `wish_02_sealed_water_bottle.png` | Rounded clear thick-glass bottle with wax-sealed cap and cool tint, visibly distinct from ordinary plastic water. |
| `wish_03_folded_towel.png` | Folded soft white towel with muted blue stitch border, no embroidered text. |
| `wish_04_old_raincoat.png` | Folded mustard rubber raincoat, hood and dark fastening visible. |
| `wish_05_gift_noodles.png` | Rectangular paper-wrapped instant noodle packet with red cloth ribbon. Distinct from a retail cup. |
| `wish_06_brass_desk_key.png` | Small plain single drawer key with a round head, distinct from the Manager’s Key in the atlas. |

## Lighting, effects and backgrounds

| Exact filename | Authoring folder → runtime folder | Canvas | Purpose |
|---|---|---|---|
| `lighting_normal.png` | `07_vfx/two_phase/` → `vfx/two_phase/` | 512×512, 1:1 RGBA | Neutral board-space translucent light pool. Diffuse cool-white fluorescent sheen and transparent outer edge. |
| `lighting_haunted.png` | same | 512×512, 1:1 RGBA | Board-space ghostly teal/violet vignette, transparent readable center. No imagined walls or room geometry. |
| `cctv_glitch_atlas.png` | same | 1080×1920, 9:16 RGBA; 2×2, 540×960 per cell | Four screen-space frames of sparse analog noise, scan bands, muted chromatic offset. Transparent negative space. |
| `demon_lunge_matte.png` | same | 1080×1920, 9:16 RGBA | Screen-space shadow occlusion sweeping from counter toward camera. No gore or depiction of impact. |
| `liberation_particles_atlas.png` | same | 1024×256, 4:1 RGBA; 4×1, 256×256 per cell | Soft silver motes and ghost fade bloom, no objects. |
| `wish_pickup_ring.png` | same | 256×256, 1:1 RGBA | Lightweight amber ring surrounding the wish on the floor. |
| `ghost_alert_burst.png` | same | 128×128, 1:1 RGBA | Short cyan-to-amber impact halo around a UI-rendered alert glyph. No drawn punctuation. |
| `bg_customer_demon_loss.png` | `06_backgrounds/two_phase/` → `backgrounds/two_phase/` | 1080×1920, 9:16 opaque RGB | Dedicated normal-phase loss backdrop; looming demon at the register, clear low-contrast lower third for localized text. |

Use board lighting behind HUD and above geometry with low opacity. Scale full-viewport overlays with cover and account for SafeArea. Animate glitch opacity in Flutter so reduced motion can bypass the frames. Reuse the existing haunted-caught backdrop, result art, victory sequence, and certificate; use the new loss background only for invalid **normal** checkout.

## Slots, buttons and symbols

All filenames in this table use `05_ui/two_phase/` → `ui/two_phase/`. Symbols are composited with widget-rendered labels and numbers.

| Exact filename | Canvas | Use |
|---|---|---|
| `slot_bag_empty.png` | 128×128, 1:1 RGBA | Empty bag cell, subtle obsidian inset |
| `slot_bag_filled.png` | 128×128, 1:1 RGBA | Neutral filled-cell frame behind the product |
| `slot_bag_wrong.png` | 128×128, 1:1 RGBA | Amber edge and two diagonal corner notches, with a separate textual warning |
| `slot_bag_selected.png` | 128×128, 1:1 RGBA | Cyan focus outline, transparent center |
| `slot_wish.png` | 128×128, 1:1 RGBA | Distinct round-corner wish pocket, amber edge |
| `button_return_idle.png` | 384×144, 8:3 RGBA | Inactive-free state for return action; neutral metallic gradient |
| `button_return_pressed.png` | 384×144, 8:3 RGBA | Pressed button, matching silhouette and inset |
| `button_return_disabled.png` | 384×144, 8:3 RGBA | Disabled button, identical hitbox silhouette |
| `icon_return_item.png` | 96×96, 1:1 RGBA | Bent arrow placing a box back on a shelf |
| `icon_bag_capacity.png` | 96×96, 1:1 RGBA | Bag outline next to slot counters |
| `icon_wrong_item.png` | 96×96, 1:1 RGBA | Amber crossed carton, usable in grayscale |
| `icon_phase_normal.png` | 96×96, 1:1 RGBA | Lit store awning silhouette |
| `icon_phase_haunted.png` | 96×96, 1:1 RGBA | Ghost silhouette in a dim storefront doorway |
| `icon_phase_glitch.png` | 96×96, 1:1 RGBA | Broken CCTV monitor silhouette with abstract bands |
| `icon_star_earned.png` | 96×96, 1:1 RGBA | Raised gold star and restrained glow |
| `icon_star_empty.png` | 96×96, 1:1 RGBA | Unfilled star outline, same geometric bounds |
| `icon_criterion_met.png` | 96×96, 1:1 RGBA | Check in an outlined circle |
| `icon_criterion_pending.png` | 96×96, 1:1 RGBA | Neutral hollow ring with a short interior stroke |

Keep a 10% clear margin in 1:1 symbols. Keep the center of slots/button skins empty; use consistent corner dimensions to support nine-slice. The UI draws all labels, counters, alerts and subtitles. No new wordmark or environmental lettering is needed.

[Unified design](../Phase-1/GDD-Two-Phase-Shift.md) · [Exact art prompt pack](../Prompts-Phat-trien/Prompt-Two-Phase-Shift-Art.md)
