"""Draw the Pause UI from the store board, original UI surfaces and character art."""
from PIL import Image, ImageDraw, ImageFilter, ImageFont

from render_menu import RESAMPLE, ROOT, SIZE, art, save

PANEL = "05_ui/panels/pause_glass_frame.png"
TITLE = "05_ui/panels/pause_title_plate.png"
BUTTONS = {k:f"05_ui/buttons/pause_{k}.png" for k in ("resume","secondary","leave")}


def gradient(size, top, bottom):
    image = Image.new("RGBA", size)
    draw = ImageDraw.Draw(image)
    for y in range(image.height):
        fade = y / max(1,image.height-1)
        color = tuple(round(a+(b-a)*fade) for a,b in zip(top,bottom))
        draw.line((0,y,image.width,y),fill=color)
    return image


def shaped(image, polygon):
    alpha = Image.new("L",image.size)
    ImageDraw.Draw(alpha).polygon(polygon,fill=255)
    image.putalpha(alpha)
    return image


def panel():
    w,h=972,887
    shape=[(9,53),(50,12),(w-99,12),(w-20,54),(w-7,101),
           (w-7,h-39),(w-52,h-8),(54,h-8),(8,h-47)]
    image=shaped(gradient((w,h),(39,78,92),(31,43,61)),shape)
    light=Image.new("RGBA",image.size)
    d=ImageDraw.Draw(light)
    d.line(shape+[shape[0]],fill=(118,223,216,194),width=8,joint="curve")
    d.line([(29,66),(63,34),(w-96,34),(w-42,65),(w-29,108),
            (w-29,h-52),(w-63,h-27),(67,h-27),(29,h-60),(29,66)],
           fill=(103,180,186,150),width=4,joint="curve")
    d.line([(42,210),(42,110),(76,69),(150,53)],fill=(173,236,226,208),width=5)
    d.line([(w-43,h-207),(w-43,h-79),(w-79,h-47),(w-145,h-45)],
           fill=(172,132,179,185),width=5)
    for x,y in [(32,64),(w-48,72),(40,h-60),(w-53,h-52)]:
        d.ellipse((x-8,y-8,x+8,y+8),fill=(35,64,80,255),outline=(171,211,206,184),width=3)
    image.alpha_composite(light.filter(ImageFilter.GaussianBlur(10)))
    image.alpha_composite(light)
    return image


def plaque():
    w,h=629,153
    outline=[(3,38),(37,9),(w-42,9),(w-4,41),(w-13,h-39),(w-43,h-11),(34,h-11),(11,h-38)]
    image=shaped(gradient((w,h),(49,105,115),(30,50,71)),outline)
    d=ImageDraw.Draw(image)
    d.line(outline+[outline[0]],fill="#82C5C5",width=6,joint="curve")
    d.line([(31,45),(53,24),(w-59,24),(w-27,50),(w-32,h-45),(w-56,h-25),
            (52,h-25),(34,h-48),(31,45)],fill="#AC9079",width=3,joint="curve")
    for x in (51,w-51):
        d.polygon([(x,65),(x+9,76),(x,87),(x-9,76)],fill="#B88DDD")
    return image


def button_skin(kind):
    palette={
        "resume":((68,194,158),(27,109,100),"#92E9CF","#3DAF92"),
        "secondary":((62,122,145),(32,66,86),"#6FB4C2","#3B788D"),
        "leave":((80,111,130),(60,58,74),"#B296A2","#896C83")
    }
    top,bottom,rim,inner=palette[kind]
    size=(800,113)
    colored=gradient(size,top,bottom)
    mask=Image.new("L",size)
    ImageDraw.Draw(mask).rounded_rectangle((3,2,796,108),25,fill=255)
    colored.putalpha(mask)
    d=ImageDraw.Draw(colored)
    d.rounded_rectangle((3,2,796,108),25,outline=rim,width=4)
    d.rounded_rectangle((12,10,788,99),20,outline=inner,width=3)
    d.line((31,11,769,11),fill=rim,width=2)
    image=Image.new("RGBA",size)
    image.alpha_composite(colored)
    return image


