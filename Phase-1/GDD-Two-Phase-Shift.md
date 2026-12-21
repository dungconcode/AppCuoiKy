# Midnight Checkout · Unified Two-Phase Shift

**Design baseline 1.0 · English canonical text · Vietnamese secondary · Flutter Android/iOS**

## 1. Current project and design decision

The installed Flutter app reads six maps from `midnight_checkout_app/assets/data/preview_levels.json`. `lib/game/engine.dart` currently starts in the haunted ruleset, spawns ghosts immediately, tracks picked goods as a set, and sends a filled order at E directly to victory. Ghost pursuit already uses random walkable destinations, a straight sight ray, alert, a four-cell chase radius, and continuous proximity. The runtime has no carrying and return workflow or liberation state. `StoreGamePort` serializes dispatches to SQLite, and the selector can display a saved star count, but the current win transaction does not award stars. The Unity C# reference is separate from the playable Flutter app.

Keep `GridMotion`, the board painter, pause and resume, the Shift 1 intro, the result sequence, and `UiLanguage.en` / `UiLanguage.vi` in `lib/ui/theme/app_strings.dart`. English is already the default. This design adopts the six 9×9 mazes from the [liberation design](GDD-Giai-thoat-hon-ma-va-3-sao.md) as a **versioned future map pack**. The diagrams in §4 are authoritative for this version. Each shift plays both orders in one run, on the same maze, with the same E counter.

## 2. Game rules

### Normal shift

- Start at S with bright store lighting, one stationary living customer behind E, an empty service bag, and only the Phase 1 items present. Q and G are empty. Spawn the listed customer products and decoys at fixed positions. A Phase 1 pickup happens when Linh reaches the center of a new cell. All pickup instances have stable IDs; a product SKU, its display name, and its instance ID are separate.
- Bag capacity equals the exact number of requested units in that shift. Each item occupies one slot. Decoys consume slots just like correct items. A pickup succeeds only if a slot is free, otherwise the item remains on the floor. The wrong item is never automatically replaced or discarded.
- To return a decoy, select it in the bag, walk back to its marked **original pickup cell**, and press **Return item** while centered there. Its original floor instance is restored; merely walking onto the cell with it still in the bag does nothing. A returned item can be picked up again only after leaving and re-entering the cell. Requested items stay in the bag until checkout. Returning uses no additional step.
- The first arrival at the center of E submits immediately, even with an empty bag. Compare the exact SKU multiset in the bag with the customer ticket. Any missing or unexpected unit commits `customerDemon` loss. Show the living customer deforming into the demon in a 0.9 s sequence, then use a dark silhouette lunge and fade to convey Linh being devoured. Show the dedicated Game Over screen with the reason and replay/menu actions. No haunted phase or stars follow a failed normal checkout.
- HUD shows the exact order, occupied/free slots, and named item chips. Mark a wrong item once identified in the bag. Before gameplay, the order slip states that **entering the normal checkout submits the bag**. Use an icon and text together; color alone does not carry warnings.

### Glitch transition and haunted shift

