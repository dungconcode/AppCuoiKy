"""Compose edge-to-edge gameplay mockups using the existing tile and icon art."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter

from render_menu import RESAMPLE, SIZE, art

LIGHT = "#EBF8F5"
SECONDARY = "#CCE2E0"
GOLD = "#FFE1A1"
DARK = "#153038"
MAP_Y = 343
MAP_SIZE = SIZE[0]


def font(size, bold=False):
    name = "segoeuib.ttf" if bold else "segoeui.ttf"
    return ImageFont.truetype(f"C:/Windows/Fonts/{name}", size)


def text(image, xy, label, size, color=LIGHT, bold=False, anchor="la", max_width=None):
    style = font(size, bold)
    while max_width and style.getlength(label) > max_width and size > 16:
        size -= 1
        style = font(size, bold)
    ImageDraw.Draw(image).text(xy, label, fill=color, font=style, anchor=anchor)
    return style.getlength(label)


def icon(image, name, x, y, side, tint=None):
    if name == "wait":
        glyph = Image.new("RGBA",(128,128))
        d = ImageDraw.Draw(glyph)
        c = tint or LIGHT
        d.line([(33,26),(95,26)],fill=c,width=7)
        d.line([(33,102),(95,102)],fill=c,width=7)
        d.line([(39,28),(42,45),(50,54),(62,64),(50,75),(42,84),(39,100)],fill=c,width=6,joint="curve")
        d.line([(89,28),(86,45),(78,54),(66,64),(78,75),(86,84),(89,100)],fill=c,width=6,joint="curve")
        d.polygon([(48,47),(80,47),(64,61)],fill=c)
        d.polygon([(48,94),(80,94),(64,78)],fill=c)
        image.alpha_composite(glyph.resize((side,side),RESAMPLE),(x,y))
        return
    symbol = art(f"05_ui/icons/icon_{name}.png").resize((side, side), RESAMPLE)
    if tint:
        solid = Image.new("RGBA", symbol.size, tint)
        solid.putalpha(symbol.getchannel("A"))
        symbol = solid
    image.alpha_composite(symbol, (x, y))


def glass(image, box, radius, opacity=122, color=(13,44,54), rim=(214,253,245,103)):
    x0,y0,x1,y1 = box
    width,height = x1-x0,y1-y0
    under = image.crop(box).filter(ImageFilter.GaussianBlur(5)).convert("RGBA")
    under.alpha_composite(Image.new("RGBA",under.size,(*color,opacity)))
    mask = Image.new("L",under.size)
    ImageDraw.Draw(mask).rounded_rectangle((0,0,width-1,height-1),radius,fill=255)
    under.putalpha(mask)
    image.alpha_composite(under,(x0,y0))
    border = Image.new("RGBA",under.size)
    d = ImageDraw.Draw(border)
    d.rounded_rectangle((1,1,width-2,height-2),radius,outline=rim,width=3)
    d.line((radius,4,width-radius-1,4),fill=(225,255,252,50),width=2)
    image.alpha_composite(border,(x0,y0))


def tiled_shell(grid_size):
    image = Image.new("RGBA",SIZE)
    tiles = [art("03_environment/floors/floor_basic.png"),art("03_environment/floors/floor_variant.png")]
    width,height = SIZE
    row_min = -((MAP_Y+width//grid_size-1)*grid_size//width)
    row_max = (height-MAP_Y)*grid_size//width + 1
    for row in range(row_min,row_max+1):
        top = MAP_Y+round(row*width/grid_size)
        bottom = MAP_Y+round((row+1)*width/grid_size)
        for col in range(grid_size):
            left = round(col*width/grid_size)
            right = round((col+1)*width/grid_size)
            tile = tiles[int((row*7+col*11)%7==3)]
            image.alpha_composite(tile.resize((right-left,bottom-top),RESAMPLE),(left,top))
    shade = Image.new("RGBA", SIZE)
    draw = ImageDraw.Draw(shade)
    for y in range(height):
        strength = round(max(0,1-y/590)*128 + max(0,(y-1390)/670)*48)
        draw.line((0,y,width,y),fill=(10,35,47,strength))
    image.alpha_composite(shade)
    return image


def compose_gameplay(level, level_data, board_image, mode):
    grid_size = len(level_data["rows"])
    image = tiled_shell(grid_size)
    image.alpha_composite(board_image.convert("RGBA"), (0, MAP_Y))
    title = ("Ma thường","Ma tàng hình","Ma da")[level] if level < 3 else level_data["title"]
    steps,clock,items = {"start":(0,"00:00",0),"early":(2,"00:06",0),"save":(2,"00:12",1),"puddle":(1,"00:02",0)}[mode]
    glass(image,(31,29,1049,328),29,66)
    text(image,(54,50),f"Màn {level+1} · {title}",52,bold=True,max_width=798)
    stats=f"{grid_size}×{grid_size} · {len(level_data['items'])} món, {len(level_data['patrols'])} ma · Tối ưu {level_data['win_steps']} bước"
    text(image,(55,122),stats,31,SECONDARY,max_width=825)
    glass(image,(55,181,356,233),14,114)
    text(image,(72,192),f"CA {level+1:02} / PHIẾU ĐƠN:",26,bold=True,max_width=268)
    text(image,(373,191),level_data['title'],30,bold=True,max_width=645)
    for x,kind in [(864,"settings"),(958,"pause")]:
        glass(image,(x,46,x+73,119),36,151)
        icon(image,kind,x+8,54,57)
    for (key,value),(x,w) in zip([("timer",clock),("steps",str(steps)),("basket",f"{items}/{len(level_data['items'])}")],[(55,225),(296,185),(497,213)]):
        glass(image,(x,251,x+w,319),17,139)
        icon(image,key,x+11,255,58)
        text(image,(x+75,258),value,38,bold=True)

    y=MAP_Y+MAP_SIZE+14
    glass(image,(45,y,1035,y+70),29,160)
    if mode=="early":
        text(image,(68,y+14),"Còn thiếu 2 món · Hộp cơm, chai nước",31,GOLD,True,max_width=935)
    else:
        items_label="Đã lấy hộp cơm · Còn chai nước" if mode=="save" else " · ".join(level_data["item_names"])
        destination=f"Điểm giao: {level_data['destination']}"
        gap=27
        size=30
        while font(size,True).getlength(items_label)+font(size).getlength(destination)+gap*2>930 and size>19:
            size-=1
        line_y=y+36
        left=text(image,(68,line_y),items_label,size,GOLD,True,"lm")
        line_x=round(68+left+gap/2)
        ImageDraw.Draw(image).line((line_x,y+20,line_x,y+50),fill="#779999",width=2)
        text(image,(68+left+gap,line_y),destination,size,LIGHT,False,"lm")

    for key,x,y in [("up",158,1554),("left",43,1665),("right",273,1665),("down",158,1776)]:
        glass(image,(x,y,x+110,y+104),25,119,(103,151,152),(205,249,242,108))
        icon(image,key,x+20,y+17,71)
    for x,key,name,count,tint in [
        (505,"flashlight","ĐÈN PIN","3/3","#D0F0EC"),
        (682,"sprint","TĂNG TỐC","1","#FFD485"),
        (859,"wait","CHỜ","∞","#E8F5F0"),
    ]:
        y=1681
        glass(image,(x,y,x+157,y+157),29,150,(30,71,79))
        icon(image,key,x+33,y+2,91,tint)
        text(image,(x+78,y+113),name,24,bold=True,anchor="mm",max_width=140)
        draw=ImageDraw.Draw(image)
        draw.rounded_rectangle((x+44,y+135,x+114,y+178),20,fill="#D7E9E6",outline="#F1FAF8",width=2)
        text(image,(x+79,y+155),count,30,DARK,True,"mm")
    return image
