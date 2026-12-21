from render_base import *
from render_menu import menu_background, menu_screen
from render_results import loss_screen, plate, win_screen
from render_gameplay import MAP_SIZE, compose_gameplay
from render_manager import manager_assets, manager_screen
from render_pause import pause_screen, visual_assets as pause_visual_assets
from functools import lru_cache
import sys

PAUSE_ONLY = "--pause-only" in sys.argv
PREVIEW_ONLY = "--preview-only" in sys.argv or PAUSE_ONLY
WRITING_PREVIEWS = False
save_asset = save

def save(image, path):
    if not PREVIEW_ONLY or WRITING_PREVIEWS:
        save_asset(image, path)

if not PREVIEW_ONLY:
    render_base()

items=['bento','water','milk','battery','bread','noodles','tissues','flashlight']
for key in items:
    im,d=canvas();shadow(im,(57,180,204,218))
    if key=='bento':
        rr(d,(44,100,210,199),24,'#a36d43',INK,4);rr(d,(44,74,210,171),24,'#f2daba',INK,4)
        d.rectangle((112,75,143,191),fill='#ce8c4f');d.line((59,97,106,97),fill='#ffecd1',width=5)
    if key=='water':
        rr(d,(87,62,170,208),28,'#b4d6ce',INK,4);rr(d,(107,39,151,75),6,'#4da994',INK,4)
        d.rectangle((89,111,167,156),fill='#529b96');d.line((103,81,100,185),fill='#e1f8e9',width=7)
    if key in ['milk','tissues']:
        d.polygon([(66,73),(108,47),(180,62),(191,91),(190,194),(123,220),(66,192)],fill='#e1ebe0',outline=INK,width=4)
        d.polygon([(123,102),(189,91),(189,194),(123,218)],fill='#6eaaa8')
        d.line((66,74,123,103,189,92),fill='#4f7b80',width=3)
        if key=='tissues':d.polygon([(104,76),(110,41),(141,30),(163,78),(137,86)],fill='#f4f5dc',outline='#7aa7a1',width=3)
    if key in ['battery','flashlight']:
        for j in range(2 if key=='battery' else 1):
            x=74+j*64;rr(d,(x,65,x+48,206),14,'#2b5261',INK,4)
            rr(d,(x+3,64,x+45,113),8,'#dca059');d.line((x+9,119,x+9,183),fill='#77a6a5',width=5)
            if key=='flashlight':
                d.ellipse((x-16,52,x+66,105),fill='#779d9f',outline=INK,width=4);d.ellipse((x-9,57,x+59,96),fill='#f9df9a')
    if key=='bread':
        d.ellipse((49,75,211,191),fill='#a7663d',outline=INK,width=4)
        d.ellipse((49,64,211,172),fill='#dfac63',outline=INK,width=4)
        for x in [86,120,154]:d.arc((x,76,x+40,151),111,244,fill='#f8db96',width=6)
    if key=='noodles':
        d.polygon([(62,94),(192,94),(172,204),(83,204)],fill='#b86757',outline=INK,width=4)
        d.ellipse((55,62,199,117),fill='#ead5ae',outline=INK,width=4)
        d.arc((70,73,184,102),175,348,fill='#c9875d',width=5);d.rectangle((101,134,157,162),fill='#dfbe78')
    save(im,f'04_interactables/checkpoints/item_{key}.png')
def portal(kind,state):
    im,d=canvas();shadow(im,(27,175,228,235));light={'locked':'#809694','open':GOLD,'activating':MINT}[state]
    d.polygon([(33,126),(70,105),(220,105),(220,193),(185,213),(34,213)],fill='#284c58',outline=INK,width=4)
    d.polygon([(33,126),(70,105),(220,105),(186,126)],fill='#699397',outline=INK,width=3)
    d.line((41,180,180,180),fill=light,width=5)
    if kind=='register':
        rr(d,(81,69,173,143),8,'#152c39',INK,3);rr(d,(92,77,164,107),4,light);d.rectangle((99,83,148,88),fill='#e6eee3')
        for x in range(101,155,12):d.rectangle((x,119,x+5,124),fill='#b6cbc0')
    elif kind=='bell':
        d.ellipse((85,100,175,143),fill='#a67b4d',outline=INK,width=3);d.pieslice((91,65,168,143),180,360,fill=light,outline=INK,width=3);d.ellipse((123,57,137,72),fill=GOLD)
    else:
        rr(d,(66,47,195,172),9,'#1b3745',light,5)
        if state=='locked':
            for y in range(62,163,14):d.line((75,y,184,y),fill='#668287',width=3)
        else:
            d.polygon([(77,67),(184,67),(184,161),(77,161)],fill='#554b3e');d.polygon([(83,155),(174,155),(194,170),(63,170)],fill=light)
    return im
for k in ['register','bell','hatch']:
    for state in ['locked','open','activating']:save(portal(k,state),f'04_interactables/portals/{k}_{state}.png')
