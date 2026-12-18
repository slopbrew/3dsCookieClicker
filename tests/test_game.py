from pathlib import Path
import sys,re
from lupa.lua53 import LuaRuntime
from PIL import Image
path = Path(sys.argv[1] if len(sys.argv)>1 else Path(__file__).resolve().parents[1])
src=(path/'index.lua').read_text(encoding='utf-8')
lua=LuaRuntime(register_eval=False,register_builtins=False)
lua.globals().sizes=lua.table()
for p in (path/'data').rglob('*'):
    if not p.is_file(): continue
    dim=(1,1)
    if p.suffix=='.png':
        with Image.open(p) as f:
            dim=f.size
            f.verify()
    lua.globals().sizes['romfs:/'+p.relative_to(path).as_posix()]=lua.table_from(dim)
lua.execute("""
function noop() end
local function stub(t) return setmetatable(t,{__index=function() return noop end}) end
local cwd='/'
local function chdir(p) if p then cwd=p end return cwd end
local count=0
local function load(p) assert(sizes[p],p) count=count+1 return {size=sizes[p],id=p} end
local function free(p) assert(p and not p.free) p.free=true count=count-1 end
function images() return count end
Graphics=stub{loadImage=load,freeImage=free,getImageWidth=function(i)return i.size[1] end,getImageHeight=function(i)return i.size[2] end}
drawn={}
local function track(x,y,u,v,w,h,img)
  assert(img and not img.free)
  assert(u>=0 and v>=0 and u+w<=img.size[1] and v+h<=img.size[2],img.id)
  local name=img.id:match('([^/]+)%.png$')
  drawn[name]=drawn[name] or {}
  drawn[name][v]=true
  if name=='goldenCookie' then
    assert(w==64 and h==64 and x+32==Run.gx and y+32==Run.gy)
    assert(x>=0 and x+w<=320 and y>=26 and y+h<=205)
  end
end
Graphics.drawPartialImage=track
Graphics.drawImageExtended=function(x,y,u,v,w,h,rot,sx,sy,img) track(x,y,u,v,w,h,img) end
Graphics.drawImage=function(x,y,img) track(x,y,0,0,img.size[1],img.size[2],img) end
Color={new=noop}
Screen=stub{}
Sound=stub{openOgg=function(p) assert(sizes[p]) end}
files={}
millis=0
hour,minute,second,day,month,year=12,30,0,17,12,2026
function tick(dt) millis=millis+dt; step() end
function press(button) step(button); step() end
main='/ccsave.sav'; bak='/ccsave.bak'; tmp='/ccsave.tmp'
System={getTime=function()return hour,minute,second end,getDate=function()return 1,day,month,year end,
currentDirectory=chdir, getBatteryLife=function()return 4 end,
doesFileExist=function(p) return sizes[p]~=nil or files[p]~=nil end,
deleteFile=function(p) files[p]=nil end,
renameFile=function(a,b) if noMove==a then return end;assert(files[a] and not files[b]);files[b]=files[a];files[a]=nil end,
mainLoop=function() coroutine.yield() return not quit end,
takeScreenshot=function() error("screenshot") end}
FCREATE=2 FREAD=0
io={open=function(p,mode)
  assert(p==main or p==bak or p==tmp)
  if mode==2 then assert(p==tmp);files[p]='' else assert(files[p]) end
  return p end,read=function(p)return files[p] end,size=function(p)return #files[p] end,
write=function(p,o,s,n) assert(#s==n and p==tmp); files[p]=badWrite and s:sub(1,8) or s end,close=noop}
Timer=stub{getTime=function(t)return millis-t.start end,new=function()return {start=millis} end,reset=function(t)t.start=millis end}
function near(x,y) assert(math.abs(x-y)<1e-6*math.max(1,math.abs(y)),tostring(x)..' expected '..tostring(y)) end
function fresh() back();files={};start() end
function reload() state='MENU';start() end
keys={} tx,ty=0,0
Controls={read=function()return keys end,check=function(t,k)return t[k] end, readTouch=function()return tx,ty end,readCirclePad=function()return stick or 0,vertical or 0 end}
function step(k,x,y)
 drawn={}
 keys={} for key in string.gmatch(k or '', '%S+') do keys['KEY_'..key]=true end
 tx,ty=x or 0,y or 0
 local ok,msg=coroutine.resume(game)
 if not ok then error(debug.traceback(game,msg)) end
 assert(coroutine.status(game)=='suspended')
end
function start() step('',140,55) step() assert(state=='GAME',state) step() end
function back() step('',260,215) step() assert(state=='MENU',state) end
""")
for key in set(re.findall(r'KEY_\w+',src)): lua.globals()[key]=key
lua.globals().program=lua.compile(src,name='index.lua')
lua.execute("game=coroutine.create(program); step(); System.wait=function(ms) millis=millis+ms end")
fail=[]
def test(name,script):
    try: lua.execute(script); print('PASS',name)
    except Exception as e: print('FAIL',name,str(e)[:720]);fail.append(name)
