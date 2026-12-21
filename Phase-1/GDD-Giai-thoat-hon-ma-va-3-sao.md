# Midnight Checkout · Giải thoát hồn ma và Hệ thống 3 Sao

**Game Design Document · Bản thiết kế 1.0**

Linh nhận ca đêm tại một cửa hàng tiện lợi. Máy in nhả sáu phiếu giao hàng. Sau mỗi phiếu là một người từng làm ca đêm và một món đồ họ chưa kịp trả lại, gửi đi hoặc mang về. Người chơi có thể giao đơn bằng cách lách qua hồn ma, hoặc mang đồ tâm nguyện đến gặp họ để biết chuyện gì đã xảy ra trong cửa hàng.

Tài liệu này đặc tả một phiên bản chơi mới gồm **sáu mê cung 9×9**, **mỗi màn một hồn ma**, **mỗi màn một đồ tâm nguyện** và **một quầy thu ngân chung làm điểm giao**. Tên ca và danh sách hàng lấy từ thiết kế gốc. Ma trận, vị trí giao và mốc bước thuộc phiên bản này. [GDD hiện hành](GDD-Midnight-Checkout.md)

## 1. Luồng chơi

1. **Nhận phiếu.** Xem danh sách hàng, nghe một gợi ý về người đang đi lại trong cửa hàng và thấy biểu tượng đồ tâm nguyện còn trống.
2. **Vào mê cung.** Linh di chuyển bằng joystick theo bốn hướng. Mỗi lần hoàn tất bước sang tâm một ô kề khác, bộ đếm tăng một. Ép vào kệ, quay tại chỗ, chờ, nhặt món và xem hoạt cảnh đều giữ nguyên số bước.
3. **Chọn cách xử lý hồn ma.** Người chơi có thể né ma và giao hàng, hoặc nhặt đồ tâm nguyện rồi chủ động đến gần ma. Đồ tâm nguyện có khe riêng trên HUD. Giỏ hàng chỉ đếm các món trong phiếu.
4. **Giao đơn.** Quay về ô E của quầy thu ngân khi đã nhặt đủ hàng. Kết quả hiển thị số bước, số món, trạng thái hồn ma và số sao. Xong một ca là mở ca kế tiếp dù người chơi đạt 1, 2 hay 3 sao.

## 2. Giải thoát hồn ma

### 2.1 Phát hiện và tiếp xúc

- Hồn ma chọn một điểm trên các ô sàn đi được và tuần tra tới đó. Khi thấy Linh trong vùng nhìn thẳng, ma hiện dấu **!**, rồi bắt đầu đuổi. Khi đang đuổi, ma đi vòng kệ nếu Linh còn trong bán kính bốn ô. Ra khỏi bán kính, ma trở lại tuần tra ngẫu nhiên.
- **Phát hiện** là bắt đầu đuổi. **Tiếp xúc** mới quyết định kết quả gặp ma. Khi cách Linh tối đa **0,75 ô** và giữa hai nhân vật có lối tiếp xúc, hệ thống xử lý gặp ma. Kệ ngăn tiếp xúc xuyên tường.
- **Giỏ tâm nguyện trống.** Ma tấn công. Hiện câu thoại bắt gặp của màn và chuyển sang **Linh bị giữ lại**. Lượt thua không nhận sao. Người chơi có thể chơi lại từ đầu ca.
- **Đang giữ đúng đồ tâm nguyện.** Linh tự đưa đồ. Khóa điều khiển và dừng đồng hồ chơi trong hoạt cảnh. Khi hoạt cảnh kết thúc, đồ đã trao và ma biến mất khỏi bản đồ cùng vùng nhìn. Linh tiếp tục từ vị trí đang đứng với nguyên số món và số bước. Mọi ô kệ vẫn giữ va chạm.
- Nếu ma đã biến mất, mọi sự kiện tiếp xúc cũ với ma đó bị bỏ qua. Mỗi ma chỉ nhận đồ một lần trong một lượt.

### 2.2 Đọc tín hiệu và hoạt cảnh

