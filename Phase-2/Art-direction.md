# Midnight Checkout · Duyệt mỹ thuật và UI/UX

**Phase 2 · Đã chọn phương án B: 2.5D với sprite render sẵn.**  
[Mở bản duyệt giao diện hiện tại](../Assets/screen_preview.html) · [Đối chiếu GDD](../Phase-1/GDD-Midnight-Checkout.md)

## Dãy kệ và các góc khuất

Ở ca 3, dãy kệ dọc tại cột 5 kéo từ hàng 7 tới hàng 10; dãy ở cột 9 kéo từ hàng 4 tới hàng 8. Mép kim loại và chân kệ chạy liên tục giữa các ô tường kề nhau. Tại chỗ gấp chữ L, chỉ hai mặt tiếp giáp lối đi mới có viền nổi. Nhìn từ trên, Linh phải chạy hết dãy rồi vòng qua đầu kệ để sang lối bên kia. Kệ thực phẩm khô dùng cụm bao bì ấm, kệ lạnh dùng vạch sáng xanh. Bóng và hàng hóa nằm trọn trong ô chắn, giữ rõ ngã rẽ và tầm nhìn của ma.

[Tranh gameplay kệ dài](B-ca3-concept.png) · [Sơ đồ mê cung theo GDD](../Phase-1/So-do-me-cung.svg)

## Hai cách nhìn cùng một cửa hàng

**A · 2D Flat Art — phiếu giao hàng.** Người chơi đọc màn hình như đọc một tờ phiếu in hai mặt. Nền giấy ấm, chữ mực xanh, kệ là mảng đặc, sàn là khoảng sáng. Linh, món và cửa giao đều nhận diện được bằng đường bao khi thu về cỡ một ô. Chất kinh dị đến từ việc bóng khách đổi hướng giữa một bố cục vốn rất trật tự.

**B · 2.5D — cửa hàng dưới đèn lạnh.** Linh và hàng hóa có khối, kệ có cạnh trên và cạnh trước, ánh đèn cùng chiếu từ trái trên. Biển điểm giao và giỏ hàng có sắc ấm giữa nền xanh lạnh. Camera trực giao đặt cao; trục hàng/cột trùng với phím hướng. Dùng ảnh sprite render trước có bóng gọn, rồi đặt vào lưới 2D lúc chạy.

| Vai trò màu | A · mực và giấy | B · cửa hàng đêm |
|---|---|---|
| Nền màn / chữ chính | #F6EBD6 / #112E2B | #10232D / #E9F4E9 |
| Mặt phiếu / chữ trên phiếu | #FFF9E9 / #112E2B | #E9F4E9 / #10232D |
| Sàn / kệ | #D7E3CE / #254F49 | #92B6B6 / #28515C |
| Chi tiết kệ / bề mặt nút phụ | #73938A / #E6DDC9 | #698D91 / #203D47 |
| Nút hành động chính / chữ trên nút | #006653 / #FFF9E9 | #72E3BF / #10232D |
| Tạp dề Linh / món cần lấy | #56CFAB / #FFD166 | #72E3BF / #FFCA70 |
| Ma / sắc cảnh báo | #DE82A8 / #822849 | #DCA1EF / #F3B4C8 |

### Nhân vật, môi trường và tương tác

