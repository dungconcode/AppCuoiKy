# UI Evidence Directory (`docs/evidence/ui/`)

Thư mục này chứa ảnh chụp từ **bản build chạy thật** (Android emulator/thiết bị thực, và iOS khi có macOS/Xcode) sau khi tích hợp `MidnightApp(port: port)` với engine của AI A.

> **Không** dùng ảnh PNG trong `Assets/01_screen_mockups/` thay thế cho ảnh chụp chạy thật.

## Danh sách ảnh cần thu sau khi tích hợp A + B

| Mã | Tình huống | Trạng thái |
|---|---|---|
| A | Ca 1 tại S `(2,2)`, 0 bước, 0/2 món, va tường hướng ↑ (nháy cạnh va) | Chờ scaffold & build từ AI A |
| B | Ca 1 tới E sớm `(2,4)`, 2 bước, 0/2 món, banner `Còn thiếu 2 món · Hộp cơm, Chai nước`, rời được E | Chờ scaffold & build từ AI A |
| C | Hoàn thành ca (biên nhận giờ `MM:SS,mmm`, bước, kỷ lục, nút Ca tiếp theo) + Chứng nhận Ca 6 (`6/6`, `7/7`) | Chờ scaffold & build từ AI A |
| D1 / D2 | Trước và sau khi đóng/mở lại app cùng `runId` (mở ở Pause, khớp tọa độ/món/bước/giờ/ma) | Chờ scaffold & build từ AI A |
| UI-19x19 | Ca 6 (19×19) trên màn nhỏ 360×640 dp (kiểm tra safe area, không tràn, nút ≥ 48 dp) | Chờ scaffold & build từ AI A |