def icon(k):
    im,d=canvas(128);c=PAPER;w=7
    def line(points,col=c,width=w):d.line(points,fill=col,width=width,joint='curve')
    if k in ['up','down','left','right','back','next','play']:
        p=[(65,26),(37,56),(54,56),(54,99),(76,99),(76,56),(94,56)];d.polygon(p,fill=c)
        return im.rotate({'up':0,'down':180,'left':90,'right':270,'back':90,'next':270,'play':270}[k])
    if k in ['pause']:rr(d,(44,31,56,97),4,c);rr(d,(72,31,84,97),4,c)
    elif k in ['timer','wait','restart','settings','record']:
        d.ellipse((31,31,97,97),outline=c,width=w)
        if k=='restart':line([(27,41),(31,64),(52,59)])
        elif k=='settings':
            for a in range(0,360,45):
                a=math.radians(a);line([(64+34*math.cos(a),64+34*math.sin(a)),(64+43*math.cos(a),64+43*math.sin(a))])
            d.ellipse((53,53,75,75),outline=c,width=6)
        else:line([(63,45),(63,64),(78,72)]);line([(54,21),(74,21)])
    elif k in ['check','confirm','success']:line([(32,67),(54,89),(97,42)],MINT,10)
    elif k in ['close','cancel','sound_off','music_off','vibration_off']:line([(38,38),(90,90)]);line([(38,90),(90,38)])
    elif k in ['lock','unlock']:
        d.arc((44,25,83,77),180,360,fill=c,width=7);rr(d,(35,55,91,99),8,GOLD);d.ellipse((59,66,69,79),fill=INK)
        if k=='unlock':d.rectangle((78,44,90,54),fill=(0,0,0,0))
    elif k in ['flag','exit']:
        line([(36,102),(36,28)]);d.polygon([(40,31),(95,43),(40,66)],fill=GOLD)
    elif k in ['checkpoint','basket']:
        d.polygon([(29,53),(101,53),(89,97),(40,97)],fill=GOLD);line([(40,52),(63,25),(86,52)]);line([(51,65),(54,83)],INK,4);line([(73,65),(71,83)],INK,4)
    elif k=='steps':
        d.ellipse((35,48,57,82),fill=c);d.ellipse((42,88,56,99),fill=c);d.ellipse((68,31,90,63),fill=c);d.ellipse((72,68,87,79),fill=c)
    elif k in ['warning','sprint','drop','star','trophy','new_record']:
        if k=='drop':d.polygon([(64,22),(88,67),(87,85),(74,99),(54,99),(39,86),(39,68)],fill='#7cdbeb')
        elif k=='sprint':d.polygon([(70,21),(41,69),(61,69),(54,102),(94,52),(72,52),(83,21)],fill=GOLD)
        elif k=='warning':d.polygon([(64,24),(103,97),(25,97)],fill=GOLD);line([(64,48),(64,72)],INK);d.ellipse((61,80,67,87),fill=INK)
        elif k=='trophy':d.polygon([(43,34),(85,34),(78,67),(67,76),(67,90),(83,94),(83,101),(43,101),(43,94),(59,90),(59,76),(48,67)],fill=GOLD);d.arc((27,36,99,72),0,180,fill=GOLD,width=5)
        else:d.polygon([(64+math.cos(math.pi*i/5-math.pi/2)*(38 if i%2==0 else 15),64+math.sin(math.pi*i/5-math.pi/2)*(38 if i%2==0 else 15)) for i in range(10)],fill=GOLD)
    elif k=='eye':
        d.ellipse((28,45,100,83),outline=c,width=6);d.ellipse((54,53,75,75),fill=GHOST)
    elif k in ['save','home']:
        if k=='home':d.polygon([(24,61),(64,27),(104,61),(91,61),(91,95),(37,95),(37,61)],fill=c);d.rectangle((56,73,72,95),fill=INK)
        else:rr(d,(34,30,94,98),7,c);d.rectangle((48,34,79,53),fill=INK);rr(d,(48,65,80,92),5,TEAL)
    elif k=='flashlight':
        d.polygon([(32,48),(56,48),(72,36),(87,36),(87,91),(72,91),(56,78),(32,78)],fill=c);line([(99,40),(109,32)],GOLD,5);line([(99,64),(116,64)],GOLD,5);line([(99,86),(109,95)],GOLD,5)
    elif k in ['sound_on','music_on','vibration_on','motion']:
        if k=='sound_on':
            d.polygon([(30,53),(45,53),(64,36),(64,92),(45,76),(30,76)],fill=c);d.arc((45,33,100,95),290,70,fill=c,width=5)
        elif k=='music_on':line([(53,80),(53,43),(88,35),(88,68)]);d.ellipse((36,73,57,88),fill=c);d.ellipse((71,61,92,77),fill=c)
        else:rr(d,(45,33,83,95),7,None,c,6);line([(31,47),(25,65),(31,82)]);line([(97,47),(103,65),(97,82)])
    return im
