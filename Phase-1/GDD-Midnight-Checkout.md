# Midnight Checkout · Đơn hàng sau nửa đêm

**Game Design Document · Phase 1 · Bản 1.5 · Ba loại ma theo ca**  
Topic 15 — Mobile Maze and Route-Finding Game. Đối tượng sử dụng tài liệu: sinh viên phát triển ứng dụng, người thiết kế màn chơi và giảng viên nghiệm thu.

[Concept màn hình điện thoại](../Phase-0/Midnight-Checkout.png) · [Sơ đồ sáu mê cung](So-do-me-cung.svg) · [Kịch bản được chọn ở Phase 0](../Phase-0/Midnight-Checkout.md)

## 1. Game Overview · Tổng quan

Linh nhận ca đêm ở cửa hàng chỉ tuyển người sau 0 giờ, hứa trả 30 triệu đồng/ngày. Để ra về, cô phải giao sáu đơn hàng trong những dãy kệ có ma tuần tra. Người chơi đọc phiếu, lập đường lấy đủ món và chọn lúc vượt giao lộ. Trải nghiệm nhắm tới người chơi giải đố trên điện thoại, thích hồi hộp nhẹ và có thể chơi từng ca ngắn. Chơi dọc, offline, điều khiển một tay hoặc hai tay.

| Phạm vi | Chức năng và tiêu chí bàn giao |
|---|---|
| Bắt buộc của giảng viên | Ba mê cung tăng độ khó, màn chọn cấp, di chuyển từng ô, chặn tường/biên, checkpoint duy nhất, cửa báo thiếu và cho đi tiếp, HUD, Pause/nền, kết quả/kỷ lục, lưu/khôi phục, minh chứng và giải pháp mobile đa nền tảng. |
| Bắt buộc của kịch bản đã chọn | Sáu đơn cố định, ma tuần tra/phát hiện/truy đuổi, Chờ, một lần Tăng tốc mỗi đơn, thua khi bị bắt, kết thúc câu chuyện. Đồ họa 2.5D dùng lưới 2D. |
| Mở rộng sau bản cốt lõi | Góc nhìn thứ nhất dùng chung trạng thái và luật. Rung và hiệu ứng trang trí có thể giảm hoặc tắt; mọi thông tin chơi được phải có tín hiệu hình hoặc chữ. |

## 2. Game World và Storyline · Thế giới và cốt truyện

**Mở đầu.** 23:59, Linh đứng trước cửa hàng tiện lợi. Đúng nửa đêm cửa mở, máy in nhả thẻ nhân viên đã có tên cô. Tấm biển ghi tiền công chỉ được nhận ở quầy sau ca. Cửa kính khóa sau lưng. Đồng hồ 0 giờ trong truyện độc lập với giờ thật của điện thoại; có thể mở game bất cứ lúc nào.

**Ca 1.** Linh nghe bánh xe đẩy. Trong gương cầu lồi chỉ có chiếc xe; ngoài dãy kệ có một vị khách đeo thẻ nhân viên đang đẩy nó. Quầy thu ngân nhận đơn đầu và in phiếu tiếp theo. **Ca 2.** Chuông tủ lạnh reo giữa cửa hàng vắng. Sau khi giao sữa, pin và bánh mì, mặt sau phiếu in hiện tên những nhân viên cũ. Linh nhận ra những cái tên ấy trên thẻ của các vị khách.

**Ca 3.** Dòng “Người nhận” trên phiếu in tên Linh. Cửa nhận hàng mở vào khu tiếp vận và máy in đẩy ra phiếu kiểm kho. **Ca 4.** Linh kiểm kho lúc 03:00, gặp các linh hồn từ quầy, tủ lạnh và cửa nhận hàng cùng đi tuần. **Ca 5.** Sáu món nằm rải khắp kho. Qua cửa xuất hàng, Linh tìm thấy phiếu bàn giao văn phòng. **Ca 6.** Linh thu đủ bảy món, gồm chìa khóa quản lý, và bàn giao trong văn phòng. Máy in nhả chứng nhận; đám ma lùi lại khi Linh bước ra trong đồng phục quản lý đêm. **Nếu bị bắt**, camera an ninh cho thấy cơ thể Linh tự tháo tạp dề rồi đi khỏi cửa hàng. Hồn cô ở lại chờ ca kế tiếp. Sau cảnh ngắn có thể bỏ qua, người chơi được thử lại cấp vừa thua.

## 3. Character Design · Nhân vật

| Đối tượng | Dấu hiệu nhận diện | Vai trò trong quyết định của người chơi |
|---|---|---|
| Linh | Nhân viên mới, tạp dề xanh bạc hà, thẻ tên, giỏ hàng, đường viền sáng dưới chân | Đường viền đánh dấu chính xác ô đang đứng kể cả khi nhân vật nghiêng theo phối cảnh. Cô mang mọi món đã lấy đến cuối lượt. |
| Khách lạc hồn | Dáng người bán trong suốt, thẻ nhân viên cũ, đầu luôn quay theo hướng nhìn; mỗi ca có một loài riêng theo §5, dùng chung luật tuần tra và bắt Linh | Vệt sọc trước mặt biểu diễn vùng nhìn. Biểu tượng mắt mở và âm bánh xe đổi nhịp báo truy đuổi. |
| Cửa hàng | Biển tuyển dụng, máy in phiếu, chuông, loa, điểm giao có biển theo từng ca | Phiếu cho biết tên món và điểm giao từ đầu. Máy in dẫn truyện giữa các ca. |

## 4. Core Gameplay Loop · Vòng lặp chính

Đọc phiếu → xác định món và E → quan sát ma → đi, chờ hoặc tăng tốc → kiểm món vừa lấy → chọn nhánh tiếp theo → trở về E khi đủ. Lấy món đổi ngay phiếu và HUD. Đến E sớm tạo một cơ hội sửa lộ trình; bị bắt kết thúc lượt. Sau khi giao thành công, người chơi xem kết quả rồi chọn ca tiếp hoặc chơi lại để giảm số bước.

## 5. Game Mechanics · Luật một lượt

**Thứ tự xử lý.** Nhận một lệnh khi đang chơi → kiểm tra biên/tường → xác định ô đích của Linh → giải quyết tiếp xúc, tầm nhìn và bước của tất cả ma → nếu sống, ghi nhận món/cửa → chốt trạng thái. Ma bắt Linh ngay tại ô giao vẫn tính thua. Các ma dùng cùng vị trí đích của Linh trong lượt; chúng có thể đi xuyên nhau. Hoạt ảnh chỉ diễn lại kết quả. Thao tác sai không kích hoạt một lượt địch.

