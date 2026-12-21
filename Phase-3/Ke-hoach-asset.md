# Midnight Checkout · Kế hoạch asset 2.5D

**Phase 3 · Bản trình duyệt**  
[Danh mục chi tiết 75 mục, lọc theo 11 nhóm (CSV)](Danh-muc-asset.csv) · [GDD](../Phase-1/GDD-Midnight-Checkout.md) · [Hướng mỹ thuật đã chọn](../Phase-2/Art-direction.md) · [Sơ đồ mê cung theo GDD](../Phase-1/So-do-me-cung.svg)

## Khối lượng cần phê duyệt

Đề xuất **31 hình nguồn cho thế giới game**, đóng chung một atlas, **1 mẫu biểu tượng ứng dụng** và **7 clip âm thanh**. Các giao diện, vật liệu sàn, khung kệ, vùng nhìn và chuyển động theo lượt dùng Flutter widget/Canvas. Bảng CSV là danh mục đầy đủ: mỗi hàng có ID, tên file/điểm vẽ, công dụng, thông số, số lượng, góc nhìn, pivot, alpha, animation, frame, phạm vi tái sử dụng, ưu tiên và prompt khi phù hợp.

| Nhóm | ID | Khối lượng dự kiến |
|---|---|---|
| 1. Character Assets | CH01–CH04 | 4 nhân vật × 4 hướng = 16 hình |
| 2. Environment Assets | EN01–EN03 | 2 bộ hàng × 2 trục = 4 hình; 1 mặt tiền vẽ Canvas |
| 3. Wall & Floor Tiles | TL01–TL04 | 4 thành phần Canvas cho sàn, kệ, biên và S |
| 4. Checkpoint Assets | CP01–CP08 | 8 hình cho 9 vị trí món qua 3 ca |
| 5. Exit Gate Assets | EX01–EX03 | 3 hình tương ứng 3 điểm giao |
| 6. Background Assets | BG01–BG02 | 2 nền dựng khi hiển thị |
| 7. UI Assets | UI01–UI12 | 12 thành phần diện mạo/giao diện |
| 8. Icon Assets | IC01–IC17 | 16 ký hiệu vector runtime + 1 master launcher |
| 9. Animation Assets | AN01–AN04 | 4 chuyển động nội suy, 0 frame bitmap bổ sung |
| 10. VFX Assets | FX01–FX10 | 10 hiệu ứng/trạng thái Canvas |
| 11. Audio Assets | AU01–AU08 | 7 clip âm + 1 cấu hình rung dùng API hệ thống |

**Cách đọc.** Số lượng tính theo hình nguồn, clip hoặc thành phần tái sử dụng. Ký hiệu `{n,e,s,w}` tách thành bốn tên file, mỗi file một góc hướng tĩnh. Chữ “1/hình” là một pose tĩnh; bốn hướng không phải bốn frame đi bộ. Tên dạng `file.dart#thanh_phan` là địa chỉ triển khai dự kiến, không phát sinh file hình. Các giá trị UI @1× ứng với khung tham chiếu 360×640; khi triển khai đổi theo dp và safe area. Pivot chuẩn hóa từ góc trái trên; pivot chân sprite đặt tại tâm ô đích. P0 cần để đọc/chơi/kiểm thử bản cốt lõi, P1 hoàn thiện bầu không khí, kể chuyện hoặc phản hồi. Cả hai thuộc phạm vi lập kế hoạch. Góc nhìn thứ nhất là mở rộng của GDD, không đưa bộ model 3D riêng vào ngân sách này.

## Vật thể cần ảnh và phần nên vẽ trực tiếp

