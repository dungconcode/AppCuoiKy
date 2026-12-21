# Hướng dẫn dùng trong Android Studio

## Chọn nhóm để nhập

- **Lưới:** floors, walls, stock, checkpoint/portal và spawn marker, hoặc dùng renderer Canvas kết hợp atlas. Tile 128×128; bốn bit mask theo thứ tự N=1, E=2, S=4, W=8. Block 0, ngang 10, dọc 5, góc mẫu 3, T mẫu 11, giao bốn phía 15, đầu mẫu 2. Đường bao chọn mask theo ô tường liền kề, không cần nhân bản tile cho tên gọi khác.
- **Atlas 1024²:** 33 sprite gồm 16 tư thế tĩnh từ bộ reference mới, bốn mẫu kệ, chín món và bốn điểm giao. Dùng rect và pivot từ store_atlas.json. Texture RGBA8 khoảng 4 MiB khi giải mã. Cổng mở/kích hoạt có PNG ngoài atlas.
- **Nhân vật:** Bốn bảng hướng trong Characters/00_reference là mẫu hiện hành. Frame và sprite sheet của thiết kế cũ đã được chuyển vào Thùng rác. Đợt 2 và Đợt 3 của bộ chuyển động mới chờ phê duyệt.
- Nhịp chạy trong trang duyệt nhằm soi tư thế. Khi tích hợp, có thể lấy mẫu/điều chỉnh tốc độ vòng bước theo 120 ms đi bộ hoặc 80 ms tăng tốc trên mỗi lệnh. Animation không tự phát lệnh, không đổi khoảng cách một ô, không cộng bước. Pause hoặc giảm chuyển động dùng đúng quy tắc GDD. Không nạp đồng thời toàn bộ ảnh rời và sheet.
- **UI:** dùng bề mặt primary/secondary/direction làm nền dùng chung. Play, Continue, Resume, Restart, Home, Settings, Back, Next Level, Confirm, Cancel và Exit là kết hợp bề mặt, icon và chữ thật. Các trạng thái normal/pressed/disabled/selected có ảnh; nếu đổi chiều rộng dùng nine-slice hoặc vẽ lại đường biên thay vì kéo góc. Bề mặt direction dùng chung bốn hướng, chọn icon xoay tương ứng. IC nhạc có thể dùng cho mở rộng; mockup Settings chỉ hiển thị âm nền chung.
- **VFX:** ảnh VFX là một khung nguồn; ánh sáng, opacity, dịch chuyển, góc soi và thời gian hết hạn lấy từ engine. Vùng nhìn tối đa ba ô và tia pin bị kệ chặn theo ma trận. Puddle chỉ là lớp dưới vật thể, tồn tại 2.000 ms chơi. Không nhầm icon đèn công cụ ca 2 với món đèn pin của ca 3.
- **Âm:** WAV PCM16 mono 44,1 kHz có thể dùng trực tiếp với trình phát tương thích; chuyển AAC-LC nếu cần giảm bundle sau khi đo loop. Chime loa kết ca đi cùng phụ đề; thoại tiếng Việt thu giọng thật là hạng mục có thể bổ sung. Haptic được gọi qua hệ điều hành.
- **Launcher:** app_icon.png 1024² dùng làm master để công cụ build xuất theo từng nền tảng. Biểu trưng, ảnh nền và ảnh mockup đã có độ phân giải bàn giao riêng.
- **Nội dung và tài liệu:** thư mục mockup, preview, các ảnh frame rời được giữ để duyệt và chọn pack. Chỉ đưa nhóm đã chọn vào bundle, tránh đóng gói cả catalog. Mọi con số HUD trong ảnh là dữ liệu minh họa.

## Dựng lại bản xuất

Hai tệp render trong 11_source_files dùng Python, Pillow, font Segoe UI của Windows và ma trận từ GDD bên cạnh thư mục Assets. render_assets.py tạo cả ảnh và manifest; build_preview.py nhúng manifest vào index.html để dùng offline. Chạy lại trên bản sao nếu muốn giữ các tệp xuất đã bàn giao. Bộ dựng chỉ phục vụ sản xuất hình và tài liệu.