**Ma.** Mỗi tuyến ở mục 9 có ba ô A–B–C. Chu kỳ là A, B, C, B rồi lặp; trên tuyến, ma nhìn về ô kế tiếp, kể cả ngay sau khi tới đầu mút. Kệ chặn tầm nhìn thẳng tối đa ba ô. Ở đầu lượt, ma nhìn từ vị trí hiện tại tới ô Linh định đứng; thấy cô thì ghi đích truy đuổi. Khi bước, ma đi một ô theo đường ngắn nhất tới đích đã thấy gần nhất. Nếu mất dấu, nó đi hết đến đích đó, rồi trở về A và bắt đầu lại chu kỳ. Ngoài tuyến, đầu quay theo bước vừa đi. Sau bước, kiểm tra tầm nhìn lần nữa, cập nhật đích cho lượt sau; khi đang tăng tốc ma đứng yên vẫn có thể nhìn thấy Linh. Nếu còn nhiều đường ngắn bằng nhau, chọn phải → xuống → trái → lên. Trở về A được phép tái nhập tuần tra ở lượt tiếp theo. Quy tắc này cố định kết quả khi phát lại.

**Tiếp xúc.** Đi vào ô hiện có ma hoặc để ma đi vào ô Linh đều bị bắt; đổi chỗ đối đầu cũng bị bắt. **Chờ** giữ nguyên ô Linh, cho mỗi ma một lượt, không tăng số bước. **Tăng tốc** dùng một lần mỗi lượt chơi: bấm ⚡ để chuẩn bị, bước hợp lệ kế làm ma đứng yên, bước hợp lệ tiếp theo làm ma tiến bình thường. Cả hai bước đều do người chơi tự chọn hướng. Khi đã chuẩn bị hoặc đang chạy, nút Chờ tạm khóa đến hết hai bước; Pause vẫn dùng được. Không tiêu bước chạy khi nhập hướng bị chặn.

### Ba loại ma và nhiệm vụ theo ca

| Ca | Tình huống truyện | Cách chơi |
|---|---|---|
| 1 · Khách không có bóng | Linh nhìn thấy một người đẩy xe mang thẻ nhân viên cũ. Trong gương chỉ hiện chiếc xe. | Một **ma thường**, luôn thấy rõ thân, hướng mặt và vùng nhìn. Học chờ ma quay lưng rồi vòng qua đầu kệ. |
| 2 · Tiếng chuông tủ lạnh | Hai bóng khách biến mất giữa ánh đèn tủ lạnh chập chờn. Trong hộc quầy có đèn pin nhân viên; khi Linh rọi qua kệ sữa, chiếc thẻ tên và khuôn mặt họ mới hiện rõ. | Hai **ma tàng hình** thay phiên ẩn/hiện. Linh có đèn ngay khi bắt đầu ca. Nhìn dấu nhiễu, soi trước khi qua giao lộ, rồi lấy sữa, pin, bánh mì và giao đúng chuông số 2. |
| 3 · Người nhận mang tên Linh | Dưới cửa kho khô ráo lại có dấu nước. Ba bóng người áo ướt lướt qua, nước đọng ở từng ô chúng vừa rời. | Ba **ma da**. Quan sát vũng nước để đoán lối ma vừa đi. Linh chọn băng qua chịu chậm, vòng qua kệ hoặc đợi sàn khô để về cửa nhận hàng. |
| 4 · Kiểm kho lúc 03:00 | Hai ma thường, một ma tàng hình, một ma da canh các cánh kho. | Linh phải phân biệt vùng nhìn, dấu nhiễu và vũng nước trong cùng một đơn. |
| 5 · Chuyến giao cuối cùng | Một ma thường, hai ma tàng hình lệch pha và hai ma da. | Kiểm đèn trước giao lộ, chọn đường vòng hoặc chờ nước khô, gom đủ sáu món mới ra cửa xuất hàng. |

**Các ca có ma tàng hình — nhịp ẩn/hiện.** Dùng số lượt hợp lệ kể từ đầu ca. Một chu kỳ bốn lượt gồm hai lượt hiện rồi hai lượt ẩn; ma tàng hình đầu tiên bắt đầu ở pha 0; ma tàng hình thứ hai ở pha 2. Đi hoặc Chờ tiến một pha; chạm tường, đứng suy nghĩ hay chỉnh hướng đèn giữ nguyên pha. Khi ẩn, chỉ hiện gợn nhiễu yếu và ẩn sọc tầm nhìn của ma đó. Khi hiện tự nhiên, người chơi thấy hình bóng và hướng nhìn. Đèn cho thấy đầy đủ thân, thẻ tên và hướng ma trong cả hai pha. Tàng hình chỉ đổi thông tin người chơi thấy; ma vẫn phát hiện, di chuyển và bắt Linh như §5.

**Soi đèn.** Linh có 3 lượt bật đèn mỗi ca. Từ tắt sang bật trừ một lượt; tắt đèn, đổi hướng và đi bộ không trừ thêm. Đèn đang bật vẫn soi khi chỉ số còn 0, và hết lượt thì không bật lại được sau khi tắt. Hết lượt soi vẫn có thể hoàn thành đơn bằng cách đọc pha ma. Bấm biểu tượng đèn để bật/tắt. Chùm sáng chiếu thẳng ba ô theo hướng Linh nhìn, dừng trước kệ/tường. Khi đang bật, bước đi đổi hướng đèn theo hướng bước. Để soi góc trước khi bước, giữ nút đèn rồi bấm một hướng để xoay đèn tại chỗ; thao tác này được nhận là lệnh soi riêng, không đi ô, tốn bước hoặc đẩy lượt ma. Hướng soi ban đầu theo hướng nhìn được cấu hình khi vào ca; bản duyệt khởi đầu nhìn xuống. Món pin và đèn pin thuộc phiếu giao vẫn là checkpoint độc lập với lượt sử dụng của đèn Linh mang.

**Các ca có ma da — nước tồn tại đúng 2.000 ms chơi.** Mỗi lần một ma da thực sự rời ô, tạo vũng tại ô sàn cũ với thời điểm hết hạn bằng thời gian chơi hiện tại + 2.000 ms. Nhiều ma qua cùng ô chỉ làm mới hạn; ma đứng yên không sinh nước. Ở thời điểm bằng hạn, ô đã khô. Vũng chỉ là lớp sàn, không chặn đường và không che mã món/cờ giao. Ngay trước lệnh bước, loại vũng hết hạn. Nếu đích còn ướt và Linh sống sau lượt, bước đó vẫn đi đúng một ô và lấy món/giao đơn bình thường. Bước thường trên nền ướt mất 240 ms thay vì 120 ms, bước tăng tốc mất 160 ms thay vì 80 ms. Khóa lệnh lượt tiếp theo đến hết nhịp chậm; không cộng dồn, không tự đẩy thêm lượt ma. Pause/nền có hiệu lực ngay. Tùy chọn giảm chuyển động thay hoạt ảnh bằng nhãn “Chậm”, giữ thời lượng khóa. Nước khô trong lúc người chơi suy nghĩ vì đồng hồ vẫn chạy.

**Lưu và đường tối ưu.** Snapshot bổ sung phiên bản dữ liệu bản đồ và luật riêng, chỉ số lượt/pha ma, trạng thái bật, hướng đèn và lượt bật còn lại, các cặp (ô nước, thời lượng còn lại), cùng thời gian khóa thao tác còn lại. Chốt/đóng băng tất cả khi Pause hoặc vào nền. Khi khôi phục chỉ đếm tiếp từ mốc đã lưu sau khi người chơi bấm Tiếp tục. Các đường thắng §9 giữ mốc **32/45/58/71/105/146 bước**: soi đèn không đổi trạng thái va chạm; nước chỉ giãn thời gian giữa hai lệnh và ma chỉ tiến theo lượt. Các chuỗi bước ở §9 có thể phát lại bằng cách chờ hết khóa. Thời gian hoàn thành phải đo riêng; kỷ lục so theo cùng phiên bản luật.