- **Ảnh render trước** dành cho hình có khối hoặc chất liệu thật sự giúp nhận diện: Linh, ba loài ma, cụm hàng ngang/dọc, tám món và ba điểm giao. Giữ camera trực giao cao khoảng 65° so với sàn và ánh sáng trái trên cho cả bộ. Chỉ xoay vật thể trước khi render từng hướng; tránh lật cả ánh sáng và thẻ tên. Thân nhân vật không vượt 82% chiều rộng và 88% chiều cao ô. Dùng render tham chiếu đã duyệt để khóa kiểu tóc, tạp dề, giỏ và màu trước khi làm các hướng còn lại.
- **Kệ dài** dùng TL02 ghép vùng tường theo bốn cạnh. Trước hết tô nền liên tục cho toàn cụm. Cạnh giữa hai ô kệ cùng cụm bỏ đường viền; cạnh tiếp giáp sàn mới vẽ mép kim loại, cạnh hướng nam có chân kệ ≤15% chiều cao ô. EN01/EN02 chỉ phủ hàng bên trong thân. Trục ngang/dọc dùng bản render tương ứng. Góc L, T và giao bốn phía ghép phần thân bằng mặt nạ Canvas, chia vùng hàng thành các nhánh có clip, không chồng hàng ở tâm. Cách này xử lý cả đầu kệ cụt và ô đơn. Bóng nằm trọn ô tường. Hai dãy cột 5 và 9 của ca 3 là mẫu kiểm đường nối, góc khuất và chiều rộng lối đi.
- **Vật phẩm và cửa** tách hình khỏi trạng thái. ①–④ lấy từ ID trong *từng cấp*, không in vào texture. Ví dụ CP02 là chai nước mã ② ở ca 1 nhưng là nước suối mã ④ ở ca 3. Gán FX03 và IC10 khi đã nhận; khi khôi phục chỉ dựng trạng thái tĩnh. EX01–03 nhận chung IC08, IC09 và đèn sẵn sàng FX05. Khi Linh đứng lên cửa sớm, cờ còn hiện ở góc ô.
- **UI** dùng văn bản thật, số có độ rộng ổn định và font hệ thống hỗ trợ dấu tiếng Việt. Chuẩn chạm tối thiểu 48×48 dp. D-pad dùng cùng mũi tên xoay bốn hướng; IC12 có thể gọi lại path IC01. Ưu tiên icon+chữ cho trạng thái khóa và đã dùng. Biểu tượng launcher lấy hình giỏ làm lõi. Khi xuất cho hệ điều hành dùng các kích thước do bộ công cụ nền tảng yêu cầu; một master được tính một lần.
- **Chuyển động** lấy tọa độ và hướng sau lượt từ GDD. Linh nội suy đúng một ô trong 120 ms, tăng tốc khoảng 80 ms; ma dùng cùng phép nội suy. Chờ, Va tường, Pause và Chơi tiếp không cần pose riêng. Dừng khi app xuống nền; bật giảm chuyển động thì hiển thị ngay ô và trạng thái đã chốt. Âm bánh xe ở ca 1 dùng cùng clip với khoảng phát ngắn hơn khi truy đuổi; giới hạn một nhịp cảnh báo nổi bật dù có ba ma. Cài đặt âm và rung độc lập.
- **Kể chuyện** dùng chữ thật và các vật thể sẵn có. Mặt tiền EN03 + Linh cho cảnh tuyển dụng; phiếu UI03/UI11 và thẻ trên ma cho các đoạn chuyển ca. Kết thua tái dựng cảnh vừa chơi dưới lớp camera BG02; dùng dáng Linh cùng dáng ma để mô tả mất hồn. Kết thắng dùng EX03, UI11 và tiếng loa AU07. Biển tuyển, lời thoại, thẻ người nhận và tên món thuộc dữ liệu tiếng Việt; chúng không cần tranh riêng từng câu.

## Phủ các màn và ngoại lệ

| Màn / sự kiện | Asset ghép lại |
|---|---|
| 01 Splash · 02 Menu | BG01, UI01–02, IC07/IC16; menu có thể dùng lại CH01. |
| 03 Chọn ca / phiếu đầu ca | UI03, UI09, IC08–10, tên món và thumbnail CP theo ID. |
| 04 Gameplay | CH, EN01–02, TL, CP, EX, UI04–05, FX01/03/04/05. |
| 05 Pause · 10 Continue Saved Game | Dùng snapshot của 04 bên dưới FX06 + UI06; khôi phục đúng hướng và vị trí, không phát lại âm nhận món. |
| 06 Early Exit | UI07, IC08, AU04. Số và tên món thiếu lấy từ phiếu; banner chừa đường điều khiển. |
| 07 Level Complete · 08 Best Results | UI08–09, IC05–06, IC10, AN03 và AU03; khóa/trống dùng chữ và IC09. |
| 09 Settings | UI10, IC13–15, AU08. Công tắc giảm chuyển động điều khiển nhóm AN/FX. |
| Tường/biên, thua, lỗi lưu | FX02/AU08 cho va; BG02 + AN04 + UI11 cho thua; UI06 có nút thử lại và thông tin phiên. |

## Cấu trúc thư mục dự kiến trong project