| Trạng thái | Linh nhìn thấy hoặc nghe thấy |
|---|---|
| Chưa có đồ | Biểu tượng đồ tâm nguyện rỗng trên HUD. Đồ trên sàn có viền hổ phách và bóng riêng để phân biệt với hàng giao. |
| Đã nhặt đồ | HUD hiện hình đồ vật và nhãn **Có thể trao**. Câu thoại nhặt đồ hiện ở thanh dưới, cho phép Linh tiếp tục di chuyển. |
| Đang bị đuổi | Dấu ! trên đầu ma. Khi Linh mang đúng món đồ, HUD hiện gợi ý **Đến gần để trao**. |
| Đang trao đồ | Linh giơ món đồ. Ma nhận đồ, nói lời cuối, chuyển dần sang ánh sáng bạc rồi tan trong khoảng 1,2 giây. Phụ đề có nút **Bỏ qua**. |
| Đã giải thoát | HUD chuyển sang **Đã giải thoát**. Quầy vẫn yêu cầu các món còn thiếu trong phiếu. |

Chế độ giảm chuyển động dùng một chuyển cảnh mờ và phụ đề. Tắt âm vẫn đọc được toàn bộ nội dung. Bỏ qua hoạt cảnh phải đưa lượt chơi tới đúng trạng thái cuối của việc trao đồ.

### 2.3 Thứ tự xử lý và lưu tiến độ

- Khi Linh tới tâm một ô, ghi nhận món hàng hoặc đồ tâm nguyện của ô đó trước. Sau đó kiểm tra tiếp xúc với ma rồi mới xét giao đơn tại E. Nếu việc tiếp xúc đã xảy ra trước khi Linh tới tâm ô Q, Linh chưa có đồ để trao.
- Nếu một lần cập nhật vừa đủ điều kiện trao đồ vừa đứng ở E với đủ hàng, phát hoạt cảnh giải thoát trước. Sau hoạt cảnh, tự chốt giao đơn và tính sao, giữ nguyên số bước.
- Nếu đã đủ hàng ở E nhưng ma chạm Linh trong cùng lần cập nhật và Linh chưa có đồ, xử lý bị bắt trước khi giao. Nếu đứng ở E khi thiếu hàng, ghi tên và số món thiếu rồi cho Linh rời quầy.
- Lưu cục bộ trạng thái đồ tâm nguyện, hàng đã nhặt, vị trí, số bước, đồng hồ và trạng thái ma. Ghi lần trao đồ như một giao dịch trước khi phát hoạt cảnh. Nếu ứng dụng đóng giữa hoạt cảnh, lượt mở lại ở **Tạm dừng**, ma đã biến mất và đồ đã trao. Nếu đã đủ điều kiện giao tại E, mở lại biên nhận tương ứng. Lượt thua hoặc đang chơi chưa ghi sao.

## 3. Hệ thống 3 Sao

| Kết quả | Điều kiện |
|---|---|
| **0 sao** | Lượt thua hoặc chưa giao đủ hàng tại E. |
| **1 sao** | Giao đủ hàng tại E. Hồn ma chưa được giải thoát, kể cả khi Linh vẫn đang giữ đồ tâm nguyện. |
| **2 sao** | Giải thoát hồn ma, giao đủ hàng tại E và số bước **lớn hơn** mốc tối ưu của màn. |
| **3 sao** | Giải thoát hồn ma, giao đủ hàng tại E và số bước **nhỏ hơn hoặc bằng** mốc tối ưu của màn. |

Màn kết quả thể hiện theo thứ tự **Giao đủ đơn → Giải thoát hồn ma → Đạt mốc bước**. Nếu Linh đã giải thoát ma nhưng đi quá mốc, chỉ rõ số bước vượt. Ví dụ ở ca 1, **26/26 bước** được 3 sao, **27/26 bước** được 2 sao và giao đủ hàng trong **20 bước** mà chưa giải thoát ma vẫn được 1 sao. Thời gian chơi có thể hiện trên biên nhận và phân hạng kỷ lục khi bằng bước. Tiêu chí sao dùng số bước.