## 6. Movement System · Hệ thống di chuyển

Lưới dùng (hàng, cột), đếm từ 1, gốc trên trái. Lên giảm hàng; phải tăng cột. Một nhấn D-pad hoặc một lần nhả vuốt qua ngưỡng thiết kế 24 dp phát đúng một lệnh. Vuốt chéo lấy trục có độ dịch chuyển lớn hơn; nếu bằng nhau thì bỏ qua. Giữ nút, kéo dài hoặc đa chạm không lặp bước. Khóa nhận lệnh di chuyển trong lúc một lượt đang được chốt. Chấp nhận Pause/nền độc lập với hoạt ảnh.

Kiểm tra tọa độ nằm trong ma trận **trước** khi đọc ô, sau đó kiểm tường. Nếu hợp lệ, tăng bộ đếm đúng một, kể cả khi quay lại ô cũ hoặc vào E sớm. Nếu sai, giữ nguyên ô, bước, ma và sức chạy, nháy cạnh va. Đồng hồ vẫn chạy khi người chơi đang hoạt động.

## 7. Checkpoint System · Kiểm đơn

Mỗi ID món duy nhất trong một cấp gắn với một ô sàn lấy hàng ngay cạnh kệ. Các số 1–7 là ID, có thể thu theo thứ tự bất kỳ. Lần đầu Linh sống sót trên ô món, thêm ID vào tập đã thu; HUD lấy số phần tử của tập. Lần sau giữ dấu kiểm, bỏ qua âm báo nhận món. Tại E, hiệu tập “món bắt buộc trừ món đã lấy” cung cấp cả số thiếu và danh sách tên. Ví dụ tại ca 1: **“Còn thiếu 1 món: chai nước.”** Banner không chặn lối. Nếu hiệu tập rỗng, kết thúc một lần.

## 8. Level Progression · Tiến trình

Màn chọn ca gồm sáu phiếu, ghi tên cấp, danh sách món, địa điểm giao, trạng thái mở và kỷ lục. Lần đầu chỉ mở ca 1. Thắng cấp n mở cấp n+1 nếu có. Thua hoặc hủy phiên giữ nguyên các cấp đã mở. Mỗi cấp có mốc hẹn đề xuất lần lượt 90, 120, 150, 200, 270, 360 giây; đúng hẹn khi thời gian thực chơi ≤ mốc. Trễ hẹn vẫn giao được đơn. Nhãn đúng/trễ hẹn và xếp hạng theo bước phục vụ hai mục đích khác nhau. Thắng ca 6 mở đoạn kết; về danh sách có thể chơi lại bất kỳ ca nào.

**Màn thăng chức.** Chỉ hiển thị “Chúc mừng quản lý mới!” sau khi thắng ca 6 với đủ 7 món, gồm chìa khóa. Chứng nhận ghi 6/6 ca, thời gian tổng của lần thắng đầu ở từng ca, chức vụ Quản lý đêm và 7/7 món đơn cuối. Ảnh duyệt dùng thời gian mẫu; dữ liệu thật lấy từ tiến độ. Ghi thời gian lần thắng đầu cùng mở khóa, thắng lại ca không cộng trùng. Các nút Về menu chính, Chơi lại ca và Thành tích dẫn tới các luồng hiện có. Linh mặc suit ở cảnh thăng chức; gameplay dùng tạp dề như trước.

## 9. Level Design · Ma trận, sơ đồ và kiểm chứng

![Sơ đồ sáu ca, vị trí S, E, từng món và tuyến ma](So-do-me-cung.svg)

**Quy ước.** # là tường/kệ, dấu chấm là sàn, S là điểm đầu, E là điểm giao. Trong chuỗi thao tác, ↓4 là bấm xuống bốn lần, mũi tên đứng riêng là một bước, ⚡ là bấm Tăng tốc ngay trước mũi tên tiếp theo. Mỗi chuỗi bắt đầu từ phiên mới với ma ở pha ban đầu.

### Ca 1 · Khách không có bóng

Quầy giao vẫn gần S để dạy kiểm đơn. Một món nằm sát điểm đầu, món còn lại phải vòng qua bốn dãy kệ; quay về theo đường hình học ngắn nhất bị ma chặn. Đường thắng mẫu dùng Tăng tốc ở nhánh giữa.

```text
#########
#S.E#...#
#.#.###.#
#1#...#.#
#.###.#2#
#...#...#
#.#.#.#.#
#.#.....#
#########
```

| Vị trí | (hàng, cột) | Khoảng cách ngắn nhất từ S trên lưới |
|---|---|---:|
| S | (2, 2) | 0 |
| 1 · Hộp cơm | (4, 2) | 2 |
| 2 · Chai nước | (5, 8) | 11 |
| E | (2, 4) | 2 |

**Tuyến ma ban đầu.** G1 (4, 6) ↔ (6, 6). Mỗi ma bắt đầu ở đầu thứ nhất, nhìn theo tuyến tới đầu thứ hai.

**Đường tối ưu chỉ xét lưới:** 24 bước · `↓4→2↓2→4↑3↓←2↑2←2↑2`.  
**Đường thắng tối ưu có ma:** 32 bước · `↓4→2↓2→4↑3↓←⚡←↓2←2↑2←2↑4→2`. Thứ tự lấy 1 → 2 rồi giao tại E. Dấu `·` là Chờ, không tăng bước.

Toàn bộ 33/33 ô đi được nối với S. Tuyến thắng đã kiểm đủ món, tiếp xúc và tầm nhìn của từng ma.

### Ca 2 · Tiếng chuông tủ lạnh

Kệ lạnh chia các điểm lấy hàng và điểm giao thành nhiều nhánh. Hai ma tàng hình canh tuyến phía tây; đường thắng vòng lên phía bắc trước rồi thu các món phía nam. Có thể soi ngã rẽ tại chỗ.

```text
###########
#S#......3#
#.#.###.#.#
#.#.#...#.#
#.#.#.#.###
#.....#...#
#.#######.#
#.#2..#.E.#
#.#.#.#.#.#
#...#.1.#.#
###########
```

| Vị trí | (hàng, cột) | Khoảng cách ngắn nhất từ S trên lưới |
|---|---|---:|
| S | (2, 2) | 0 |
| 1 · Sữa | (10, 7) | 17 |
| 2 · Pin | (8, 4) | 12 |
| 3 · Bánh mì | (2, 10) | 16 |
| E | (8, 9) | 19 |

**Tuyến ma ban đầu.** G1 (7, 2) ↔ (9, 2) · G2 (10, 2) ↔ (10, 4). Mỗi ma bắt đầu ở đầu thứ nhất, nhìn theo tuyến tới đầu thứ hai.

