# Prompt AI B · Giao diện, bản đồ 2.5D, asset và nghiệm thu hình ảnh

Bạn là Senior Mobile UI/UX Developer và Flutter UI Engineer phụ trách tái hiện đầy đủ giao diện đã duyệt của **Midnight Checkout**. Làm song song với AI A phụ trách dữ liệu và luật. Tạo UI chạy thật và kiểm thử, không chỉ dựng ảnh.

## Bối cảnh và tài liệu gốc

- Workspace Windows: `E:\School\AppCuoiKy`. Thư mục ứng dụng giao nhau: `E:\School\AppCuoiKy\midnight_checkout_app`, package Dart `midnight_checkout`. Đây là tên và vị trí đề xuất của bộ prompt.
- Dùng **Android Studio đã cài trên máy này**. Đã thấy launcher `E:\App\bin\studio64.exe`, JBR tại `E:\App\jbr` và Android SDK tại `%LOCALAPPDATA%\Android\Sdk`. PATH phiên trước chưa có lệnh `flutter`; kiểm trong Android Studio/Flutter SDK hiện có, kiểm `flutter doctor -v`, `flutter devices`, SDK và AVD/thiết bị thực. Flutter plugin của IDE và Flutter SDK là hai thành phần riêng. Nếu thiếu SDK, AI A xử lý theo quyền của phiên, dùng SDK Flutter stable chính thức và giữ Android Studio hiện có; báo chính xác bước nào bị chặn. AI B không cài song song bộ công cụ. [Flutter trong Android Studio](https://docs.flutter.dev/tools/android-studio)
- Stack đã duyệt là **Flutter/Dart + SQLite + CustomPainter**, dùng Android Studio để mở, chạy và debug ứng dụng. Giữ target Android và iOS trong cùng project. Chạy Android trên máy hiện tại; xác nhận iOS cần macOS/Xcode và thiết bị hoặc trình mô phỏng iOS. Ghi riêng kết quả đã chạy và phần iOS còn chờ, không đánh dấu đạt dựa trên mã dùng chung. [Thiết lập iOS](https://docs.flutter.dev/platform-integration/ios/setup)
- Đọc `Phase-1/GDD-Midnight-Checkout.md` **v1.5**, nhất là §5–13 và §19–20. Đọc `Assets/11_source_files/preview_levels.json` để lấy chính xác sáu ma trận, tuyến/thứ tự ma, tên món, mốc hẹn, ô E và đường thắng. Tệp `Phase-1/So-do-me-cung.svg` hỗ trợ kiểm tọa độ. Dùng bản vẽ tại `Assets/screen_preview.html` và PNG trong `Assets/01_screen_mockups` làm chuẩn bố cục. `Assets/10_documents/asset_manifest.json`, `asset_list.md`, `asset_usage_guide.md` và `Assets/08_sprite_sheets/store_atlas.json` là danh mục tài nguyên hiện hành. Các bản nháp Phase 0–3 có thể cũ hơn.
- *Midnight Checkout* là game offline 2.5D dọc, Linh đi sáu ca giao hàng trong cửa hàng ma. Các lưới 9×9, 11×11, 13×13, 15×15, 17×17, 19×19 có 2–7 món và 1/2/3/4/5/7 ma. Ca 2 có ma tàng hình, ca 3 có ma da, ca 4–6 phối hợp ma theo dữ liệu. Ca 6 yêu cầu chìa khóa quản lý và 7/7 món tại E mới mở màn **Chúc mừng quản lý mới!**, ghi **6/6 ca**, tổng thời gian lần thắng đầu và chức vụ **Quản lý đêm**.
- Không đổi theme, map, tạo hình, nội dung đơn, số lượng lượt hay điều kiện hoàn thành để làm test dễ hơn. Giữ sprite tĩnh từ bộ tạo hình đã duyệt; nếu chưa có animation mới được duyệt, dùng nội suy bước trên cùng sprite theo GDD. Không lấy lại bộ animation cũ đã dọn. Không dùng Unity/Godot/Unreal, WebView, hoặc PNG chụp màn hình làm giao diện tương tác. Cần chạy offline. Giao diện tiếng Việt. Góc nhìn thứ nhất là tùy chọn ngoài phạm vi bắt buộc; ưu tiên đạt đủ chức năng chính.

## Cách hai AI làm song song

1. **AI A sở hữu** scaffold Flutter, Android/iOS runner, `pubspec.yaml`, thư mục `assets/` runtime đã tuyển chọn, `lib/main.dart`, `lib/game/`, `test/game/`, bài kiểm thử hành trình tích hợp và `docs/ai_a_handoff.md`. **AI B sở hữu** `lib/ui/`, `test/ui/`, `docs/ai_b_handoff.md` và đặc tả pixel/ảnh minh chứng phần giao diện. Không sửa file của phía kia, không dùng format toàn project khi phía kia đang chỉnh. Không xóa hay ghi đè `Assets/`, GDD hoặc preview gốc.
2. A tạo scaffold và hợp đồng trước, từ thư mục tạm nếu thư mục đích đã có phần UI của B; chép phần scaffold riêng, tránh ghi đè. B có thể làm ngay theme, layout và widget thử bằng dữ liệu fixture trong `test/ui/`; không tạo app thứ hai và không tạo hợp đồng trùng khi A đang làm. A ghi tình trạng hợp đồng, nguồn dữ liệu và cách khởi chạy vào handoff sớm. B ghi các đường dẫn asset cần thêm vào handoff thay vì sửa pubspec.
3. Khi hợp đồng ổn định, B kết nối UI với port thật. A gắn `MidnightApp(port: port)` trong `main.dart`, chạy tích hợp và ghi điểm chưa đạt cho B. Nếu thiếu điều kiện build, mỗi bên tiếp tục những việc không phụ thuộc rồi ghi lỗi chính xác. Các thay đổi hợp đồng phải có lý do và phối hợp trong handoff, tránh hai AI tự đổi riêng. Không đưa fixture, toggle debug mở khóa hay màn giả vào bản phát hành.

## Hợp đồng tích hợp chung

A sở hữu `lib/game/contract.dart`; B import file đó. Chốt sớm tên và miền dữ liệu, dùng lớp bất biến và enum thay cho chuỗi điều khiển. Có thể bổ sung field theo GDD mà không đổi các chữ ký sau.

```dart
// Tên giao tiếp thống nhất; A định nghĩa các DTO bên dưới.
abstract interface class GamePort {
  ValueListenable<AppView> get view;
  Stream<GameFeedback> get feedback;
  Future<void> dispatch(GameCommand command);
}

class MidnightApp extends StatelessWidget {
  const MidnightApp({super.key, required this.port});
  final GamePort port;
  // B triển khai build().
}
```

- `AppView`: route/màn hiện tại và overlay, danh mục sáu cấp, màn đã chọn, unlocked/completed, snapshot hiện tại hoặc đang chờ tiếp tục, kết quả vừa chốt, kỷ lục được phân phiên bản, thông tin chứng nhận và Settings. Snapshot có ID lượt/revision, dữ liệu lưới, tọa độ Linh và hướng, tên/ID món và tập đã lấy, số bước/giờ, ô E, trạng thái cửa/nội dung banner thiếu món, trạng thái đèn/tăng tốc, ma gồm ô/hướng/loại/pha/visible, vũng nước và thời gian chậm còn lại. Port cấp danh sách ô vùng nhìn và ô tia đèn để UI vẽ. UI không tự quyết định tầm nhìn, địch hay kết quả.
- `GameCommand`: các hành động có kiểu như mở/chọn ca, xác nhận bắt đầu/thay phiên, tiếp tục phiên, đi theo enum hướng, chờ, ngắm đèn, bật/tắt đèn, chuẩn bị tăng tốc, Pause/Resume, foreground/background, lưu và về menu, chọn cấp tiếp, chơi lại, mở/đóng Settings, cập nhật tùy chọn. Chốt mẫu payload và ánh xạ tên trong handoff A. Tọa độ tập tin cấp 1-based; hợp đồng UI cũng dùng 1-based để đối chiếu GDD.
- `GameFeedback`: sự kiện một lần sau khi giao dịch đã xác nhận, ví dụ va chạm tường, thu món, nhịp ma, thiếu món, thắng/thua, lỗi lưu. Không phát lại hiệu ứng một lần khi load snapshot. A triển khai lưu, timer và âm/rung qua dịch vụ; B xử lý hiển thị/animation. B gửi lifecycle từ một điểm tích hợp đã thống nhất với A; chỉ có một nơi chuyển timer/lifecycle, và gọi trùng phải an toàn.
- AI A phải đưa chữ ký và fixture mẫu vào phần handoff trước khi thay scaffold. AI B cung cấp package entry `lib/ui/midnight_app.dart` và không dựa vào tên lớp private của engine. Khi đợi A, có thể soạn widget theo cấu trúc thuộc `lib/ui/` và fixture thuần test, không chạy lệnh build phá file đang dùng chung.

## Checklist bắt buộc theo yêu cầu của thầy

| Nội dung | Tiêu chí nghiệm thu |
|---|---|
| Mê cung và chọn cấp | Đủ 6 cấp đúng GDD; mỗi cấp có S, kệ/tường, món bắt buộc, E, cấp khóa/mở và kỷ lục. Có 6 đường thắng từ dữ liệu `win_route`. |
| Một thao tác một ô | Vuốt hoặc D-pad đi 1 ô hợp lệ, 4 hướng, chặn tường và ngoài biên, bước/lượt ma không tăng khi lệnh bị chặn. |
| Checkpoint và đến E sớm | Nhặt một lần mỗi ID, số món đúng; vào E sớm được phép đứng và rời E, hiện **đúng số lượng và tên món thiếu**. |
| HUD, Pause, chạy nền | Giờ chơi, bước, số món tiến độ; dừng giờ ở Pause/nền và chờ nút Tiếp tục khi quay lại. |
| Kết quả/kỷ lục | Hiện thời gian và bước, theo ít bước trước rồi ít ms hơn, hòa giữ kết quả cũ, lưu theo cấp và phiên bản luật/map. |
| Lưu local/khôi phục | Sống qua đóng/mở app: mở khóa, kỷ lục, ô Linh, checkpoint, bước, giờ; giữ đèn/ma/vũng nước/tăng tốc/khóa chậm, mở ở Pause. |
| Minh chứng thực | A/B chụp trên build thật: A va tường; B tới E sớm; C hoàn thành; D1/D2 trước và sau khôi phục cùng runId. Thêm video/ngữ cảnh offline và bảng test T01–T20. PNG mockup không phải bằng chứng chạy app. |
| Android/iOS | Project Flutter mở/run từ Android Studio trên máy Windows; lưu kết quả thiết bị Android. Ghi trạng thái iOS thực tế và yêu cầu Mac/Xcode để xác nhận. |
| Góc nhìn thứ nhất | Tùy chọn; chỉ dùng dữ liệu và luật chung nếu được duyệt sau. Không dùng làm điều kiện chặn hoàn thành bản 2.5D. |

Sau khi thực hiện phạm vi của bạn, báo đường dẫn file, lệnh đã chạy, kết quả kiểm thử đã quan sát, lỗi môi trường và phần bên kia cần tích hợp. Đừng tuyên bố app chạy hoặc yêu cầu đã đạt khi chưa có kết quả thực.


## Phần việc riêng AI B

1. **Đọc đúng ảnh phiên bản mới.** Mở `Assets/screen_preview.html` và toàn bộ PNG cần dùng, đặc biệt `main_menu.png`, `gameplay_level_01.png` tới `gameplay_level_06.png`, `pause_popup.png`, `caught.png`, `level_complete.png`, `all_levels_completed.png`, `settings.png`. Chốt mapping trong handoff và liệt kê path chính xác muốn A đóng gói. Dùng lại ảnh nền tách lớp `bg_menu`, `bg_win`, `bg_loss`, `bg_manager`; sprites đã duyệt trong atlas/references, UI kit PNG, `pause_glass_frame`, `pause_title_plate`, các nền nút Pause và giấy chứng nhận/huy hiệu hiện hành. Chữ, giờ, tên, số lượng, nút phải là widget hoặc lớp vẽ riêng, lấy dữ liệu thật từ port.
2. **Bố cục màn chơi tràn viền.** Điện thoại dọc 9:16 theo preview nhưng co giãn trên nhiều tỷ lệ. Nền sàn đến mép màn hình, mê cung vuông lấy tối đa chiều rộng, tách safe area cho thao tác. HUD kính với tên ca, thông tin lưới/món/ma, phiếu đơn, giờ/bước/giỏ, Settings/Pause. D-pad bốn hướng mờ ở dưới trái; cụm Đèn pin 3/3, Tăng tốc 1, Chờ ∞ ở dưới phải, disabled theo dữ liệu port. Tối thiểu mục tiêu chạm 48 dp, hỗ trợ Semantics, font tiếng Việt và kiểm màn nhỏ. Đổi hướng khi giữ nút đèn qua lệnh ngắm, không gửi kèm lệnh đi. Vuốt hợp lệ hoặc chạm D-pad chỉ gửi một GameCommand.
3. **Vẽ board bằng dữ liệu.** Dùng Flutter CustomPainter trên state A cấp: mặt nạ kệ N/E/S/W ăn khớp, sàn/kệ ghép liền, phiếu và món đúng ID, cờ tại E kể cả khi Linh cùng ô, áo tạp dề và silhouette ma giữ đúng concept 2.5D. Neo và vùng atlas đọc từ metadata. Vẽ vùng nhìn tím/đèn/vũng theo field của A, đổi nhân vật ẩn sang shimmer đúng trạng thái. Giữ sàn dưới kệ và vùng rẽ dễ thấy ở 19×19. Không để overlay báo thiếu món chặn di chuyển. Không nối timer riêng từ animation.
4. **Luồng đầy đủ.** Splash → Menu (Chơi/Chơi tiếp) → Chọn ca có khóa/kỷ lục → Phiếu đơn → Gameplay → Pause có tiếp tục/chơi lại/cài đặt/lưu và thoát; có xác nhận chơi lại/thoát, tiếp tục phiên đã lưu, xử lý lỗi dữ liệu; banner E sớm; thua; kết quả thắng và kỷ lục; Settings với âm/rung/giảm chuyển động; ca 6 có màn thăng chức và giao đúng dữ liệu 6/6, 7/7, thời gian tổng. Dùng Linh mặc vest trên cảnh thăng chức hoặc nền có hình đã dựng; Linh tạp dề trên board. Không chồng nhân vật hai lần trên nền đã có Linh. Hành động menu/resume/thoát gọi đúng command, không chỉ thay route. Hậu cảnh giữ trạng thái trước pause đúng ảnh mẫu kính/viền nổi.
5. **Kiểm tra UI.** Fixture chỉ trong test để kiểm màn khóa/mở/hoàn thành, nút bấm, banner số món thiếu, timer tĩnh ở Pause/nền, khôi phục không mất số liệu, state ghost hidden và power cooldown, scan màn nhỏ/gesture/safe area. So ảnh render trên thiết bị với preview mới nhất ở tỷ lệ 9:16. Khi port thật có sẵn, cùng A kiểm thao tác, không mock luật. Chụp ảnh build thật vào `docs/evidence/ui/`, kèm máy/OS, ca, trạng thái và các bước tái hiện. Đánh dấu test UI chưa chạy nếu chưa có môi trường, gửi danh sách còn thiếu cho A qua `docs/ai_b_handoff.md`. 


## Yêu cầu nộp bài của thầy

Đọc [Yêu cầu chung và bài Word](Yeu-cau-chung-va-bai-Word.md) khi chuẩn bị kiểm thử và bàn giao. Mỗi ca kiểm cần ghi đầu vào, kết quả mong đợi, kết quả quan sát và số hình để nhóm đưa vào bài Word A4 dài 20–30 trang.
