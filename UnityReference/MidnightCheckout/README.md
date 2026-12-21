# Midnight Checkout · Logic giải thoát và tính sao bằng C#

Mô-đun logic dùng được trong Unity. Chép hai tệp trong [Gameplay](Gameplay) vào `Assets/Scripts/MidnightCheckout/Gameplay` của project Unity. Tạo một `LevelGameplay` cho mỗi lượt. `LevelConfig` giữ dữ liệu thiết kế, còn `LevelGameplay` giữ tồn kho và tiến độ của lượt.

## Nối với scene

| Nguồn trong Unity | Điểm tích hợp |
|---|---|
| Bộ di chuyển xác nhận Linh tới tâm ô kề | Gọi `OnTileStepped(tile)` với cùng đối tượng `Tile` mà bộ quản lý lưới đang dùng. |
| Ma đổi ô | Bỏ `HasGhost` ở ô cũ và bật ở ô mới. |
| Ma áp sát Linh khi Linh đang đứng yên | Gọi `OnGhostContact()` sau khi hệ thống va chạm xác nhận tiếp xúc. Việc này không cộng bước. |
| `OnQuestItemCollected`, `OnTargetItemCollected` | Ẩn sprite món đã nhặt và cập nhật HUD. |
| `OnGhostLiberated` | Tắt collider và AI của ma, phát hoạt cảnh. Gọi `FinishLiberation()` lúc hoạt cảnh kết thúc hoặc bị bỏ qua. |
| `OnLevelComplete` | Nhận sao và `LevelStats`, lưu kết quả, phát hoạt ảnh thắng rồi hiện biên nhận. |
| `OnGameOver` | Khóa điều khiển và hiện màn **Linh bị giữ lại**. |

Nếu chuyển động của Linh và tiếp xúc với ma được xác nhận trong cùng một lần cập nhật, ưu tiên gọi `OnTileStepped` với `HasGhost = true` tại ô đích. Mô-đun sẽ nhặt đồ, xử lý ma rồi kiểm tra quầy. Nếu ma thực sự bắt kịp Linh trước khi cô tới tâm ô đồ tâm nguyện, gọi `OnGhostContact()` tại thời điểm tiếp xúc.

Tạo một bộ `Tile` mới khi chơi lại để khôi phục các món đã nhặt. `CurrentSteps` và `TotalStepsTaken` cùng biểu diễn số bước hợp lệ của lượt hiện tại. `CalculateStars()` cho biết sao theo tiến độ hiện tại. Chỉ lưu sao đã đạt từ callback `OnLevelComplete`, sau khi Linh giao đủ đơn tại quầy. Nếu Linh giải thoát ma ngay ở quầy với đủ món, callback hoàn thành chờ hết hoạt cảnh.

## Ví dụ khởi tạo

```csharp
using MidnightCheckout.Gameplay;

// Ví dụ một ca dùng chìa khóa làm đồ tâm nguyện.
var config = new LevelConfig(
    levelID: 1,
    levelName: "Ca trực đầu tiên",
    targetItemsCount: 2,
    optimalSteps: 26,
    ghostQuestItemName: "Chìa khóa bị bỏ quên",
    ghostQuestItemType: GhostQuestItemType.KEY);

var spawn = new Tile(2, 2);
var session = new LevelGameplay(config, spawn);

session.OnQuestItemCollected += (tile, itemType) =>
    UpdateQuestHud(itemType);
session.OnGhostLiberated += () =>
    PlayLiberationAnimation(session.FinishLiberation);
session.OnLevelComplete += (stars, stats) =>
    ShowResult(stars, stats);
session.OnGameOver += () => ShowCaughtScreen();
```

Các hàm hiển thị trong ví dụ do scene cung cấp. Danh sách enum dùng các mã được yêu cầu cho phiên bản C#. Khi nối với GDD có đồ tâm nguyện khác tên, cấu hình tên hiển thị và gán mã nội bộ nhất quán giữa `LevelConfig` và ô vật phẩm. Món giao và đồ tâm nguyện là hai thuộc tính độc lập của ô, cả khi hình dáng của chúng giống nhau.