icon_names='up down left right back next play pause timer wait restart settings record check confirm success close cancel lock unlock flag exit checkpoint basket steps warning sprint drop star trophy new_record eye save home flashlight sound_on sound_off music_on music_off vibration_on vibration_off motion'.split()
for k in icon_names:save(icon(k),f'05_ui/icons/icon_{k}.png')
for n in ['normal','pressed','disabled','selected']:
    for t in ['primary','secondary','direction']:
        sz=(160,160) if t=='direction' else (512,160);im=Image.new('RGBA',sz);d=ImageDraw.Draw(im);w,h=sz
        base=({'normal':'#60cda9','pressed':'#329a83','disabled':'#52676a','selected':'#ffca70'} if t=='primary' else {'normal':'#234450','pressed':'#19343e','disabled':'#384d53','selected':'#41686d'})[n]
        rr(d,(3,5,w-4,h-4),28,'#0c2029');rr(d,(3,3 if n!='pressed' else 11,w-4,h-13),26,base,'#83b4ac' if n!='disabled' else '#52676a',2)
        d.line((30,15,w-30,15),fill='#a3d5c0' if t=='primary' else '#527780',width=3)
        save(im,f'05_ui/buttons/btn_{t}_{n}.png')
for i,key in enumerate(['main','popup','result','level_card','settings','notification','overlay','dpad','badge','progress','toggle_off','toggle_on','divider','hud']):
    im=Image.new('RGBA',(512,256));d=ImageDraw.Draw(im)
    base=['#172f3c','#203e48','#e9e4cb','#1c3945','#213e49','#716043'][i%6]
    if key=='overlay':d.rectangle((0,0,511,255),fill=(9,19,27,181))
    elif key=='divider':d.line((7,127,505,127),fill='#70928e',width=4)
    elif key.startswith('toggle'):rr(d,(28,60,485,196),65,MINT if i==11 else '#567078');d.ellipse((352 if i==11 else 47,72,465 if i==11 else 160,184),fill=PAPER)
    else:
        rr(d,(3,5,509,250),24,base,'#749b97',3);d.line((29,16,481,16),fill='#9cb9a6',width=2)
    dest='hud' if key=='hud' else ('controls' if key in ('dpad','toggle_on','toggle_off') else ('badges' if key=='badge' else 'panels'))
    save(im,f'05_ui/{dest}/{key}.png')
