# Chọn ca trực · Midnight Checkout

Màn Flutter dùng sáu ảnh bối cảnh theo số ca, Cormorant Garamond cho tiêu đề, Barlow Condensed cho thông tin và viền sáng khi tương tác. Tùy chọn giảm chuyển động bỏ nhịp chập chờn. Lớp sương, xích và ổ khóa đi theo trạng thái từng ca.

- Bộ ảnh JPG 600 × 400 trong [assets/ui/shift_cards](../assets/ui/shift_cards). Sáu tranh gốc được tạo riêng bằng ImageGen tích hợp.
- Hai font và giấy phép OFL trong [assets/fonts](../assets/fonts). [Cormorant Garamond](https://github.com/google/fonts/tree/main/ofl/cormorantgaramond) · [Barlow Condensed](https://github.com/google/fonts/tree/main/ofl/barlowcondensed)
- [Adapter Unity](../../UnityReference/MidnightCheckout/UI/README.md) dùng cùng bộ ảnh và font.

Dòng sao nhận `UiLevelSummary.bestStars` trong Flutter hoặc `LevelSummary.Stars` trong Unity. Khi bản lưu chưa có số sao, Flutter hiển thị sao rỗng. Ổ khóa, sao và tên ca là lớp UI đọc từ dữ liệu. Chúng không nằm trong ảnh.

## Prompt minh họa

### Ca 01

Create one landscape thumbnail artwork for the original 2.5D mystery-horror mobile game Midnight Checkout. Landscape 3:2 artwork, edge-to-edge, no interface, no frames, no icons, no stars, no padlock graphics. The app applies the stars and locks dynamically. Semi-realistic stylized 3D game concept render, midnight desaturated slate-teal shadows, industrial moody teal lighting, small violet accents, restrained contrast with readable mids and central subject. Compose to read when shown at 120x80 px. No gore. Scene: An uncanny translucent blue-gray uniformed guard or customer, white pinprick eyes, standing at a dark Vietnamese minimart aisle by glass entrance, the floor underneath him conspicuously bears no cast shadow. A warm handheld flashlight beam cuts across the tiled floor. The character on the center-right framed knees-up.

### Ca 02

Create one landscape thumbnail artwork for the original 2.5D mystery-horror mobile game Midnight Checkout. Landscape 3:2 artwork, edge-to-edge, no interface, no frames, no icons, no stars, no padlock graphics. The app applies the stars and locks dynamically. Semi-realistic stylized 3D game concept render, midnight desaturated slate-teal shadows, industrial moody teal lighting, small violet accents, restrained contrast with readable mids and central subject. Compose to read when shown at 120x80 px. No gore. Scene: An old row of glass freezer doors completely fogged, several unnatural handprints pressed on the inside, uncanny face partly obscured in condensation, and a tarnished small brass push bell on the checkout counter in close foreground. Bell and handprints both in the central crop.

### Ca 03

Create one landscape thumbnail artwork for the original 2.5D mystery-horror mobile game Midnight Checkout. Landscape 3:2 artwork, edge-to-edge, no interface, no frames, no icons, no stars, no padlock graphics. The app applies the stars and locks dynamically. Semi-realistic stylized 3D game concept render, midnight desaturated slate-teal shadows, industrial moody teal lighting, small violet accents, restrained contrast with readable mids and central subject. Compose to read when shown at 120x80 px. No gore. Scene: A misty back receiving door ajar with a floating purple security guard in it, chunky CCTV camera overhead at upper left, and a rusty simple enamel nameplate bearing the exact text LINH beside the door. Old boxes below. No other readable text.

### Ca 04

Create one landscape thumbnail artwork for the original 2.5D mystery-horror mobile game Midnight Checkout. Landscape 3:2 artwork, edge-to-edge, no interface, no frames, no icons, no stars, no padlock graphics. The app applies the stars and locks dynamically. Semi-realistic stylized 3D game concept render, midnight desaturated slate-teal shadows, industrial moody teal lighting, small violet accents, restrained contrast with readable mids and central subject. Compose to read when shown at 120x80 px. No gore. Scene: Inside a narrow dark stockroom, deep metal shelving packed with cardboard boxes, paired luminous violet eyes deep in the gaps, and a red LED clock clearly displaying exactly 03:00 in the central upper third. No other readable text.

### Ca 05

Create one landscape thumbnail artwork for the original 2.5D mystery-horror mobile game Midnight Checkout. Landscape 3:2 artwork, edge-to-edge, no interface, no frames, no icons, no stars, no padlock graphics. The app applies the stars and locks dynamically. Semi-realistic stylized 3D game concept render, midnight desaturated slate-teal shadows, industrial moody teal lighting, small violet accents, restrained contrast with readable mids and central subject. Compose to read when shown at 120x80 px. No gore. Scene: Outside the minimart loading bay in torrential night rain, a dark hooded delivery figure carrying a soaked brown cardboard parcel at center-right, and a parked delivery truck with warm headlights behind on the left. Blue wet pavement and slanting rain.

### Ca 06

Create one landscape thumbnail artwork for the original 2.5D mystery-horror mobile game Midnight Checkout. Landscape 3:2 artwork, edge-to-edge, no interface, no frames, no icons, no stars, no padlock graphics. The app applies the stars and locks dynamically. Semi-realistic stylized 3D game concept render, midnight desaturated slate-teal shadows, industrial moody teal lighting, small violet accents, restrained contrast with readable mids and central subject. Compose to read when shown at 120x80 px. No gore. Scene: Dark disused manager office, a ring of antique brass keys suspended in soft purple light just above an old desk near center, with a mysterious figure in a swivel chair facing away in shadow at rear. Desk lamp and louvered window.


## Kiểm thử Android

37 bài test Flutter đạt. APK debug x86_64 đã được cài trên Pixel 7. Ảnh chụp thực tế sau khi bấm Chọn ca từ menu hiển thị cả sáu tranh, ca 1 hoàn thành, ca 2 đã mở và ca 3–6 khóa. Bản lưu trên thiết bị có kỷ lục bước và giờ cho ca 1 nhưng chưa có số sao. Test widget đã kiểm tra sao vàng khi truyền dữ liệu 3 sao và sao rỗng cho ca chưa có sao.

[Ảnh chụp Pixel 7](evidence/ui/shift-selection-pixel7.png)
