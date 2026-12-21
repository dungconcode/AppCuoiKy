# Kiểm tra chất lượng · GDD v1.5

- Sáu mê cung chính là 9×9, 11×11, 13×13, 15×15, 17×17 và 19×19. Các ô đi được nối với điểm bắt đầu, lần lượt 33, 51, 74, 101, 132 và 168 ô. Phát lại đường thắng theo tầm nhìn, tuần tra và tiếp xúc cho kết quả 32, 45, 58, 71, 105 và 146 bước; đủ 2, 3, 4, 5, 6 và 7 món rồi tới E. Soi đèn và khóa ngắn do nước giữ nguyên đơn vị bước.
- 21 mockup 1080×1920. [Trang duyệt mười hai màn](../screen_preview.html) dùng ảnh chính hiện hành. [Tile Test Map](../09_preview/tile_test_map.png) ghép tile với tư thế nhân vật mới.
- Cả sáu preview gameplay dùng bản đồ rộng 1.080 px, sàn gạch đến mép khung, HUD kính, cụm phím mờ và ba nút kỹ năng. Kiểm PNG RGB và điểm ảnh tại cả bốn góc, kiểm biên trái/phải ở giữa bản đồ. Pause và cửa sớm dùng cùng bố cục tràn viền.
- Atlas có 33 vùng gồm 16 tư thế chuẩn lấy từ 4 reference sheet, 4 tile hàng, 9 món và 4 điểm giao. Các nguồn atlas tồn tại; bản PNG nhân vật có alpha thật. Các frame và sheet của thiết kế cũ được chuyển vào Thùng rác, không nằm trong manifest mới.
- Manifest có 181 PNG, 7 WAV, tổng 42,536,240 byte media (bao gồm các ảnh để duyệt). Đã đối chiếu tên, kích thước tệp và giải mã mockup.
- Bộ nhân vật mới đang dùng tư thế tĩnh. Quy trình duyệt animation bắt đầu ở Đợt 2 sau khi chốt tạo hình. Các ảnh mockup không dùng làm bằng chứng kiểm thử thực tế trên Android/iOS.

- Ca 6 và màn chứng nhận thăng chức đều là PNG 1080×1920. Tư thế quản lý, chìa khóa, cửa văn phòng, huy hiệu và khung chứng nhận có alpha thực. Đồng hồ hiển thị trong chứng nhận là giá trị minh họa.