Sau mỗi lượt thắng, lưu nhiều sao nhất của từng ca theo phiên bản bản đồ và luật. Khi bằng sao, ưu tiên ít bước hơn rồi đến ít thời gian chơi hơn. Màn chọn ca hiển thị 0–3 sao từng ca và tổng tối đa **18 sao**. Lượt chơi lại có số sao thấp hơn vẫn hiện kết quả thật của lượt đó. Nếu hoàn thành cả sáu ca với ít nhất một lần giải thoát từng hồn ma, mở thêm đoạn thoại cuối về cửa hàng. Đoạn thoại này có thể mở ở mức 2 sao mỗi ca.

### Mốc thiết kế

| Ca | Đích 3 sao | Bước chuẩn khi giải thoát tại ô G | Bước chuẩn nếu tránh ô G |
|---|---:|---:|---:|
| 1 | ≤ 26 | 22 | 20 |
| 2 | ≤ 40 | 34 | 22 |
| 3 | ≤ 46 | 38 | 34 |
| 4 | ≤ 32 | 24 | 22 |
| 5 | ≤ 38 | 30 | 34 |
| 6 | ≤ 48 | 38 | 26 |

Các mốc 3 sao là **giá trị thiết kế đề xuất**. Hai cột chuẩn tính bằng cách duyệt các bước hợp lệ trên ma trận ở §4, giả sử ma đứng ở ô G. Ca giải thoát phải lấy Q trước khi đến G, rồi lấy đủ hàng và đến E. Ca tránh ma không đi qua G. Đây là đường chuẩn bố trí, chưa mô phỏng tuần tra và truy đuổi. Có thể gặp ma ở một ô khác trong lượt thật. Khi triển khai, thử nhiều lượt với các tuyến tuần tra khác nhau để hiệu chỉnh phần dư bước.

## 4. Kịch bản và bố trí sáu màn

Mỗi ma trận có 9 hàng và 9 cột. Tọa độ tính từ 1, theo hàng rồi cột. **S** là chỗ Linh xuất phát, **E** là quầy thu ngân, **G** là ô ma xuất hiện, **Q** là đồ tâm nguyện, **1–7** là hàng theo thứ tự phiếu, **#** là kệ hoặc tường và **.** là sàn. G chỉ xác định vị trí xuất hiện, sau đó ma có thể rời ô này.

Đồ tâm nguyện dùng vị trí cố định trong cả sáu màn để người chơi học đường và làm lại kỷ lục. Nếu thêm biến thể ngẫu nhiên, chỉ bốc từ các ô hợp lệ đã kiểm đường đi và chốt vị trí lúc tạo lượt. Lưu vị trí đó cùng lượt chơi. Mỗi bố cục ngẫu nhiên cần mốc 3 sao riêng nếu làm thay đổi độ dài đường chuẩn.

### Ca 1 · Khách không có bóng

**Hồn ma:** Ông Tư, người đẩy xe hàng. Ông từng đứng quầy thay một đồng nghiệp rồi mất tích trước giờ bàn giao. Trong gương, Linh chỉ thấy chiếc xe lăn qua.

**Đồ tâm nguyện:** Thẻ nhân viên số 07 ở **(4, 8)**. Tấm thẻ nhựa xanh xước, dây đeo đứt một đầu, nằm sát chân tủ. Khi đèn quét ngang, số **07** phản sáng.

**Đơn giao quầy:** **1** Hộp cơm · **2** Chai nước. **Mốc 3 sao:** 26 bước.

| Tình huống | Lời thoại và dàn cảnh |
|---|---|
| Nhặt đồ | **Linh:** “Thẻ số 07… Ông làm ca này trước cháu à?” |
| Giải thoát | **Ông Tư:** “Tôi tưởng họ quên tên tôi rồi. Cảm ơn cô. Giờ tôi được tan ca.” Chiếc xe dừng. Ông cài thẻ lên ngực rồi biến mất khi tiếng bánh xe lắng xuống. |
| Bị bắt | **Ông Tư:** “Chưa bàn giao thì không ai được về. Cô ở lại trông quầy.” |