- An exact normal checkout commits `glitchPending` in the same run and removes the normal bag and all normal floor instances. Preserve Linh at E, map ID, walls, position, facing, run ID, and step counters. Lock input and pause active play time during the **1.0 s** transition. Use a brief analogue static sweep, two slow scan bands and a cyan-to-violet lighting crossfade. Reduced motion uses a single 0.35 s fade with a phase label.
- At the end, switch the view to haunted lighting and spawn the listed fresh haunted order items, Q wish item and one ghost at G. Remove the living customer. No ghost exists or ticks before the transition ends. Set phase-two time to zero. The normal and haunted checkout both use E. Linh must first leave E and then re-enter it to submit the haunted order; standing on E at the phase boundary never auto-submits.
- Haunted cargo is a unique-set objective with all listed items required, including the manager key in Shift 6. No Phase 1 carry limit or decoys apply here. The wish occupies a separate pocket. Identical-looking cargo and a wish item must still use distinct IDs, UI labels and sprite silhouettes.
- The ghost uses the current 0.8 s patrol step, 0.24 s visible alert and 0.43 s chase step. It acquires Linh in a straight wall-blocked ray of up to three cells and uses a shortest walkable path while Linh remains within a four-cell radius. Outside that radius, it resumes random reachable-cell patrol. An initial acquisition may show **!**; no player tracking through shelves until acquisition. Where used, keep the existing invisible shimmer/reveal-by-flashlight and wet-trail behaviors.
- Contact means continuous positions at most **0.75 cell** apart with no shelf between. Without the wish, contact commits `ghostCaught` loss. With the same level’s wish, consume it, mark the ghost liberated, and remove its AI, contact, and vision in one transaction. Play the 1.2 s handover/fade presentation from the last live ghost pose; the player keeps all cargo and steps. **Skip** completes the presentation. Reduced motion uses a static handover plus a short fade. The ghost cannot respawn during the same run.
- At a committed cell center, apply that cell’s pickup before checking simultaneous contact, then evaluate checkout. Contact earlier along a move occurs before pickup. If contact at E liberates the ghost and all cargo is ready, finish delivery after the handover. Contact without the wish wins over a simultaneous haunted submission. If an armed haunted checkout is entered with missing cargo and no contact, show the missing list and let Linh leave. An exact haunted delivery without liberation is allowed. An unspent wish does not qualify as liberation.

### State, timing, saves, and results

| State | Entry / exit |
|---|---|
| `normal` | Start same shift at S. Next states are `glitchPending` for exact checkout or `lostCustomerDemon` for invalid checkout. |
| `glitchPending` | Durable boundary after exact bag. End of presentation arms `haunted` once. Ignore movement, submissions and ghost ticks. |
| `haunted` | Same run and map. Checkout, contact, and item rules above. Contact can enter `liberationPresentation` or `lostGhostCaught`. |
| `liberationPresentation` | Ghost already cleared in state. End or skip resumes haunted play or opens victory for a pending exact checkout. |
| `won`, `lostCustomerDemon`, `lostGhostCaught` | Terminal. Present the existing win celebration/popup or the correct loss variant. Results never accept movement. |

Count one step on validated arrival at a distinct adjacent center in either phase. Auto-alignment and reversing short of a new center do not count. Count phase steps separately and sum them for stars. Both active clocks exclude pauses, backgrounding, glitch, liberation and results. Keep the existing deadline as a receipt statistic only. On a terminal outcome, freeze both timers and joystick state.

Persist phase, run ID, version, occupied center, phase steps and active time, bag order and slot identity, floor/return states, cargo, wish/ghost state and AI seed, transition flag, haunted checkout arming, and committed result/awards. Store accepted state changes atomically before emitting presentation events. On cold restore, keep the run ID and open safe in Pause. A committed `glitchPending` restores as haunted with its spawn set initialized exactly once; an interrupted handover restores already liberated, with a pending exact delivery resolved once. Intro, animations and audio are not replayed merely because a run was restored. SQLite error restores the last committed state and presents Retry. Keep legacy active runs playable with their stored map/rules and retain existing unlocks. Legacy scores remain readable with their version and no fabricated stars.

A win unlocks the next shift at any star count. Record maximum stars per map/rules version, then lowest total steps, then shortest active time. A weaker repeat cannot replace the saved best. Stars are **0** before confirmed delivery or after loss; **1** for haunted checkout with the ghost still present; **2** for haunted checkout plus liberation above par; **3** for haunted checkout plus liberation at or below par. Shift 6 confirms all seven haunted goods including the manager key before the manager certificate. Display the current run’s phase breakdown, total and best. Play the existing win animation before scaling in the receipt.

## 3. Levels 1–6 content and scoring

All customers wait behind E without occupying a walkable collision cell. Coordinates are **(row, column), one-based**. Phase 1 required goods use the corresponding numbered cells, starting with digit 1. Phase 2 uses all numbered cells, with the goods listed in digit order. Both orders have unique SKU instances. Fixed decoy instances are used only in Phase 1. A decoy can occupy a cell reserved for a Phase 2-only product because the two spawn sets never overlap in play. Q is a wish in Phase 2 only.

