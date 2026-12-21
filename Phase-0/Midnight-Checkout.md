# Đơn hàng sau nửa đêm · Midnight Checkout

**Bản duyệt Phase 0 — Topic 15: Mobile Maze and Route-Finding Game.** Game giải đố đường đi 2.5D trên điện thoại, chơi dọc, offline. [Xem concept gameplay](Midnight-Checkout.png).

## Ca đầu của Linh

23:59. Linh đứng trước một cửa hàng tiện lợi vẫn sáng đèn. Tấm biển trên cửa ghi “Chỉ tuyển nhân viên sau 0 giờ. Lương 30 triệu đồng/ngày. Thanh toán tại quầy sau ca.” Đúng nửa đêm, cửa mở. Máy in nhả thẻ tên của cô dù chưa ai hỏi cô tên gì.

Đơn đầu trông bình thường: một hộp cơm và một chai nước. Linh quét món thứ nhất, nghe tiếng bánh xe đẩy ở dãy bên cạnh. Trong gương cầu lồi, cô thấy chiếc xe tự trôi. Nhìn xuống lối đi, cô thấy một vị khách đang đẩy nó. Linh lùi vào sau kệ. Vị khách đi ngang, trên ngực đeo một thẻ nhân viên giống hệt thẻ của cô.

Qua ba đơn, Linh phát hiện những vị khách là các linh hồn mắc lại trong cửa hàng. Bất kỳ hồn ma nào bắt được nhân viên ca đêm sẽ được nhập vào thân xác người đó và bước qua cửa kính. Linh hồn của nhân viên bị giữ lại, trở thành vị khách cho ca sau. Khoản lương 30 triệu là mồi nhử để cửa hàng luôn tuyển được người thay thế.

**Kết thắng.** Trên đơn cuối, ô “người nhận” in tên Linh và mã giao ở cửa nhận hàng phía sau. Khi cô quét đủ hàng vào đúng máy, cửa nhận hàng mở cho người nhận đơn. Linh bước ra. Phía sau cô, máy tính tiền ở quầy trước vẫn nhắc: “Mời nhân viên quay lại nhận lương.” Cô đi tiếp. **Kết thua.** Trong kính giám sát, Linh thấy chính mình tháo tạp dề và đi ra ngoài. Cô chạy theo, cửa kính vẫn đóng. Người chơi có thể thử lại đơn hiện tại từ đầu.

## Ba đơn giao hàng

Mỗi cấp có một phiếu cố định. Mỗi món trên phiếu là một checkpoint. Điểm giao E được ghi từ đầu đơn. Giao cho khách, về quầy hay ra cửa nhận hàng đều dùng cùng một luật kết thúc. Thời gian hẹn là **mốc thưởng giao đúng hẹn**; quá mốc vẫn được hoàn tất đơn. Các mốc bên dưới là giá trị thử nghiệm, sẽ chỉnh sau khi đo trên điện thoại.

| Ca | Đơn và điểm giao | Thử thách | Hẹn |
|---|---|---|---|
| 1 · Khách không có bóng | ① Hộp cơm, ② chai nước → quầy thu ngân | 7×7, một ma đẩy xe qua hành lang giữa. Quầy ngay gần điểm đầu giúp người chơi học cách kiểm đơn thiếu. | 60 giây |
| 2 · Tiếng chuông tủ lạnh | ① Sữa, ② pin, ③ bánh mì → chuông nhận hàng số 2 | 9×9, hai ma tuần tra hai đoạn nối tiếp. Đường vòng phía dưới cho phép đổi thứ tự lấy món. | 90 giây |
| 3 · Người nhận mang tên Linh | ① Mì ly, ② khăn giấy, ③ đèn pin, ④ nước suối → cửa nhận hàng phía sau | 11×11, ba ma. Linh phải gom hàng hai bên cửa hàng và tính đường quay về cửa sau. | 120 giây |

Số trước tên món là **mã ô trên bản đồ**; mỗi đơn cần đúng một đơn vị mỗi món.

