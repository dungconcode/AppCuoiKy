# Joystick của Midnight Checkout

## Điều khiển

Giữ và kéo joystick ở góc dưới trái. Trục mạnh hơn chọn một hướng. Vùng chết và khoảng giữ hướng giúp tránh đổi hướng liên tục khi kéo chéo. Kéo nhẹ để đi, kéo xa để chạy. Thả tay dừng tại vị trí hiện tại và đưa núm về tâm trong 100 ms. Có thể giữ đèn pin bằng ngón khác rồi kéo joystick để ngắm. Vuốt trên mê cung vẫn đi một ô.

`GridMotion` tiến bằng thời gian giữa các frame. Mỗi đoạn nối hai tâm ô kề có lối đi. Nhân vật có thể quay ngược ngay giữa đoạn. Nếu giữ hướng rẽ hợp lệ khi ít nhất 60% ô chỉ vị trí của Linh nằm trên hàng hoặc cột có cửa rẽ (cách tâm tối đa 0,4 ô), bộ điều khiển căn Linh theo trục trước rồi mới rẽ. Chỉ khi đến tâm ô mới, engine mới xác nhận một bước, xử lý vật phẩm, cửa và lưu theo tọa độ lưới. Vị trí lẻ được giữ khi dừng và tạm dừng trong màn chơi. Mở lại ứng dụng khôi phục tới ô gần nhất đã được xác nhận.

Walk và Run dùng tạo hình tĩnh bốn hướng có sẵn, với nhịp bước thủ tục kéo theo quãng đường. Màn thua và thắng sử dụng giao diện kết quả hiện hành.

## Tệp

| Đường dẫn tương đối | Nội dung |
|---|---|
| `lib/ui/board/grid_motion.dart` | Tốc độ Walk 4 ô/s, Run 6 ô/s, vùng chết 15%, ngưỡng Run 70%, ngưỡng căn góc 60% (tối đa 0,4 ô) và kích thước joystick mặc định 28% cạnh ngắn. |
| `lib/ui/widgets/virtual_joystick.dart` | Pointer, joystick nhiều ngón và chuyển động của núm. |
| `lib/ui/widgets/gameplay_controls.dart` | Ghép joystick với đèn, tăng tốc và chờ. |
| `lib/ui/screens/gameplay_screen.dart`, `lib/ui/board/maze_board_painter.dart` | Đồng bộ frame, vị trí lẻ, hướng mặt và nhịp bước. |
| `lib/ui/screens/outcome_and_settings_screens.dart`, `lib/ui/shift_pages.dart` | Cập nhật hướng dẫn điều khiển. |
| `assets/ui/joystick/`, `pubspec.yaml` | Năm lớp PNG RGBA và khai báo bundle. |
| `test/ui/grid_motion_test.dart`, `test/ui/midnight_ui_test.dart` | Test chuyển động và thao tác. |
| [joystick-preview.png](joystick-preview.png) | Preview ghép các lớp joystick. |

## Kiểm thử

Bộ test Flutter kiểm hành lang 10 ô ở bước thời gian 30/60/120 FPS, dừng và đảo hướng giữa ô, căn rẽ sớm 0,2 ô và muộn 0,15 ô, chặn kệ khi nhảy thời gian, giữ hướng quanh góc 45 độ, kéo ra ngoài vùng núm, ngắm đèn bằng hai ngón, và bố cục trên năm kích thước màn hình. Kết quả các tỷ lệ và FPS là test mô phỏng. Kiểm tra Android trực tiếp trên AVD Pixel 7 x86_64. Chưa kiểm trên máy Android thật, tablet thật hoặc iOS.

**Kết quả** · 36 bài test đạt. Build APK debug x86_64 và cài thành công trên Pixel 7, Android 17 (API 37).

[Ảnh gameplay trên Pixel 7](evidence/ui/joystick-pixel7.png) · Ca 1, giữ joystick sang phải khoảng 105 ms rồi thả. Linh dừng giữa hai ô. HUD vẫn giữ 44 bước vì chưa tới tâm ô kế.