Hai món nằm ở hai đầu của hành lang giữa. Nhánh phía đông đưa Linh tới thẻ. Khi đi vòng qua lối dưới, người chơi có thể ưu tiên lấy đủ đơn rồi trở lại quầy.

```text
#########
#S.E#...#
#.#.###.#
#1#...#Q#
#.....#2#
#.#.G...#
#.#.#.#.#
#.......#
#########
```

### Ca 2 · Tiếng chuông tủ lạnh

**Hồn ma:** Mai, nhân viên tủ sữa. Cứ đến giờ hỏi thăm mẹ, Mai lại nghe chuông báo nhiệt và phải quay về kho lạnh. Cuộc gọi cuối vẫn nằm trong chiếc máy của cô.

**Đồ tâm nguyện:** Điện thoại nắp gập ở **(6, 6)**. Vỏ bạc ngả xanh, màn hình ngoài có hình chiếc chuông và một dấu cuộc gọi nhỡ. Một vòng sáng lạnh giúp nhận ra nó khi Mai đang tàng hình.

**Đơn giao quầy:** **1** Sữa · **2** Pin · **3** Bánh mì. **Mốc 3 sao:** 40 bước.

| Tình huống | Lời thoại và dàn cảnh |
|---|---|
| Nhặt đồ | **Linh:** “Màn hình vẫn hiện ‘Mẹ’. Chị Mai chưa kịp gọi lại.” |
| Giải thoát | **Mai:** “Mẹ ơi, con tan ca rồi.” Mai nghe một tiếng “ừ” rất nhỏ. Hơi lạnh quanh vai tan đi, màn hình điện thoại tắt. |
| Bị bắt | **Mai:** “Đừng tắt chuông. Đó là cuộc gọi của mẹ tôi.” |

Đặt điện thoại gần nhánh hẹp phía đông. Linh có thể dùng đèn pin để thấy Mai khi cô đi qua kệ sữa. Tín hiệu nhiễu vẫn giúp đoán vị trí khi đèn tắt.

```text
#########
#S..#..E#
#.#.#.#.#
#1#...#.#
#.#G#.#2#
#...#Q#.#
###.#.#.#
#3......#
#########
```

### Ca 3 · Người nhận mang tên Linh

**Hồn ma:** Huệ, người nhận hàng ở cửa sau. Một đêm ngập nước, Huệ viết nhầm tên người nhận lên phiếu. Từ đó, cô cầm phiếu đi tìm một người chưa từng tới cửa hàng.

**Đồ tâm nguyện:** Ảnh gia đình ép nhựa ở **(8, 6)**. Góc bao nhựa bong, mặt ảnh có ba bóng người dưới mái hiên. Đốm phản quang màu mật ong giúp phân biệt ảnh với vũng nước xanh.

**Đơn giao quầy:** **1** Mì ly · **2** Khăn giấy · **3** Đèn pin · **4** Nước suối. **Mốc 3 sao:** 46 bước.

| Tình huống | Lời thoại và dàn cảnh |
|---|---|
| Nhặt đồ | **Linh:** “Mặt sau ghi ‘Huệ, nhớ về ăn cơm’. Phiếu nhận hàng này chắc không phải dành cho mình.” |
| Giải thoát | **Huệ:** “Tôi đi tìm người nhận lâu quá. Người chờ tôi ở nhà.” Huệ úp tấm ảnh vào ngực. Vệt nước dưới chân khô dần và chữ **Linh** biến khỏi phiếu. |
| Bị bắt | **Huệ:** “Trên phiếu ghi tên cô. Vào nhận hàng đi.” |

Ảnh nằm ở cuối lối phía nam, cùng nhánh với nước suối. Huệ có thể để lại vũng nước khi rời ô. Vũng còn hiệu lực tự khô theo đồng hồ chơi sau khi Huệ được giải thoát.