### Sơ đồ dùng để thiết kế và thử

S bắt đầu, E điểm giao/lối ra, # tường hoặc kệ chắn, dấu chấm là ô đi được. Tọa độ tuần tra dưới đây đếm hàng, cột từ 1, gồm cả viền. Mỗi ma đi từ đầu tới cuối đoạn thẳng rồi quay lại, khởi đầu ở đầu đoạn và nhìn theo chiều đi.

**Ca 1**
```text
#######
#S.E..#
#.###.#
#1....#
#.###.#
#...2.#
#######
```
Tuyến ma: (4,4) ↔ (4,6).

**Ca 2**
```text
#########
#S..#..1#
#.#.#.#.#
#2#...#.#
#.###...#
#...#.#E#
###.#.#.#
#3......#
#########
```
Tuyến ma: (5,6) ↔ (7,6) và (2,6) ↔ (4,6).

**Ca 3**
```text
###########
#S..#....1#
#.#.#.###.#
#.#...#...#
#.###.#.#.#
#2....#.#3#
###.#...#.#
#...#.###.#
#.#.#...#.#
#4..#..E..#
###########
```
Tuyến ma: (2,6) ↔ (2,8) và (3,6) ↔ (5,6) và (4,8) ↔ (6,8).


## Điều khiển, giao hàng và ma

- **Vuốt hoặc bấm một hướng = đúng một ô.** Kệ, tủ lạnh, tường và viền chặn di chuyển. Ô bị chặn nháy cạnh, không tăng bước hoặc làm ma tiến lượt. Đứng vào ô lấy hàng cạnh kệ sẽ gạch đúng một dòng khỏi phiếu; quay lại không đếm thêm.
- **Giao đơn.** Vào E khi thiếu món vẫn là một bước hợp lệ. Hiện “Còn thiếu N món” và tên món, người chơi rời E để lấy tiếp. Khi đủ hàng và đứng vào E, chốt thời gian, kết thúc lượt, cập nhật kỷ lục và mở cấp tiếp theo.
- **Né và cắt đuôi.** Ma tuần tra một ô sau mỗi bước đi bộ hoặc lệnh Chờ. Tầm nhìn thẳng ba ô, bị kệ chắn; vệt sọc trên nền báo hướng nhìn. Bị thấy thì ma đuổi về vị trí Linh. Rẽ khuất kệ khiến ma chỉ còn biết ô cuối đã thấy. Đến đó, nếu không thấy Linh, ma trở về tuyến. Chạm cùng ô hoặc đổi chỗ đối đầu thì mất hồn. Nút Chờ tiêu một lượt địch nhưng không tính bước di chuyển. Khi người chơi suy nghĩ, ma giữ nguyên vị trí; thời gian chơi vẫn trôi.
- **⚡ Tăng tốc.** Một lần mỗi đơn. Bấm để chuẩn bị, rồi tự chọn hướng cho từng bước tiếp theo. Trong hai bước hợp lệ kế tiếp, ma đứng ở bước đầu và tiến ở bước thứ hai. Va tường không tiêu lượt chạy. Tầm nhìn và tiếp xúc vẫn kiểm tra từng ô. Công dụng là vượt giao lộ và rẽ sau kệ.
- **Giao diện.** Trên cùng là thời gian đã chơi, số bước, số món đã lấy/tổng, Pause. Giữa là sơ đồ cửa hàng có Linh, ma, biểu tượng món và biển điểm giao. Bên dưới có phím hướng, Chờ và ⚡. Kệ có mặt trên và bóng cạnh; màu cùng hình dạng giúp phân biệt vùng nhìn của ma, ô lấy món và ô giao.
- **Chọn ca và kết quả.** Ban đầu chỉ mở ca 1. Mỗi thẻ cấp ghi đơn, điểm giao, trạng thái khóa và kỷ lục. Chỉ lượt thắng được xếp hạng: ít bước hơn đứng trước, bằng bước thì so thời gian thực chơi đến mili giây, hòa cả hai giữ bản cũ. Kết quả hiện bước, thời gian, đúng/trễ hẹn và kỷ lục riêng của cấp.