test('both splash credits fade together before the menu',"""
for i=1,105 do
  local loading=state=='LOADING'
  step()
  if loading then
    assert(drawn.titlecreckeryop and drawn.SLOPBREW)
  else
    assert(not drawn.titlecreckeryop and not drawn.SLOPBREW)
  end
end
assert(state=='MENU' and version=='1.5')
""")
lua.execute("start()")
test('billion threshold','COOKIE.count=999999999; step("X"); step(); assert(COOKIE.count==1e9 and state=="GAME"); step("L"); step(); assert(COOKIE.count>1e9)')
test('old save',"""files[main]='1000000001#1#1000000002#50#0#0#0#-1#-1#1#0#-1#0#-1#0#-1#0#-1#2#1#1#1#1#1#1#1#1#0#0#0#0#0#0#0#';continue();step();assert(COOKIE.count==1000000001 and CURSOR.upgrade==2 and CURSOR_CLICK_MULT==1 and state=='GAME')""")
test('sell mode guard',"""step('DRIGHT');step(); step('SELECT');step(); local b=COOKIE.count;step('A');step();assert(b==COOKIE.count and not CURSOR_UPGRADES[1].bought)""")
test('overlapping shoulders',"""local b=COOKIE.count;local amount=getCursorTapAmount();step('L');step('L R');step();assert(COOKIE.count-b==2*amount)""")
test('out-of-order bonus',"""status='BUY menu';CURSOR.count=50; COOKIE.count=20000000; loadCursorUpgrades(nil); CURSOR_UPGRADE_INDEX=5;buyCurrentCursorUpgrade();assert(not CURSOR_UPGRADES[5].bought and COOKIE.count==20000000)""")
test('purchase persistence',"""loadCursorUpgrades(nil); COOKIE.count=20000000;CURSOR_UPGRADE_INDEX=4;buyCurrentCursorUpgrade();CURSOR_UPGRADE_INDEX=5;buyCurrentCursorUpgrade();buyCurrentCursorUpgrade();assert(COOKIE.count==9900000 and CURSOR_FINGER_MULT==5); save();loadCursorUpgrades(nil);continue();assert(CURSOR_FINGER_MULT==5 and CURSOR_UPGRADE_INDEX==5 and COOKIE.count==9900000)""")
test('formatting',"""assert(formatRateCompact(0.1)=='0.1');assert(formatRateCompact(999999)=='1.0M');assert(formatNumberCompact(1e36)~=formatNumberCompact(1e39))""")
test('hidden Y guard',"""CURSOR.upgrade=1;CURSOR.avupgrade=1;CURSOR_SUBITEM_INDEX=0;step(); step('DRIGHT'); step();step('Y');step();assert(CURSOR.upgrade==1)""")
test('menu cycles',"""local n=images();for i=1,6 do back();start() end assert(images()==n,images()-n)""")
test('touch input',"""local b=COOKIE.count;step('',160,120);step();assert(COOKIE.count>b)""")
test('shoulder hold and release',"""local b=COOKIE.count;local t=getCursorTapAmount();step('L R');step('L R');step();step();assert(math.abs(COOKIE.count-b-2*t)<0.00001 and COOKIE.size==1)""")
test('shop navigation and purchase',"""STORE.stat=0;status='BUY menu';CURSOR_SUBITEM_INDEX=0;CURSOR_UPGRADE_INDEX=1;loadCursorUpgrades(nil);COOKIE.count=101;local c=CURSOR.count;step('DRIGHT');step();step('A');step();assert(COOKIE.count==1 and CURSOR.count==c and CURSOR_CLICK_MULT==2);step('DLEFT');step();assert(CURSOR_SUBITEM_INDEX==0)""")
test('full upgrade list and save round-trip',"""CURSOR.count=550;COOKIE.count=1e35;for i=1,#CURSOR_UPGRADES do CURSOR_UPGRADE_INDEX=i;buyCurrentCursorUpgrade();assert(CURSOR_UPGRADES[i].bought) end;local b=getCursorTapAmount();save();loadCursorUpgrades(nil);continue();assert(getCursorTapAmount()==b and CURSOR_UPGRADE_INDEX==15 and COOKIE.count>1e33)""")
test('1.1 save migration',"""fresh();files[main]='10000#3#12345#30#0#0#0#-1#-1#1#0#-1#0#-1#0#-1#0#-1#2#1#1#1#1#1#1#1#1#0#0#0#0#0#0#0#110000000000000#2#';local prior=files[main];reload();assert(COOKIE.count==10000 and CURSOR_CLICK_MULT==4 and CURSOR_UPGRADE_INDEX==2 and files[bak]==prior and files[main]:sub(1,5)=='CC15#');near(Run.raw,27);near(CpS,27*1.04)""")
test('irregular frames',"""local b=COOKIE.count;for _,d in ipairs({7,16,25,55,101,796}) do tick(d) end near(COOKIE.count-b,27*1.04)""")
test('save rotation at 60 seconds',"""local original=files[main];tick(58800);assert(files[main]==original);tick(220);assert(files[bak]==original and files[main]~=original and not files[tmp])""")
test('bulk purchasing and cache',"""fresh();COOKIE.count=1e12;press('START'); assert(Run.bulk==10);local p=0;for i=0,9 do p=p+15*1.15^i end;near(CURSOR.price,p);press('A');assert(CURSOR.count==10);near(CpS,1.02); press('START');assert(Run.bulk==100);press('DDOWN');press('A');assert(GRANDMA.count==100 and GRANDMA.currency==0);near(CpS,101*1.04);press('START');assert(Run.bulk==1);press('Y');near(CpS,201*1.04)""")
test('partial purchase denied',"""press('START');COOKIE.count=GRANDMA.price-1;local balance=COOKIE.count;press('A');assert(GRANDMA.count==100 and COOKIE.count==balance)""")
test('sell is single only',"""press('SELECT');press('A');assert(GRANDMA.count==99 and Run.raw==199);near(CpS,199*1.04);press('SELECT')""")
test('live stats block trades',"""press('B');local b=COOKIE.count;press('A');press('DDOWN');assert(STORE.stat==1 and Run.stats and COOKIE.count==b);tick(1000);near(COOKIE.count-b,199*1.04);press('B');assert(not Run.stats)""")
test('gold spawn and touch',"""fresh();COOKIE.count=1000;press('DDOWN');press('A');near(CpS,1);tick(55000);assert(Run.goldLife>0);step('',Run.gx,Run.gy);step();assert(Run.gold==1 and Run.boost==30 and CpS==3 and Run.taps==0);local b=COOKIE.count;press('X');near(COOKIE.count-b,5);assert(Run.taps==1)""")
test('bonus split across long frame',"""local b=COOKIE.count;tick(31250);near(COOKIE.count-b,91.25);assert(CpS==1 and getCursorTapAmount()==1)""")
test('expired golden cookie',"""Run.nextGold=1;tick(1100);assert(Run.goldLife>0);tick(14001);step('',Run.gx,Run.gy);step();assert(Run.gold==1 and Run.boost==0)""")
test('offline credit and persisted stats',"""Run.boost=25;back();hour=13;local b=COOKIE.count;start();near(COOKIE.count-b,900);assert(Run.gold==1 and Run.taps==1 and Run.boost==0 and Run.away==900 and Run.played>100);reload();near(COOKIE.count-b,900)""")
test('offline cap and backwards clock',"""back();day=20;start();near(Run.credited,7200*1.02);local saved=COOKIE.count;day=19;reload();assert(Run.credited==0);back();day=20;start();near(COOKIE.count,saved)""")
test('year rollover',"""day=31;month=12;hour=23;minute=59;second=50;back();year=2027;month=1;day=1;hour=0;minute=0;second=10;start();near(Run.credited,5*1.02)""")
test('corrupt primary recovers backup',"""COOKIE.count=7777;assert(save());COOKIE.count=9999;assert(save());files[main]=files[main]:gsub('9999','8989');reload();near(COOKIE.count,7777);assert(not Run.saveFailed and files[main])""")
test('short write protected',"""local prev=files[main];badWrite=true;assert(not save());badWrite=false;assert(files[main]==prev and Run.saveFailed);assert(save())""")
test('interrupted file rotation',"""COOKIE.count=123456;noMove=tmp;assert(not save());assert(files[bak] and files[tmp]);noMove=nil;reload();near(COOKIE.count,123456);assert(files[main] and not files[tmp])""")
test('preserve unreadable files',"""files={[main]='damaged',[bak]='also damaged'};reload();assert(Run.readOnly and not save());tick(61000);assert(files[main]=='damaged' and files[bak]=='also damaged')""")
test('reset clears all slots',"""back();step('',122,125);step();assert(state=='OPTIONS');step('',120,92);step();assert(not next(files));step('',140,135);step();assert(state=='MENU');start();assert(COOKIE.count==0 and Run.taps==0 and not Run.readOnly)""")
test('round trip all eight producers',"""
COOKIE.count=1e23
press('START')
for i=1,8 do
  local c=Run.buildings[i]
  if i>1 then press('DDOWN') end
  press('A')
  assert(c.count==10)
end
local expected=10*(0.1+1+8+47+260+1400+7800+44000)
near(Run.raw,expected);near(CpS,expected*1.04)
back()
start()
for i=1,8 do
  local c=Run.buildings[i]
  assert(c.count==10)
  if i>1 then assert(c.currency==i-2) end
end
near(Run.raw,expected);near(CpS,expected*1.04)
""")
test('CPS on cursor and building upgrades',"""
local base=Run.raw
press('DRIGHT');press('A')
near(Run.raw,base+1)
press('DLEFT');press('Y')
near(Run.raw,base+3)
press('DDOWN');press('Y')
near(Run.raw,base+13)
""")
test('zero buildings still benefit from gold',"""
fresh()
tick(56000)
step('',Run.gx,Run.gy);step()
press('X')
assert(COOKIE.count==5 and Run.taps==1 and Run.gold==1)
tick(30000)
press('R')
assert(COOKIE.count==6)
""")
test('upgrade bits unaffected by migration',"""
COOKIE.count=1e15; press('A'); press('DRIGHT'); press('A')
assert(CURSOR_UPGRADES[1].bought)
back();start()
assert(CURSOR_UPGRADES[1].bought and CURSOR_CLICK_MULT==2)
""")
test('repeated transactions and menu saves',"""
for i=1,15 do
  press('X');press('B');press('B')
  local b=COOKIE.count
  back();start()
  near(COOKIE.count,b)
end
""")
test('migrate 1.2 with existing statistics and cursor perks',"""
fresh()
function seal(body)
  local n=1
  for i=1,#body do n=(n*31+body:byte(i))%65521 end
  return body..'#'..n
end
local legacy=seal('CC12#4000#3#12345#30#0#0#0#-1#-1#1#0#-1#0#-1#0#-1#0#-1#2#1#1#1#1#1#1#1#1#0#0#0#0#0#0#0#110000000000000#2#0#105#3#300#900')
files[main]=legacy;reload()
assert(files[bak]==legacy and files[main]:sub(1,5)=='CC15#')
assert(Run.taps==105 and Run.gold==3 and Run.played==300 and Run.away==900)
assert(Run.awardCount==4 and CURSOR_UPGRADE_INDEX==2 and CURSOR_CLICK_MULT==4)
near(CpS,27*1.08)
reload();near(CpS,27*1.08)
""")
test('milk is permanent after selling and additive',"""
fresh();COOKIE.count=1e10;press('START');press('A')
near(CpS,1.02);press('SELECT');press('A')
assert(CURSOR.count==9 and Run.awardCount==1)
back();start();near(CpS,0.9*1.02)
Run.taps=99;press('L');near(CpS,0.9*1.04)
assert(getCursorTapAmount()==1)
tick(56000);step('',Run.gx,Run.gy);step()
near(CpS,0.9*1.04*3);assert(getCursorTapAmount()==5)
tick(30000);near(CpS,0.9*1.04)
""")
test('stats pages wrap and shop stays locked',"""
fresh();COOKIE.count=1e10;press('B')
for i=1,4 do press('DRIGHT');assert(Run.page==i);press('Y');press('A') end
press('DDOWN');assert(Run.page==0);press('DLEFT');assert(Run.page==4)
assert(COOKIE.count==1e10 and Run.owned==0)
press('B');assert(not Run.stats and STORE.stat==0)
""")
test('circle pad pages and facility previews',"""
fresh();stick=100;step();step();assert(STORE.stat==5)
stick=0;step();press('DRIGHT');assert(Run.preview)
for i=1,25 do press('DDOWN') end
assert(STORE.stat==19);press('DLEFT');assert(not Run.preview)
stick=-100;step();stick=0;step();assert(STORE.stat==14)
""")
test('tier gates and no accidental Y repeat',"""
fresh();COOKIE.count=1e12;press('DDOWN');press('Y');assert(GRANDMA.upgrade==1)
press('A');step('Y');step('Y');step();press('Y');assert(GRANDMA.upgrade==2)
for i=1,4 do press('A') end
COOKIE.count=4999;press('Y');assert(GRANDMA.upgrade==2)
COOKIE.count=5000;press('Y');assert(GRANDMA.upgrade==4 and COOKIE.count==0)
""")
test('all 100 shop upgrades and all twenty buildings persist',"""
fresh();COOKIE.count=1e45;press('START');press('START')
for i=1,20 do
  if i>1 then press('DDOWN') end
  press('A')
  local c=Run.buildings[i]
  assert(c.count==100 and c.rate>0)
  local initial=c.rate
  for j=1,5 do press('Y');near(c.rate,initial*2^j) end
  local bank=COOKIE.count;press('Y');assert(bank==COOKIE.count and c.level==5)
end
assert(Run.tiers==100 and Run.types==20 and Run.owned==2000)
assert(Run.awardCount==9 and getNonCursorOwned()==1900)
local before=CpS;back();start();near(CpS,before)
for i,c in ipairs(Run.buildings) do assert(c.count==100 and c.upgrade==32) end
press('DRIGHT');CURSOR_UPGRADE_INDEX=4;CURSOR_SUBITEM_INDEX=4;press('A')
near(getCursorTapAmount(),32+190)
near(CpS,before+190*100*1.18)
""")
test('complete all goals and retain milk after reload',"""
COOKIE.total=1e25;Run.taps=10000;Run.gold=50;Run.away=1e6
CURSOR.count=550
for i=1,15 do CURSOR_UPGRADE_INDEX=i;buyCurrentCursorUpgrade() end
step();assert(Run.awardCount==24);near(Run.milk,1.48)
near(CpS,Run.raw*1.48)
back();start();assert(Run.awardCount==24);near(CpS,Run.raw*1.48)
""")
test('reject invalid CC15 progress even with a valid checksum',"""
local body=files[main]:match('^(.*)#%d+$')
local valid=files[main]
for _,pair in ipairs({{65,'3'},{66,'x'},{66,'011'},{67,'-1'},{68,'1'},{69,'100000'},
    {69,'0'},{70,'-1'},{71,'4'},{72,'x'},{72,'000'},{73,'-2'},{76,'0'},{80,'6'}}) do
  local fields={}
  for value in body:sub(6):gmatch('[^#]+') do table.insert(fields,value) end
  fields[pair[1]]=pair[2]
  files={[main]=seal('CC15#'..table.concat(fields,'#')),[bak]=valid}
  reload();assert(Run.awardCount==24 and files[main]==valid and not Run.readOnly)
end
""")
test('reset clears milk, goals and late buildings',"""
back();step('',122,125);step();step('',120,92);step();step('',140,135);step();start()
assert(Run.awardCount==0 and Run.milk==1 and Run.owned==0 and Run.tiers==0 and CpS==0)
""")