| Shift and living customer | Slots and Phase 1 required goods | Phase 1 decoy SKU and cell | Phase 2 required cargo | Ghost and wish at Q |
|---|---|---|---|---|
| 01 · The Shadowless Shopper · Night guard | **2** · Bento Box, Bottled Water | Milk (2,3); Tissues (8,8) | Bento Box, Bottled Water | **Uncle Tu**, regular · **Brass Lighter** (4,8) |
| 02 · The Freezer Bell · Commuter | **3** · Milk, Batteries, Bread | Cup Noodles (2,3); Bottled Water (7,6) | Milk, Batteries, Bread | **Mai**, invisible · **Sealed Water Bottle** (6,6) |
| 03 · The Recipient Named Linh · Rain-soaked courier | **3** · Cup Noodles, Tissues, Flashlight | Bread (2,6); Milk (8,8); Batteries (7,6) | Cup Noodles, Tissues, Flashlight, Bottled Water | **Hue**, wet-trail · **Folded Towel** (8,6) |
| 04 · Stocktake at 03:00 · Stock clerk | **4** · Bento Box, Milk, Batteries, Cup Noodles | Tissues (2,3); Bottled Water (7,6); Bread (2,7) | Bento Box, Milk, Batteries, Cup Noodles, Tissues | **Madam Van**, regular · **Old Raincoat** (8,4) |
| 05 · The Last Delivery · Truck driver | **4** · Bottled Water, Bread, Batteries, Flashlight | Milk (2,6); Tissues (8,8); Bento Box (4,4) | Bottled Water, Bread, Batteries, Flashlight, Milk, Cup Noodles | **Khai**, invisible · **Gift Noodles** (6,5) |
| 06 · The Manager’s Key · Office visitor | **4** · Bento Box, Bottled Water, Milk, Batteries | Bread (2,3); Flashlight (8,8); Tissues (8,2) | Bento Box, Bottled Water, Milk, Batteries, Bread, Cup Noodles, Manager’s Key | **Mr. Lam**, regular · **Brass Desk Key** (6,6) |

| Shift | Geometric normal / haunted liberation baseline | 1 star | 2 stars | 3 stars |
|---|---:|---|---|---|
| 01 | 20 / 24 | Checkout, no liberation, any steps | Liberated and checkout, ≥ 53 | Liberated and checkout, ≤ 52 |
| 02 | 22 / 36 | Checkout, no liberation, any steps | Liberated and checkout, ≥ 69 | Liberated and checkout, ≤ 68 |
| 03 | 24 / 32 | Checkout, no liberation, any steps | Liberated and checkout, ≥ 69 | Liberated and checkout, ≤ 68 |
| 04 | 22 / 32 | Checkout, no liberation, any steps | Liberated and checkout, ≥ 69 | Liberated and checkout, ≤ 68 |
| 05 | 26 / 36 | Checkout, no liberation, any steps | Liberated and checkout, ≥ 79 | Liberated and checkout, ≤ 78 |
| 06 | 22 / 38 | Checkout, no liberation, any steps | Liberated and checkout, ≥ 79 | Liberated and checkout, ≤ 78 |

Baseline is the shortest clean Phase 1 path avoiding decoys and E until exact, plus a geometric Phase 2 route from E collecting Q before entering G, all cargo, then returning to E. It treats the ghost as stationary at G and does not simulate danger. Par adds step budgets of **8, 10, 12, 14, 16, 18** for live pursuit, avoiding hazards, and recoverable detours. These are the shipping design targets for the stated pack. Verify fairness on fixed patrol seeds in implementation and version any later tuning.

## 4. Authoritative maps

`#` wall, `.` floor, `S` start, `E` checkout, `G` haunted ghost spawn, `Q` wish spawn, digits numbered product sites. All cells except walls are passable. A digit above the normal slot count is ordinary floor in Phase 1 unless the decoy table assigns a product to it.

### Shift 01
```text
#########
#S.E#...#
#.#.###.#
#1#...#Q#
#.....#2#
#.#.G...#
#.#.#.#.#
#.......#
#########
```