| Thành phần | A · 2D phẳng | B · Sprite tạo chiều sâu |
|---|---|---|
| Linh | Tóc đen thành một mảng, tạp dề bạc hà, giỏ vàng, dấu chân hình bầu dục. | Tóc có khối, thẻ tên và giỏ nhỏ, bóng tiếp đất ngắn. Neo ở tâm chân trên ô. |
| Khách lạc hồn | Dáng áo rách, đường viền liền, thẻ cũ và mũi hướng ở mép ô. | Hình người tím mờ, viền sáng, thân thuôn; đầu quay theo hướng nhìn. Mũi hướng vẫn đọc được khi sprite đứng yên. |
| Tường và sàn | Kệ đặc, vài nét đứng cho mặt hàng. Tường viền đặc, sàn sáng có đường chia ô. | Kệ thấp, cạnh trước và bóng được render trong ô va chạm. Sàn lát cùng kích thước; ít tương phản ở đường ron. |
| Checkpoint | Hộp cơm chữ nhật, chai nước cổ hẹp, mã món trùng phiếu. Ô nhận nằm trên sàn cạnh kệ. | Cùng silhouette và mã món; phản sáng ngắn giúp đọc chất liệu nhựa/nắp hộp. Dấu ✓ và dòng phiếu xác nhận lấy thành công. |
| Cổng giao E | Máy tính tiền và cờ caro, chân ô có viền. Ca 2 dùng chuông, ca 3 cửa nhận hàng, giữ ký hiệu cờ. | Quầy thấp có cờ trên bảng đứng, đèn hổ phách khi đủ hàng. Cờ nhỏ vẫn hiện bên cạnh Linh nếu đứng tại E. |
| Nút điều khiển | D-pad phẳng, mũi tên đậm; Chờ dùng đồng hồ, ⚡ kèm số lượt còn lại. Nền đổi sắc khi nhấn. | Bố trí giống A; nút có mép sáng và bóng chìm ngắn khi nhấn. Chữ nằm trên nền màu đặc. |
| Trạng thái khóa | Hiện chữ Khóa/Đã dùng và khóa input. | Giảm sáng mặt nút, giữ chữ mô tả rõ. Nút Chờ khóa sau khi bật ⚡ cho đến hết hai bước. |

### Bố cục và khả năng đọc

Khung chuẩn **360 × 640** theo tỷ lệ **9:16**. Hai mockup đặt cạnh nhau trên máy tính, xếp dọc trên điện thoại. Mặt bảng nằm giữa HUD và cụm tay cầm. Ca 1 dùng bảng rộng 270 đơn vị; nếu 11×11, ưu tiên mở rộng bảng tới phần rộng khả dụng và giữ toàn bộ viền. Vuốt trên bảng, D-pad dưới trái, Chờ/⚡ dưới phải. Mỗi đích chạm chính tối thiểu 48 × 48 dp trên thiết bị chuẩn. Trên máy có tai thỏ/thanh hệ thống, trừ safe area trước, co bảng và khoảng trống trước khi co chữ; màn danh sách cho cuộn khi tăng cỡ chữ. HUD dùng số độ rộng cố định; kết quả hiển thị tới mili giây.

Thứ tự vẽ từ dưới lên: sàn → vùng nhìn có gạch chéo → kệ trong ô tường → dấu món/cờ → Linh và ma → dấu trạng thái nhỏ. Vệt nhìn dài tối đa ba ô theo GDD và dừng khi gặp kệ. Trong bản thực hiện, chân nhân vật nằm giữa ô; thân tối đa 82% chiều rộng và 88% chiều cao ô. Mép trước kệ B ≤ 15% chiều cao ô; cắt bóng theo ô, không để che lối ở hàng kế tiếp. Nếu Linh đứng trùng checkpoint hoặc E, giữ ✓ hoặc cờ ở góc ô. Ở kích thước nhỏ nhất, ưu tiên dáng người, mã món và hướng ma trước chi tiết sản phẩm trên kệ.

### Màn hình và trạng thái mẫu

| Màn | Điểm cần duyệt |
|---|---|
| 01 · Splash | Tên game và trạng thái đọc dữ liệu. Tự chuyển khi hoàn tất. |
| 02 · Main Menu | Chơi tiếp khi có snapshot, Chọn ca, Kỷ lục, Cài đặt. Khi cài mới, Chọn ca là nút chính. |
| 03 · Level Selection | Đơn và điểm giao trên từng phiếu, kỷ lục nếu có, điều kiện mở khóa. Cấp mới mở dẫn tới phiếu xác nhận trước khi bắt đầu. |
| 04 · Gameplay | Ca 1, Linh (4,2) sau ↓↓, 2 bước, 1/2 món, 00:12. Ma ở (4,6), nhìn trái. Hai hướng vẽ dùng chung ma trận đã duyệt. |
| 05 · Pause Popup | Nền giảm sáng, khóa điều khiển; lưu và dừng tại 00:12. Tiếp tục hoặc về menu giữ phiên. |
| 06 · Early Exit | Một lượt khác, →→ từ S, Linh ở E (2,4), 0/2. Banner ghi “Còn thiếu 2 món: hộp cơm, chai nước.” Vẫn thấy đường và nút để rời quầy. |
| 07 · Level Complete | Ca 1 giao đủ, 14 bước, 00:39,850, đúng hẹn, kỷ lục mới và mở ca 2. Ca cuối thay hành động Ca tiếp theo bằng Xem kết. |
| 08 · Best Results | Từng ca một kết quả, phân biệt chưa hoàn thành/chưa mở. Quy tắc ưu tiên ít bước rồi nhanh hơn. |
| 09 · Settings | Âm, rung, giảm chuyển động bật/tắt riêng. Mockup đổi trạng thái cục bộ để xem hình dạng hai trạng thái. |
| 10 · Continue Saved Game | Thế cờ như màn 04, thông tin lần lưu, trạng thái tạm dừng trước nút Tiếp tục. Được phép quay về menu. |