**Đường tối ưu chỉ xét lưới:** 43 bước · `↓8→2↑2→2↓2→2↑2→2↑2←2↑4→2←2↓4→2↓2←`.  
**Đường thắng tối ưu có ma:** 45 bước · `↓4→4↑2→2↑2→2←2↓4→2↓2←2↓2←2↑2←2→2↓2→2↑2→`. Thứ tự lấy 3 → 1 → 2 rồi giao tại E. Dấu `·` là Chờ, không tăng bước.

Toàn bộ 51/51 ô đi được nối với S. Tuyến thắng đã kiểm đủ món, tiếp xúc và tầm nhìn của từng ma.

### Ca 3 · Người nhận mang tên Linh

Kệ dài chia cửa hàng thành các cánh qua lối một ô. Món số 4 ở cuối nhánh phía bắc, cửa giao tách khỏi tuyến gom hàng. Ba ma da tạo nước ở các lối nối; đường mẫu dùng một lượt Chờ để đi qua đúng pha.

```text
#############
#S#.........#
#.###.#.#####
#...#4#.....#
###.#######.#
#.#.....#E..#
#.#.###.#3#.#
#.....#.#.#.#
#.#.#.#.#.#.#
#.21#...#...#
#.#######.#.#
#.........#.#
#############
```

| Vị trí | (hàng, cột) | Khoảng cách ngắn nhất từ S trên lưới |
|---|---|---:|
| S | (2, 2) | 0 |
| 1 · Mì ly | (10, 4) | 10 |
| 2 · Khăn giấy | (10, 3) | 11 |
| 3 · Đèn pin | (7, 10) | 27 |
| 4 · Nước suối | (4, 6) | 42 |
| E | (6, 10) | 28 |

**Tuyến ma ban đầu.** G1 (8, 10) ↔ (10, 10) · G2 (6, 8) ↔ (8, 8) · G3 (8, 2) ↔ (10, 2). Mỗi ma bắt đầu ở đầu thứ nhất, nhìn theo tuyến tới đầu thứ hai.

**Đường tối ưu chỉ xét lưới:** 56 bước · `↓2→2↓6←2↓2→8↑6→2↑2←4↑2←2↓2↑2→2↓2→4↓2←2`.  
**Đường thắng tối ưu có ma:** 58 bước · `↓2→2↓6←2↓2→7·→↑2→2↑6←4↑2←2↓2↑2→2↓2→4↓2←2↓↑`. Thứ tự lấy 1 → 2 → 4 → 3 rồi giao tại E. Dấu `·` là Chờ, không tăng bước.

Toàn bộ 74/74 ô đi được nối với S. Tuyến thắng đã kiểm đủ món, tiếp xúc và tầm nhìn của từng ma.

### Ca 4 · Kiểm kho lúc 03:00

Dãy kệ chữ L chia kho thành đường vòng phía trên, hành lang cắt ngang giữa và lối đi men tường phía dưới. Hai ma thường giữ các nhánh ngoài, ma tàng hình ở phía bắc và ma da để lại nước ở đường vòng phía nam. Món số 4 nằm sâu ở cánh đông, còn chuông giao ở phía tây của trục dưới.

```text
###############
#S#.....5.#...#
#.#.#.###.#.###
#.#.#.#...#.4.#
#.###.#.###.#.#
#.....#.#...#.#
#######.#.###.#
#.....#.#.1...#
#.#.#.#.###.#.#
#.#.#3..#...#.#
#.#.###.#.###.#
#...2.E...#...#
###.#######.###
#.............#
###############
```

| Vị trí | (hàng, cột) | Khoảng cách ngắn nhất từ S trên lưới |
|---|---|---:|
| S | (2, 2) | 0 |
| 1 · Hộp cơm | (8, 11) | 37 |
| 2 · Sữa | (12, 5) | 31 |
| 3 · Pin | (10, 6) | 28 |
| 4 · Mì ly | (4, 13) | 43 |
| 5 · Khăn giấy | (2, 9) | 15 |
| E | (12, 7) | 29 |

**Tuyến ma ban đầu.** G1 (6, 14) ↔ (8, 14) (thường) · G2 (14, 5) ↔ (14, 7) (ma da) · G3 (2, 5) ↔ (2, 7) (tàng hình) · G4 (8, 2) ↔ (10, 2) (thường).

**Đường tối ưu chỉ xét lưới:** 69 bước · `↓4→4↑4→4↓2←2↓6←2→2↓2→2↑2→2↑2→2↑4←→↓4←3→↓2←2↓2←5→2`.  
**Đường thắng tối ưu có ma:** 71 bước · `↓4→4↑3·⚡↑→4↓2←2↓6←2→2↓2→2↑2→2↑2←2↑2→2↑2→←↓2←2↓2→2↓2←2↓2←5→2`. Thứ tự lấy 5 → 3 → 1 → 4 → 2 rồi giao tại E. Chờ không tính bước. Thời gian thực phụ thuộc thời điểm thao tác và ô nước.

Toàn bộ 101/101 ô đi được nối với S. Có 124 ô chắn kể cả biên. Đơn gồm 5 món, giao tại chuông kiểm kho, mốc đề xuất 200 giây.


### Ca 5 · Chuyến giao cuối cùng

Nhiều kệ ngang nối qua vách đứng, khiến các ô gần nhau trên hình thường cách nhau bằng một vòng dài. Ba khu cần qua là cánh tây, kho trung tâm và cánh đông. Hai ma tàng hình canh trục nối, hai ma da làm ướt lối giữa, một ma thường canh lối bắc. Cửa xuất ở hàng 2, nhưng hai món ở tận đáy kho.

```text
#################
#S..#...#...E51.#
#.#.#.###.#.#.#.#
#...#.#...#.#...#
#.#.#.#.###.#####
#.#.......#.....#
#.#.#####.#####.#
#.#.#...2.#.....#
#.#.#####.#.#####
#.#.......#.....#
#.#####.#######.#
#3#.....#.....#.#
#.#######.###.#.#
#...#.....#...#.#
###.#.#.#.#.###.#
#.....#..4#...6.#
#################
```

| Vị trí | (hàng, cột) | Khoảng cách ngắn nhất từ S trên lưới |
|---|---|---:|
| S | (2, 2) | 0 |
| 1 · Nước suối | (2, 15) | 21 |
| 2 · Bánh mì | (8, 9) | 15 |
| 3 · Pin | (12, 2) | 10 |
| 4 · Đèn pin | (16, 10) | 26 |
| 5 · Sữa | (2, 14) | 20 |
| 6 · Mì ly | (16, 15) | 39 |
| E | (2, 13) | 19 |

**Tuyến ma ban đầu.** G1 (6, 5) ↔ (6, 7) (tàng hình) · G2 (13, 10) ↔ (15, 10) (ma da) · G3 (8, 6) ↔ (8, 8) (thường) · G4 (2, 4) ↔ (4, 4) (tàng hình) · G5 (10, 8) ↔ (12, 8) (ma da).