test('classic textures and late facility artwork',"""
fresh()
assert(drawn.storehead and drawn.ButtonsSheet and drawn.backgroundtop)
COOKIE.count=1e40
for i=2,20 do
  press('DDOWN');press('A')
  assert(#Run.facilities==i-1 and Run.facilities[i-1]==i)
  assert(drawn.storehead and drawn.frameupgrade)
  if i<=8 then
    assert(drawn.BackgroundSprites[(i-2)*71] and drawn.ObjectsSheet[0])
  else
    assert(drawn.ExtraScenes[(i-9)*71] and drawn.ExtraBuildings[(i-9)*50])
  end
end
assert(justcurrency==7)
""")
test('scroll limits independent of shop selection and stats',"""
assert(Run.scroll==19*71-131)
vertical=150
for n=1,175 do step() end
assert(STORE.stat==19 and Run.scroll==0 and drawn.BackgroundSprites[0])
press('B');vertical=-150;step();assert(Run.scroll==0 and not drawn.storehead)
press('B')
for n=1,175 do step() end
vertical=0
assert(STORE.stat==19 and Run.scroll==19*71-131 and drawn.ExtraScenes[781])
""")
test('loaded facility order and sale banner',"""
fresh();COOKIE.count=1e35
for _,i in ipairs({4,2,15,12}) do STORE.stat=i-1;press('A') end
assert(table.concat(Run.facilities,',')=='4,2,15,12')
back();start()
assert(table.concat(Run.facilities,',')=='4,2,12,15')
STORE.stat=1;press('SELECT');press('A')
assert(drawn.allsoldbanner and GRANDMA.count==0)
press('SELECT');press('A')
assert(#Run.facilities==4 and GRANDMA.count==1 and not drawn.allsoldbanner)
""")
test('preview an unowned late building without buying',"""
fresh();STORE.stat=19;press('DRIGHT')
assert(Run.preview and drawn.ExtraScenes[781] and drawn.ExtraBuildings[550])
assert(Run.owned==0 and #Run.facilities==0)
press('DLEFT');assert(not Run.preview and not drawn.ExtraScenes)
""")
test('reset and repeat menu visits release the classic assets once',"""
local n=images()
for i=1,5 do back();start();assert(images()==n and drawn.storehead) end
""")