### Shift 02
```text
#########
#S..#..E#
#.#.#.#.#
#1#...#.#
#.#G#.#2#
#...#Q#.#
###.#.#.#
#3......#
#########
```

### Shift 03
```text
#########
#S..#..E#
###.#.#.#
#1..#.#2#
#.#...#.#
#.#.#G..#
#.#.#.#.#
#3..#Q.4#
#########
```

### Shift 04
```text
#########
#S..#..E#
#.#.#.#.#
#1#...#2#
#...#.G.#
###.#.#.#
#3..#.#4#
#..Q...5#
#########
```

### Shift 05
```text
#########
#S.1#..E#
#.#.#.#.#
#2#...#3#
#.###.#.#
#...Q...#
###.#G#.#
#4.5#6..#
#########
```

### Shift 06
```text
#########
#S.1#..E#
#.#.#.#.#
#2#...#3#
#.#G#.#.#
#4..#Q..#
###.#.#.#
#5.6...7#
#########
```

## 5. Exact bilingual UI keys

Add these to the existing `AppStrings` English/Vietnamese switch. `{…}` marks a typed interpolation. Translate item names before building lists. Persist phase, level, reason and item IDs, and localize by key at render time. Reuse existing strings for generic Pause, Resume, Retry, Save, Menu, and basic HUD controls. Use already-translated shift titles from the catalog. All decorative art is text-free.

### Phase, order, bag, checkout and results

| Key | English (en, default) | Vietnamese (vi) |
|---|---|---|
| `shiftPhaseNormal` | NORMAL SHIFT | CA BÌNH THƯỜNG |
| `shiftPhaseGlitch` | SIGNAL LOST | MẤT TÍN HIỆU |
| `shiftPhaseHaunted` | HAUNTED SHIFT | CA MA ÁM |
| `livingOrderTitle` | Customer order | Đơn của khách |
| `normalOrderWarning` | Entering checkout submits your bag. Bring exactly what the customer ordered. | Bước vào quầy sẽ nộp giỏ hàng. Hãy mang đúng các món khách đã gọi. |
| `livingOrderLine` | {item} ×{count} | {item} ×{count} |
| `bagTitle` | Carry bag | Giỏ hàng |
| `bagCapacity` | Bag {used}/{capacity} | Giỏ {used}/{capacity} |
| `bagEmptySlot` | Empty slot | Ô trống |
| `bagSelectedItem` | Selected: {item} | Đã chọn: {item} |
| `bagWrongBadge` | Wrong item | Sai món |
| `bagFullWarning` | Bag full. Return a wrong item to free a slot. | Giỏ đã đầy. Trả món sai để trống một ô. |
| `wrongPickup` | {item} is not on this order. | {item} không có trong đơn. |
| `returnWrongItem` | Return wrong item | Trả món sai |
| `returnAtOrigin` | Return {item} to row {row}, column {column}. | Mang {item} về hàng {row}, cột {column}. |
| `returnSelectWrongItem` | Select a wrong item to return it. | Chọn món sai cần trả. |
| `returnNotAtOrigin` | Stand at the original pickup spot. | Hãy đứng tại ô đã nhặt món. |
| `itemReturned` | Returned {item}. One slot is free. | Đã trả {item}. Giỏ trống thêm một ô. |
| `livingOrderAccepted` | Exact order accepted. | Đã giao đúng đơn. |
| `glitchCaption` | The signal cuts out. Someone else is on shift. | Tín hiệu vụt tắt. Có người khác vào ca. |
| `hauntedOrderTitle` | After-hours order | Đơn sau nửa đêm |
| `hauntedCargoProgress` | Haunted cargo: {collected}/{total} | Hàng ca ma: {collected}/{total} |
| `hauntedCheckoutRearm` | Leave the counter, then come back with the order. | Rời quầy rồi quay lại khi đã đủ đơn. |
| `hauntedCheckoutMissing` | Still missing {count}: {items}. | Còn thiếu {count} món: {items}. |
| `wishPocketEmpty` | Wish pocket empty | Túi tâm nguyện trống |
| `wishPocketHeld` | Carrying: {item} | Đang mang: {item} |
| `wishPocketLiberated` | Ghost liberated | Đã giải thoát hồn ma |
| `wishHandOverHint` | Come close to hand over the wish item. | Đến gần để trao đồ tâm nguyện. |
| `ghostAlertLabel` | The ghost spotted you. | Ma đã phát hiện bạn. |
| `liberationTitle` | GHOST LIBERATED | ĐÃ GIẢI THOÁT HỒN MA |
| `liberationSkip` | Skip | Bỏ qua |
| `demonLossTitle` | THE CUSTOMER WAS A DEMON | VỊ KHÁCH LÀ QUỶ |
| `demonLossBody` | The customer rejected the bag. Linh never made it out. | Vị khách từ chối giỏ hàng. Linh không thoát ra được. |
| `demonLossMissing` | Missing: {items} | Còn thiếu: {items} |
| `demonLossWrong` | Wrong items: {items} | Sai món: {items} |
| `ghostLossTitle` | LINH WAS CAUGHT | LINH BỊ GIỮ LẠI |
| `ghostLossNoWish` | Linh met {ghost} without {item}. | Linh gặp {ghost} khi chưa mang {item}. |
| `starCheckoutCondition` | Deliver the haunted order | Giao đủ đơn ca ma |
| `starLiberationCondition` | Liberate the ghost | Giải thoát hồn ma |
| `starParCondition` | Finish in {par} total steps or fewer | Hoàn thành trong không quá {par} bước |
| `starConditionMet` | Met | Đã đạt |
| `starConditionNotMet` | Not met | Chưa đạt |
| `starOutcome` | {stars}/3 stars | {stars}/3 sao |
| `starBreakdown` | Normal {normal} + Haunted {haunted} = {total} steps | Ca thường {normal} + Ca ma {haunted} = {total} bước |
| `starParExceeded` | {count} steps over the target | Vượt mốc {count} bước |
| `starBest` | Best: {stars}/3 | Cao nhất: {stars}/3 |
| `starNoRating` | No star rating for this ruleset | Chưa có sao theo bộ luật này |
| `starThreeTitle` | OUTSTANDING! | HOÀN THÀNH XUẤT SẮC! |

