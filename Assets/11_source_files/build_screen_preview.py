"""Build an offline review of the twelve requested screens."""
import json

from PIL import Image, ImageDraw, ImageFont

from render_menu import RESAMPLE, ROOT, refresh_manifest, save


SCREENS = [
    ('main_menu', 'Menu chính', 'Cửa hàng trong mưa, có phiên chơi đang lưu.'),
    ('gameplay_level_01', 'Màn 1 · Ma thường', '9×9 · 2 món, 1 ma · Tối ưu 32 bước.'),
    ('gameplay_level_02', 'Màn 2 · Ma tàng hình', '11×11 · 3 món, 2 ma · Tối ưu 45 bước. Có dấu nhiễu của ma đang ẩn.'),
    ('gameplay_level_03', 'Màn 3 · Ma da', '13×13 · 4 món, 3 ma · Tối ưu 58 bước. Vũng nước xuất hiện sau lượt đầu.'),
    ('gameplay_level_04', 'Màn 4 · Kiểm kho lúc 03:00', '15×15 · 5 món, 4 ma thuộc ba loại · Tối ưu 71 bước.'),
    ('gameplay_level_05', 'Màn 5 · Chuyến giao cuối cùng', '17×17 · 6 món, 5 ma thuộc ba loại · Tối ưu 105 bước.'),
    ('gameplay_level_06', 'Màn 6 · Chìa khóa quản lý', '19×19 · 7 món, 7 ma thuộc ba loại · Tối ưu 146 bước.'),
    ('all_levels_completed', 'Chúc mừng quản lý mới', 'Linh nhận chứng nhận quản lý đêm sau khi giao đủ đơn cuối và hoàn thành 6/6 ca.'),
    ('caught', 'Màn thua', 'Khung camera ghi lại cảnh Linh bị chiếm xác.'),
    ('level_complete', 'Màn thắng', 'Biên nhận mẫu cho ca 1, đủ 2/2 món và có kỷ lục mới.'),
    ('settings', 'Cài đặt', 'Âm thanh, rung, giảm chuyển động và điều khiển.'),
    ('pause_popup', 'Tạm dừng', 'Lượt ca 1 dừng ở 00:12, 2 bước và 1/2 món.'),
]


def path(name):
    return f'01_screen_mockups/{name}.png'


def checked_image(name):
    with Image.open(ROOT / path(name)) as source:
        if source.size != (1080, 1920):
            raise ValueError(f'{name}: {source.size}')
        return source.convert('RGB')