test('golden sprite and glints stay aligned at every spawn limit',"""
fresh();assert(not drawn.goldenCookie)
for _,x in ipairs({39,281}) do
  for _,y in ipairs({65,165}) do
    Run.gx,Run.gy,Run.goldLife=x,y,14
    step()
    assert(drawn.goldenCookie[0] and drawn.goldenCookie[64])
    tick(13999);assert(drawn.goldenCookie[0] and drawn.goldenCookie[64])
    tick(2);assert(not drawn.goldenCookie)
  end
end
""")
test('golden sprite disappears only on a valid tap',"""
fresh();Run.gx,Run.gy,Run.goldLife=39,120,14
step('',69,120);step();assert(drawn.goldenCookie and Run.gold==0)
step('',68,120);assert(not drawn.goldenCookie and Run.gold==1 and Run.boost==30)
step();assert(Run.taps==0)
""")
test('legacy input is separate from the shop and ascension can be cancelled',"""
function legacyPage(n)
  Run.stats=false;Run.legacy=0
  press('B');press('START')
  for i=2,n do press('DRIGHT') end
  assert(Run.stats and Run.legacy==n)
end
fresh();COOKIE.count=1e9;COOKIE.total=1e12-1;press('DDOWN');press('A')
legacyPage(1);press('A');assert(not Run.confirm and GRANDMA.count==1)
COOKIE.total=1e12;press('A');assert(Run.confirm)
local b=COOKIE.count;press('A');press('X');step('',160,120);step()
assert(Run.confirm and COOKIE.count==b)
press('B');assert(not Run.confirm and Run.prestige==0 and Run.owned==1)
press('B');press('B');assert(not Run.stats and STORE.stat==1)
""")
test('first ascension saves a checkpoint and clears only the current run',"""
COOKIE.total=8e12;Run.gold=14;Run.taps=500;Run.away=37
Run.lumps=7;Run.growth=1.75;Run.buildings[2].sugar=2;Run.finds[4]=5
press('Y');press('DUP');press('A');press('DRIGHT');press('A')
assert(CURSOR_UPGRADES[1].bought and GRANDMA.upgrade==2)
Run.boost=20;local awards=Run.awardCount;assert(save());local before=files[main]
legacyPage(1);press('A');press('START')
assert(Run.prestige==2 and Run.ascensions==1 and Run.legacy==2)
assert(files[bak]==before and not Run.saveFailed)
assert(Run.owned==0 and Run.tiers==0 and Run.perks==0 and COOKIE.count==0)
assert(COOKIE.total==8e12 and Run.awardCount==awards and Run.gold==14 and Run.taps==500)
assert(Run.away==37 and Run.boost==0 and Run.lumps==7 and Run.growth==1.75)
assert(Run.finds[4]==5 and GRANDMA.sugar==2 and getCursorTapAmount()==1)
press('DLEFT');press('A');assert(not Run.confirm)
""")
test('spending is permanent and chips cannot be spent twice',"""
press('DRIGHT');press('A');press('A');assert(getCursorTapAmount()==2)
press('DDOWN');press('A');assert(not Run.permanent[2])
reload();assert(Run.permanent[1] and getCursorTapAmount()==2 and Run.prestige==2)
COOKIE.count=200;press('DDOWN');press('A')
near(CpS,1.2*Run.milk*1.02*1.05)
COOKIE.total=27e12;legacyPage(1);press('A');press('START')
assert(Run.prestige==3 and Run.ascensions==2 and Run.permanent[1])
press('DDOWN');press('A');assert(Run.permanent[2])
press('B');press('B');COOKIE.count=200;press('DDOWN');press('A')
near(CpS,1.2*Run.milk*1.03*1.05*1.25)
""")
test('unwriteable SD blocks ascension and perk spending',"""
fresh();COOKIE.total=1e12;COOKIE.count=900;press('DDOWN');press('A')
legacyPage(1);press('A');badWrite=true;press('START');badWrite=false
assert(Run.saveFailed and Run.prestige==0 and Run.owned==1)
press('A');press('START');assert(Run.prestige==1)
badWrite=true;press('A');badWrite=false
assert(not Run.permanent[1] and getCursorTapAmount()==1)
""")
test('failed second rotation restores pre-ascension save',"""
fresh();COOKIE.total=1e12;COOKIE.count=300;press('DDOWN');press('A')
legacyPage(1);press('A')
local rename=System.renameFile;local moves=0
System.renameFile=function(a,b)
  if a==tmp then moves=moves+1;if moves==2 then return end end
  rename(a,b)
end
press('START');System.renameFile=rename
assert(moves==2 and Run.saveFailed and Run.owned==1 and not files[tmp])
reload();assert(Run.prestige==0 and Run.owned==1 and COOKIE.count==200)
""")
test('sugar unlock, harvest, permanent building boost and increasing cost',"""
fresh();COOKIE.total=999999;step();assert(Run.growth<0)
press('X');assert(Run.growth==1)
COOKIE.count=200;press('DDOWN');press('A');local before=CpS
legacyPage(3);press('Y');press('Y');assert(Run.lumps==1 and Run.growth==0)
press('A');press('A');assert(GRANDMA.sugar==1 and Run.lumps==0)
near(CpS,before*1.1)
reload();assert(GRANDMA.sugar==1);near(CpS,before*1.1)
""")
test('sugar grows online and offline with a three lump cap',"""
fresh();year=2028;month=5;day=1;hour=0;minute=0;second=0
COOKIE.total=1e6;step();legacyPage(3);press('Y')
tick(3600000);near(Run.growth,0.125)
back();hour=7;start();near(Run.growth,1)
reload();near(Run.growth,1);back();day=4;start();near(Run.growth,3)
legacyPage(3);press('Y');assert(Run.lumps==4)
day=3;reload();assert(Run.growth==0);day=4;reload();assert(Run.growth==0)
""")
test('level cap, all buildings and rollback on failed sugar spend',"""
fresh();COOKIE.total=1e6;step();Run.lumps=1000;legacyPage(3)
badWrite=true;press('A');badWrite=false;assert(CURSOR.sugar==0 and Run.lumps==1000)
for i=1,20 do
  press('A');assert(Run.buildings[i].sugar==1);press('DDOWN')
end
for i=1,10 do press('A') end
assert(CURSOR.sugar==9 and Run.lumps==936)
reload();assert(CURSOR.sugar==9 and Run.buildings[20].sugar==1)
""")
test('wrinkler timing, partial frames and touch payout',"""
fresh();COOKIE.count=200;COOKIE.total=1e9;press('DDOWN');press('A')
local b,base=COOKIE.count,Run.base
tick(119000);assert(Run.attached==0)
tick(11000);assert(Run.attached==1)
near(COOKIE.count-b,base*(120+9.5));near(CpS,base*.95)
near(Run.banks[1],base*.5)
local stored=Run.banks[1];b=COOKIE.count
step('',93,183);step('',160,120);step()
near(COOKIE.count-b,stored*1.5)
assert(Run.taps==0 and Run.attached==0 and Run.banks[1]==-1)
""")
test('boost split, three wrinklers, no offline drain, pop all and ascension',"""
COOKIE.total=1e12;step();tick(360000);assert(Run.attached==3)
local base=Run.base;local first=Run.banks[1];local b=COOKIE.count
Run.boost=10;tick(20000);near(Run.banks[1]-first,base*2);near(COOKIE.count-b,base*40*.85)
near(CpS,base*.85);first=Run.banks[1];back();minute=1;start()
near(Run.banks[1],first);near(Run.credited,base*15)
legacyPage(1);press('A');assert(not Run.confirm)
press('Y');assert(Run.attached==0);press('A');assert(Run.confirm)
press('START');assert(Run.prestige==1 and Run.attached==0)
""")
test('annual date windows and no event outside each window',"""
fresh();year=2028
for i,t in ipairs({{2,1,14},{4,1,14},{10,18,31},{12,15,31}}) do
  month,day=t[1],t[2];tick(30000);assert(Run.season==i)
  day=t[3];tick(30000);assert(Run.season==i)
  if t[3]==31 then month=t[1]%12+1;day=1 else day=t[3]+1 end
  tick(30000);assert(Run.season==0 and Run.eventLife==0)
end
""")
test('timed event rewards, persistent sets and no duplicate bonuses',"""
fresh();month=12;day=20;reload();assert(Run.season==4)
tick(60000);assert(Run.eventLife>0 and drawn.Endgame)
tick(15001);step('',93,53);step();assert(Run.finds[4]==0)
COOKIE.count=500;press('DDOWN');press('A');local base=Run.base
for i=1,6 do
  Run.nextEvent=1;tick(1000);local b=COOKIE.count;local gross=Run.base
  step('',93,53);step('',93,53);step()
  near(COOKIE.count-b,gross*60);assert(Run.finds[4]==math.min(i,5))
end
assert(Run.taps==0);near(Run.base,base*1.05)
back();start();assert(Run.finds[4]==5);near(Run.base,base*1.05)
""")
test('six permanent upgrades work together across saves',"""
fresh();COOKIE.total=40^3*1e12;legacyPage(1);press('A');press('START')
assert(Run.prestige==40)
for i=1,6 do press('A');assert(Run.permanent[i]);press('DDOWN') end
reload();assert(Run.permanent[6])
COOKIE.count=300;press('DDOWN');press('A')
near(Run.base,Run.milk*1.4*1.25)
Run.goldLife=10;Run.gx=39;Run.gy=65;step('',39,65);step()
assert(Run.boost==45 and getCursorTapAmount()==10)
Run.banks[1]=100;local b=COOKIE.count
step('',93,183);step();near(COOKIE.count-b,200)
Run.growth=0;back();hour=hour+4;start()
near(Run.credited,Run.base*7200);near(Run.growth,1)
""")
test('prestige saturates safely and a full reset clears legacy data',"""
fresh();COOKIE.total=1e90;legacyPage(1);press('A');press('START')
assert(Run.prestige==1000000);press('A');press('DLEFT');press('A');assert(not Run.confirm)
back();step('',122,125);step();step('',120,92);step();step('',140,135);step();start()
assert(Run.prestige==0 and not Run.permanent[1] and Run.growth==-1 and Run.lumps==0)
assert(Run.ascensions==0 and Run.attached==0 and Run.finds[4]==0)
""")