### Item and character names

| Key | English | Vietnamese |
|---|---|---|
| `skuBento` | Bento Box | Hộp cơm |
| `skuWater` | Bottled Water | Chai nước |
| `skuMilk` | Milk | Sữa |
| `skuBattery` | Batteries | Pin |
| `skuBread` | Bread | Bánh mì |
| `skuNoodles` | Cup Noodles | Mì ly |
| `skuTissues` | Tissues | Khăn giấy |
| `skuFlashlight` | Flashlight | Đèn pin |
| `skuManagerKey` | Manager’s Key | Chìa khóa quản lý |
| `wishLighter` | Brass Lighter | Bật lửa đồng |
| `wishSealedWater` | Sealed Water Bottle | Chai nước còn niêm phong |
| `wishTowel` | Folded Towel | Khăn gấp |
| `wishRaincoat` | Old Raincoat | Áo mưa cũ |
| `wishGiftNoodles` | Gift Noodles | Mì gói buộc nơ |
| `wishDeskKey` | Brass Desk Key | Chìa khóa bàn làm việc |
| `customer01` | Night guard | Bảo vệ ca đêm |
| `customer02` | Commuter | Khách đi làm |
| `customer03` | Rain-soaked courier | Người giao hàng ướt mưa |
| `customer04` | Stock clerk | Nhân viên kiểm kho |
| `customer05` | Truck driver | Tài xế xe tải |
| `customer06` | Office visitor | Khách đến văn phòng |
| `ghost01` | Uncle Tu | Ông Tư |
| `ghost02` | Mai | Mai |
| `ghost03` | Hue | Huệ |
| `ghost04` | Madam Van | Bà Vân |
| `ghost05` | Khai | Khải |
| `ghost06` | Mr. Lam | Ông Lâm |

