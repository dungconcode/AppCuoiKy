# AI B Handoff · Midnight Checkout UI/UX & 2.5D Board

**Vai trò:** AI B (Flutter UI/UX, CustomPainter 2.5D, Widget Tests, Pixel Spec)  
**Thư mục ứng dụng:** `E:\School\AppCuoiKy\midnight_checkout_app`  
**Package Dart:** `midnight_checkout`

---

## 1. Trạng thái hiện tại & Ràng buộc môi trường

- **Phạm vi đã hoàn thành phía AI B:**
  - `lib/ui/theme/app_theme.dart`: bảng màu, typography (font hệ thống có dấu tiếng Việt + `tabularFigures` cho đồng hồ/bước), hằng số chạm tối thiểu `48 dp`, ngưỡng vuốt `24 dp`, formatter `MM:SS` và `MM:SS,mmm`.
  - `lib/ui/theme/ui_assets.dart`: bảng đường dẫn runtime `assets/...` khớp 1-1 với tài nguyên duyệt mới nhất.
  - `lib/ui/models/ui_models.dart`: các DTO trình diễn bất biến dùng tọa độ 1-based `(row, col)` theo GDD §6 & §9.
  - `lib/ui/widgets/mc_asset_image.dart`: loader ảnh PNG an toàn (có fallback cho unit test không đóng gói asset).
  - `lib/ui/widgets/mc_glass.dart`: `GlassSurface`, `McButton` (≥ 48 dp, Semantics), `ReceiptEdgeClipper` (viền răng cưa hóa đơn/chứng nhận).
  - `lib/ui/widgets/gameplay_controls.dart`: D-pad 4 hướng mờ góc dưới trái + cụm `ĐÈN PIN 3/3`, `TĂNG TỐC 1`, `CHỜ ∞` góc dưới phải; hỗ trợ giữ nút đèn + bấm hướng để phát `onAimFlashlight` **không kèm lệnh đi**.
  - `lib/ui/widgets/pause_and_modals.dart`: `PauseOverlay` (giữ hậu cảnh bàn chơi đã đóng băng), `McConfirmModal` (Chơi lại, Lưu & thoát, Thay phiên, Tiếp tục phiên đã lưu, Lỗi lưu).
  - `lib/ui/board/atlas_cache.dart`: đọc `store_atlas.png` + `store_atlas.json` (rect + pivot), 16 tile tường `wall_mask_00..15`, tile sàn, vũng nước, shimmer, cổng mở.
  - `lib/ui/board/maze_board_painter.dart`: `TiledFloorShellPainter` (sàn tràn viền 9:16) + `MazeBoardPainter` (mặt nạ kệ N=1/E=2/S=4/W=8, vũng nước dưới lớp vật thể, vùng nhìn sọc tím, tia đèn vàng, món 1..7, cờ E luôn hiện kể cả khi Linh đứng trên E, 3 loại ma, ma ẩn chuyển shimmer, nội suy bước chỉ phục vụ hiển thị 120/80 ms, nháy va tường 150 ms).
  - `lib/ui/board/maze_gesture_layer.dart`: vuốt đơn điểm ≥ 24 dp, ưu tiên trục lớn hơn, bỏ qua hòa đường chéo, không lặp bước khi kéo dài/đa chạm.
  - `lib/ui/screens/splash_and_menu_screens.dart`: `SplashScreen`, `MainMenuScreen`.
  - `lib/ui/screens/level_select_and_brief_screens.dart`: `LevelSelectScreen` (kiêm `BestResults`), `OrderBriefScreen`.
  - `lib/ui/screens/gameplay_screen.dart`: `GameplayScreen` tràn viền với HUD kính, bàn vuông edge-to-edge, banner đơn/E sớm không chặn di chuyển (`IgnorePointer`), cụm điều khiển.
  - `lib/ui/screens/outcome_and_settings_screens.dart`: `CaughtScreen` (CCTV), `LevelCompleteScreen` (biên nhận), `PromotionScreen` (chứng nhận 6/6, 7/7, tổng giờ lần thắng đầu, chức vụ Quản lý đêm), `SettingsScreen`.
  - `lib/ui/midnight_shell.dart`: shell trình diễn thuần nối đủ 10 màn + 6 overlay.
  - `lib/ui/contract_adapter.dart` & `lib/ui/midnight_app.dart`: package entry `MidnightApp(port: port)` và điểm gắn `WidgetsBindingObserver` duy nhất (idempotent).
  - `test/ui/ui_fixtures.dart` & `test/ui/midnight_ui_test.dart`: bộ fixture thuần test + widget/unit tests (không đưa fixture vào `lib/`).