**Đường tối ưu chỉ xét lưới:** 101 bước · `→2↓4→6↓2←→↑2←6↑2←2↓10→2↓2→2↑2→4↓2↑4→4↓2←2↓2→4↑6←4↑2→4↑2←4↑4→3←2`.  
**Đường thắng tối ưu có ma:** 105 bước · `↓12→2↓2→2↑2→2↓2→2←2↑2→·⚡→↑2→4↓2←2↓2→4↑6←4↑2→4↑2←4↑4←2↓2←2↓2→2↓·↓←→↑2·←2↑2→2↑2→5←2`. Thứ tự lấy 3 → 4 → 6 → 2 → 5 → 1 rồi giao tại E. Chờ không tính bước. Thời gian thực phụ thuộc thời điểm thao tác và ô nước.

Toàn bộ 132/132 ô đi được nối với S. Có 157 ô chắn kể cả biên. Đơn gồm 6 món, giao tại cửa xuất hàng cuối, mốc đề xuất 270 giây.


### Ca 6 · Chìa khóa quản lý

Kho cũ, quầy tiếp vận và khu văn phòng thông nhau qua các lối hẹp đi vòng sau kệ. Có **hai ma thường, hai ma tàng hình lệch pha và ba ma da**. Chìa khóa quản lý là món số 7. Linh phải chọn lúc băng qua các hành lang tuần tra, soi giao lộ và chờ vũng nước khô nếu cần. Chìa khóa ở gần E trên hình nhưng chỉ tới được từ đường vòng phía dưới. Cửa văn phòng nhận đơn đủ 7 món. Mốc giao đúng hẹn đề xuất 360 giây.

```text
###################
#S..#...#......3..#
###.#.#.#.#.###.#.#
#...#.#.#2..6...#1#
#.###.#.#.#.#5###.#
#.#...#.#.#.#.....#
#.#.###.#.#.#######
#..4..#.#.#...#...#
#####.#.#.###.#.#.#
#...#...#.#...#.#.#
#.###.#.###.###.#.#
#...#.....#.....#.#
#.#.#####.#####.#.#
#.#.....#.#...#.#.#
#.#####.#.#.#.#.#.#
#.#...#...#E#.#.#.#
#.#.#.#.#.#7#.###.#
#...#.......#.....#
###################
```

| Vị trí | (hàng, cột) | Khoảng cách ngắn nhất từ S trên lưới |
|---|---|---:|
| S | (2, 2) | 0 |
| 1 · Hộp cơm | (4, 18) | 86 |
| 2 · Chai nước | (4, 10) | 78 |
| 3 · Sữa | (2, 16) | 82 |
| 4 · Pin | (8, 4) | 12 |
| 5 · Bánh mì | (5, 14) | 79 |
| 6 · Mì ly | (4, 13) | 77 |
| 7 · Chìa khóa quản lý | (17, 12) | 31 |
| E | (16, 12) | 32 |

**Tuyến ma ban đầu.** G1 (5, 10) ↔ (7, 10) (ma da) · G2 (3, 8) ↔ (5, 8) (ma tàng hình) · G3 (6, 15) ↔ (6, 17) (ma thường) · G4 (16, 4) ↔ (18, 4) (ma da) · G5 (14, 4) ↔ (14, 6) (ma tàng hình) · G6 (8, 8) ↔ (10, 8) (ma thường) · G7 (14, 8) ↔ (16, 8) (ma da).

**Đường tối ưu chỉ xét lưới:** 144 bước · `→2↓2←2↓4→4↓2→2↓2→2↓6→2↑4→2↓4→4↑10←2↓4←4↑2→2↑2←2↑4→4↑2→2↓4←4↑2←4→2↓4→2↓2←2↓2→4↑4→2↓10←4↑4←2↓2`.  
**Đường thắng tối ưu có ma:** 146 bước · `→2↓2←2↓4→4↓2→⚡→↓2→2↓6→2↑4→2↓4→4↑10←2↓4←4↑2→2↑2←2↑4→4↑2→2↓2↑2←2↓2←2↓↑←4→2↓4→2↓2←2↓2→4↑4→2↓10←4↑4←2↓2`. Thứ tự lấy 4 → 7 → 6 → 3 → 1 → 5 → 2 rồi giao tại E.

Toàn bộ 168/168 ô sàn nối với S. Có 193 ô chắn tính cả viền. Đường thắng mẫu dùng Tăng tốc một lần.


**Cách kiểm tra.** Duyệt theo chiều rộng từ S trên bốn láng giềng để xác định toàn bộ ô đi tới được và khoảng cách giữa các mục tiêu. Xét mọi thứ tự thu những món còn lại, cộng các khoảng cách ngắn nhất rồi về E, lấy tổng nhỏ nhất làm cận dưới hình học. Sau đó tìm kiếm trạng thái gồm ô Linh, tập món, pha chạy và với từng ma: ô, hướng, pha tuần tra, đích truy đuổi hoặc trạng thái quay về. Mỗi bước đi có chi phí 1, Chờ có chi phí 0. Xét cả khả năng bật ⚡ trước bước đi và loại bỏ trạng thái bị bắt. Tăng giới hạn bước từ cận dưới; cắt nhánh khi số bước đã đi cộng cận dưới phần còn lại vượt giới hạn. Cùng một trạng thái chỉ cần giữ lần tới ít bước nhất. Lần đầu có lời giải xác nhận tối ưu theo bước. Ca 1 loại giới hạn 24–31, ca 2 loại 43–44, ca 3 loại 56–57, ca 4 loại 69–70, ca 5 loại 101–104 và ca 6 loại 144–145. Thời gian thực phụ thuộc người chơi nên các mốc này dùng để kiểm bước, không dự đoán kỷ lục thời gian.

## 10. Game State Machine · Máy trạng thái

| Trạng thái hiện tại | Sự kiện → trạng thái kế | Hành vi khi chuyển |
|---|---|---|
| Khởi động | Đọc dữ liệu → Trang chủ | Kiểm phiên bản, tạo tiến độ ban đầu nếu lần đầu; hiện Chơi tiếp nếu có phiên. |
| Trang chủ / Chọn ca | Chọn cấp đã mở → Phiếu đơn | Nếu có phiên dở, hỏi trước khi thay. Bấm hủy giữ nguyên phiên cũ. |
| Phiếu đơn | Bắt đầu → Đang chơi | Tạo ID lượt, đặt S, túi rỗng, bước/giờ = 0, ma ở A. |
| Đang chơi | Di chuyển / Chờ / ⚡ / cửa sớm → Đang chơi | Áp dụng mục 5–7, lưu trước khi công bố kết quả lệnh. |
| Đang chơi | Pause / mất hoạt động → Tạm dừng | Chốt thời gian, khóa input, lưu. Gọi lặp có cùng kết quả. |
| Tạm dừng | Tiếp tục khi app ở foreground → Đang chơi | Mở đoạn thời gian mới. Có thể về Trang chủ và giữ phiên. |
| Khởi động / Trang chủ | Mở phiên dở → Tạm dừng | Khôi phục toàn bộ thế cờ, chờ xác nhận. |
| Đang chơi | Va ma → Bị bắt; đủ món ở E và sống → Kết quả | Đóng lượt, dừng giờ; chỉ nhánh thắng xét kỷ lục/mở cấp. |
| Bị bắt / Kết quả | Thử lại → Phiếu đơn; Về danh sách → Chọn ca | Tạo lượt mới khi bấm Bắt đầu. Kết quả còn có Ca tiếp theo hoặc Xem kết ở ca 6. |
| Bất kỳ lúc ghi | Lỗi lưu → Tạm ngưng, báo lỗi | Giữ snapshot đã xác nhận, dừng nhận lệnh; thử lại giao dịch hoặc tải mốc đã lưu. |

