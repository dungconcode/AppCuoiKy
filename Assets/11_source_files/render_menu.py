"""Compose the menu preview from the production background and UI kit."""
from pathlib import Path
import json

from PIL import Image, ImageDraw, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parents[1]
SIZE = (1080, 1920)
BACKGROUND = "06_backgrounds/bg_menu.png"
RESAMPLE = Image.Resampling.LANCZOS


def art(path):
    with Image.open(ROOT / path) as source:
        return source.convert("RGBA")


def menu_background():
    return ImageOps.fit(art("11_source_files/menu_key_art.png"), SIZE, RESAMPLE).convert("RGB")


def menu_screen():
    image = art(BACKGROUND)
    shade = Image.new("RGBA", SIZE)
    draw = ImageDraw.Draw(shade)
    for y in range(1250, SIZE[1]):
        alpha = round(min(165, (y - 1250) / 360 * 165))
        draw.line((0, y, SIZE[0], y), fill=(4, 17, 25, alpha))
    image.alpha_composite(shade)

    def text(label, x, y, size, color, bold=False):
        filename = "segoeuib.ttf" if bold else "segoeui.ttf"
        font = ImageFont.truetype(f"C:/Windows/Fonts/{filename}", size)
        ImageDraw.Draw(image).text((x, y), label, fill=color, font=font, anchor="mm")

    image.alpha_composite(art("05_ui/logo/game_logo.png").resize((800, 245), RESAMPLE), (140, 100))
    text("CỬA HÀNG TIỆN LỢI ÁM ẢNH", 540, 373, 38, "#E9F4E9", True)
    text("Hãy sống sót qua ca đêm", 540, 440, 30, "#C7DDDA")
    text("Phiên đã lưu · Ca 1 · 1/2 món", 540, 1400, 28, "#BBE8D9", True)

    def button(label, icon, x, y, width, primary=False):
        kind = "primary" if primary else "secondary"
        surface = art(f"05_ui/buttons/btn_{kind}_normal.png").resize((width, 116), RESAMPLE)
        image.alpha_composite(surface, (x, y))
        image.alpha_composite(art(f"05_ui/icons/icon_{icon}.png").resize((58, 58), RESAMPLE), (x + 22, y + 25))
        text(label, x + width // 2 + 12, y + 53, 36, "#10232D" if primary else "#F1F4E7", True)

    button("Chơi tiếp", "play", 84, 1445, 912, True)
    button("Chọn ca", "flag", 84, 1575, 912)
    button("Kỷ lục", "trophy", 84, 1705, 444)
    button("Cài đặt", "settings", 552, 1705, 444)
    return image.convert("RGB")


def save(image, path):
    image.save(ROOT / path, optimize=True)


def refresh_manifest(paths):
    manifest = ROOT / "10_documents/asset_manifest.json"
    data = json.loads(manifest.read_text(encoding="utf8"))
    by_path = {entry["file"]: entry for entry in data["files"]}
    for path in paths:
        target = ROOT / path
        with Image.open(target) as image:
            by_path[path] = {
                "file": path, "group": path.split("/")[0], "bytes": target.stat().st_size,
                "size": list(image.size), "alpha": image.mode == "RGBA" and image.getchannel("A").getextrema()[0] < 255,
            }
            image.load()
    files = sorted(by_path.values(), key=lambda e: e["file"])
    data["files"] = files
    data["counts"].update(png=sum(e["file"].endswith(".png") for e in files), bytes=sum(e["bytes"] for e in files))
    manifest.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf8")


def refresh_menu():
    save(menu_background(), BACKGROUND)
    screen = menu_screen()
    main = "01_screen_mockups/main_menu.png"
    overview = "09_preview/all_screens_preview.png"
    save(screen, main)
    with Image.open(ROOT / overview) as original:
        sheet = original.convert("RGB")
    sheet.paste(screen.resize((187, 333), RESAMPLE), (266, 96))
    save(sheet, overview)
    refresh_manifest([BACKGROUND, main, overview, "11_source_files/menu_key_art.png"])


if __name__ == "__main__":
    refresh_menu()