## Lưu phiên offline

Sau mỗi lượt được xác nhận, ghi một snapshot có phiên bản gồm cấp và đơn đang chơi, tọa độ Linh, tập ID món đã lấy, bước, thời gian tích lũy, lượt/chế độ ma, tọa độ, hướng, nhịp tuần tra, ô cuối thấy Linh của từng ma và số bước tăng tốc còn lại. Lưu cả cấp đã mở và kỷ lục. Khi thắng, ghi kết quả, mở cấp và đóng phiên trong cùng một giao dịch để mở app lại không tính hai lần.

Pause hoặc đưa app xuống nền chốt thời gian bằng đồng hồ đơn điệu, dừng cả địch và bộ đếm. Khi mở lại, hiển thị trạng thái đã lưu và chờ bấm Tiếp tục. Nếu tiến trình bị ngắt đột ngột, dùng snapshot đã ghi gần nhất; để bảo toàn thời gian hiển thị khi người chơi đứng suy nghĩ, ghi bổ sung ở mỗi giây hiển thị.

## Minh chứng dự kiến cho báo cáo

Dùng ca 1. Các thao tác là kịch bản chụp trên bản chạy sau này. Các đường dưới đây đã được kiểm tra trên ma trận ở mức thiết kế với tuyến tuần tra, tránh cả vùng nhìn trước và sau khi ma bước.

| Ảnh | Thao tác | Kết quả cần thấy |
|---|---|---|
| Xuyên tường | Từ S bấm lên | Linh vẫn ở (2,2), 0 bước, 0/2 món. |
| Đến E quá sớm | Từ S bấm phải hai lần | Ở (2,4), 2 bước, hiện “Còn thiếu 2 món: hộp cơm, chai nước”; có thể rời quầy. |
| Trước/sau khôi phục | Lượt mới, từ S xuống hai ô lấy hộp cơm, Pause, chụp, đóng/mở app | Hai ảnh khớp (4,2), 2 bước, 1/2 món, thời gian, vị trí và hướng ma. Bấm Tiếp tục mới chạy lại đồng hồ. |
| Giao thành công | Từ S đi ↓↓↓↓→→→←←←↑·↑↑↑→→ (· là Chờ) | Đủ 2/2, giao được tại E, 16 bước, hiển thị thời gian, kỷ lục và mở ca 2. |

## Công nghệ và phạm vi

**Đề xuất Flutter/Dart trong Android Studio**, Android và iOS dùng chung bản đồ, luật, UI, bộ vẽ CustomPainter và lớp lưu SQLite. Chọn 2.5D bằng ô vuông, mặt kệ và bóng cạnh để giữ đường đi dễ đọc. Một kiểu ma với nhiều tuyến, ba bản đồ cố định, một màn chơi tái sử dụng và vật phẩm đóng gói sẵn giúp giảm lượng mã, asset và ngữ cảnh cần trao đổi. Android Studio dùng được trên Windows cho phần phát triển; bản iOS cần build và kiểm thử trên macOS có Xcode. [Flutter trong Android Studio](https://docs.flutter.dev/tools/android-studio) · [Thiết lập iOS](https://docs.flutter.dev/platform-integration/ios/setup)

**Nếu môn ưu tiên Kotlin**, Kotlin Multiplatform + Compose Multiplatform có thể dùng chung luật và giao diện Android/iOS. Kotlin + Jetpack Compose thuần Android chỉ cung cấp bản Android. Góc nhìn thứ nhất là mở rộng sau: đọc cùng ma trận, túi hàng, tọa độ, trạng thái ma và bộ xử lý bước đi; chỉ đổi cách vẽ. [Compose Multiplatform](https://kotlinlang.org/compose-multiplatform/) · [Jetpack Compose](https://developer.android.com/compose)