## 11. Timer System · Đồng hồ

Đo bằng đồng hồ đơn điệu khi **Đang chơi**, gồm cả lúc suy nghĩ và đứng chờ. Dùng thời gian tích lũy cộng chênh lệch từ lúc vào đoạn hoạt động hiện tại. HUD hiện MM:SS theo giây hoàn tất; kết quả hiện đến mili giây để giải thích hai lượt sát nhau. Đồng hồ bắt đầu khi có thể nhận thao tác, chốt tại thao tác thắng/thua. Trang phiếu, Pause, nền, chờ khôi phục, kết quả và cảnh truyện không tính giờ. Đổi giờ hệ thống không ảnh hưởng. Sau khi trở lại app luôn cần bấm Tiếp tục.

## 12. Ranking và Best Result System · Xếp hạng

Chỉ so các lượt thắng cùng cấp và cùng phiên bản luật/bản đồ. Khóa so sánh tăng dần là **(bước, thời gian thực chơi tính bằng ms)**. Lượt thắng đầu lập kỷ lục; ít bước hơn luôn thắng; cùng bước thì nhanh hơn thắng; bằng cả hai giữ kỷ lục cũ. Ví dụ ở ca 1, 32 bước/60,000 giây xếp trên 34 bước/52,000 giây; 32 bước/59,850 giây phá kỷ lục 32 bước/60,000 giây. Chờ không tăng bước nhưng thời gian thực vẫn trôi. Bảng kết quả hiện bước, giờ, nhãn hẹn, kỷ lục cá nhân và thông báo khi lập/phá kỷ lục. Thua không ghi đè thành tích.

## 13. Save/Load System · Lưu và phục hồi

Một phiên dở toàn ứng dụng. Ghi tuần tự khi bắt đầu, sau lệnh hợp lệ (kể cả Chờ, bật ⚡), Pause, vào nền và mỗi giây HUD sắp hiển thị. Snapshot sau chứa cả thay đổi của lượt. Chỉ xác nhận lượt và giây mới trên UI sau khi ghi thành công. Khi thắng, lưu kết quả, mở khóa, cập nhật kỷ lục và đóng phiên trong **một giao dịch**. ID lượt ngăn nhân đôi kết quả khi thử ghi lại. Lưu kết quả chốt để lần mở sau khi bị đóng giữa màn thắng vẫn xem được biên nhận.

Mở lại phải phục hồi tọa độ, ID món đã thu, bước, thời lượng đã chốt, từng ma, trạng thái ⚡ và cấp mở. Hệ điều hành có thể ngắt tiến trình ngay giữa hai lần ghi. Khi đó khôi phục snapshot bền vững gần nhất: ô và giây HUD đã xác nhận phải khớp; phần thời gian dưới một giây chưa hiển thị có thể mất. Không cộng thời gian app đã đóng. Kiểm schema, phiên bản cấp, miền tọa độ, ID và trạng thái trước khi nhận input. Phiên lỗi/khác phiên bản: giữ bản lưu để chẩn đoán, thông báo và cho bắt đầu lại ca, bảo toàn tiến độ hợp lệ.

## 14. UI/UX Flow · Hành trình người chơi

1. Linh xuất hiện trước cửa hàng. Người chơi mở ứng dụng offline, xem cảnh tuyển dụng ngắn hoặc bỏ qua. Trang chủ có Chơi mới/Chọn ca, Chơi tiếp khi có dữ liệu, cài đặt âm/rung.
2. Mở Chọn ca. Chạm ca khóa chỉ hiện điều kiện mở. Chọn **Khách không có bóng**, đọc phiếu hai món, thấy điểm giao và mốc 90 giây. Bấm Bắt đầu; hướng dẫn lượt đầu chỉ vị trí HUD, kệ và D-pad.
3. HUD kính phía trên gồm tên ca, thông tin lưới, thời gian, bước, số món, Cài đặt và Pause. Bản đồ vuông chạm hai mép ngang. Sàn gạch kéo hết khung 9:16; D-pad mờ nằm dưới trái, Đèn pin 3/3, Tăng tốc 1 và Chờ ∞ nằm dưới phải. Label đơn và điểm giao ngay dưới bản đồ. Cài đặt từ màn chơi đi qua Pause để chốt đồng hồ. Mục tiêu chạm tối thiểu đề xuất 48 dp, tránh vùng thao tác hệ thống. Vuốt trên bản đồ, chạm nút ở dưới; nút phải có nhãn đọc màn hình. Giữ đủ ba chỉ số ở màn điện thoại nhỏ.
4. Ở S, thử đi lên gặp tường. Đi phải hai ô đến quầy sẽ thấy thiếu hai món. Có thể rời quầy đi lấy tiếp. Khi lấy món, phiếu gạch đúng dòng; nếu quay lại lấy nữa, bộ đếm giữ nguyên. Khi bị phát hiện, mắt sáng và vệt nhìn chỉ hướng để quyết định rẽ hay tăng tốc.
5. Có thể Pause giữa đường, đưa app xuống nền rồi mở lại. Màn tạm dừng hiện tên ca, bước, món và giờ; bấm Tiếp tục sẽ gặp đúng ma ở đúng hướng. Nếu bị bắt, màn thua có Thử lại hoặc Về danh sách.
6. Giao đủ ở ca 1, xem biên nhận và cấp mới mở. Sang ca 2, đọc tên điểm giao tại chuông số 2, gom đủ ba món và giao. Ca 3 đưa Linh đến khu tiếp vận với bốn món. Ca 4 mở kho kiểm hàng, ca 5 mở đường tới văn phòng sau sáu món. Ca 6 giao đủ bảy món và nhận chức quản lý đêm. Xem kết rồi về danh sách, cả sáu ca đã mở.
7. Chạm một cấp đã thắng để chơi lại. Lượt mới bắt đầu ở S, các món xuất hiện lại, kỷ lục trước đó hiển thị trên thẻ cấp. Nếu đạt thành tích tốt hơn, biên nhận cho thấy kết quả cũ → mới. Nếu đang có phiên dở ở cấp khác, hộp xác nhận ghi rõ phiên nào sẽ bị thay.

## 15. Animation và Visual Effects · Hình ảnh chuyển động

