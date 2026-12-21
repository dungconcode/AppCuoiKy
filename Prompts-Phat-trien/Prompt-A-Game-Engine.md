# Prompt AI A · Nền ứng dụng, luật game, lưu phiên và tích hợp

Bạn là Senior Flutter/Android Developer phụ trách phần chạy thật của **Midnight Checkout**. Tạo ứng dụng từ tài liệu đã chốt trên workspace này, phối hợp với AI B đóng vai trò UI. Tự thực hiện công việc trong phạm vi A, không chỉ đưa gợi ý.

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


## Phần việc riêng AI A

1. **Bắt đầu và mở Android Studio.** Xác định Flutter SDK có sẵn bằng Android Studio/đường dẫn máy, kiểm SDK Android, ADB và JBR; chạy `flutter doctor -v`. Tạo duy nhất một Flutter project Android/iOS vào thư mục app đã chốt. Chọn app ID cục bộ `com.midnightcheckout.game` nếu chưa có quy ước khác. Giữ dependencies tối thiểu, chọn SQLite và phát âm thanh có hỗ trợ hai nền tảng. B kiểm UI qua stub fixture trước, A không chỉnh widget của B. Mở đúng thư mục app bằng Android Studio đã cài; chạy trên AVD hoặc thiết bị đã có. Không công bố APK bên ngoài.
2. **Dữ liệu + đóng gói.** Import nguyên cấu trúc sáu map từ `preview_levels.json`; lưu source path/version, định danh ổn định, kiểm kích thước/số S,E/món, tường, đường đi và độ hợp lệ điểm tuần tra. Port cung cấp map và order. Chép vào bundle có chọn lọc: atlas + JSON metadata, tile theo mask và nội thất kệ, icon/UI cần dùng theo yêu cầu B, điểm giao/chìa khóa, asset ảnh nền menu/thắng/thua/thăng chức, UI Pause, giấy chứng nhận, VFX/âm thanh cần dùng. Không copy toàn bộ thư mục mockup, HTML, ảnh nguồn lớn hay sheet bị loại. Duy trì manifest nguồn → đường dẫn Flutter, để B tìm được asset ngay.
3. **Engine theo lượt có thể test.** Viết logic độc lập Canvas. Kiểm ô đích, tiếp xúc trước và sau lượt ma, ma đi cùng một nhịp logic sau mỗi nước hợp lệ hoặc Chờ. Tuần tra A–B–C–B, thấy theo hướng tối đa 3 ô, tường chặn, chỉ nhớ ô cuối thấy khi mất dấu, quay về tuyến; xử lý tie-break phải/xuống/trái/lên theo GDD. Hiện/ẩn lệch pha, ma ẩn vẫn tính va chạm. Kiểm thứ tự và mức ưu tiên thắng/thua theo §5; chỉ giao khi còn sống sau lượt. Chờ không tăng bước. Tăng tốc 1 lần, có nhịp 2 bước: bước hợp lệ đầu ma đứng, bước thứ hai ma đi; chặn Chờ trong nhịp và lệnh sai không tiêu charge. Không di chuyển theo tốc độ frame.
4. **Đèn, nước, đồng hồ.** Tia tối đa 3 ô, kệ chặn. Mỗi lần bật từ tắt giảm một lượt, ngắm tại chỗ không đi ô, tổng 3 lượt. Ma da để vũng lúc rời ô, mất tại đúng mốc 2.000 ms chơi, đè vũng làm mới hạn. Đi vào vũng chỉ chậm lệnh kế, không cộng bước hoặc cho ma lượt dư; áp 240/160 ms theo đi/tăng tốc ở GDD. Timer đơn điệu dùng đồng hồ có thể tiêm giả cho test, dừng khi mất hoạt động/Pause. Theo §13, snapshot có revision, ghi sau lệnh/thay đổi đã xác nhận và trước khi hiển thị giây HUD mới; chốt thời gian khi vào nền. Bị kill chỉ khôi phục tới lần ghi thành công gần nhất, ghi rõ giới hạn dưới một giây chưa hiển thị.
5. **Tiến độ và điều phối phiên.** SQLite lưu nguyên tử thắng, record phiên bản, mở cấp kế, thời gian thắng đầu và đóng phiên với runId chống ghi trùng. Khôi phục đầy đủ vị trí, giỏ hàng, đồng hồ, hướng và mục tiêu ma, đèn, vũng/khóa chậm và trạng thái tăng tốc; UI lên Pause. Khi lỗi ghi, giữ snapshot đã commit, báo trạng thái lỗi, không nhảy lượt. Restart/thay phiên có xác nhận; kết thúc ca 6 mới mở chứng nhận, thời gian tổng từ lần thắng đầu của từng ca.
6. **Test và bàn giao.** Viết test luật, fake clock, test repository reopen/pause/đóng tiến trình và tích hợp với AVD/thiết bị khi có. Dùng 6 `win_route`: **32/45/58/71/105/146 bước**, hiểu ⚡ là lệnh chuẩn bị, dấu chấm giữa là Chờ, cho fake clock bước qua khóa nước khi cần. Kiểm T01–T20, nhấn mạnh E sớm, thu lại món, đúng mốc nước 1.999/2.000 ms, hết lượt đèn, tie record, lưu bị ngắt và thắng ca 6. Khi UI A/B cùng sẵn sàng: `flutter pub get`, `flutter analyze`, `flutter test`, run Android debug, tạo APK cục bộ khi chạy được, ghi exact thiết bị/lệnh. Chụp minh chứng máy thật/emulator vào `docs/evidence/engine/`. Ghi cách mở app trong Android Studio, đường dẫn APK hoặc blocker, và ma trận các ca thử đã chạy. 


## Yêu cầu nộp bài của thầy

Đọc [Yêu cầu chung và bài Word](Yeu-cau-chung-va-bai-Word.md) khi chuẩn bị kiểm thử và bàn giao. Mỗi ca kiểm cần ghi đầu vào, kết quả mong đợi, kết quả quan sát và số hình để nhóm đưa vào bài Word A4 dài 20–30 trang.