```text
#########
#S..#..E#
###.#.#.#
#1..#.#2#
#.#...#.#
#.#.#G..#
#.#.#.#.#
#3..#Q.4#
#########
```

### Ca 4 · Kiểm kho lúc 03:00

**Hồn ma:** Bà Vân, tổ trưởng kiểm kho. Sổ cuối ca thiếu một chữ ký. Bà đã kiểm lại cùng một dãy kệ nhiều năm vì tin rằng còn một người làm chưa về.

**Đồ tâm nguyện:** Sổ kiểm kho có chữ ký cuối ở **(8, 4)**. Sổ bìa đỏ sẫm, kẹp một bút chì gãy. Trang mở có cột số lượng, dấu mực tím và chữ ký ở dòng cuối.

**Đơn giao quầy:** **1** Hộp cơm · **2** Sữa · **3** Pin · **4** Mì ly · **5** Khăn giấy. **Mốc 3 sao:** 32 bước.

| Tình huống | Lời thoại và dàn cảnh |
|---|---|
| Nhặt đồ | **Linh:** “Dòng cuối có chữ ký của bà Vân. Đêm đó kho đã kiểm xong.” |
| Giải thoát | **Bà Vân:** “Đủ người, đủ hàng. Khóa kho thôi, Linh.” Bà đặt bút xuống. Đồng hồ đang lặp phút 03:00 nhích sang 03:01. |
| Bị bắt | **Bà Vân:** “Còn thiếu một người trong sổ. Cô ký vào đây rồi ở lại.” |

Hai nhánh Nam và Đông chia các món lớn. Cuốn sổ ở hành lang cuối. Bà Vân dùng kiểu ma thường, vùng nhìn rõ giúp người chơi lập đường qua các giao lộ.

```text
#########
#S..#..E#
#.#.#.#.#
#1#...#2#
#...#.G.#
###.#.#.#
#3..#.#4#
#..Q...5#
#########
```

### Ca 5 · Chuyến giao cuối cùng

**Hồn ma:** Khải, tài xế giao hàng. Sau mỗi ca, anh mang về cho con một tấm bưu thiếp. Tấm cuối đã dán tem nhưng còn kẹt dưới pallet.

**Đồ tâm nguyện:** Bưu thiếp chưa gửi ở **(6, 5)**. Giấy màu kem, tem vàng lệch góc, mặt hình là một chiếc xe tải dưới mưa. Mép giấy nhô ra sau chân kệ.

**Đơn giao quầy:** **1** Nước suối · **2** Bánh mì · **3** Pin · **4** Đèn pin · **5** Sữa · **6** Mì ly. **Mốc 3 sao:** 38 bước.

| Tình huống | Lời thoại và dàn cảnh |
|---|---|
| Nhặt đồ | **Linh:** “Gửi Bông. Ba về sau chuyến này. Bưu thiếp có tem rồi.” |
| Giải thoát | **Khải:** “Cho tôi gửi tấm cuối. Bông hay ngồi đợi bên cửa.” Khải nhận bưu thiếp. Từ bên ngoài vọng vào một tiếng còi xe xa dần. |
| Bị bắt | **Khải:** “Xe sắp chạy. Cô lên thay tôi chuyến này.” |

Bưu thiếp nằm gần giao lộ trung tâm. Khải có lúc tàng hình. Chọn đến trao đồ ở ngã tư mở giúp rút ngắn phần quay đầu, còn vượt cả hai nhánh để né Khải có thể dài hơn.

```text
#########
#S.1#..E#
#.#.#.#.#
#2#...#3#
#.###.#.#
#...Q...#
###.#G#.#
#4.5#6..#
#########
```

### Ca 6 · Chìa khóa quản lý

**Hồn ma:** Ông Lâm, quản lý ca đêm. Ông từng ký một biên bản bỏ trống dòng “người kết thúc ca”. Cửa hàng vẫn giữ chân những người chưa được bàn giao chính thức.

