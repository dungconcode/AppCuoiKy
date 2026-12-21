# Midnight Checkout — Shift 1 intro art specification

Four separate full-bleed portrait comic stills. Export each as **PNG, 1080 × 1920 px, 9:16, sRGB**. Keep the main story action inside the middle 72% of the frame so a tighter phone crop preserves it. Leave the bottom quarter comparatively quiet for the separate Flutter caption layer. The top-right Skip button and caption never belong to the image. Do not generate lettering, logos, captions, speech bubbles, watermarks, UI, or readable numbers. In panel 2, the game overlays **30,000,000 VND per day** in English or **30.000.000 đồng mỗi ngày** in Vietnamese.

For all four prompts, use the approved Linh character reference and the existing Midnight Checkout store artwork as **design references**. Keep Linh’s face, hair, age, chibi proportions and warm brown eyes consistent. Panels 1–3 use her student clothes; panel 4 uses her approved store uniform. Use the same convenience store for panels 3 and 4.

| Panel | Exact path relative to the workspace |
|---|---|
| 01 | `midnight_checkout_app/assets/story/shift_01/panel_01.png` |
| 02 | `midnight_checkout_app/assets/story/shift_01/panel_02.png` |
| 03 | `midnight_checkout_app/assets/story/shift_01/panel_03.png` |
| 04 | `midnight_checkout_app/assets/story/shift_01/panel_04.png` |

## Panel 01 — The cost of going home

> Create one cinematic vertical 9:16 still for Midnight Checkout, a stylized 3D chibi dark-mystery game with tactile materials, subtle film grain, expressive faces, and moody teal-blue shadows. Use the approved reference for Linh, an adult Vietnamese university student. Show her at the end of a late part-time shift, at a modest rented-room table stacked with textbooks, small bills, and a hospital envelope with indistinct markings. She holds a phone listening with exhausted concern. A small framed photograph of Linh with her mother in their rural hometown hints at who she is working for. Render warm desk-lamp light on her face, cold night outside the window, believable everyday poverty, and a restrained, intimate mood. Frame her hands and face near the middle of the image. Keep the lower quarter dark and uncluttered. No words, legible paperwork, text overlays, speech bubbles, UI or watermark.

## Panel 02 — The flyer

> Create one cinematic vertical 9:16 still for Midnight Checkout in the same stylized 3D chibi dark-mystery style. Use the exact same adult Vietnamese student Linh as panel 1, in the same student outfit and carrying a worn school backpack. In the morning on her way to university, Linh stops beside a damp alley wall and cautiously lifts a mysterious convenience-store recruiting flyer with one hand. The flyer has a small, anonymous teal storefront pictogram, lots of blank paper, and torn tape; put absolutely no lettering or numbers on it. Her widened eyes suggest disbelief. Show overcast morning light, distant students in soft focus and a slightly uncanny wedge of cyan light on the paper. Place Linh’s face and the flyer in the central crop, with a quiet lower foreground for UI. No printed wage, captions, lettering, speech bubbles, UI or watermark.

## Panel 03 — Hired on the spot

> Create one cinematic vertical 9:16 still for Midnight Checkout, the same stylized 3D chibi dark-mystery series. Late that same night, Linh arrives at the original haunted convenience-store entrance in her student clothes and backpack. A human manager dressed head to toe in black, including black gloves and a black coat, wears a pale creepy mask with a fixed smiling expression. The moment he sees her he eagerly shakes her hand. Compose both faces and the handshake clearly in the center, the masked manager emerging from a dark doorway and Linh looking startled. Wet tiles and cool fluorescent teal store light contrast with warm street reflections. Preserve her approved character design and the established store layout. Keep the bottom quarter simple for localized UI. No legible signage, captions, speech bubbles, UI or watermark.

## Panel 04 — The first shift

> Create one cinematic vertical 9:16 still for Midnight Checkout in the same stylized 3D chibi dark-mystery art direction. Linh is on her first night shift inside the same convenience store, now wearing her approved mint apron over her work clothes. She turns toward a refrigerator aisle where a small metal bell seems to have rung by itself. One fluorescent light flickers, the glossy tile floor reflects a dark shape that vanishes behind shelving, and a faint mist curls at the freezer door. Keep the threat suggested and keep Linh clearly readable in the central crop. Use cold cyan lighting, subtle violet in the shadow, and warm highlights on her flashlight hand. Reserve quiet dark space at the bottom for dynamic captions. No legible text, subtitles, dialogue, UI, gore or watermark.

## Runtime handoff

The intro uses the existing `UiLanguage` preference and the `AppStrings` dictionary. English remains the default. The four panels advance every nine foreground seconds or on a tap. Finish and Skip use the same game command. The command starts Shift 1 immediately unless an existing saved shift must be replaced, in which case its normal confirmation remains in place. When illustrations are absent, captions play over a built-in dark background. Rebuild after placing the PNGs in the paths above.