def build():
    colors = ('#10232D', '#E9F4E9', '#8BDFCB')
    regular = 'C:/Windows/Fonts/segoeui.ttf'
    bold = 'C:/Windows/Fonts/segoeuib.ttf'
    images = {name: checked_image(name) for name, _, _ in SCREENS}
    overview = Image.new('RGB', (1600, 1900), colors[0])
    draw = ImageDraw.Draw(overview)
    draw.text((42, 22), 'MIDNIGHT CHECKOUT', font=ImageFont.truetype(bold, 45), fill=colors[1])
    draw.text((43, 79), 'Bản duyệt mười hai màn hình', font=ImageFont.truetype(regular, 25), fill=colors[2])
    for i, (name, title, _) in enumerate(SCREENS):
        x, y = 30 + i % 5 * 315, 130 + i // 5 * 590
        draw.text((x, y), title, font=ImageFont.truetype(bold, 20), fill=colors[2])
        overview.paste(images[name].resize((292, 519), RESAMPLE), (x, y+45))
    overview_path = '09_preview/twelve_screens_preview.png'
    save(overview, overview_path)

    # Keep thumbnails in the full 21-screen sheet in sync with canonical PNGs.
    old_order = 'splash_screen main_menu level_selection gameplay_level_01 gameplay_level_02 gameplay_level_03 gameplay_level_04 gameplay_level_05 gameplay_level_06 pause_popup early_exit level_complete settings best_results continue_game confirm_restart confirm_exit all_levels_completed order_brief caught save_error'.split()
    old_path = '09_preview/all_screens_preview.png'
    with Image.open(ROOT / old_path) as old_image:
        legacy = old_image.convert('RGB')
    for name, image in images.items():
        i = old_order.index(name)
        legacy.paste(image.resize((187, 333), RESAMPLE), (26+i%6*240, 96+i//6*387))
    save(legacy, old_path)
    all_assets_path = '09_preview/all_assets_preview.png'
    with Image.open(ROOT / all_assets_path) as file:
        all_assets = file.convert('RGB')
    thumbnail = legacy.copy()
    thumbnail.thumbnail((416, 406), RESAMPLE)
    all_assets.paste(thumbnail, (440 + (440-thumbnail.width)//2, 556))
    save(all_assets, all_assets_path)

    page = '''<!doctype html><html lang="vi"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Midnight Checkout · Bản duyệt mười hai màn hình</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#0e222c;color:#eaf5ed;font:16px/1.5 system-ui,sans-serif}main{max-width:1260px;margin:auto;padding:clamp(14px,4vw,42px)}h1{font:700 clamp(32px,6vw,66px)/1.1 Georgia,serif;color:#8bdfcb;margin:12px 0 8px}p{margin:6px 0 14px}a{color:#a7ead8}nav{display:flex;gap:8px;flex-wrap:wrap;margin:18px 0 28px}nav a{display:block;text-decoration:none;border:1px solid #547983;border-radius:6px;padding:8px 12px;background:#1e3a45}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(240px,100%),1fr));gap:24px}article{background:#182f3b;border:1px solid #375561;border-radius:10px;padding:12px;scroll-margin-top:16px}h2{font-size:19px;margin:0 0 6px}article p{min-height:3em;color:#c4d8d7;font-size:14px}img{display:block;width:100%;aspect-ratio:9/16;border-radius:6px;object-fit:contain}dialog{background:#10232d;color:#eaf5ed;border:1px solid #5b8a87;border-radius:10px;max-width:94vw}dialog::backdrop{background:#000b}dialog img{max-height:78vh;width:auto;max-width:88vw;margin:auto}button{border:1px solid #51757d;background:#21505a;color:#f1f6ed;padding:7px 13px;border-radius:6px;font:inherit;cursor:pointer}.buttons{display:flex;flex-wrap:wrap;gap:8px;margin-bottom:8px}:focus-visible{outline:3px solid #ffca70;outline-offset:2px}
</style><main><a href="index.html">← Danh mục tài nguyên</a><h1>Midnight Checkout</h1><p>Mười hai mẫu màn hình, gồm sáu gameplay tràn viền dọc 9:16. Chọn một ảnh để xem lớn.</p><a href="09_preview/twelve_screens_preview.png">Mở bảng tổng hợp</a><nav id="nav"></nav><div class="grid" id="grid"></div></main>
<dialog id="viewer"><div class="buttons"><button id="prev">← Màn trước</button><button id="next">Màn tiếp →</button><button id="exit">Đóng</button></div><p id="caption"></p><img id="big" alt=""></dialog>
<script type="application/json" id="screens">__DATA__</script><script>
const el=id=>document.getElementById(id), screens=JSON.parse(el('screens').textContent), nav=el('nav'), grid=el('grid'), dialog=el('viewer');
let index=0;
function display(i){index=(i+screens.length)%screens.length;const {name,title,file}=screens[index];el('caption').textContent=title;el('big').src=file;el('big').alt=title;history.replaceState(null,'','#'+name);}
screens.forEach(({name,title,description,file},i)=>{
 const jump=document.createElement('a');jump.href='#'+name;jump.textContent=title;nav.append(jump);
 const card=document.createElement('article');card.id=name;
 const h=document.createElement('h2');h.textContent=title;const p=document.createElement('p');p.textContent=description;
 const a=document.createElement('a');a.href=file;const img=document.createElement('img');img.src=file;img.alt=title;img.loading='lazy';a.append(img);
 a.onclick=e=>{e.preventDefault();display(i);dialog.showModal()};card.append(h,p,a);grid.append(card);
});
el('prev').onclick=()=>display(index-1);el('next').onclick=()=>display(index+1);el('exit').onclick=()=>dialog.close();
dialog.addEventListener('keydown',e=>{if(e.key==='ArrowLeft')display(index-1);if(e.key==='ArrowRight')display(index+1)});
</script></html>'''
    data = [{'name': n,'title': t,'description': d,'file': path(n)} for n,t,d in SCREENS]
    (ROOT / 'screen_preview.html').write_text(page.replace('__DATA__',json.dumps(data,ensure_ascii=False)),encoding='utf-8')
    refresh_manifest([path(n) for n in images] + [overview_path, old_path, all_assets_path])


if __name__ == '__main__':
    build()
