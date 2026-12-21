# PROMPT A · Art production for Midnight Checkout

Copy this entire prompt into your art production brief. Each bullet specifies one export. If your image generator cannot export exact pixel sizes or registered sprite sheets, generate the poses as individual cells and assemble, key and resize them before delivery.

You are creating original 3D chibi dark-mystery game assets for Midnight Checkout. Match Linh to Assets/Characters/00_reference/player_reference.png and the playable store to Assets/08_sprite_sheets/store_atlas.png and Assets/06_backgrounds/bg_menu.png. Keep the same face, hair, clothes, body proportions and materials across every Linh pose. Use stylized proportions, a soft overhead 2.5D camera, readable shapes, matte materials, muted teal shadows and restrained violet accents. Normal shift uses cool-white fluorescent light. Haunted shift uses darker teal and violet with readable silhouettes. Show supernatural danger with silhouette and motion.

Use zero baked-in language, numbers, letters, signage, marks resembling writing, watermarks or timecodes. All PNGs are RGBA with real transparency except the named opaque loss backdrop. Keep shadows inside cell bounds and avoid colored fringes, backplates and checkered transparency. Deliver assets individually at the exact names below. Leave a clear margin for downsampling. Preview body silhouettes and item shapes at 32–48 px on both dark and light floor tiles. The paths below are relative to the repo root. The art source goes under Assets. If packaging the artwork for the game, copy the exact exports to the corresponding runtime folder under midnight_checkout_app/assets.

## Living customers

Export to Assets/02_characters/two_phase/customers/ and package in midnight_checkout_app/assets/characters/two_phase/customers/. Every sheet is 512×256, 2:1, two 256×256 cells. Use an upright waiting pose on the left and a gentle breathing pose on the right. Use a constant front three-quarter pose looking toward the shop floor, constant silhouette scale and a ground pivot at (0.5, 0.82) in both cells. Every character carries empty hands.

- customer_01_night_guard.png — Tired night guard with navy jacket, plain cap, broad stance and cheek catching white fluorescent light.
- customer_02_commuter.png — Sleepy commuter in a taupe coat with a soft scarf and crossbody strap, shifting weight slightly.
- customer_03_rain_courier.png — Damp courier with compact rust-orange hood, dark cuffs and a messenger satchel, with wet fabric sheen.
- customer_04_stock_clerk.png — Stock clerk in rolled sleeves and a dull green work apron, square posture and attentive expression.
- customer_05_truck_driver.png — Truck driver in a brown work jacket with a wool collar, late-night fatigue and broad shoulders.
- customer_06_office_visitor.png — Office visitor in a charcoal overcoat, small leather satchel, neat silhouette and guarded expression.

## Demon and Linh

Export the demon to Assets/02_characters/two_phase/demon/ and package in midnight_checkout_app/assets/characters/two_phase/demon/. Use the same ground pivot (0.5, 0.82) in each cell.

- demon_counter_transform.png — 1024×512, 2:1, 4×2 of 256×256. Eight frames in row-major order. Generic dark human outline, lifted shoulders, head tilts, violet eyes kindle, face opens as a creature silhouette, shoulders widen, looming lean, short forward lunge. The first frame reads as the customer in sudden shadow. Use hollow shapes and deep smoke. No gore, lettering or background.

Export Linh to Assets/02_characters/two_phase/player/ and package in midnight_checkout_app/assets/characters/two_phase/player/. Preserve her established three-quarter front view and registered pivot.

- linh_handover.png — 768×256, 3:1, 3×1. Present with cupped empty hands, reach forward with open empty hands, recover into a relaxed stance. The game overlays the wish prop.
- linh_demon_recoil.png — 512×256, 2:1, 2×1. Sharp flinch with forearms raised, then one backward reaction pose. Keep the ground pivot stable so the game controls movement.

## Ghosts

Export to Assets/02_characters/two_phase/ghosts/ and package in midnight_checkout_app/assets/characters/two_phase/ghosts/. Each sheet is 1024×768, 4:3, 4×3 of 256×256. Columns are front, back, left, right. Rows are relaxed idle/patrol, forward alert/chase, relieved handover. Keep ground pivot (0.5, 0.82), color, proportions and recognizable hairstyle/outfit fixed across all 12 cells. Leave both invisible-archetype characters clearly visible in the source sheet for runtime opacity control.

- ghost_01_uncle_tu.png — Uncle Tu, grey-haired elderly guard in worn work layers, faint cold blue edges, shoulders relax when relieved.
- ghost_02_mai.png — Mai, young freezer clerk with chin-length hair, desaturated blue uniform and bright rim frost, faint breath haze inside the silhouette bounds.
- ghost_03_hue.png — Hue, receiving clerk with damp black hair and a teal work coat, small droplets near her hovering stance and a deeply tired expression.
- ghost_04_madam_van.png — Madam Van, older stocktake supervisor with tied hair, narrow spectacles and a maroon cardigan, strict stance softening during handover.
- ghost_05_khai.png — Khai, delivery driver in a deep-indigo hooded rain jacket, tired eyes, cool rim light and a relaxed handover gesture.
- ghost_06_mr_lam.png — Mr. Lam, manager in dark office clothes with an empty lapel, indistinct face and violet edge lighting, straight-backed until relief.

## Wish sprites

