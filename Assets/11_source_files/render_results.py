"""Compose the victory and loss mockups from the editable text and art layers."""
from PIL import Image, ImageDraw, ImageFont, ImageOps

from render_menu import RESAMPLE, ROOT, SIZE, art, refresh_manifest, save

PAPER = "#F3F4E7"
MINT = "#9BE4D3"
INK = "#102932"


def label(image, x, y, text, size, color=PAPER, bold=False, anchor="la"):
    name = "segoeuib.ttf" if bold else "segoeui.ttf"
    font = ImageFont.truetype(f"C:/Windows/Fonts/{name}", size)
    ImageDraw.Draw(image).text((x, y), text, fill=color, font=font, anchor=anchor)


def plate(state):
    return ImageOps.fit(art(f"11_source_files/{state}_key_art.png"), SIZE, RESAMPLE).convert("RGB")


def icon(image, name, x, y, size):
    image.alpha_composite(art(f"05_ui/icons/icon_{name}.png").resize((size, size), RESAMPLE), (x, y))


def button(image, name, text, x, y, width, primary=False):
    key = "primary" if primary else "secondary"
    image.alpha_composite(art(f"05_ui/buttons/btn_{key}_normal.png").resize((width, 125), RESAMPLE), (x, y))
    icon(image, name, x + 20, y + 28, 61)
    label(image, x + width / 2 + 12, y + 57, text, 37, INK if primary else PAPER, True, "mm")


def darken(image, start, end, opacity):
    overlay = Image.new("RGBA", SIZE)
    draw = ImageDraw.Draw(overlay)
    for y in range(start, SIZE[1]):
        alpha = round(opacity * min(1, (y - start) / (end - start)))
        draw.line((0, y, SIZE[0], y), fill=(8, 24, 31, alpha))
    image.alpha_composite(overlay)


def win_screen():
    image = art("06_backgrounds/bg_win.png")
    darken(image, 870, 1330, 101)
    d = ImageDraw.Draw(image)
    label(image, 70, 73, "CA 01  /  KHÁCH KHÔNG CÓ BÓNG", 29, MINT, True)
    d.line((70, 132, 1010, 132), fill="#668D8F", width=3)
    label(image, 540, 228, "Đã giao đủ đơn", 82, "#FFE3A4", True, "mm")
    label(image, 540, 316, "Đúng hẹn · Đã mở ca 2", 38, MINT, True, "mm")

    paper = "#F3EBD2"
    d.rounded_rectangle((92, 980, 988, 1492), 30, fill=paper, outline="#FFF8E2", width=3)
    d.rounded_rectangle((94, 983, 986, 1093), 28, fill="#F7E5B7")
    d.rectangle((94, 1035, 986, 1093), fill="#F7E5B7")
    for x in range(104, 967, 25):
        d.polygon(((x, 1488), (x + 25, 1488), (x + 12, 1508)), fill=paper)
    icon(image, "trophy", 115, 992, 88)
    label(image, 218, 1016, "KỶ LỤC CÁ NHÂN MỚI", 34, "#875D26", True)
    for index, (key, value) in enumerate([
        ("Thời gian", "00:59,850"), ("Số bước", "32"), ("Món đã giao", "2/2"),
    ]):
        y = 1120 + index * 95
        label(image, 137, y, key, 37, "#2B4447")
        label(image, 941, y, value, 37, INK, True, "ra")
        d.line((137, y + 68, 941, y + 68), fill="#C5C2AD", width=2)
    label(image, 137, 1433, "Kỷ lục trước: 34 bước", 28, "#4D5C56")
    button(image, "next", "Ca tiếp theo", 92, 1553, 896, True)
    button(image, "restart", "Chơi lại", 92, 1725, 431)
    button(image, "home", "Về menu", 557, 1725, 431)
    return image.convert("RGB")


def loss_screen():
    image = art("06_backgrounds/bg_loss.png")
    darken(image, 900, 1335, 140)
    label(image, 70, 74, "CAM 03  /  CỬA NHẬN HÀNG", 29, PAPER, True)
    d = ImageDraw.Draw(image)
    d.line((70, 138, 1010, 138), fill="#789095", width=3)
    scan = Image.new("RGBA", SIZE)
    s = ImageDraw.Draw(scan)
    for y in range(187, 1002, 7):
        s.line((75, y, 1005, y), fill=(166, 194, 189, 24), width=1)
    image.alpha_composite(scan)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((75, 181, 1005, 1005), radius=24, outline="#A4B5B3", width=3)
    for x, y, dx, dy in [(96, 204, 1, 1), (984, 204, -1, 1), (96, 982, 1, -1), (984, 982, -1, -1)]:
        d.line((x + 47*dx, y, x, y, x, y + 47*dy), fill="#BBCAC6", width=2)
    d.ellipse((111, 226, 126, 241), fill="#F78483")
    label(image, 138, 214, "ĐANG GHI", 25, "#FFACAE", True)
    label(image, 967, 935, "00:42", 27, PAPER, True, "ra")

    label(image, 540, 1120, "Linh bị giữ lại", 76, "#EDDFF5", True, "mm")
    label(image, 540, 1213, "Camera thấy một người rời khỏi cửa hàng.", 32, "#CADBDC", False, "mm")
    label(image, 540, 1260, "Trên áo người đó là thẻ tên của Linh.", 32, "#CADBDC", False, "mm")
    d.line((167, 1348, 913, 1348), fill="#66848C", width=2)
    label(image, 540, 1433, "Ca 3 · Người nhận mang tên Linh", 35, PAPER, True, "mm")
    button(image, "restart", "Thử lại ca", 94, 1510, 892, True)
    button(image, "back", "Về chọn ca", 94, 1681, 892)
    return image.convert("RGB")


def refresh_results():
    bg_paths = [f"06_backgrounds/bg_{key}.png" for key in ("win", "loss")]
    for state, path in zip(("win", "loss"), bg_paths):
        save(plate(state), path)
    win, loss = win_screen(), loss_screen()
    main_paths = ["01_screen_mockups/level_complete.png", "01_screen_mockups/caught.png"]
    for screen, main in zip((win, loss), main_paths):
        save(screen, main)

    overview = "09_preview/all_screens_preview.png"
    sheet = art(overview).convert("RGB")
    for screen, xy in zip((win, loss), [(1226, 483), (266, 1257)]):
        sheet.paste(screen.resize((187, 333), RESAMPLE), xy)
    save(sheet, overview)
    refresh_manifest(bg_paths + main_paths + [overview] +
                     [f"11_source_files/{key}_key_art.png" for key in ("win", "loss")])


if __name__ == "__main__":
    refresh_results()