def visual_assets():
    save(panel(),PANEL)
    save(plaque(),TITLE)
    for key,path in BUTTONS.items():
        save(button_skin(key),path)
    return [PANEL,TITLE,*BUTTONS.values()]


def label(im,xy,value,size,color="#E6F7F4",bold=False,anchor="mm"):
    name="segoeuib.ttf" if bold else "segoeui.ttf"
    ImageDraw.Draw(im).text(xy,value,font=ImageFont.truetype(f"C:/Windows/Fonts/{name}",size),
                           fill=color,anchor=anchor)


def icon(im,name,x,y,size):
    if name=="logout":
        glyph=Image.new("RGBA",(64,64))
        d=ImageDraw.Draw(glyph)
        color="#F5C3C7"
        d.line([(24,15),(13,15),(13,49),(24,49)],fill=color,width=4,joint="curve")
        d.line([(22,32),(50,32),(40,22)],fill=color,width=4,joint="curve")
        d.line([(50,32),(40,42)],fill=color,width=4)
        im.alpha_composite(glyph.resize((size,size),RESAMPLE),(x,y))
        return
    im.alpha_composite(art(f"05_ui/icons/icon_{name}.png").resize((size,size),RESAMPLE),(x,y))


def pose(name,width,height):
    image=art(f"Characters/00_reference/{name}_reference.png")
    image=image.crop((0,0,image.width//2,image.height//2))
    bounds=image.getchannel("A").point(lambda v:255 if v>38 else 0).getbbox()
    x,y,r,b=bounds
    image=image.crop((max(0,x-8),max(0,y-8),min(image.width,r+8),min(image.height,b+8)))
    image.thumbnail((width,height),RESAMPLE)
    return image


def mist(im):
    layer=Image.new("RGBA",SIZE)
    d=ImageDraw.Draw(layer)
    for chain,color,weight in [
        ([(106,687),(182,665),(174,630),(231,612),(247,567)],(93,226,213,123),9),
        ([(223,710),(284,682),(257,648),(304,619),(266,587)],(171,111,226,125),8),
        ([(844,689),(794,673),(829,636),(787,604),(814,553)],(184,134,233,139),11),
        ([(900,686),(863,643),(916,619),(923,563),(889,534)],(175,131,226,148),9),
    ]:
        d.line(chain,fill=color,width=weight,joint="curve")
    im.alpha_composite(layer.filter(ImageFilter.GaussianBlur(14)))


def pause_screen(background):
    im=background.convert("RGBA").copy()
    im.alpha_composite(Image.new("RGBA",SIZE,(8,21,32,152)))
    mist(im)
    linh=pose("player",192,220)
    ghost=pose("ghost_01",123,159)
    im.alpha_composite(linh,(111,620-linh.height))
    im.alpha_composite(ghost,(864,639-ghost.height))
    label(im,(976,544),"?",40,"#C4A2EE",True)
    im.alpha_composite(art(PANEL),(54,609))
    im.alpha_composite(art(TITLE),(228,553))
    label(im,(524,625),"TẠM DỪNG",63,"#F7E2A1",True)
    icon(im,"pause",689,590,72)

    metrics=[(145,119,None,"Ca 1"),(286,168,"timer","00:12"),
             (475,182,"steps","2 bước"),(678,242,"basket","1/2 món")]
    for x,w,glyph,value in metrics:
        y=745
        d=ImageDraw.Draw(im)
        d.rounded_rectangle((x,y,x+w,y+61),15,fill="#2C5364",outline="#5A8C98",width=2)
        if glyph:
            icon(im,glyph,x+11,y+8,44)
        label(im,(x+w/2+(18 if glyph else 0),y+30),value,29)
    for i,(name,glyph,kind) in enumerate([
        ("Tiếp tục","play","resume"),("Chơi lại","restart","secondary"),
        ("Cài đặt","settings","secondary"),("Lưu và thoát","logout","leave"),
    ]):
        y=838+i*137
        im.alpha_composite(art(BUTTONS[kind]),(140,y))
        width=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",39).getlength(name)
        left=540-(49+11+width)/2
        icon(im,glyph,round(left),y+29,49)
        label(im,(left+60+width/2,y+54),name,39,"#F7D8D8" if kind=="leave" else "#ECF9F6",True)
    return im