Export to Assets/04_interactables/two_phase/wishes/ and package in midnight_checkout_app/assets/interactables/two_phase/wishes/. Each file is 256×256, 1:1. Use a centered 2.5D prop with a compact footprint and clear silhouette. The world ring comes from a separate overlay.

- wish_01_brass_lighter.png — Worn brass flip-top lighter with one chipped corner, hinge and faint warm edge. Use scratches without etching.
- wish_02_sealed_water_bottle.png — Thick rounded clear-glass bottle with wax cap and cool tint. Distinct from the existing plastic retail bottle.
- wish_03_folded_towel.png — Folded soft white towel, visible fold ridges and muted blue stitched border.
- wish_04_old_raincoat.png — Folded mustard rubber raincoat with visible hood and dark fasteners.
- wish_05_gift_noodles.png — Rectangular paper-wrapped noodle packet tied with red cloth, shaped distinctly from the existing cup noodles.
- wish_06_brass_desk_key.png — A single plain small brass drawer key with round bow and a compact bit, distinct from the existing Manager’s Key.

Reuse the existing atlas art for ordinary products and decoys. Their existing atlas keys are bento, water, milk, battery, bread, noodles, tissues, flashlight, manager_key and register. A SKU looks identical in either phase and when used as either a decoy or a requested item.

## Lighting, effects and loss backdrop

Export the following effects to Assets/07_vfx/two_phase/ and package in midnight_checkout_app/assets/vfx/two_phase/.

- lighting_normal.png — 512×512, 1:1. Even diffuse cool-white fluorescent sheen on a clear field with a transparent outer edge. Flat board-space lighting texture without architecture.
- lighting_haunted.png — 512×512, 1:1. Dark teal and violet board-space vignette with a readable transparent center and gentle asymmetry. No imagined shelves or walls.
- cctv_glitch_atlas.png — 1080×1920, 9:16, 2×2 of 540×960. Four frames in row-major order. Sparse analog snow, first slow sweep, displaced scan bands with restrained cyan/magenta offset, dissipating noise. Most pixels transparent. No embedded timecodes or viewfinder text.
- demon_lunge_matte.png — 1080×1920, 9:16. Irregular dark silhouette occluding the screen from the counter side toward the camera, with a smoky soft edge and transparent space. Abstract danger without visible impact.
- liberation_particles_atlas.png — 1024×256, 4:1, 4×1 of 256×256. Sparse floating silver points, compact expanding bloom, loose dust motes, nearly clear finish.
- wish_pickup_ring.png — 256×256, 1:1. Thin amber floor-plane ring, subdued glow, transparent center.
- ghost_alert_burst.png — 128×128, 1:1. Compact cyan-to-amber halo around a blank center reserved for the game’s alert glyph.

- bg_customer_demon_loss.png — Export to Assets/06_backgrounds/two_phase/ and package in midnight_checkout_app/assets/backgrounds/two_phase/. 1080×1920, 9:16, opaque RGB. Low camera inside the same shop, a looming shadow demon beyond the register, violet eye accents and hard fluorescent light turned ominous. Keep the lower third still and low contrast for runtime title, reason and buttons. No visible impact, Linh injury or lettering.

## UI skins and pictograms

Export to Assets/05_ui/two_phase/ and package in midnight_checkout_app/assets/ui/two_phase/. Preserve clear text space and identical geometry within each skin family. Use dark obsidian, aged metal, teal focus and muted amber warning. Skins must support nine-slice. Icons have a 10% clear margin and remain distinct in grayscale.

- slot_bag_empty.png — 128×128, 1:1. Recessed obsidian slot, softly beveled border and empty center.
- slot_bag_filled.png — 128×128, 1:1. Matching cell with a brighter neutral rim, empty center for composite item.
- slot_bag_wrong.png — 128×128, 1:1. Matching cell with amber edging and two distinctive diagonal corner notches.
- slot_bag_selected.png — 128×128, 1:1. Matching cyan outline on a transparent center.
- slot_wish.png — 128×128, 1:1. Distinct rounded wish pocket with a narrow amber edge and empty center.
- button_return_idle.png — 384×144, 8:3. Aged metal rim and quiet neutral gradient, blank center.
- button_return_pressed.png — 384×144, 8:3. Identical footprint and corners with a visibly depressed inset.
- button_return_disabled.png — 384×144, 8:3. Identical footprint and corners with reduced contrast and no glow.
- icon_return_item.png — 96×96, 1:1. Bent arrow depositing a tiny box back onto a shelf.
- icon_bag_capacity.png — 96×96, 1:1. Readable grocery bag outline.
- icon_wrong_item.png — 96×96, 1:1. Amber crossed carton with a clear, distinct shape.
- icon_phase_normal.png — 96×96, 1:1. Lit shop awning with a bright upper stroke.
- icon_phase_haunted.png — 96×96, 1:1. Pale ghost silhouette set in a dim storefront doorway.
- icon_phase_glitch.png — 96×96, 1:1. Cracked CCTV monitor with abstract offset bands.
- icon_star_earned.png — 96×96, 1:1. Raised gold star with controlled glow.
- icon_star_empty.png — 96×96, 1:1. Unfilled star outline with the same points and bounds.
- icon_criterion_met.png — 96×96, 1:1. Simple check in an outlined circle.
- icon_criterion_pending.png — 96×96, 1:1. Hollow circle with a short neutral interior stroke.

Verify exact filenames, sizes, sheet order, alpha and absence of lettering before handoff.