test('locked rooms, button navigation, touch tabs and back hitboxes',"""
function touch(x,y) step('',x,y);step() end
function openRoom(page)
  local rows={2,7,6,5}
  STORE.stat=rows[page]
  touch(160,13)
  assert(Run.games.page==page and drawn.MiniScenes[68*(page-1)])
end
function unlock(rooms)
  if Run.games.page>0 then press('B') end
  fresh();COOKIE.count=1e11
  local rows={2,7,6,5}
  for _,page in ipairs(rooms) do STORE.stat=rows[page];press('A') end
end
fresh()
press('B');press('SELECT');assert(Run.games.page==1 and Run.stats)
for i=1,4 do
  assert(Run.games.page==i and drawn.MiniScenes[68*(i-1)])
  press('A');press('Y');press('START');press('R')
end
assert(Run.taps==0 and Run.owned==0 and COOKIE.count==0)
press('B');assert(Run.stats);press('B')
openRoom(2);touch(270,16);assert(Run.games.page==4)
step('',260,217);step('',260,217);step()
assert(Run.games.page==0 and state=='GAME' and not Run.stats)
assert(status=='BUY menu' and Run.bulk==1 and Run.taps==0)
""")
test('unlock stays available after selling, including after a reload',"""
unlock({1,2,3,4})
press('SELECT')
for _,row in ipairs({2,7,6,5}) do STORE.stat=row;press('A') end
assert(Run.owned==0)
back();start()
for i=1,4 do openRoom(i);assert(drawn.MiniIcons);press('B') end
""")
test('garden cost, seed selection, adjacent yield and no double action',"""
unlock({1});openRoom(1)
local g=Run.games
local base=Run.base
COOKIE.count=base*3-1;press('A');assert(not g.plots[1])
COOKIE.count=10000
step('',34,70);step('',34,70);step('',90,70);step()
near(COOKIE.count,10000-3*base)
assert(g.plots[1] and not g.plots[2] and Run.taps==0)
touch(232,113);touch(90,70)
assert(g.plots[2].kind==2)
press('DLEFT');press('A');assert(g.harvests==0)
tick(60000);local b=COOKIE.count;local lifetime=COOKIE.total
press('A');near(COOKIE.count-b,12*base*1.1);near(COOKIE.total-lifetime,12*base*1.1)
assert(g.harvests==1 and not g.plots[1])
press('DLEFT');assert(g.plot==3);press('DUP');assert(g.plot==9)
""")
test('nine plots, all three crops and no wraparound neighbor',"""
unlock({1});openRoom(1)
local g=Run.games;local rate=Run.base
for i=1,9 do
  g.plot=i;g.seed=(i==3 and 3 or 1);press('A')
end
tick(480000)
for i=1,9 do assert(g.plots[i].left==0) end
g.plot=4;local b=COOKIE.count
press('A');near(COOKIE.count-b,12*rate)
g.plot=3;b=COOKIE.count;press('A');near(COOKIE.count-b,100*rate*1.2)
""")
test('grimoire validates targets and spends mana exactly once',"""
unlock({1,2});openRoom(2)
local g=Run.games
touch(80,87);touch(145,190);assert(g.mana==100 and g.casts==0)
touch(25,15);touch(30,65);touch(123,19)
press('DDOWN');press('A');assert(g.plots[1].left==0 and g.mana==75)
press('A');assert(g.mana==75)
press('DUP');local b,rate=COOKIE.count,Run.base;press('A');near(COOKIE.count-b,45*rate)
assert(g.mana==45 and g.casts==2)
tick(40000);near(g.mana,55)
press('DDOWN');press('DDOWN');press('A')
assert(g.page==0 and Run.goldLife==14 and g.mana==0)
touch(Run.gx,Run.gy);assert(Run.boost==30 and Run.gold==1)
g.mana=100;openRoom(2);press('DDOWN');press('DDOWN');press('A')
assert(g.mana==100 and g.page==2)
""")
test('sugar spell respects unlock, cap, and mana',"""
unlock({2});openRoom(2);local g=Run.games
press('DUP');press('A');assert(g.mana==100 and Run.growth<0)
COOKIE.total=1e6;step();press('A');near(Run.growth,1.25);near(g.mana,20)
press('A');near(Run.growth,1.25)
Run.growth=3;g.mana=100;press('A');assert(g.mana==100)
""")
test('pantheon moves, swaps and removes spirits without stacking',"""
unlock({3});openRoom(3)
local g=Run.games;local base=Run.base
press('A');near(Run.base,base*1.1)
touch(140,68);touch(92,132);touch(140,190)
near(getCursorTapAmount(),1.3)
press('DUP');press('A')
assert(g.seats[1]==2 and g.seats[2]==1)
near(getCursorTapAmount(),1.5);near(Run.base,base*1.06)
press('A');near(Run.base,base)
press('DRIGHT');press('DDOWN');press('A')
assert(g.seats[1]==0 and g.seats[3]==2)
near(getCursorTapAmount(),1.15)
""")
test('offline growth, mana and away spirit apply once with clock rollback',"""
unlock({1,2,3});year=2027;month=5;day=11;hour=2;minute=0;second=0
openRoom(1);press('Y');press('Y');press('A')
press('R');press('A');press('R')
local g=Run.games
g.item=3;press('A');press('DRIGHT');press('DDOWN');press('A')
press('DRIGHT');press('DDOWN');press('A')
assert(g.seats[3]==5 and g.mana==70)
press('B');local rate=Run.base;back();minute=1;start()
near(Run.credited,60*rate*0.31);near(Run.games.mana,89.5)
near(Run.games.plots[1].left,390)
reload();near(Run.games.plots[1].left,390);near(Run.games.mana,89.5)
minute=0;reload();near(Run.games.plots[1].left,390)
minute=1;reload();near(Run.games.plots[1].left,390)
""")
test('market prices lock while invested, fees, profit and lots',"""
unlock({4});openRoom(4);local g=Run.games
local unit=Run.base;local stock=g.market[1];local b=COOKIE.count
press('Y');near(COOKIE.count,b)
touch(80,161);assert(g.lot==10);touch(44,190)
assert(stock.held==10 and g.unit==unit);near(b-COOKIE.count,105*unit)
press('B');press('A');assert(Run.base>unit)
openRoom(4);local lifetime=COOKIE.total;b=COOKIE.count
touch(235,192);near(COOKIE.count-b,100*unit);near(COOKIE.total,lifetime)
assert(g.unit==0 and stock.held==0)
press('START');press('A');press('A');assert(stock.held==100)
local basis=g.unit;stock.prices={10,14}
press('START');press('Y')
near(COOKIE.total-lifetime,3.5*basis);near(stock.paid,99*10.5*basis)
assert(stock.held==99)
COOKIE.count=0;press('A');assert(stock.held==99 and COOKIE.count==0)
""")
test('market clock and graph survive reload without replaying trades',"""
unlock({4});openRoom(4);local g=Run.games
touch(52,103);press('A');assert(g.market[2].held==1)
tick(29999);assert(#g.market[2].prices==1)
tick(2);assert(#g.market[2].prices==2)
tick(480000);assert(#g.market[3].prices==12)
local prices=table.concat(g.market[2].prices,',');local seed=g.random
local due=g.untilTick;press('B');back();hour=hour+1;start()
assert(Run.games.market[2].held==1 and Run.games.random==seed)
assert(table.concat(Run.games.market[2].prices,',')==prices)
near(Run.games.untilTick,due)
""")
test('hidden pickups pause, active production continues, no stray taps',"""
unlock({1});Run.goldLife=7;Run.gx=39;Run.gy=120;Run.season=1;Run.eventLife=7
openRoom(1);local b=COOKIE.count
tick(5000);assert(Run.goldLife==7 and Run.eventLife==7 and COOKIE.count>b)
touch(39,120);press('X');assert(Run.gold==0 and Run.taps==0)
press('B');touch(39,120);assert(Run.gold==1)
""")
test('migration from CC14 checksums and saved facilities',"""
unlock({1,2,3,4});assert(save())
local fields={}
for token in files[main]:sub(6):gmatch('[^#]+') do table.insert(fields,token) end
local old=seal('CC14#'..table.concat(fields,'#',1,80))
local rate=Run.base
files={[main]=old};reload()
assert(files[bak]==old and files[main]:sub(1,5)=='CC15#')
near(Run.base,rate);assert(Run.games.mana==100 and Run.games.unit==0)
openRoom(4);assert(drawn.MiniIcons)
""")
test('malformed game data rejected before loading a valid backup',"""
unlock({1,2,3,4});openRoom(1);press('A');press('R');press('A');press('R');press('A')
press('R');press('A');assert(save())
local valid=files[main]
for _,pair in ipairs({{81,'101'},{83,'1'},{84,'6'},{85,'0'},{86,'65521'},{87,'0'},
  {90,'4'},{91,'61'},{92,'0'},{117,'101'},{118,'0'},{119,'99'},{121,'12'}}) do
  local fields={}
  for v in valid:sub(6):match('^(.*)#%d+$'):gmatch('[^#]+') do table.insert(fields,v) end
  fields[pair[1]]=pair[2]
  files={[main]=seal('CC15#'..table.concat(fields,'#')),[bak]=valid}
  reload();assert(files[main]==valid and not Run.readOnly,pair[1])
end
""")
test('ascension resets games but retains legacy and achievements',"""
unlock({1,2,3,4});COOKIE.total=1e12;Run.lumps=4
openRoom(1);press('A');press('R');press('A');press('R');press('A');press('R');press('A')
local earned=Run.awardCount
press('B');legacyPage(1);press('A');press('START')
local g=Run.games
assert(Run.prestige==1 and Run.lumps==4 and Run.awardCount==earned)
assert(not next(g.plots) and g.mana==100 and g.casts==0)
assert(g.seats[1]==0 and g.market[1].held==0 and g.unit==0)
assert(Run.owned==0 and Run.tiers==0)
""")

test('shared fallback cleanup',"""local n=images();freefunction();assert(images()<n);local m=images();freefunction();assert(images()==m)""")
if fail:sys.exit(1)