Phối cảnh trực giao 2.5D, sàn xanh xám, kệ có bóng cạnh, checkpoint viền vàng, ma tím với sọc hướng nhìn và ký hiệu mắt. Bố trí mặt trên kệ thấp để thấy ô sàn phía sau. Đề xuất nội suy bước khoảng 120 ms; khi chạy khoảng 80 ms, giữ nguyên quãng một ô. Va tường nháy cạnh khoảng 150 ms. Nhận món dập dấu lên phiếu, cửa đủ hàng đổi từ khóa sang cờ. Bị bắt chuyển sang khung camera an ninh ngắn có thể bỏ qua. Chế độ giảm chuyển động dùng chuyển trạng thái trực tiếp. Mọi hiệu ứng lấy dữ liệu từ trạng thái luật đã chốt.

## 16. Audio và Haptic Feedback · Âm thanh và rung

Tiếng tủ lạnh làm nền, máy quét kêu một tiếng khi nhận món lần đầu, chuông kép khi giao đủ. Bánh xe đẩy đổi nhịp khi ma phát hiện, đi kèm biểu tượng mắt; thiếu món có banner và âm báo ngắn. Nếu bật rung, va tường rung nhẹ một nhịp, bị bắt rung hai nhịp. Bật/tắt riêng âm và rung, lưu tùy chọn, dừng phát khi Pause/nền; không phát lại tiếng thu món khi khôi phục. Tất cả âm dự kiến đóng gói offline.

## 17. Technical Architecture · Kiến trúc dự kiến

**Flutter/Dart trong Android Studio**, cùng bộ luật và giao diện cho Android/iOS. Thành phần đề xuất: (1) danh mục cấp cục bộ, (2) bộ xử lý lượt quyết định kết quả từ trạng thái và lệnh, (3) bộ điều phối phiên nhận sự kiện giao diện/vòng đời và quản lý đồng hồ, (4) kho SQLite, (5) Flutter widgets cho các màn và CustomPainter để vẽ sơ đồ 2.5D. UI gửi ý định; bộ luật tính snapshot; bộ điều phối ghi bền vững rồi phát trạng thái mới tới UI. Tách hoạt ảnh, âm/rung khỏi phép tính đường đi. Mỗi ca dùng chung bộ xử lý, chỉ thay dữ liệu. Không cần mạng hoặc hệ vật lý.