**Đồ tâm nguyện:** Biên bản bàn giao chưa đóng dấu ở **(6, 6)**. Xấp giấy xám viền đen, buộc dây đỏ, góc trên in con dấu tròn chưa có mực. Chìa khóa quản lý là **món số 7 trong giỏ hàng**, có hình chìa đồng và nhãn số riêng.

**Đơn giao quầy:** **1** Hộp cơm · **2** Chai nước · **3** Sữa · **4** Pin · **5** Bánh mì · **6** Mì ly · **7** Chìa khóa quản lý. **Mốc 3 sao:** 48 bước.

| Tình huống | Lời thoại và dàn cảnh |
|---|---|
| Nhặt đồ | **Linh:** “Dòng ‘người kết thúc ca’ vẫn trống. Ông đã đợi ai ký vào đây?” |
| Giải thoát | **Ông Lâm:** “Không cần tìm người đứng thay tôi. Cô ghi giờ đóng cửa là được.” Ông đóng dấu. Máy in từ quầy nhả một biên nhận có chữ **Hết ca**, rồi ông biến mất. |
| Bị bắt | **Ông Lâm:** “Đến giờ đổi ca. Cô để tên lại, tôi sẽ mở cửa.” |

Biên bản nằm ở cánh đông, chìa khóa ở lối dưới cùng. Phiếu giao và thông báo thiếu đồ phải phân biệt hai món. Giao đủ 7/7 hiện **Chúc mừng quản lý mới!** dù Linh chọn không trao biên bản. Nếu cả sáu hồn ma đều từng được giải thoát, máy in thêm một dòng **Sáu nhân viên đã tan ca**. Linh tắt biển mở cửa khi trời sáng.

```text
#########
#S.1#..E#
#.#.#.#.#
#2#...#3#
#.#G#.#.#
#4..#Q..#
###.#.#.#
#5.6...7#
#########
```

## 5. Tiêu chí kiểm thử

| Bài kiểm | Thao tác | Kết quả mong đợi |
|---|---|---|
| GT01 | Chạm ma khi tay trống | Hiện đúng thoại bị bắt của màn. Lượt kết thúc và không ghi sao. |
| GT02 | Lấy Q rồi đến gần ma | Linh tự trao đồ. Hiện đúng thoại giải thoát. Ma và vùng nhìn biến mất. Đồ tâm nguyện không làm tăng số món đã giao. |
| GT03 | Đến E ngay sau khi nhặt Q, thiếu hàng | Hiện tên và số món thiếu. Q còn trong túi. Linh có thể rời E. |
| GT04 | Né ma rồi giao đủ, kể cả đã nhặt Q | Ghi 1 sao. HUD kết quả nêu chưa giải thoát. |
| GT05 | Giải thoát, giao đủ, lần lượt ở mốc −1, đúng mốc và mốc +1 | Nhận lần lượt 3, 3 và 2 sao. |
| GT06 | Đóng và mở lại sau khi nhặt Q; sau đó thử lại khi đang xem hoạt cảnh giải thoát | Lượt trước trao vẫn giữ Q. Lượt đã trao khôi phục ma đã biến mất. Không lặp số món hoặc ghi sao hai lần. |
| GT07 | Nhặt biên bản ca 6 nhưng chưa nhặt chìa khóa | Q sẵn sàng để trao. Danh sách đơn vẫn báo thiếu chìa khóa quản lý. |
| GT08 | Thắng 3 sao, chơi lại chỉ được 1 sao | Màn kết quả hiện 1 sao của lượt mới. Chọn ca vẫn hiện 3 sao cao nhất. |
| GT09 | Bật giảm chuyển động, tắt âm và bỏ qua hoạt cảnh | Đọc được thoại. Lượt chuyển đúng sang trạng thái đã giải thoát và tiếp tục theo số bước cũ. |

Đã đối chiếu tĩnh sáu ma trận. Mỗi ma trận có đúng một S, E, G và Q, đủ số hàng theo phiếu, có đường giao đơn tránh ô G và có đường lấy Q rồi đến G trước khi giao. Các ca kiểm thử chức năng ở trên là kế hoạch nghiệm thu khi tích hợp vào game.