# Semantic action references map to reusable unlabeled surfaces.
save(icon('basket'),'04_interactables/spawn_points/spawn_marker.png')
for group,names in {'checkpoint':['idle_glow','collect','sparkle'],'portal':['glow','activation','missing'],'victory':['rays'],'interaction':['wall_hit','button_highlight','flashlight','invisible_shimmer','puddle','slow']}.items():
    for k in names:
        im,d=canvas()
        if k=='puddle':
            d.polygon([(35,132),(54,113),(80,113),(111,91),(143,107),(173,100),(207,122),(225,140),(198,166),(166,171),(138,185),(96,173),(61,176),(31,151)],fill=(37,117,145,184),outline='#a0e0dd',width=3)
            d.arc((53,110,195,166),12,172,fill='#78c6ce',width=4)
        elif k=='flashlight':
            d.polygon([(108,238),(147,238),(221,12),(32,12)],fill=(255,229,147,82));d.line((32,12,221,12),fill=(255,237,169,112),width=4)
        elif k=='wall_hit':d.line((26,127,226,127),fill='#f79f93',width=10)
        elif k=='slow':im=icon('drop').resize((256,256))
        elif k in ['sparkle','rays','collect']:
            for x,y,l in [(126,125,44),(72,66,19),(182,79,25),(177,175,19),(65,175,13)]:
                d.polygon([(x,y-l),(x+l//4,y-l//4),(x+l,y),(x+l//4,y+l//4),(x,y+l),(x-l//4,y+l//4),(x-l,y),(x-l//4,y-l//4)],fill=GOLD)
        else:
            color='#d7a5ef' if k=='invisible_shimmer' else ('#ef9686' if k=='missing' else MINT if k=='activation' else GOLD)
            for i in range(6):d.ellipse((32+i*4,36+i*4,224-i*4,220-i*4),outline=tuple(bytes.fromhex(color[1:]))+(40+i*20,),width=3)
        save(im,f'07_vfx/{group}/{k}.png')

def paste(bg,path,box):
    im=Image.open(ROOT/path).convert('RGBA').resize((int(box[2]),int(box[3])),Image.Resampling.LANCZOS)
    bg.alpha_composite(im,(int(box[0]),int(box[1])))
def stamp(im,xy,s,px=22,color=PAPER,bold=False):
    d=ImageDraw.Draw(im);d.text(xy,s,font=font(px,bold),fill=color)
def measure(s,px,b=False): return font(px,b).getlength(s)
def center(im,y,s,px=22,color=PAPER,bold=False):
    stamp(im,((im.width-measure(s,px,bold))/2,y),s,px,color,bold)
def market():
    im=grad(540,960,'#173542','#101f2b').convert('RGBA')
    d=ImageDraw.Draw(im)
    for y in range(70,350,46):d.line((0,y,540,y+100),fill='#233f48',width=1)
    for i in range(4):
        x=37+i*123;rr(d,(x,132,x+93,325),5,'#1b3440','#345761',2)
        for j in range(4):
            y=152+j*36; d.line((x+7,y+23,x+86,y+23),fill='#3a5660',width=2)
            for k in range(4):rr(d,(x+9+k*18,y,x+20+k*18,y+19),2,['#36575b','#526662','#4b5b59','#48636a'][(k+j)%4])
    d.rectangle((0,348,540,380),fill='#132a35')
    return im
for k in ['menu','selection','result']:
    background = menu_background() if k == 'menu' else market().resize((1080,1920),Image.Resampling.LANCZOS).convert('RGB')
    save(background,f'06_backgrounds/bg_{k}.png')
for result_state in ('win','loss'):
    save(plate(result_state),f'06_backgrounds/bg_{result_state}.png')
im,d=canvas(1024);rr(d,(0,0,1023,1023),194,'#14313e');rr(d,(85,85,938,938),146,'#244d54','#81c9b3',10)
i=icon('basket').resize((800,800),Image.Resampling.LANCZOS);im.alpha_composite(i,(112,98))
save(im.convert('RGB'),'05_ui/logo/app_icon.png')
logo=Image.new('RGBA',(980,300));center(logo,9,'MIDNIGHT',111,PAPER,True);center(logo,133,'CHECKOUT',111,MINT,True);save(logo,'05_ui/logo/game_logo.png')
palette=Image.new('RGB',(1440,550),INK);stamp(palette,(55,46),'MIDNIGHT CHECKOUT / BẢNG MÀU',47,PAPER,True)
for i,(label,c) in enumerate([('Đêm',INK),('Kệ',TEAL),('Sàn','#92b6b6'),('Linh',MINT),('Món',GOLD),('Ma',GHOST)]):
    x=52+i*222;d=ImageDraw.Draw(palette);rr(d,(x,160,x+197,380),14,c,'#9bb5a9',2);stamp(palette,(x,397),label,31);stamp(palette,(x,443),c.upper(),27,MINT)
save(palette,'00_art_style_guide/color_palette.png')
if not PAUSE_ONLY:
    manager_assets()
level_data=json.loads((ROOT/'11_source_files/preview_levels.json').read_text(encoding='utf8'))
grids=[level['rows'] for level in level_data]
titles=[level['title'] for level in level_data]
orders=[level['items'] for level in level_data]
itemnames=[level['item_names'] for level in level_data]
dest=[level['destination'] for level in level_data]
exits=[level['exit_asset'] for level in level_data]
actor_ids={'normal':'ghost_01','invisible':'ghost_02','water':'ghost_03'}
def patrol_frames(level, turn):
    ghosts=[]
    for r,c,end_r,end_c in level_data[level]['patrols']:
        dy,dx=(end_r-r)//2,(end_c-c)//2
        offset=(0,1,2,1)[turn%4]
        sign=1 if turn%4<2 else -1
        heading={(0,1):'right',(0,-1):'left',(1,0):'front',(-1,0):'back'}[(dy*sign,dx*sign)]
        ghosts.append((r-1+dy*offset,c-1+dx*offset,heading))
    return ghosts
@lru_cache(maxsize=16)
def reference_pose(character, direction):
    file = ROOT / 'Characters' / '00_reference' / f'{character}_reference.png'
    with Image.open(file) as source:
        w,h = source.size
        column,row = {'front':(0,0),'left':(1,0),'right':(0,1),'back':(1,1)}[direction]
        pose = source.crop((column*w//2,row*h//2,(column+1)*w//2,(row+1)*h//2)).convert('RGBA')
    a = pose.getchannel('A')
    left,top,right,bottom = a.point(lambda v: 255 if v>42 else 0).getbbox()
    return pose.crop((max(0,left-6),max(0,top-6),min(pose.width,right+6),min(pose.height,bottom+6)))

def draw_preview_actor(board_image, character, direction, x, y, tile):
    source = reference_pose(character,direction).copy()
    source.thumbnail((round(tile*.79),round(tile*.87)),Image.Resampling.LANCZOS)
    board_image.alpha_composite(source,(x+(tile-source.width)//2,y+tile-3-source.height))

def board(level,mode='start',size=484):
    g=grids[level];n=len(g);q=max(52,round(size/n));b=Image.new('RGBA',(q*n,q*n),INK)
    def px(value):return round(value*q/52)
    def wallat(y,x):return 0<=y<n and 0<=x<n and g[y][x]=='#'
    def at(ch):return next((y,x) for y,row in enumerate(g) for x,c in enumerate(row) if c==ch)
    p=at('S');gs=patrol_frames(level,0);facing='front';collected=[]
    if mode in ['save','early']:
        p=at('1') if mode=='save' else at('E'); gs=patrol_frames(level,2); collected=['1'] if mode=='save' else []
        if mode=='early':facing='right'
    if mode=='puddle':
        gs=patrol_frames(level,1)
        first=next(c for c in level_data[level]['win_route'] if c in '↑↓←→')
        dy,dx,facing={'↑':(-1,0,'back'),'↓':(1,0,'front'),'←':(0,-1,'left'),'→':(0,1,'right')}[first]
        p=(p[0]+dy,p[1]+dx)
    ghost_types=level_data[level]['ghost_types']
    for y,row in enumerate(g):
        for x,c in enumerate(row):
            tile_x,tile_y=x*q,y*q
            if c=='#':
                mask=sum(1<<j for j,(dy,dx) in enumerate([(-1,0),(0,1),(1,0),(0,-1)]) if wallat(y+dy,x+dx))
                paste(b,f'03_environment/walls/wall_mask_{mask:02}.png',(tile_x,tile_y,q,q))
                if wallat(y-1,x) and wallat(y+1,x) and not (wallat(y,x-1) or wallat(y,x+1)):
                    paste(b,f"03_environment/decorations/stock_{'chilled' if level==1 else 'dry'}_v.png",(tile_x+round(q*.08),tile_y,round(q*.84),q))
            else:paste(b,f"03_environment/floors/floor_{'start' if c=='S' else 'checkpoint' if c.isdigit() else 'exit' if c=='E' else 'basic'}.png",(tile_x,tile_y,q,q))
    if mode=='puddle':
        for kind,(y,x,_) in zip(ghost_types,patrol_frames(level,0)):
            if kind=='water':paste(b,'07_vfx/interaction/puddle.png',(x*q,y*q,q,q))
    invisible_index=0
    for j,(y,x,dr) in enumerate(gs):
        kind=ghost_types[j]
        if kind=='invisible':
            turn=1 if mode=='puddle' else 0
            is_hidden=(turn+2*invisible_index)%4>=2
            invisible_index+=1
            if is_hidden:
                paste(b,'07_vfx/interaction/invisible_shimmer.png',(x*q,y*q,q,q));continue
        dy,dx={'right':(0,1),'left':(0,-1),'front':(1,0),'back':(-1,0)}[dr]
        for ii in range(1,4):
            r,c=y+dy*ii,x+dx*ii
            if wallat(r,c):break
            strip=Image.new('RGBA',(q,q),(108,55,123,47));sd=ImageDraw.Draw(strip)
            for a in range(-q,q,px(7)):sd.line((a,0,a+q,q),fill=(121,68,153,105),width=px(3))
            b.alpha_composite(strip,(c*q,r*q))
        draw_preview_actor(b,actor_ids[kind],dr,x*q,y*q,q)
    for y,row in enumerate(g):
        for x,c in enumerate(row):
            if c.isdigit():
                if c in collected: paste(b,'05_ui/icons/icon_check.png',(x*q+px(5),y*q+px(5),px(42),px(42)))
                else:
                    paste(b,f'04_interactables/checkpoints/item_{orders[level][int(c)-1]}.png',(x*q+px(5),y*q+px(4),px(42),px(42)))
                    rr(ImageDraw.Draw(b),(x*q+px(31),y*q+px(2),x*q+px(49),y*q+px(20)),px(4),GOLD)
                    stamp(b,(x*q+px(35),y*q+px(1)),c,px(13),INK,True)
            if c=='E':
                paste(b,f'04_interactables/portals/{exits[level]}_locked.png',(x*q+px(2),y*q+px(2),px(48),px(48)))
                paste(b,'05_ui/icons/icon_flag.png',(x*q+px(29),y*q+px(1),px(22),px(22)))
    y,x=p;draw_preview_actor(b,'player',facing,x*q,y*q,q)
    if mode=='early':paste(b,'05_ui/icons/icon_flag.png',(x*q+px(27),y*q,px(25),px(25)))
    return b.resize((size,size),Image.Resampling.LANCZOS)
def bg(key):return Image.open(ROOT/f'06_backgrounds/bg_{key}.png').convert('RGBA').resize((540,960),Image.Resampling.LANCZOS)
def button(im,x,y,w,label,primary=False,ico=None):
    paste(im,f"05_ui/buttons/btn_{'primary' if primary else 'secondary'}_normal.png",(x,y,w,63))
    if ico:paste(im,f'05_ui/icons/icon_{ico}.png',(x+13,y+14,30,30))
    col=INK if primary else PAPER;stamp(im,(x+(w-measure(label,20,True))/2+(8 if ico else 0),y+15),label,20,col,True)
def skin(im,key,box):
    paste(im,f'05_ui/panels/{key}.png',box)
def header(im,eyebrow,title):
    stamp(im,(28,32),eyebrow,15,MINT,True);stamp(im,(28,62),title,30,PAPER,True)
def gameplay(level,mode='start'):
    return compose_gameplay(level,level_data[level],board(level,mode,MAP_SIZE),mode)
def modal(im,title,lines,buttons):
    im.alpha_composite(Image.new('RGBA',im.size,(7,17,24,166)))
    layer=Image.new('RGBA',(540,960))
    h=155+38*len(lines)+65*len(buttons);y=(960-h)//2
    skin(layer,'popup',(31,y,478,h));stamp(layer,(59,y+25),title,30,PAPER,True)
    z=y+83
    for l in lines:stamp(layer,(60,z),l,20,PAPER);z+=38
    for i,b in enumerate(buttons):button(layer,59,z+12+i*64,421,b,i==0)
    im.alpha_composite(layer.resize(im.size,Image.Resampling.LANCZOS))
    return im
def overview(show_records=False):
    im=bg('selection');header(im,'TIẾN ĐỘ CỬA HÀNG','Kỷ lục cá nhân' if show_records else 'Chọn ca trực')
    for i,t in enumerate(titles):
        y=127+i*116;skin(im,'level_card',(27,y,486,108));im.alpha_composite(board(i,size=76),(42,y+16))
        status='ĐÃ HOÀN THÀNH' if i==0 else 'ĐÃ MỞ' if i==1 else 'KHÓA'
        record=f"{level_data[0]['win_steps']} bước · 00:59,850" if i==0 else 'Chưa có kỷ lục' if i==1 else f'Hoàn thành ca {i} để mở'
        stamp(im,(147,y+10),f'CA {i+1:02}  /  '+status,13,MINT if i<2 else GOLD,True)
        stamp(im,(147,y+32),t,21,PAPER,True)
        stamp(im,(147,y+64),record,15,PAPER)
        stamp(im,(147,y+85),dest[i],14,'#b6ceca')
    button(im,28,838,484,'Về menu',False,'home')
    return im
def named(name):
    if name.startswith('gameplay_'):
        level=int(name[-2:])-1
        return gameplay(level,'puddle' if level>=2 else 'start')
    if name=='early_exit':return gameplay(0,'early')
    if name in ('level_selection','best_results'):return overview(name=='best_results')
    if name=='level_complete':return win_screen()
    if name=='caught':return loss_screen()
    if name=='pause_popup':return pause_screen(gameplay(0,'save'))
    if name in ['continue_game','confirm_restart','confirm_exit','save_error']:
        data={
            'continue_game':('Tiếp tục phiên đã lưu',['Khách không có bóng','00:12 · 2 bước · 1/2 món','Linh ở hàng 4, cột 2'],['Tiếp tục','Hủy']),
            'confirm_restart':('Bắt đầu lại ca?',['Đơn hiện tại sẽ quay về đầu ca.'],['Chơi lại','Hủy']),
            'confirm_exit':('Về menu chính?',['Ca trực được lưu tại bước thứ 2.'],['Lưu và thoát','Ở lại']),
            'save_error':('Chưa lưu được lượt',['Vị trí trước đó vẫn còn trong bản lưu.'],['Thử lưu lại','Về menu'])
        };return modal(gameplay(0,'save'),*data[name])
    if name=='main_menu':
        return menu_screen()
    if name=='splash_screen':
        im=market();paste(im,'05_ui/logo/game_logo.png',(64,98,412,126))
        paste(im,'05_ui/icons/icon_basket.png',(214,440,112,112));center(im,733,'Đang đọc phiên đã lưu…',20)
        skin(im,'progress',(99,781,342,14));ImageDraw.Draw(im).rounded_rectangle((100,782,312,793),radius=4,fill=MINT)
        return im
    if name=='settings':
        im=bg('selection');header(im,'TÙY CHỌN','Cài đặt')
        for i,(s,desc,on,glyph) in enumerate([('Âm thanh','Hiệu ứng và âm nền',True,'sound_on'),('Rung','Va tường và bị bắt',True,'vibration_on'),('Giảm chuyển động','Rút ngắn hiệu ứng hình ảnh',False,'motion'),('Điều khiển','Vuốt trên lưới hoặc chạm D-pad',None,'up')]):
            y=150+132*i;skin(im,'settings',(28,y,484,112))
            paste(im,f'05_ui/icons/icon_{glyph}.png',(43,y+21,48,48))
            stamp(im,(99,y+18),s,22,PAPER,True);stamp(im,(99,y+55),desc,16)
            if on is not None:paste(im,'05_ui/controls/toggle_'+('on' if on else 'off')+'.png',(385,y+27,103,52))
        button(im,28,837,484,'Quay lại',False,'back');return im
    if name=='all_levels_completed':
        return manager_screen()
    im=bg('selection');header(im,'CA 01  /  PHIẾU ĐƠN','Khách không có bóng')
    skin(im,'result',(28,189,484,336))
    for i,key in enumerate(['bento','water']):paste(im,f'04_interactables/checkpoints/item_{key}.png',(50,222+i*105,85,80));stamp(im,(157,246+i*105),itemnames[0][i],23,INK,True)
    stamp(im,(50,461),'Giao tại quầy thu ngân · Hẹn 90 giây',21,INK,True)
    button(im,28,735,484,'Bắt đầu ca',True,'play');button(im,28,813,484,'Quay lại',False,'back')
    return im
screens='splash_screen main_menu level_selection gameplay_level_01 gameplay_level_02 gameplay_level_03 gameplay_level_04 gameplay_level_05 gameplay_level_06 pause_popup early_exit level_complete settings best_results continue_game confirm_restart confirm_exit all_levels_completed order_brief caught save_error'.split()
WRITING_PREVIEWS = True
pause_assets = pause_visual_assets()
preview_names = ('pause_popup',) if PAUSE_ONLY else tuple(screens)
for n in preview_names if PREVIEW_ONLY else screens:
    save(named(n).resize((1080,1920),Image.Resampling.LANCZOS).convert('RGB'),f'01_screen_mockups/{n}.png')
if PREVIEW_ONLY:
    if PAUSE_ONLY:
        from render_menu import refresh_manifest
        refresh_manifest(pause_assets+['01_screen_mockups/pause_popup.png'])
    raise SystemExit(0)

def tone(k,t,n):
    f=lambda z:math.sin(2*math.pi*z)
    env=min(1,t*100)*max(0,1-t/n)**1.6
    if k=='fridge':return .055*f(60*t)+.017*f(120*t)+.012*f(180*t)
    if k=='scan':return env*(.22*f(950*t)+.07*f(1500*t))
    if k in ['bell','pa_chime']:
        tt=t-(.27 if t>=.27 else 0);return env*math.exp(-tt*6)*(.28*f((780 if t>.27 else 570)*tt)+.06*f(1200*tt))
    if k=='missing':return .22*env*f(390*t-210*t*t)
    if k=='cart':return .11*env*f(180*t+2*f(15*t))*(.4+.6*f(12*t)**2)
    return .10*env*f(235*t+f(43*t))*(.3+.7*f(31*t)**2)
for k,n in [('fridge',8),('scan',.18),('bell',.6),('missing',.25),('cart',.55),('printer',.65),('pa_chime',.85)]:
    p=ROOT/f'12_audio/{k}.wav';p.parent.mkdir(exist_ok=True)
    with wave.open(str(p),'wb') as w:
        w.setparams((1,2,44100,0,'NONE','not compressed'));w.writeframes(b''.join(struct.pack('<h',int(tone(k,i/44100,n)*32767)) for i in range(round(n*44100))))
def contact(entries,columns,width,slot,title,out):
    rows=math.ceil(len(entries)/columns); im=grad(width,107+rows*slot,'#213e4a','#101f2a').convert('RGBA')
    stamp(im,(26,22),title,34,MINT,True)
    cell=width//columns
    for i,(path,label) in enumerate(entries):
        x=i%columns*cell;y=88+i//columns*slot
        d=ImageDraw.Draw(im);rr(d,(x+9,y,x+cell-9,y+slot-12),11,'#1a3440','#36535e',1)
        p=Image.open(ROOT/path).convert('RGBA');p.thumbnail((cell-24,slot-54),Image.Resampling.LANCZOS)
        im.alpha_composite(p,(x+(cell-p.width)//2,y+8));stamp(im,(x+17,y+slot-38),label,14,PAPER,True)
    save(im.convert('RGB'),out)
contact([(f'01_screen_mockups/{n}.png',n) for n in screens],6,1440,387,'21 MÀN HÌNH / MIDNIGHT CHECKOUT','09_preview/all_screens_preview.png')
env=[(f'03_environment/walls/wall_mask_{k:02}.png',f'Mặt nạ {k:02}') for k in range(16)]+[(f'03_environment/floors/floor_{k}.png',k) for k in ['basic','variant','start','checkpoint','exit']]
contact(env,6,1200,194,'KỆ LIỀN / BỘ TILE 128 PX','09_preview/environment_preview.png')
ui_preview=[(f'05_ui/icons/icon_{k}.png',k) for k in icon_names]+[(f'05_ui/buttons/btn_{k}_normal.png',k) for k in ['primary','secondary','direction']]
contact(ui_preview,8,1200,146,'UI KIT / BIỂU TƯỢNG VÀ NÚT','09_preview/ui_kit_preview.png')
im=grad(2640,570,'#203d49','#10232d').convert('RGBA');stamp(im,(25,18),'TILE TEST MAP / SÁU MA TRẬN GDD',35,MINT,True)
for i in range(len(grids)):
    x=25+i*432;stamp(im,(x,76),f'CA {i+1} · {titles[i]}',20);im.alpha_composite(board(i,size=400),(x,119))
save(im.convert('RGB'),'09_preview/tile_test_map.png')
contact([(p,Path(p).stem) for p in ['Characters/00_reference/all_characters_reference.png','09_preview/environment_preview.png','09_preview/ui_kit_preview.png','09_preview/tile_test_map.png','09_preview/all_screens_preview.png']],3,1320,460,'TỔNG QUAN BỘ TÀI NGUYÊN','09_preview/all_assets_preview.png')
atlas=Image.new('RGBA',(1024,1024))
actors=[(f'Characters/00_reference/{actor}_reference.png',actor+' · '+direction, actor, direction)
        for actor in ('player','ghost_01','ghost_02','ghost_03') for direction in DIRS]
entries=[entry[:2] for entry in actors]+[(f'03_environment/decorations/stock_{k}_{axis}.png',f'stock_{k}_{axis}') for k in ['dry','chilled'] for axis in ['h','v']]+[(f'04_interactables/checkpoints/item_{k}.png',k) for k in items+['manager_key']]+[(f'04_interactables/portals/{k}_locked.png',k) for k in dict.fromkeys(exits)]
meta={}
for j,(p,label) in enumerate(entries):
    x=2+(j%7)*132;y=2+(j//7)*132;s=96 if 20<=j<29 else 128
    if j<len(actors):
        _,_,actor,direction=actors[j]
        im=Image.new('RGBA',(s,s))
        pose=reference_pose(actor,direction).copy()
        pose.thumbnail((84,89),Image.Resampling.LANCZOS)
        im.alpha_composite(pose,((s-pose.width)//2,104-pose.height))
    else:
        im=Image.open(ROOT/p).convert('RGBA').resize((s,s),Image.Resampling.LANCZOS)
    atlas.paste(im,(x,y))
    for edge,box,at in [(im.crop((0,0,1,s)),(2,s),(x-2,y)),(im.crop((s-1,0,s,s)),(2,s),(x+s,y)),(im.crop((0,0,s,1)),(s,2),(x,y-2)),(im.crop((0,s-1,s,s)),(s,2),(x,y+s))]:
        atlas.paste(edge.resize(box,Image.Resampling.NEAREST),at)
    for u,v,xx,yy in [(0,0,x-2,y-2),(s-1,0,x+s,y-2),(0,s-1,x-2,y+s),(s-1,s-1,x+s,y+s)]:
        atlas.paste(Image.new('RGBA',(2,2),im.getpixel((u,v))),(xx,yy))
    meta[label]={'rect':[x,y,s,s],'pivot':[.5,104/128 if j<16 else .78 if j>=29 else .5],'source':p}
save(atlas,'08_sprite_sheets/store_atlas.png')
(ROOT/'08_sprite_sheets/store_atlas.json').write_text(json.dumps(meta,indent=2,ensure_ascii=False),encoding='utf8')
assert len(meta)==len(entries)==33
files=[];dupe={};png_count=0;audio_count=0
for p in sorted(ROOT.rglob('*')):
    if p.suffix not in ('.png','.wav'):continue
    path=p.relative_to(ROOT).as_posix()
    rec={'file':path,'bytes':p.stat().st_size,'group':path.split('/')[0]}
    if p.suffix=='.png':
        with Image.open(p) as im:im.verify()
        with Image.open(p) as im:
            rec.update(size=list(im.size),alpha=im.mode=='RGBA' and im.getchannel('A').getextrema()[0]<255)
            if path.startswith('01_'):assert im.size==(1080,1920)
            if path.startswith('02_'):assert rec['alpha']
            if path.startswith('03_environment/walls'):assert im.size==(128,128)
        png_count+=1
    else:
        with wave.open(str(p)) as w:rec.update(duration=round(w.getnframes()/w.getframerate(),3),sample_rate=w.getframerate())
        audio_count+=1
    h=hashlib.sha256(p.read_bytes()).hexdigest();dupe.setdefault(h,[]).append(path);files.append(rec)
for i,g in enumerate(grids):
    from collections import deque
    cells={(r,c) for r,row in enumerate(g) for c,ch in enumerate(row) if ch!='#'}
    p=next((r,c) for r,c in cells if g[r][c]=='S');q=deque([p]);seen={p}
    while q:
        r,c=q.popleft()
        for v in [(r+1,c),(r-1,c),(r,c+1),(r,c-1)]:
            if v in cells and v not in seen:seen.add(v);q.append(v)
    assert seen==cells and len(orders[i])==sum(ch.isdigit() for row in g for ch in row)
duplicates=[p for p in dupe.values() if len(p)>1]
data={'files':files,'animations':{},'atlas':meta,'counts':{'png':png_count,'audio':audio_count,'screens':len(screens),'bytes':sum(p['bytes'] for p in files)},'identical_groups':duplicates}
doc=ROOT/'10_documents';doc.mkdir(exist_ok=True)
(doc/'asset_manifest.json').write_text(json.dumps(data,indent=2,ensure_ascii=False),encoding='utf8')
print(data['counts'], 'identical groups:',len(duplicates))
