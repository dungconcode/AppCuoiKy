# Level Select UI · Midnight Checkout

Adapter Canvas cho Unity dùng uGUI và TextMeshPro. Trong scene, tạo một card mẫu có các trường trong `LevelCard`. Nhân thành sáu card và gán cho `LevelSelectUI`.

1. Nhập sáu ảnh `shift_01.jpg` đến `shift_06.jpg` từ `midnight_checkout_app/assets/ui/shift_cards`. Chọn **Sprite (2D and UI)** và gán vào `levelThumbnails` theo thứ tự ca. Khi để trống, mã tải sprite từ `Assets/Resources/MidnightCheckout/ShiftCards/`.
2. Nhập hai TTF và các tệp OFL từ `midnight_checkout_app/assets/fonts`. Tạo TMP Font Asset cho từng TTF với atlas Dynamic để thêm dấu tiếng Việt khi hiển thị, rồi gán `horrorTitle` và `mysteryBody`.
3. Gán Header, Button, Thumbnail, Status, Title, Record, Destination và ba Image sao cho mỗi card. Các đối tượng `LockedFog`, `Chain`, `Lock` phải đặt trên Thumbnail. Gán `ShiftCardGlow` và một Graphic viền cyan riêng để dùng hiệu ứng khi trỏ, lấy nét hoặc chạm.
4. Khi tải xong tiến độ, gọi `SetLevels(summaries, reduceMotion)`. Hàm này gọi `UpdateLevelCardsUI()` để đặt ảnh, sao, chữ, màu viền và trạng thái khóa. Nối `onLevelSelected(int)` với luồng vào ca.

[API TMP Font Asset](https://docs.unity3d.com/Packages/com.unity.textmeshpro@3.0/api/TMPro.TMP_FontAsset.html)