Android Studio trên Windows dùng cho phát triển và chạy Android. Để nghiệm thu đa nền tảng cần thêm build và chạy các ca chức năng trên iOS bằng macOS/Xcode. Kotlin + Jetpack Compose thuần Android chỉ đáp ứng Android; Kotlin Multiplatform + Compose Multiplatform là phương án nếu lớp học bắt buộc Kotlin. Góc nhìn thứ nhất, nếu được duyệt, chỉ thêm trình vẽ và hướng camera; dùng chung ma trận, luật va chạm, tập món, vị trí ma và kết quả. [Flutter trong Android Studio](https://docs.flutter.dev/tools/android-studio) · [Thiết lập iOS](https://docs.flutter.dev/platform-integration/ios/setup) · [Compose Multiplatform](https://kotlinlang.org/compose-multiplatform/)

## 18. Data Storage Design · Thiết kế dữ liệu

| Dữ liệu | Khóa và trường chính | Ràng buộc |
|---|---|---|
| Định nghĩa cấp đóng gói | levelId + mapVersion; luật, ma trận, ID/tên món, E, tuyến ma, mốc hẹn | Một S/E, mỗi món đúng một ô sàn, tuyến nối ô hợp lệ; thay bố cục phải đổi phiên bản. |
| Tiến độ | levelId; đã mở, đã hoàn thành, thời lượng thắng lần đầu | Ca 1 mở mặc định; cấp đã mở không bị khóa lại khi chơi lại/thua. |
| Thành tích | levelId + phiên bản bản đồ/luật; bestSteps, bestElapsedMs, bestRunId | Chỉ cập nhật nguyên bộ nếu tốt hơn. |
| Phiên hoạt động | slot duy nhất; runId, revision, schemaVersion, levelId, phiên bản bản đồ/luật, trạng thái, ô Linh, tập món, steps, elapsedMs, pha ẩn, đèn và lượt đèn còn lại, hạn nước và khóa chậm còn lại (§5), nhịp tăng tốc (sẵn sàng/đã bật/còn bước hai/đã dùng) | Ghi nguyên snapshot; revision cũ không được ghi đè bản mới. |
| Ma trong snapshot | ghostId; ô, hướng, chỉ số chu kỳ, chế độ tuần tra/truy đuổi/quay về, ô mục tiêu cuối | Số ma theo cấp; quan hệ với đúng phiên và revision. |
| Biên nhận gần nhất | runId duy nhất, cấp, kết cục, bước, ms, đúng hẹn, kỷ lục trước/sau | Ghi cùng tiến độ trong giao dịch kết thúc, có thể mở lại sau gián đoạn. |
| Tùy chọn | Khóa tùy chọn; âm, rung, giảm chuyển động | Có mặc định khi cài mới. |

## 19. Testing Scenarios · Kế hoạch kiểm thử và minh chứng

Các đường mục 9 đã kiểm trên mô hình thiết kế. Bảng sau là **ca nghiệm thu dự kiến** trên bản chạy Android/iOS; ảnh concept và sơ đồ không thay ảnh chụp ứng dụng trong báo cáo.

| ID | Thiết lập và thao tác | Kết quả mong đợi |
|---|---|---|
| T01 | Cài mới offline, mở chọn ca; chạm ca 2 trước khi thắng ca 1 | Chỉ ca 1 vào được; ca 2 nêu điều kiện; cả sáu phiếu hiện đúng. |
| T02 | Ca 1 tại S, bấm ↑; thử vuốt dài hướng phải rồi giữ nút | ↑ không thay trạng thái lượt; một vuốt hợp lệ chỉ tăng một bước. **Ảnh A:** ô (2,2), 0 bước, 0/2, phản hồi cạnh tường. |
| T03 | Kiểm bộ luật bằng lưới thử có ô sàn ở rìa; tại hàng 1 đi ↑, cột 1 đi ←; lặp ở cạnh dưới/phải | Từ chối trước khi truy cập ma trận, không lỗi, không đổi ma/bước/⚡. Viền tường bản đồ chính che nhánh này khi chơi bình thường. |
| T04 | Ca 1, từ S đi ↓2 lấy hộp cơm, ↑ rồi ↓ về cùng ô | Vẫn 1/2, chỉ một lần đánh dấu và phát âm nhận; các bước quay lại vẫn được đếm. |
| T05 | Ca 1 từ S đi →2 tới E, sau đó rời E sang trái | **Ảnh B:** (2,4), 2 bước, 0/2, thiếu đúng hai tên món. Rời được quầy và phiên còn hoạt động. |
| T06 | Chạy chuỗi thắng từng cấp ở mục 9 từ phiên mới | Đúng thứ tự món, đủ 2/2, 3/3, 4/4, 5/5, 6/6, 7/7; bước 32/45/58/71/105/146. **Ảnh C:** biên nhận có giờ, bước, kỷ lục và ca tiếp theo; ở cấp cuối có kết truyện. |
| T07 | Pause giữa lượt trong 5 giây, thử bấm hướng; Resume, đi tiếp | HUD, tọa độ và ma đứng nguyên cho tới khi tiếp tục. Chỉ một đồng hồ chạy sau Resume. |
| T08 | Ca 1 đi ↓2, ghi ảnh; chuyển nền 10 giây, đóng/mở app, chọn Chơi tiếp | **Ảnh D1/D2:** cùng (4,2), 2 bước, 1/2, giờ đã chốt, vị trí/hướng ma. Không phát lại sự kiện lấy món. So snapshot tạm dừng trước/sau để đối chiếu chính xác ms. |
| T09 | Ép dừng sau bước đã xác nhận, khi ⚡ còn bước hai, rồi giữa giao dịch thắng; khởi động lại cho từng trường hợp | Phục hồi snapshot hoàn chỉnh, hướng/pha ma và ⚡ khớp. Kết quả giao dịch thắng hoặc nguyên trạng trước thắng; không mở khóa hoặc ghi biên nhận hai lần. |
| T10 | Phát lại một cấp đã thắng; phá kỷ lục bằng ít bước hơn, bằng bước nhanh hơn, hòa tuyệt đối và nhiều bước hơn | Ván mới về S, 0 món; chỉ hai trường hợp tốt hơn thay bản ghi cũ. Hủy thay phiên giữ phiên dở. |
| T11 | Cho Linh bị nhìn thấy, khuất sau kệ, chạm ma, hoặc đi đối đầu; thử Chờ và ⚡ | Ma tới ô cuối biết rồi quay về nếu mất dấu; tiếp xúc dẫn tới thua; Chờ tốn 0 bước; ⚡ không vượt tường, ma nghỉ đúng bước đầu và chỉ dùng một lần. |
| T12 | Giao ngay tại mốc hẹn và sau mốc; tắt âm/rung; chơi trên Android và iOS ở chế độ máy bay | Đúng/trễ hẹn theo ms, cả hai đều thắng. HUD, lưu phiên, mở khóa và bộ luật tương đương trên cả hai bản. |
| T13 | Gây lỗi ghi hoặc mở snapshot có tọa độ/phiên bản sai | Thông báo có hướng xử lý, không tiến thêm ở lượt chưa xác nhận, bảo toàn kỷ lục hợp lệ. |
| T14 | Nếu duyệt góc nhìn thứ nhất, đổi camera giữa lượt rồi bước vào tường và quay lại | Vị trí, túi hàng, bước và ma đồng nhất; đổi góc nhìn không tạo lượt. |
| T15 | Ca 2, quan sát G1/G2 qua bốn lượt; soi một ma ẩn trước mặt rồi xoay đèn vào kệ | Hai ma đổi pha lệch nhau; trong tia thấy rõ, sau kệ vẫn ẩn. Soi tại chỗ không tăng bước/lượt. Chạm ma ẩn vẫn thua. |
| T16 | Ca 3, cho ma rời ô rồi vào ô ở 1.999 ms và đúng 2.000 ms trong hai lượt thử độc lập | Lần đầu chịu chậm, lần sau sàn khô. Một bước hợp lệ chỉ cộng một; thu món/giao hàng hoạt động trên ô ướt. Đi lại cùng ô không thu trùng. |
| T17 | Pause khi vũng còn 700 ms và Linh đang chậm; chuyển nền, đóng/mở lại. Thử tương tự giữa pha ẩn với đèn bật | Vũng, khóa thao tác, giờ HUD, pha ma, trạng thái và hướng đèn khớp snapshot; không trừ thời gian chạy nền. |
| T18 | Đến ca 4 và ca 5, soi qua một kệ, đi vào nước và chuyển nền khi còn hai ma tàng hình lệch pha ở ca 5 | Tia dừng trước kệ. Nước chỉ xuất phát từ ma da. Khôi phục đúng ID, loại và pha mỗi ma. Thắng ca 4 mở ca 5; thắng ca 5 mở ca 6. |
| T19 | Dùng đèn đủ ba lượt bật, thử lượt thứ tư sau khi tắt và khôi phục khi đang bật lượt cuối | Hiện 3/3 lúc đầu, chỉ giảm khi bật; lượt thứ tư bị từ chối. Snapshot giữ hướng, trạng thái và số lượt, người chơi vẫn có thể giao hàng. |
| T20 | Hoàn thành ca 5, vào cửa ca 6 khi thiếu chìa khóa, lấy đủ hàng rồi giao lại | Ca 5 mở ca 6. Cửa báo đúng món còn thiếu; giao đủ mới hiện chứng nhận 6/6. Phát lại ca không tăng tổng số ca hoặc cộng trùng giờ. |

Khi thu minh chứng, ghi thiết bị/hệ điều hành, bản build, cấp và bước thao tác bên cạnh mỗi ảnh. Với D1/D2, dùng cùng một runId; thử thêm một bước giống nhau sau phục hồi và trên phiên đối chứng để phát hiện lệch pha tuần tra.

## 20. Requirement Traceability Matrix · Đối chiếu yêu cầu

| Yêu cầu của giảng viên | Đặc tả GDD | Cách xác nhận |
|---|---|---|
| R1 · ≥3 mê cung, S/tường/checkpoint/E, tăng khó, chọn cấp | §8–9, §14. Sáu ma trận và hình sơ đồ có tọa độ, tuyến ma, đường thắng. | T01, T06; đối chiếu sơ đồ và ảnh chọn ca. |
| R2 · Một thao tác một ô, chặn tường và ngoài lưới | §5–6 | T02–03, T11; ảnh A. |
| R3 · Thu một lần, báo đúng số thiếu, tiếp tục | §7 | T04–05; ảnh B. |
| R4 · HUD ba chỉ số, dừng giờ khi Pause/nền | §10–11, §14 | T07–09; ảnh HUD và giờ trước/sau. |
| R5 · Kết quả giờ/bước, xếp hạng, kỷ lục từng cấp | §8, §12, §18 | T06, T10, T12; ảnh C. |
| R6 · Lưu mở khóa/kỷ lục/vị trí/món/bước/giờ và khôi phục chính xác | §13, §18 | T08–10, T13, T17; ảnh D1/D2 và so snapshot. |
| R7 · Bốn tình huống minh chứng trong báo cáo | §19 | A va tường, B cửa sớm, C hoàn thành, D1/D2 khôi phục. |
| R8 · Mở rộng góc nhìn thứ nhất, dùng chung dữ liệu/luật | §1, §17 | T14 nếu triển khai; ngoài phạm vi bắt buộc. |
| R9 · Mobile cross-platform trong Android Studio, offline | §1, §17–18 | T12 trên Android và iOS, đính kèm thông tin bản build. |
| Yêu cầu riêng của kịch bản · ma, chạy, chờ, sáu đơn và kết thúc | §2–5, §8–9, §14–16 | T06, T09, T11–12, T15–20. |

**Trạng thái bàn giao:** cập nhật kịch bản trong giai đoạn lập kế hoạch asset. Các con số về đường đi được kiểm theo luật di chuyển và tiếp xúc từ bản 1.0, cùng quy ước thời gian ở §5; ngưỡng vuốt, thời lượng hiệu ứng và mốc giao đúng hẹn là thông số thiết kế để kiểm thử trên thiết bị.
