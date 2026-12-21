from pathlib import Path
import json
root=Path(__file__).resolve().parents[1]
m=json.loads((root/'10_documents/asset_manifest.json').read_text(encoding='utf8'))
page=r'''<!doctype html><html lang="vi"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Midnight Checkout · Duyệt tài nguyên</title><style>
*{box-sizing:border-box}body{margin:0;background:#10232d;color:#e9f4e9;font:16px/1.5 system-ui,sans-serif}main{max-width:1350px;margin:auto;padding:24px}header{border-bottom:1px solid #58727a;padding:12px 0 22px}h1{margin:0;color:#72e3bf;font-family:Georgia,serif;font-size:clamp(36px,6vw,66px)}header p{margin:5px 0}a{color:#a8e6d3}.bar{display:flex;flex-wrap:wrap;gap:10px;margin:18px 0}button,select,input{background:#21414b;color:#e9f4e9;border:1px solid #6f9799;border-radius:7px;padding:8px 11px;font:inherit}button{cursor:pointer}button:focus-visible,select:focus-visible,a:focus-visible{outline:3px solid #ffca70}#grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(220px,100%),1fr));gap:12px}.card{background:#193540;border:1px solid #3c5963;border-radius:8px;overflow:hidden;padding:8px}.card button{width:100%;height:240px;display:grid;place-items:center}.surface.dark{background:#09171e}.surface.light{background:#e8eddf}.surface.check{background-color:#bbb;background-image:conic-gradient(#e6e6e6 25%,#a3a3a3 0 50%,#e6e6e6 0 75%,#a3a3a3 0);background-size:20px 20px}img{object-fit:contain;max-width:100%;max-height:100%}.card img{width:100%;height:220px}.name{overflow-wrap:anywhere;font-size:13px}.meta{color:#b3c9c8;font-size:13px}audio{width:100%}dialog{background:#10232d;color:#e9f4e9;border:1px solid #6e9c9a;border-radius:12px;width:min(94vw,800px);max-height:94vh}dialog::backdrop{background:#000a}#large{height:65vh;display:grid;place-items:center;overflow:auto}#large img{max-height:62vh;transition:transform .12s}#viewerbar{display:flex;gap:8px;flex-wrap:wrap}#anim{width:180px;height:180px}#anim img{width:100%;height:100%}details{margin:18px 0}footer{margin-top:18px}
</style></head><body><main><header><h1>Midnight Checkout</h1><p>Asset 2.5D và màn hình duyệt</p><p><a href="10_documents/quality_check_report.md">Kiểm tra chất lượng</a> · <a href="10_documents/asset_usage_guide.md">Cách sử dụng</a> · <a href="10_documents/asset_manifest.json">Manifest</a></p></header>
<div class="bar"><label>Danh mục <select id="kind"></select></label><label>Nền <select id="surface"><option value="dark">Tối</option><option value="light">Sáng</option><option value="check">Caro</option></select></label><label>Tìm <input id="find" placeholder="Tên file"></label><button id="prevScreen">Màn trước</button><button id="nextScreen">Màn tiếp</button></div>
<p id="total"></p><div id="grid"></div><footer>Tham chiếu sản xuất Phase 4.</footer>
<dialog id="viewer"><div id="viewerbar"><button id="previous">Ảnh trước</button><button id="following">Ảnh tiếp</button><button id="zoom">Phóng to</button><button id="dismiss">Đóng</button></div><p id="caption"></p><div id="large" class="surface dark"><img alt=""></div></dialog></main>
<script id="manifest" type="application/json">__MANIFEST__</script><script>
const m=JSON.parse(document.querySelector('#manifest').textContent), by=id=>document.getElementById(id), grid=by('grid'), kind=by('kind'), sf=by('surface'), v=by('viewer'), lg=by('large'), pic=lg.querySelector('img');
const groups={'00_art_style_guide':'Bảng màu','01_screen_mockups':'Màn hình','Characters':'Tạo hình nhân vật','03_environment':'Môi trường và tile','04_interactables':'Checkpoint, cổng và điểm đầu','05_ui':'UI Kit','06_backgrounds':'Nền','07_vfx':'Hiệu ứng','08_sprite_sheets':'Atlas','09_preview':'Bảng kiểm và hình tổng quan','12_audio':'Âm thanh'};
const display=m.files.filter(x=>x.group in groups);
for(const [k,s] of Object.entries({'all':'Tất cả',...groups}))kind.add(new Option(s,k));
kind.value='01_screen_mockups';
const screenOrder='splash_screen main_menu level_selection gameplay_level_01 gameplay_level_02 gameplay_level_03 gameplay_level_04 gameplay_level_05 gameplay_level_06 pause_popup early_exit level_complete settings best_results continue_game confirm_restart confirm_exit all_levels_completed order_brief caught save_error'.split(' ');
const screenFiles=screenOrder.map(n=>display.find(e=>e.file.endsWith('/'+n+'.png')));
let list=[],showing=[],idx=0,sc=-1,zoom=false;
function refresh(){
 let f=by('find').value.toLowerCase().trim();
 list=(kind.value==='01_screen_mockups'?screenFiles:display).filter(e=>(kind.value==='all'||e.group===kind.value)&&e.file.toLowerCase().includes(f));
 showing=list.filter(e=>e.size);grid.replaceChildren();by('total').textContent=list.length+' tệp';
 for(const e of list){
  const card=document.createElement('article');card.className='card';
  if(e.size){const b=document.createElement('button');b.className='surface '+sf.value;const i=document.createElement('img');i.src=e.file;i.alt=e.file.split('/').at(-1);i.loading='lazy';b.append(i);b.onclick=()=>openImage(e,showing);card.append(b)}
  else{const a=document.createElement('audio');a.controls=true;a.preload='none';a.src=e.file;card.append(a)}
  const a=document.createElement('a');a.className='name';a.href=e.file;a.textContent=e.file;
  const p=document.createElement('div');p.className='meta';p.textContent=e.size?e.size.join(' × ')+' px · '+(e.alpha?'Alpha':'Nền kín'):e.duration+' s · '+e.sample_rate+' Hz';
  card.append(a,p);grid.append(card);
 }
}
let viewList=[];
function openImage(e,arr){viewList=arr;idx=arr.indexOf(e);paint();if(!v.open)v.showModal()}
function paint(){const e=viewList[idx];if(!e)return;pic.src=e.file;pic.alt=e.file;by('caption').textContent=e.file+' · '+e.size.join(' × ')+' px';lg.className='surface '+sf.value;zoom=false;pic.style.transform='';by('zoom').textContent='Phóng to'}
function step(n){idx=(idx+n+viewList.length)%viewList.length;paint()}
function screen(n){sc=(sc+n+screenFiles.length)%screenFiles.length;openImage(screenFiles[sc],screenFiles)}
by('prevScreen').onclick=()=>screen(sc<0?0:-1);by('nextScreen').onclick=()=>screen(1);
by('previous').onclick=()=>step(-1);by('following').onclick=()=>step(1);by('dismiss').onclick=()=>v.close();
by('zoom').onclick=()=>{zoom=!zoom;pic.style.transform=zoom?'scale(1.65)':'';by('zoom').textContent=zoom?'Thu nhỏ':'Phóng to'};
kind.onchange=by('find').oninput=refresh;sf.onchange=()=>{refresh();lg.className='surface '+sf.value};
refresh();
</script></body></html>'''
(root/'index.html').write_text(page.replace('__MANIFEST__',json.dumps(m,ensure_ascii=False).replace('<','\\u003c')).replace('<div class="bar"><label>Danh mục','<p><a href="screen_preview.html">Xem mười hai màn hình đã cập nhật</a> · <a href="Characters/00_reference/all_characters_reference.png">Xem tạo hình nhân vật</a></p><div class="bar"><label>Danh mục',1),encoding='utf8')

