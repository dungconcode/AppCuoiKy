# Danh sách và vị trí

[Xem từng ảnh, kích thước và nhóm](../index.html) · [Danh mục JSON](asset_manifest.json) · [Kế hoạch ID Phase 3](../../Phase-3/Danh-muc-asset.csv)

| Nhóm | Đường dẫn và nội dung |
|---|---|
| Màn hình | 01_screen_mockups, 15 màn yêu cầu và phiếu đầu ca, bị bắt, lỗi lưu |
| Nhân vật | Characters/00_reference, Linh và ba loài ma, bảng bốn hướng; atlas có tư thế tĩnh |
| Môi trường | 03_environment, năm sàn, 16 mask kệ, bốn hình hàng/kệ, bảng palette cấp |
| Vật tương tác | 04_interactables, chín hình món dùng lại giữa sáu ca, ba điểm giao × ba trạng thái và cửa văn phòng quản lý, dấu bắt đầu |
| UI kit | 05_ui, nút ba họ × bốn trạng thái, biểu tượng, panel, HUD, công tắc, logo và app icon |
| Nền | 06_backgrounds, menu, chọn ca, kết quả, thắng, thua và thăng chức; gameplay dựng sàn trực tiếp từ tile |
| VFX | 07_vfx, quầng sáng, nhận món, dấu tia, cổng, kết quả, va chạm, tia đèn, nhiễu, vũng, Chậm |
| Atlas | 08_sprite_sheets, texture và metadata cho 33 sprite bản nhẹ |
| Kiểm thử trực quan | 09_preview, sáu bảng kiểm gồm Tile Test Map |
| Nguồn sản xuất | 11_source_files, bộ dựng hình, ghép mockup và sinh catalog |
| Âm thanh | 12_audio, bảy WAV mono, gồm tiếng tủ lạnh, quét món, chuông giao, báo thiếu, xe, máy in, chime loa |

Hiệu ứng Pause, thiếu món và kết quả dùng chữ động. Mốc hẹn, chỉ số và pha ẩn/hiện lấy từ GDD 1.5. Không có bộ 3D thời gian thực hoặc nhạc nền độc lập trong phạm vi đã duyệt.


## Ca 6 và màn thăng chức

- [Nền cảnh thăng chức](../06_backgrounds/bg_manager.png) 1080×1920, ghép Linh quản lý với ba hồn ma; chữ kết quả được vẽ riêng trên giao diện.
- [Linh trong đồng phục quản lý](../Characters/manager/manager_linh.png) 512×512 RGBA. Đây là tư thế tĩnh dùng cho cảnh thưởng, tách khỏi sprite gameplay.
- [Chìa khóa](../04_interactables/checkpoints/item_manager_key.png) và [cửa văn phòng](../04_interactables/portals/office_locked.png) 256×256 RGBA, có vùng riêng trong atlas.
- [Giấy chứng nhận trống](../05_ui/panels/manager_certificate.png) và [huy hiệu](../05_ui/badges/manager_badge.png) là lớp UI độc lập; tiêu đề, 6/6 ca, tổng giờ và nút được ghép khi dựng màn.