- **Chưa chạy được kiểm thử tự động & build thực tế (chờ AI A):**
  - `flutter` chưa có trong `PATH` của phiên hiện tại và AI B **không** cài song song Flutter SDK theo quy ước.
  - AI A chưa tạo scaffold (`pubspec.yaml`, `lib/game/contract.dart`, `lib/main.dart`, Android/iOS runner, thư mục `assets/`).
  - Do đó `flutter test test/ui/midnight_ui_test.dart` và ảnh minh chứng build thật (`docs/evidence/ui/`) **chưa chạy**.
  - Xác nhận iOS cần **macOS + Xcode + thiết bị/Simulator iOS** (chưa có trên máy Windows hiện tại).

---

## 2. Danh sách Asset AI B yêu cầu AI A đóng gói vào `pubspec.yaml`

AI B **không** sửa `pubspec.yaml` và **không** copy trực tiếp từ `Assets/`. Đề nghị AI A chép chọn lọc theo bảng ánh xạ sau:

| Nguồn trong `E:\School\AppCuoiKy\Assets\` | Đường dẫn Flutter trong `midnight_checkout_app\` | Ghi chú |
|---|---|---|
| `08_sprite_sheets/store_atlas.png` | `assets/sprites/store_atlas.png` | 1024² atlas 33 sprite (Linh 4 hướng, 3 loại ma 4 hướng, 9 món, 4 cổng khóa, 4 kệ) |
| `08_sprite_sheets/store_atlas.json` | `assets/sprites/store_atlas.json` | Metadata rect & pivot |
| `06_backgrounds/bg_menu.png` | `assets/backgrounds/bg_menu.png` | Đã có sẵn Linh + 2 ma, UI không vẽ chồng nhân vật |
| `06_backgrounds/bg_win.png` | `assets/backgrounds/bg_win.png` | Đã có sẵn Linh tạp dề, UI không vẽ chồng nhân vật |
| `06_backgrounds/bg_loss.png` | `assets/backgrounds/bg_loss.png` | Đã có sẵn Linh + ma CCTV, UI không vẽ chồng nhân vật |
| `06_backgrounds/bg_manager.png` | `assets/backgrounds/bg_manager.png` | Đã có sẵn Linh vest quản lý, UI không vẽ chồng nhân vật |
| `06_backgrounds/bg_selection.png` | `assets/backgrounds/bg_selection.png` | Nền chọn ca / kỷ lục |
| `03_environment/floors/floor_*.png` (5 file) | `assets/environment/floors/` | `basic`, `variant`, `start`, `checkpoint`, `exit` |
| `03_environment/walls/wall_mask_00.png` .. `wall_mask_15.png` | `assets/environment/walls/` | 16 tile mặt nạ 4-bit (N=1, E=2, S=4, W=8) |
| `04_interactables/checkpoints/item_*.png` (9 file) | `assets/interactables/checkpoints/` | Dùng cho Phiếu đơn (`OrderBriefScreen`) |
| `04_interactables/portals/*_open.png` + `office_locked.png` | `assets/interactables/portals/` | Trạng thái cổng mở khi đủ món |
| `05_ui/logo/game_logo.png` | `assets/ui/logo/game_logo.png` | Wordmark Splash & Main Menu |
| `05_ui/badges/manager_badge.png` | `assets/ui/badges/manager_badge.png` | Huy hiệu chứng nhận ca 6 |
| `05_ui/panels/manager_certificate.png` | `assets/ui/panels/manager_certificate.png` | Khung chứng nhận ca 6 |
| `05_ui/panels/pause_glass_frame.png` | `assets/ui/panels/pause_glass_frame.png` | Khung kính Pause |
| `05_ui/panels/pause_title_plate.png` | `assets/ui/panels/pause_title_plate.png` | Biển tiêu đề Pause |
| `05_ui/buttons/pause_*.png` (3 file) | `assets/ui/buttons/` | `pause_resume`, `pause_secondary`, `pause_leave` |
| `05_ui/buttons/btn_primary_*.png`, `btn_secondary_*.png` | `assets/ui/buttons/` | Bề mặt nút dùng chung |
| `05_ui/icons/icon_*.png` | `assets/ui/icons/` | Bộ icon HUD, D-pad, nút hành động, cài đặt |
| `07_vfx/interaction/puddle.png`, `invisible_shimmer.png`, `flashlight.png`, `wall_hit.png`, `slow.png` | `assets/vfx/interaction/` | VFX 1 khung nguồn |
| `07_vfx/checkpoint/collect.png` | `assets/vfx/checkpoint/collect.png` | Hiệu ứng nhặt món |

> **Lưu ý:** Không copy `01_screen_mockups/`, `09_preview/`, `11_source_files/` hay `*.html` vào bundle runtime.

---

## 3. Điểm ghép hợp đồng (`lib/game/contract.dart` ↔ `lib/ui/midnight_app.dart`)

1. **Entry point:** `lib/ui/midnight_app.dart` cung cấp đúng `class MidnightApp extends StatelessWidget { const MidnightApp({super.key, required this.port}); final GamePort port; }`.
2. **Lifecycle duy nhất:** `_MidnightPortHost` đăng ký `WidgetsBindingObserver` tại một chỗ duy nhất và chỉ gửi `AppBackgroundedCommand` khi chuyển sang `inactive/paused/hidden/detached` (có cờ `_isBackgrounded` chống gọi trùng), gửi `AppForegroundedCommand` khi quay lại `resumed`.
3. **Danh sách Command mà `lib/ui/midnight_app.dart` đang dispatch:**
   - Điều hướng / phiên: `ContinueSavedSessionCommand`, `OpenLevelSelectCommand`, `OpenBestResultsCommand`, `OpenSettingsCommand`, `CloseSettingsCommand`, `BackToMenuCommand`, `SelectLevelCommand(int)`, `StartLevelCommand(int)`, `ConfirmReplaceSessionCommand(int)`, `CancelOverlayCommand`, `PlayNextLevelCommand`, `ReplayCurrentLevelCommand`.
   - Gameplay: `MoveCommand(MoveDirection)`, `WaitCommand()`, `ToggleFlashlightCommand()`, `AimFlashlightCommand(MoveDirection)`, `ArmSprintCommand()`.
   - Pause / lưu / vòng đời: `PauseCommand()`, `ResumeCommand()`, `RequestRestartCommand()`, `ConfirmRestartCommand()`, `RequestExitToMenuCommand()`, `SaveAndExitToMenuCommand()`, `RetrySaveCommand()`, `AppBackgroundedCommand()`, `AppForegroundedCommand()`.
   - Cài đặt: `UpdateSettingsCommand({bool? soundEnabled, bool? vibrationEnabled, bool? reduceMotion})`.
4. **Cách cập nhật nếu tên lớp trong `lib/game/contract.dart` khác:**
   - Khi AI A chốt `lib/game/contract.dart` và ghi vào `docs/ai_a_handoff.md`, AI B chỉ cần cập nhật duy nhất 2 file mỏng: `lib/ui/contract_adapter.dart` và phần `_buildCallbacks()` trong `lib/ui/midnight_app.dart`. Toàn bộ màn hình, `MazeBoardPainter` và `test/ui/` không bị ảnh hưởng.

---

## 4. Đặc tả Pixel & Bố cục tham chiếu

- **Tỷ lệ chuẩn:** 9:16 dọc (mockup 1080×1920, baseline kiểm thử màn nhỏ 360×640 dp có `SafeArea`).
- **Bảng màu cốt lõi:** Nền đêm `#10232D`, chữ sáng `#EBF8F5`, phụ `#CCE2E0`, mint `#72E3BF`, vàng `#FFCA70`, sàn `#92B6B6`, ma `#DCA1EF`, cảnh báo `#F78483`.
- **Không chồng nhân vật:** `bg_menu.png`, `bg_win.png`, `bg_loss.png`, `bg_manager.png` đã kết xuất sẵn Linh trong khung cảnh; các màn tương ứng chỉ đặt lớp scrim, chữ thật, biên nhận/chứng nhận và nút bấm lên trên.
- **Lưới 2.5D (9×9 → 19×19):**
  - Sàn lát đầy màn hình phía sau HUD & nút.
  - Bàn chơi hình vuông lấy tối đa chiều rộng (`AspectRatio(aspectRatio: 1)`).
  - Banner thiếu món ở E bọc trong `IgnorePointer` để không bao giờ chặn thao tác đi rời E.
  - Cờ tại E vẽ ở bước sau cùng trên lớp Linh để vẫn nhìn thấy điểm giao khi Linh đứng trên E.