### Dialogue

Use `customerOrderLine` for the living customer speaking from the ticket in all shifts. Other lines are chosen by exact ghost ID and event.

| Key | English | Vietnamese |
|---|---|---|
| `customerOrderLine` | I’ll take {items}, please. | Cho tôi {items} nhé. |
| `customerDemonLine` | That isn’t what I ordered. | Đây đâu phải đồ tôi gọi. |
| `ghost01WishFound` | This chipped lighter belongs to the night guard. | Chiếc bật lửa sứt góc này là của bác bảo vệ ca đêm. |
| `ghost01Caught` | You don’t leave until someone takes your place. | Chưa có người thay thì cô chưa được về. |
| `ghost01Liberated` | My lighter. I used it on the last break I ever took. Thank you. | Bật lửa của tôi. Lần nghỉ cuối cùng, tôi đã dùng nó. Cảm ơn cô. |
| `ghost02WishFound` | The seal is untouched. Mai never got her break. | Chai còn nguyên niêm. Chị Mai chưa kịp nghỉ giải lao. |
| `ghost02Caught` | Quiet. I’m still waiting for my break. | Im nào. Tôi vẫn đang chờ tới giờ nghỉ. |
| `ghost02Liberated` | You kept it cold for me. I can go home now. | Cô vẫn giữ lạnh cho tôi. Giờ tôi về nhà được rồi. |
| `ghost03WishFound` | Hue always folded her towel this way. | Chị Huệ lúc nào cũng gấp khăn theo kiểu này. |
| `ghost03Caught` | Your name is on the slip. Come inside. | Trên phiếu có tên cô. Vào đây đi. |
| `ghost03Liberated` | It’s dry. I’d forgotten what that felt like. | Khăn còn khô. Tôi quên mất cảm giác ấy rồi. |
| `ghost04WishFound` | Someone hung this raincoat up to dry years ago. | Ai đó treo chiếc áo mưa này hong khô từ nhiều năm trước. |
| `ghost04Caught` | The count is short. You’ll stay until it balances. | Kiểm kho vẫn còn thiếu. Cô ở lại đến khi đủ. |
| `ghost04Liberated` | My raincoat. So I really can walk out that door. | Áo mưa của tôi. Vậy là tôi thật sự có thể bước ra khỏi cửa. |
| `ghost05WishFound` | These noodles are tied like a gift. | Gói mì này được buộc nơ như một món quà. |
| `ghost05Caught` | The truck’s leaving. Get in. | Xe sắp chạy. Lên đi. |
| `ghost05Liberated` | For my little one. Let me take it home. | Của con tôi. Để tôi mang về cho con. |
| `ghost06WishFound` | This little key belongs to a desk drawer. | Chìa nhỏ này dùng mở ngăn bàn làm việc. |
| `ghost06Caught` | Write your name on the roster. You take my shift now. | Ghi tên cô vào sổ. Từ giờ cô trực thay tôi. |
| `ghost06Liberated` | The drawer is open. No one has to sign in after me. | Ngăn bàn đã mở. Sẽ không còn ai phải ghi tên trực sau tôi. |

## 6. Acceptance

Verify all six diagrams and spawn IDs, two orders per run, normal capacity and no-overwrite behavior, return-to-origin and re-entry, wrong/empty/missing normal failures, exact checkout without reload, glitch save/resume and reduced motion, one ghost spawn, early-haunted E, contact ordering, liberation skip/restart/background and final-delivery tie, loss and all 1/2/3-star boundaries, no double unlock, legacy migration, and EN/VI across every new state. Record playable paths on several seeded runs per shift. This design’s geometric routes were checked against the mazes and intended blocked decoy cells. The complete runtime behaviors have not been implemented by this design pass.

[Asset checklist](../Phase-3/Assets-Two-Phase-Shift.md) · [Prompt A — Art](../Prompts-Phat-trien/Prompt-Two-Phase-Shift-Art.md) · [Prompt B — Implementation](../Prompts-Phat-trien/Prompt-Two-Phase-Shift-Implementation.md)
