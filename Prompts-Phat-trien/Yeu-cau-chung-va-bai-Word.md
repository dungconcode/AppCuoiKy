# Yêu cầu chung của thầy và tiêu chí nộp bài Midnight Checkout

## Sản phẩm và phạm vi

- Mỗi nhóm tối đa ba sinh viên, nhận ngẫu nhiên một trong 25 đề tài.
- Thầy cho phép Flutter/Dart hoặc React Native với JavaScript/TypeScript. Midnight Checkout đã chọn Flutter/Dart, dùng chung mã nguồn cho Android và iOS. Các gói điều hướng, lưu trữ và tích hợp thiết bị phải tương thích với cả hai nền tảng.
- Ứng dụng phải điều hướng được giữa các màn hình chính, kiểm tra đầu vào, lưu dữ liệu cục bộ và khôi phục dữ liệu cùng tùy chọn người dùng sau khi khởi động lại. Dự án chọn SQLite.
- Có thể dùng dữ liệu mẫu trên một thiết bị. Nhóm có thể tự tạo dữ liệu, sơ đồ mặt bằng, mã QR và hình minh họa. Với đề tài hai vai trò, nhóm có thể cung cấp công tắc đổi vai để kiểm thử.
- Phần mở rộng 3D là tùy chọn. Mọi chức năng bắt buộc phải dùng được qua giao diện di động tiêu chuẩn. Với Midnight Checkout, kiểm thử toàn bộ hành trình bằng giao diện 2.5D, D-pad hoặc vuốt.

## Bài Word được chấm điểm

Mỗi nhóm nộp **một tệp Microsoft Word (.docx), khổ A4, dài 20–30 trang**. Thầy chấm toàn bộ dựa trên tệp này. Chèn ảnh và kết quả kiểm thử trực tiếp vào bài để người chấm có thể đối chiếu từng kết luận.

Bài trình bày bài toán, người dùng dự kiến, yêu cầu chức năng, sơ đồ điều hướng, mô hình dữ liệu, framework đã chọn và kỹ thuật triển khai. Mô tả thiết bị hoặc trình giả lập, hệ điều hành và phiên bản thực tế đã kiểm thử. Ghi riêng kết quả từng nền tảng.

Dùng ít nhất một ví dụ cụ thể để giải thích luật hoặc phép tính chính. Ví dụ có thể dùng ca 1 để giải thích luật giao đơn. Khi Linh đứng tại E với giỏ 0/2, kết quả mong đợi là chưa giao đơn và HUD báo thiếu Hộp cơm, Chai nước. Khi Linh quay lại E an toàn với giỏ 2/2, kết quả mong đợi là giao đơn thành công. Đối chiếu với trạng thái và số liệu thật của lượt dùng làm minh chứng.

## Minh chứng và bảng kiểm thử

Ảnh phải chụp từ ứng dụng đang chạy. Mỗi ảnh có số hình và chú thích nêu **thao tác người dùng và kết quả nhìn thấy**. Các ca dưới đây là kế hoạch thu chứng cứ. Điền kết quả thực tế và số hình sau khi chạy.

| Ca kiểm | Đầu vào và thao tác | Kết quả mong đợi | Kết quả thực tế | Hình trong bài |
|---|---|---|---|---|
| A · Đầu vào không hợp lệ | Từ một ô sát kệ, bấm hướng vào kệ | Linh giữ nguyên ô, số bước và lượt ma giữ nguyên | Chưa ghi nhận | Chờ ảnh |
| B · Ngoại lệ giao thiếu | Ở ca 1, đến E khi chưa nhặt món | Đứng được tại E, thấy số lượng và tên hai món thiếu, vẫn đi ra được | Chưa ghi nhận | Chờ ảnh |
| C · Hành trình thành công | Chọn ca, xem phiếu, nhặt đủ món, đến E an toàn | Màn kết quả hiện đơn đã giao, thời gian và số bước của lượt | Chưa ghi nhận | Chờ ảnh |
| D1/D2 · Khôi phục | Chụp trạng thái đã lưu, đóng hẳn ứng dụng, mở lại và chọn chơi tiếp | Khôi phục cùng lượt ở Pause, đối chiếu vị trí, món, bước và giờ với ảnh trước khi đóng | Chưa ghi nhận | Chờ cặp ảnh |
| E · Tùy chọn | Đổi một tùy chọn trong Cài đặt, đóng hẳn ứng dụng rồi mở lại Cài đặt | Giá trị đã chọn được giữ sau khi mở lại | Chưa ghi nhận | Chờ cặp ảnh |

## Bảng đóng góp cá nhân cuối bài

Đặt bảng này ở cuối bài Word. Mỗi thành viên thực tế có một dòng. Ghi nhiệm vụ cụ thể và dẫn tới bằng chứng như mục triển khai, hình hoặc ca kiểm thử do thành viên thực hiện. Cả nhóm thống nhất tỷ lệ trước khi nộp, tổng các dòng bằng 100%.

| Họ và tên | Mã số sinh viên | Nhiệm vụ cụ thể | Bằng chứng công việc đã hoàn thành | Tỷ lệ công sức đã thống nhất |
|---|---|---|---|---|
| [Thành viên] | [MSSV] | [Phần việc] | [Mục, hình hoặc ca kiểm] | [%] |