```text
art_source/                         nguồn sản xuất trên máy làm việc
  characters/                       CH01–04, PNG theo hướng
  environment/                      EN01–02 theo trục
  items/                            CP01–08
  exits/                            EX01–03
  branding/launcher_master.svg       nguồn cho icon bản cài
  audio_master/                     WAV PCM và ghi chú loop
assets/                             phần đóng gói chung vào ứng dụng
  atlases/store.png                 PNG RGBA 1024×1024 dự kiến
  atlases/store.json                ID, rect, pivot, sourceSize, hướng
  audio/ambience/                   fridge.m4a
  audio/sfx/                        scan, bell, missing, cart, printer (.m4a)
  audio/voice/                      call.m4a
  levels/                           ca_01.json, ca_02.json, ca_03.json theo GDD
lib/                                vị trí dự kiến của các thành phần runtime
  art/                              tile_painter, storefront_painter, backdrop_painter,
                                    effects_painter, icons, motion (.dart)
  ui/ui_components.dart             widget, theme, chữ và bố cục
  services/feedback.dart            âm và rung
  l10n/app_vi.arb                   tên, phiếu, thông báo và lời kể
android/app/src/main/res/            icon Android theo cấu hình build
ios/Runner/Assets.xcassets/          AppIcon cho iOS
```

Chỉ khai báo atlas, metadata, audio và dữ liệu cấp trong bundle chung. Giữ nguồn PNG rời, WAV, bản preview và tài liệu thiết kế ngoài danh sách tài nguyên runtime. Tệp dữ liệu cấp và chuỗi nội dung ở cây trên là phụ thuộc của asset, được quản lý riêng với danh mục vật thể.

## Ngân sách và điều kiện duyệt

| Hạng mục | Mục tiêu thiết kế | Cách kiểm ở giai đoạn sản xuất |
|---|---|---|
| Atlas | 23 hình 128² và 8 hình 96². Chừa mỗi cạnh 2 px chống lem, đùn màu mép vào gutter. Một atlas 1024² đủ cả khi xếp đơn giản 7×5 khung tối đa 132². | Kiểm đủ 31 rect, đúng pivot, alpha sạch ở nền sáng và tối, không lấy mẫu sang sprite kế. Dùng chung một texture xuyên ba ca. |
| Bộ nhớ ảnh | 1024×1024×4 = **4 MiB** cho một bản RGBA8 đã giải mã. Nếu giữ thêm một bản CPU và một bản GPU, riêng hai bản khoảng 8 MiB; mức thực tế phụ thuộc pipeline. | Đo khi vào ca 3, Pause, Resume và chuyển ca nhiều lần; giải phóng bản trung gian. Hạn chế mipmap khi kích thước hiển thị cố định. |
| Kích thước cài | Mục tiêu atlas PNG ≤1,5 MiB, audio mã hóa tổng ≤0,25 MiB, tổng media gameplay + metadata ≤2 MiB. Framework, launcher từng nền tảng và dữ liệu người chơi tính riêng. | So bundle release thực tế. Nếu atlas quá lớn, giản lược nhiễu bề mặt, thử WebP lossless có alpha trên hai máy đích và đo lại dung lượng **cùng** thời gian nạp. |
| Âm thanh | 7 clip mono, tổng thời lượng kế hoạch khoảng 13,23 s. Nếu giải mã toàn bộ thành PCM16/44,1 kHz, khoảng 1,11 MiB chưa kể buffer. | Nạp sẵn SFX ngắn, stream nền nếu bộ phát cho phép; kiểm loop không có khoảng hở ở biên codec, Pause/nền không còn tiếng. |
| Khả năng đọc | Đánh giá trên màn 360×640 ở ca 3 cùng 3 ma; thử thêm bản xám và giảm chuyển động. | Xác nhận đường đi một ô, mép kệ dài, bóng, hướng ma, ID món và cờ E còn rõ; không phát sinh sprite riêng vì một trạng thái HUD đổi. |

Các con số dung lượng là mục tiêu để phê duyệt. Phase 3 bàn giao bảng kê và thông số; việc sản xuất bắt đầu sau quyết định của bạn.


## Thay đổi theo GDD 1.1

CH02 chỉ dùng ca 1, CH03 cho cả hai ma ca 2, CH04 cho cả ba ma da ca 3. Bốn ảnh hướng mỗi loài vẫn đủ. IC17 và FX07–10 là năm mục mới vẽ runtime; vũng nước dùng một hình dạng tham số hóa cho mọi ô. CP08 vẫn là món đèn pin cần giao ở ca 3; nút soi IC17 là công cụ có sẵn ở ca 2. Kiểm bản ca 2 khi tắt tiếng: ma ẩn không lộ sọc ngoài tia và soi xuyên kệ không thành công. Ở ca 3 kiểm vũng dưới món/cờ, đọc nhãn Chậm ở màn nhỏ và khôi phục đúng phần thời gian còn lại. Ngân sách atlas và số clip giữ nguyên.