### Khả năng thực hiện trong Android Studio

Dùng Flutter/Dart với cùng widgets cho HUD, popup, menu; cùng kết quả logic lượt, database và đi/va chạm của GDD. Bản Android và iOS có thể dùng chung tài nguyên đóng gói offline. Trên iOS vẫn cần môi trường macOS/Xcode để build, chạy và kiểm tra. [Flutter trong Android Studio](https://docs.flutter.dev/tools/android-studio) · [Thiết lập iOS](https://docs.flutter.dev/platform-integration/ios/setup)

- **A:** Vẽ tile nền, vạch vùng nhìn và hình phẳng qua CustomPainter; dùng ít icon đóng gói cho các dáng phức tạp. Một kích thước nguồn có thể dùng lại qua ba ma trận. Rủi ro chính là ma/món giống nhau ở cỡ nhỏ, kiểm bằng bản xám và hình dạng trước khi chỉnh màu.
- **B:** Tạo mẫu ở một góc camera cố định, render vật thể ra ảnh có alpha, đóng chung atlas. Runtime vẽ từng sprite bằng hình chữ nhật nguồn/đích; nạp atlas một lần khi vào ca. Dùng chung ảnh kệ lặp, sprite hướng cho nhân vật, không cần cảnh 3D thời gian thực. Với atlas RGBA 1024², một bản giải mã chiếm khoảng 4 MiB trước các bản sao hoặc mipmap. Đo bộ nhớ và thời gian dựng khung trên máy Android tầm thấp sau khi duyệt. Chi phí thêm chủ yếu ở khâu tạo tư thế, ánh sáng và kiểm mép ảnh.
- **Tiêu chí chọn:** A phù hợp nếu ưu tiên sản xuất nhanh, chỉnh icon và đọc lưới nhỏ. B phù hợp nếu ưu tiên cảm giác đứng trong cửa hàng, chấp nhận công việc giữ đồng nhất góc nhìn và chất liệu. Cả hai dùng chung bản đồ và hành vi chơi.

### Tệp hình duyệt

[Concept cửa hàng với kệ dài](B-ca3-concept.png) · [Sheet mẫu chất liệu 2.5D](B-vat-the.png) · [Mê cung hiện tại](../Phase-1/So-do-me-cung.svg)

Concept và sheet 2.5D dùng để đối chiếu chất liệu. Bản duyệt hiện tại dùng ma trận, nhân vật và bố cục từ bộ Assets.


## Bổ sung theo GDD 1.1 · dấu hiệu riêng từng ca

Ca 1 giữ bóng tím, thẻ nhân viên và hướng mặt rõ. Ca 2 thêm nút Đèn pin 48 dp cạnh Chờ/Tăng tốc, hướng dẫn “Giữ đèn + bấm hướng để soi tại chỗ”. Chỉ vẽ ánh sáng trên ô sàn trong tia. Khi ẩn dùng nhiễu nhẹ, khi soi hiện viền và hướng rõ; chế độ giảm chuyển động dùng dấu nhiễu tĩnh. Ca 3 dùng dáng áo ướt, tóc rũ và vũng nước xanh có gợn viền, nhãn “Chậm” cạnh HUD. Lớp nước nằm dưới checkpoint, cờ và chân nhân vật. Các mockup hiện có là tham chiếu bố cục; các trạng thái mới được đặc tả để duyệt trước sản xuất.
