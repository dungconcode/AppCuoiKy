"""Production artwork and UI composition for the sixth-ca promotion."""
from PIL import Image, ImageDraw, ImageOps

from render_menu import RESAMPLE, ROOT, SIZE, art, save
from render_results import button, icon, label

GOLD = "#F9D88D"
MINT = "#9DE4D2"
INK = "#162933"


def _key():
    image = Image.new("RGBA", (256, 256))
    d = ImageDraw.Draw(image)
    d.ellipse((45, 186, 217, 218), fill=(10, 23, 27, 57))
    silhouette = [(100, 117), (182, 177), (190, 164), (211, 180), (226, 160),
                  (214, 149), (206, 158), (188, 144), (195, 136), (117, 83)]
    d.polygon(silhouette, fill="#9F6340", outline="#47322A", width=5)
    upper = [(x-2,y-7) for x,y in silhouette]
    d.polygon(upper, fill="#DFAD62", outline="#6F4B35", width=3)
    d.line((119, 102, 203, 164), fill="#F5D992", width=4)
    d.ellipse((38, 39, 133, 132), fill="#8D573A", outline="#493229", width=4)
    d.ellipse((34, 32, 129, 124), fill="#D8A755", outline="#674330", width=4)
    d.arc((41, 38, 122, 117), 187, 289, fill="#FFF0AE", width=5)
    d.ellipse((57, 53, 103, 101), fill=(0,0,0,0), outline="#7E5537", width=4)
    return image


def _office():
    image = art("04_interactables/portals/hatch_locked.png")
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((71,51,190,160),9,fill="#213C46",outline="#AF844C",width=4)
    d.rounded_rectangle((86,60,176,151),6,fill="#375868",outline="#70A2A0",width=3)
    d.rectangle((95,69,167,98),fill="#172E37",outline="#547F82",width=2)
    d.rounded_rectangle((108,76,153,90),3,fill="#D8A95E")
    d.line((143,111,161,111,161,129), fill="#F3D289", width=5)
    d.line((91,151,172,151),fill="#E5B862",width=3)
    return image


def _badge():
    image=Image.new("RGBA",(256,256))
    d=ImageDraw.Draw(image)
    d.polygon([(92,155),(65,232),(100,214),(123,241),(129,162)],fill="#655235",outline="#D3A859",width=4)
    d.polygon([(163,155),(190,232),(155,214),(132,241),(126,162)],fill="#655235",outline="#D3A859",width=4)
    d.ellipse((32,14,224,206),fill="#503D28",outline="#ECC47B",width=6)
    d.ellipse((45,27,211,193),fill="#D0A767",outline="#936C3D",width=4)
    d.ellipse((55,37,201,183),fill="#28363B",outline="#F4D18E",width=3)
    symbol=art("05_ui/icons/icon_trophy.png").resize((120,120),RESAMPLE)
    image.alpha_composite(symbol,(68,48))
    return image


def _certificate():
    image=Image.new("RGBA",(914,410))
    d=ImageDraw.Draw(image)
    d.rounded_rectangle((0,0,913,395),radius=23,fill="#F3E8CA",outline="#B89155",width=5)
    d.rounded_rectangle((4,4,909,115),radius=20,fill="#3D372C",outline="#D6B370",width=4)
    d.rectangle((4,77,909,110),fill="#3D372C")
    d.line((8,109,907,109),fill="#B99456",width=3)
    for x in range(13,893,26):
        d.polygon([(x,392),(x+26,392),(x+13,409)],fill="#F3E8CA")
    for y in (182,235,288,341):
        for x in range(48,866,16):
            d.line((x,y,x+8,y),fill="#C9B795",width=2)
    return image


def manager_assets():
    if (ROOT/"11_source_files/manager_key_art.png").is_file():
        save(ImageOps.fit(art("11_source_files/manager_key_art.png"),SIZE,RESAMPLE).convert("RGB"),
             "06_backgrounds/bg_manager.png")
    portrait=ROOT/"11_source_files/manager_portrait_source.png"
    if portrait.is_file():
        sprite=art("11_source_files/manager_portrait_source.png")
        spritesize=sprite.getchannel("A").point(lambda value:255 if value>32 else 0).getbbox()
        if spritesize is None:
            raise ValueError("Manager portrait has no visible alpha silhouette")
        sprite=sprite.crop(spritesize);sprite.thumbnail((378,425),RESAMPLE)
        canvas=Image.new("RGBA",(512,512))
        canvas.alpha_composite(sprite,((512-sprite.width)//2,456-sprite.height))
        (ROOT/"Characters/manager").mkdir(parents=True, exist_ok=True)
        save(canvas,"Characters/manager/manager_linh.png")
    save(_key(),"04_interactables/checkpoints/item_manager_key.png")
    save(_office(),"04_interactables/portals/office_locked.png")
    save(_badge(),"05_ui/badges/manager_badge.png")
    save(_certificate(),"05_ui/panels/manager_certificate.png")


def manager_screen():
    image=art("06_backgrounds/bg_manager.png")
    overlay=Image.new("RGBA",SIZE)
    d=ImageDraw.Draw(overlay)
    for y in range(SIZE[1]):
        alpha=round(max(0,1-y/540)*95 + max(0,min(1,(y-1000)/530))*110)
        d.line((0,y,1080,y),fill=(6,20,27,alpha))
    image.alpha_composite(overlay)
    label(image,540,105,"CA CUỐI · HOÀN THÀNH TẤT CẢ CA TRỰC",30,MINT,True,"mm")
    label(image,540,211,"CHÚC MỪNG",91,GOLD,True,"mm")
    label(image,540,316,"QUẢN LÝ MỚI!",94,GOLD,True,"mm")
    label(image,540,408,"Linh nhận chìa khóa Midnight Checkout",37,MINT,True,"mm")
    certificate=art("05_ui/panels/manager_certificate.png")
    image.alpha_composite(certificate,(83,1120))
    image.alpha_composite(art("05_ui/badges/manager_badge.png").resize((65,65),RESAMPLE),(122,1140))
    label(image,214,1152,"CHỨNG NHẬN TÂN QUẢN LÝ",38,GOLD,True)
    data=[
        ("Tổng ca trực","6 / 6 CA TRỰC"),
        ("Tổng thời gian","18:42,650"),
        ("Chức vụ mới","QUẢN LÝ ĐÊM"),
        ("Đơn cuối","7 / 7 MÓN"),
    ]
    for i,(name,value) in enumerate(data):
        y=1248+i*53
        label(image,135,y,name,29,INK)
        label(image,945,y,value,30,INK,True,"ra")
    label(image,540,1480,"Cửa hàng đã giao chìa khóa cho Linh.",25,"#65583E",False,"mm")
    button(image,"home","Về menu chính",83,1570,914,True)
    button(image,"restart","Chơi lại ca",83,1735,441)
    button(image,"trophy","Thành tích",556,1735,441)
    return image.convert("RGB")
