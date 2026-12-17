Graphics.init()
oldpad = Controls.read()
red=Color.new(255,80,80)
yellow=Color.new(255,255,80)
redformenu=Color.new(255,0,0)
green=Color.new(80,255,80)
gray=Color.new(80,80,80)
white=Color.new(255,255,255)
black=Color.new(0,0,0)
WhiteShade=Color.new(255,255,255,100)
blue=Color.new(80,80,255)
Th,Tm,Ts = System.getTime()
math.randomseed(Th*3600+Tm*60+Ts)
MAX_COOKIES = 1e300
NUM_SUFFIX = {"","K","M","B","T","QA","QI","SX","SP","OC","NO","DC"}

function sanitizeNumber(value)
	local number = tonumber(value) or 0
	if number ~= number then return 0 end
	if number == math.huge then return MAX_COOKIES end
	if number == -math.huge then return 0 end
	if number < 0 then return 0 end
	if number > MAX_COOKIES then return MAX_COOKIES end
	return number
end

local function compact(value, rate)
	local number = sanitizeNumber(value)
	local original = number
	if number < 1000 and not rate then return tostring(math.floor(number)) end
	local index = 1
	while number >= 1000 and index < #NUM_SUFFIX do
		number = number / 1000
		index = index + 1
	end
	if number >= (rate and 999.95 or 999.5) then
		if index == #NUM_SUFFIX then
			return (string.format("%.2e", original):gsub("e%+", "E"))
		end
		number = number / 1000
		index = index + 1
	end
	local fmt = rate and "%.1f" or (number >= 100 and "%.0f" or (number >= 10 and "%.1f" or "%.2f"))
	return string.format(fmt, number)..(rate and "" or " ")..NUM_SUFFIX[index]
end

function formatNumberCompact(value) return compact(value, false) end
function formatRateCompact(value) return compact(value, true) end

function normalizeCookieValues()
	COOKIE.count = sanitizeNumber(COOKIE.count)
	COOKIE.total = sanitizeNumber(COOKIE.total)
end

CURSOR_CLICK_MULT = 1
CURSOR_FINGER_MULT = 0
CURSOR_SUBITEM_INDEX = 0
CURSOR_UPGRADE_INDEX = 1
CURSOR_UPGRADE_ICONS = {}
CURSOR_UPGRADES = {
	{name="REINFORCED INDEX FINGER", unlock=1, price=100, kind="DOUBLE", mult=2, iconFile="Reinforced_Index_Finger.png"},
	{name="CARPAL TUNNEL PREVENTION CREAM", unlock=1, price=500, kind="DOUBLE", mult=2, iconFile="Carpal_tunnel_prevention_cream.png"},
	{name="AMBIDEXTROUS", unlock=10, price=10000, kind="DOUBLE", mult=2, iconFile="Ambidextrous.png"},
	{name="THOUSAND FINGERS", unlock=25, price=100000, kind="FINGER_BASE", mult=1, iconFile="Thousand Fingers.png"},
	{name="MILLION FINGERS", unlock=50, price=10000000, kind="FINGER_MULT", mult=5, iconFile="Million_Fingers.png"},
	{name="BILLION FINGERS", unlock=100, price=100000000, kind="FINGER_MULT", mult=10},
	{name="TRILLION FINGERS", unlock=150, price=1000000000, kind="FINGER_MULT", mult=20, iconFile="Trillion_Fingers.png"},
	{name="QUADRILLION FINGERS", unlock=200, price=10000000000, kind="FINGER_MULT", mult=20},
	{name="QUINTILLION FINGERS", unlock=250, price=10000000000000, kind="FINGER_MULT", mult=20},
	{name="SEXTILLION FINGERS", unlock=300, price=10000000000000000, kind="FINGER_MULT", mult=20},
	{name="SEPTILLION FINGERS", unlock=350, price=10000000000000000000, kind="FINGER_MULT", mult=20},
	{name="OCTILLION FINGERS", unlock=400, price=10000000000000000000000, kind="FINGER_MULT", mult=20},
	{name="NONILLION FINGERS", unlock=450, price=10000000000000000000000000, kind="FINGER_MULT", mult=20},
	{name="DECILLION FINGERS", unlock=500, price=10000000000000000000000000000, kind="FINGER_MULT", mult=20},
	{name="UNDECILLION FINGERS", unlock=550, price=10000000000000000000000000000000, kind="FINGER_MULT", mult=20}
}
for i=1,#CURSOR_UPGRADES do
	CURSOR_UPGRADES[i].bought = false
	CURSOR_UPGRADE_ICONS[i] = nil
end
glyph_l = {}
glyph_r = {}
glyph_w = {}
function g_init(char, l, r) --this saves to an array the left and right pixels, as well as the width of each character, and the character's string is the index
    glyph_l[char] = l
    glyph_r[char] = r
    glyph_w[char] = r-l+1
end
--glyph_w = {} --precalculate this so it's faster on the text drawing system
g_init('0',414,430)
g_init('1',431,439)
g_init('2',440,454)
g_init('3',455,468)
g_init('4',469,483)
g_init('5',484,497)
g_init('6',498,512)
g_init('7',512,525)
g_init('8',526,540)
g_init('9',541,554)
g_init('A',1,19)
g_init('B',20,35)
g_init('C',36,52)
g_init('D',53,70)
g_init('E',71,84)
g_init('F',85,98)
g_init('G',99,116)
g_init('H',117,133)
g_init('I',134,139)
g_init('J',140,148)
g_init('K',149,164)
g_init('L',165,177)
g_init('M',178,196)
g_init('N',197,213)
g_init('O',214,232)
g_init('P',233,248)
g_init('Q',249,268)
g_init('R',269,284)
g_init('S',285,296)
g_init('T',297,310)
g_init('U',311,327)
g_init('V',328,344)
g_init('W',345,367)
g_init('X',368,383)
g_init('Y',384,399)
g_init('Z',400,413)
g_init('.',562,568)
g_init(' ',580,581)
g_init(':',555,561)
g_init('-',569,580)
g_init('#',582,599)
function gpu_drawtext(x, y, text, font_color)
    local text_u = string.upper(text) --my font system is caps-only.
    local i_str=0 --the current position in the string
    local i_chr='' --the current character in the string
    local str_width = 0 --width in pixels of the string
    local str_length = string.len(text)
    local cw --character width
    while i_str < str_length do
        i_str = i_str + 1
        i_chr = string.sub(text_u, i_str, i_str)
        cw = glyph_w[i_chr]
        if cw ~= nil then --as long as the character exists
            Graphics.drawPartialImage(x+str_width, y, glyph_l[i_chr], 0, cw, 22, img_font, font_color)
            str_width = str_width + cw - 1
		end
	end
end
if System.currentDirectory() == "/" then
	System.currentDirectory("romfs:/")
end
img_font = Graphics.loadImage(System.currentDirectory().."data/Font2.png")
titlecreckeryop= Graphics.loadImage(System.currentDirectory().."data/titlecreckeryop.png")
menutitle= Graphics.loadImage(System.currentDirectory().."data/menutitle.png")
menugradient= Graphics.loadImage(System.currentDirectory().."data/menugradient.png")
gradient2= Graphics.loadImage(System.currentDirectory().."data/gradient2.png")

BackgroundBottom = Graphics.loadImage(System.currentDirectory().."data/backgroundbottom.png")
BackgroundTop1 = Graphics.loadImage(System.currentDirectory().."data/backgroundtop1.png")

backON = Graphics.loadImage(System.currentDirectory().."data/backON.png")
backOFF= Graphics.loadImage(System.currentDirectory().."data/backOFF.png")
exitON = Graphics.loadImage(System.currentDirectory().."data/exitON.png")
exitOFF= Graphics.loadImage(System.currentDirectory().."data/exitOFF.png")
playON = Graphics.loadImage(System.currentDirectory().."data/playON.png")
playOFF= Graphics.loadImage(System.currentDirectory().."data/playOFF.png")
CMON = Graphics.loadImage(System.currentDirectory().."data/CMON.png")
CMOFF = Graphics.loadImage(System.currentDirectory().."data/CMOFF.png")
optionsON = Graphics.loadImage(System.currentDirectory().."data/optionsON.png")
optionsOFF = Graphics.loadImage(System.currentDirectory().."data/optionsOFF.png")
resetON = Graphics.loadImage(System.currentDirectory().."data/resetON.png")
resetOFF = Graphics.loadImage(System.currentDirectory().."data/resetOFF.png")
resetNET = Graphics.loadImage(System.currentDirectory().."data/resetNET.png")
AUTHORTEXT = Graphics.loadImage(System.currentDirectory().."data/AUTHOR.png")

cookieshower = Graphics.loadImage(System.currentDirectory().."data/cookieShower1.png")

SAVESYSTEM = 0
cookieshowery = 0
backx=0
backy=0
rota=255
rotanum = 0
version="1.3"
Sound.init()
function loadmusic()
	bgm = Sound.openOgg(System.currentDirectory().."data/bgm.ogg", false)
	Sound.play(bgm,LOOP)
end
R12=0
BatteryColor = green
batterylevel = System.getBatteryLife()

function loadall()
	Cookie = Graphics.loadImage(System.currentDirectory().."data/cookie.png")
	Shine = Graphics.loadImage(System.currentDirectory().."data/shine.png")
	Gradient = Graphics.loadImage(System.currentDirectory().."data/Gradient.png")
	cursor = Graphics.loadImage(System.currentDirectory().."data/cursor.png")
	ObjectsSheet = Graphics.loadImage(System.currentDirectory().."data/ObjectsSheet.png")
	BackgroundSprites= Graphics.loadImage(System.currentDirectory().."data/BackgroundSprites.png")
	loadCursorUpgradeIcons()
end
state="LOADING"
Buttons={texture = {backON,playON,CMON,exitON,optionsON,resetON},texture2 = {backOFF,playOFF,CMOFF,exitOFF,optionsOFF,resetOFF},sizex={},sizey={},dntch={}}
SHINE={}
SHINE.rot=0
SHINE.speed=0.008
MENU={stat=1,max=3,"New Game","Options","Exit"}
justcurrency = 0
COOKIE = {size=1,count=0,total=0}
TOUCHes = {}
STORE={stat=0}
Shade=Color.new(250,250,250,100)
CpS=0
holdtoexit = 0
startloading=0
TOUCHALTER=0
status="BUY menu"
TAP_POPUPS = {}
TAP_POPUP_DURATION = 500
function freefunction()
	if not Cookie then return end
	Graphics.freeImage(Cookie)
	Graphics.freeImage(Shine)
	Graphics.freeImage(Gradient)
	for i=1,#CURSOR_UPGRADE_ICONS do
		if CURSOR_UPGRADE_ICONS[i] ~= nil and CURSOR_UPGRADE_ICONS[i] ~= cursor then
			Graphics.freeImage(CURSOR_UPGRADE_ICONS[i])
		end
		CURSOR_UPGRADE_ICONS[i] = nil
	end
	Graphics.freeImage(cursor)
	Graphics.freeImage(ObjectsSheet)
	Graphics.freeImage(BackgroundSprites)
end
function getNonCursorOwned()
	local count=0
	for i=2,#Run.buildings do count=count+Run.buildings[i].count end
	return count
end
function getCursorTapAmount()
	local amount = 1 * CURSOR.upgrade * CURSOR_CLICK_MULT
	if CURSOR_FINGER_MULT > 0 then
		amount = amount + 0.1 * getNonCursorOwned() * CURSOR_FINGER_MULT
	end
	return amount * (Run.boost>0 and 5 or 1)
end
function getCursorPerCursorCps()
	local amount = 0.1 * CURSOR.upgrade * CURSOR_CLICK_MULT
	if CURSOR_FINGER_MULT > 0 then
		amount = amount + 0.1 * getNonCursorOwned() * CURSOR_FINGER_MULT
	end
	return amount
end
function getCurrentCursorUpgrade()
	return CURSOR_UPGRADES[CURSOR_UPGRADE_INDEX]
end
function isCursorUpgradeUnlocked(up)
	-- A finger multiplier needs the base bonus before it can take effect.
	return CURSOR.count >= up.unlock and (up.kind ~= "FINGER_MULT" or CURSOR_FINGER_MULT > 0)
end
function isCursorUpgradeBuyable(up)
	return status == "BUY menu" and not up.bought and isCursorUpgradeUnlocked(up) and COOKIE.count >= up.price
end
function applyCursorUpgradeEffect(up)
	if up.kind == "DOUBLE" then
		CURSOR_CLICK_MULT = CURSOR_CLICK_MULT * up.mult
	elseif up.kind == "FINGER_BASE" then
		if CURSOR_FINGER_MULT == 0 then
			CURSOR_FINGER_MULT = 1.0
		end
	elseif up.kind == "FINGER_MULT" then
		if CURSOR_FINGER_MULT > 0 then
			CURSOR_FINGER_MULT = CURSOR_FINGER_MULT * up.mult
		end
	end
end
function recomputeCursorUpgradeBonuses()
	CURSOR_CLICK_MULT = 1
	CURSOR_FINGER_MULT = 0
	for i=1,#CURSOR_UPGRADES do
		if CURSOR_UPGRADES[i].bought then
			applyCursorUpgradeEffect(CURSOR_UPGRADES[i])
		end
	end
end
function serializeCursorUpgrades()
	local bits = ""
	for i=1,#CURSOR_UPGRADES do
		if CURSOR_UPGRADES[i].bought then
			bits = bits.."1"
		else
			bits = bits.."0"
		end
	end
	return bits
end
function loadCursorUpgrades(bits)
	for i=1,#CURSOR_UPGRADES do
		CURSOR_UPGRADES[i].bought = false
	end
	if bits == nil then
		recomputeCursorUpgradeBonuses()
		return
	end
	for i=1,#CURSOR_UPGRADES do
		if string.sub(bits,i,i) == "1" then
			CURSOR_UPGRADES[i].bought = true
		end
	end
	recomputeCursorUpgradeBonuses()
end
function loadCursorUpgradeIcons()
	for i=1,#CURSOR_UPGRADES do
		local icon = cursor
		local iconFile = CURSOR_UPGRADES[i].iconFile
		if iconFile ~= nil then
			local iconPath = System.currentDirectory().."data/cursor_upgrades/"..iconFile
			icon = Graphics.loadImage(iconPath)
		end
		CURSOR_UPGRADE_ICONS[i] = icon
	end
end
function buyCurrentCursorUpgrade()
	local up = getCurrentCursorUpgrade()
	if not up or not isCursorUpgradeBuyable(up) then return end
	COOKIE.count = COOKIE.count - up.price
	up.bought = true
	applyCursorUpgradeEffect(up)
	refreshProduction()
end
function registerTapCookies(amount, x, y)
	Run.taps=Run.taps+1.0
	COOKIE.count = sanitizeNumber(COOKIE.count + amount)
	COOKIE.total = sanitizeNumber(COOKIE.total + amount)
	table.insert(TAP_POPUPS, {
		amount = amount,
		x = x,
		y = y,
		startTime = Timer.getTime(TapPopupTimer)
	})
end
function drawTapPopups()
	local now = Timer.getTime(TapPopupTimer)
	for i = #TAP_POPUPS, 1, -1 do
		local popup = TAP_POPUPS[i]
		local elapsed = now - popup.startTime
		if elapsed >= TAP_POPUP_DURATION then
			table.remove(TAP_POPUPS, i)
		else
			local progress = elapsed / TAP_POPUP_DURATION
			local offsetY = math.floor(28 * progress)
			local alpha = math.floor(255 * (1 - progress))
			local text = popup.amount % 1 == 0 and formatNumberCompact(popup.amount) or formatRateCompact(popup.amount)
			gpu_drawtext(popup.x, popup.y - offsetY, text, Color.new(255,255,255,alpha))
		end
	end
end
function TOUCHCHECK()
	if TOUCHx > (160-64*COOKIE.size) and TOUCHx < (160+64*COOKIE.size) and TOUCHy > (120-64*COOKIE.size) and TOUCHy < (120+64*COOKIE.size) and TOUCHALTER~=1 then
		if COOKIE.size < 1.2 then COOKIE.size = COOKIE.size + 0.1 end
		TOUCHYstatus = "PRESSED"
		TOUCHes.xlast = TOUCHx
		TOUCHes.ylast = TOUCHy
		else
		if TOUCHx == 0 and TOUCHy == 0 and TOUCHYstatus == "PRESSED" and TOUCHALTER~=1 then
			registerTapCookies(getCursorTapAmount(), TOUCHes.xlast or 160, TOUCHes.ylast or 120)
		end
		TOUCHYstatus = "NOT PRESSED"
		if COOKIE.size > 1 and TOUCHALTER~=1 then COOKIE.size = math.max(1, COOKIE.size-0.1) end
	end
end
local clickKeys = {KEY_X, KEY_L, KEY_R}
function alternativeclick()
	TOUCHALTER = 0
	for _,key in ipairs(clickKeys) do
		if Controls.check(pad,key) then
			TOUCHALTER = 1
			if not Controls.check(oldpad,key) then
				registerTapCookies(getCursorTapAmount(), 160, 120)
			end
		end
	end
	if TOUCHALTER == 1 then COOKIE.size = math.min(1.2, COOKIE.size + 0.1) end
end
function Cursor()
	for i=1, math.min(CURSOR.count,8) do
		Graphics.drawRotateImage(160, 120, cursor,-(CURSOR.rot+pi/4*i))
	end
end
-- The game timer is in milliseconds. Only SD saves need a calendar date.
local function clockSeconds()
	local _,d,m,y = System.getDate()
	local h,min,s = System.getTime()
	if not y or y<2000 or y>2099 or m<1 or m>12 then return 0 end
	local offsets = {0,31,59,90,120,151,181,212,243,273,304,334}
	local days = 365*(y-2000) + math.floor((y-1997)/4) + offsets[m] + d-1
	if y%4==0 and m>2 then days=days+1 end
	return days*86400.0+h*3600+min*60+s
end

local function pressedOnce(key)
	return Controls.check(pad,key) and not Controls.check(oldpad,key)
end

-- Stable save order. name, initial price, production per unit, pixel emblem.
local catalog={
	{"Cursor",15,0,{16,24,28,24,4}},
	{"Grandma",100,1,{14,31,21,14,27}},
	{"Farm",1000,8,{4,21,14,4,31}},
	{"Mine",12000,47,{14,17,21,21,21}},
	{"Factory",130000,260,{1,5,15,31,21}},
	{"Bank",1400000,1400,{4,14,31,21,31}},
	{"Temple",20000000,7800,{4,14,4,14,31}},
	{"Wizard Tower",330000000,44000,{4,14,31,10,14}},
	{"Star Freighter",4.8e9,2.6e5,{4,14,10,31,10}},
	{"Alchemy Lab",7.2e10,1.55e6,{14,4,10,17,31}},
	{"Dusk Gate",1.1e12,9.6e6,{14,17,21,17,27}},
	{"Time Loom",1.8e13,6.4e7,{31,10,4,10,31}},
	{"Antimatter",3.2e14,4.8e8,{17,10,31,10,17}},
	{"Prism Mill",6e15,4e9,{4,10,21,17,31}},
	{"Lucky Wheel",1.2e17,3.6e10,{14,21,27,21,14}},
	{"Fractal Kiln",2.6e18,3.6e11,{21,14,31,14,21}},
	{"Byte Works",6.2e19,4e12,{10,31,10,31,10}},
	{"Pocket Cosmos",1.6e21,5e13,{14,17,31,17,14}},
	{"Dream Oven",4.5e22,7e14,{6,12,25,15,6}},
	{"Mirror Bakery",1.4e24,1.1e16,{27,21,21,21,27}}
}
local needs={1,5,25,50,100}
local costs={10,50,500,50000,500000}
local cursorNeeds={1,1,10,20,40}
local cursorCosts={100,500,10000,100000,10000000}
local levels={[1]=0,[2]=1,[4]=2,[8]=3,[16]=4,[32]=5}

-- Achievement positions are saved as bits. Append new milestones at the end.
local goals={
	{"Baked","baked",1000},{"Baked","baked",1e6},{"Baked","baked",1e9},
	{"Baked","baked",1e12},{"Baked","baked",1e18},{"Baked","baked",1e24},
	{"Taps","taps",100},{"Taps","taps",1000},{"Taps","taps",10000},
	{"Gold caught","gold",3},{"Gold caught","gold",15},{"Gold caught","gold",50},
	{"Buildings","owned",10},{"Buildings","owned",100},{"Buildings","owned",500},
	{"Types owned","types",5},{"Types owned","types",12},{"Types owned","types",20},
	{"Shop upgrades","tiers",5},{"Shop upgrades","tiers",25},{"Shop upgrades","tiers",100},
	{"Cursor perks","perks",5},{"Cursor perks","perks",15},{"Earned away","away",1e6}
}
local function beginSession()
	Run = {buildings={},awards={},awardCount=0,page=0,taps=0,gold=0,played=0,
		away=0,credited=0,stamp=0,bulk=1,stats=false,autosave=0,boost=0,
		nextGold=math.random(35,55),goldLife=0,noticeTime=0}
	for i,def in ipairs(catalog) do
		Run.buildings[i]={name=def[1],count=0,currency=-1,upgrade=1,avupgrade=0}
	end
	CURSOR,GRANDMA,FARM,MINE,FACTORY,BANK,TEMPLE,WIZARDTWR=table.unpack(Run.buildings,1,8)
	CURSOR.rot,CURSOR.speed=0,0.008
	STORE.stat,STORE.max=0,#catalog-1
	status="BUY menu"
	TOUCHYstatus="NOT PRESSED"
end

local function refreshPrices()
	for i,c in ipairs(Run.buildings) do
		local base=catalog[i][2]
		local unit=base*1.15^c.count
		c.price=Run.bulk==1 and unit or unit*((1.15^Run.bulk-1)/0.15)
		c.sellprice=c.count>0 and math.ceil(base*1.15^(c.count-1)/2) or 0
	end
end

local function checkGoals()
	Run.baked=COOKIE.total
	local previous=Run.awardCount
	for i,g in ipairs(goals) do
		if not Run.awards[i] and Run[g[2]]>=g[3] then
			Run.awards[i]=true
			Run.awardCount=Run.awardCount+1
			Run.lastAward=g[1].."  "..formatNumberCompact(g[3])
			Run.flashUntil=Run.played+4
		end
	end
	if previous~=Run.awardCount or not Run.base then
		Run.milk=1+Run.awardCount*0.02
		Run.base=sanitizeNumber(Run.raw*Run.milk)
		CpS=Run.base*(Run.boost>0 and 3 or 1)
	end
end

function refreshProduction()
	Run.raw,Run.owned,Run.types,Run.tiers,Run.perks=0,0,0,0,0
	for i,c in ipairs(Run.buildings) do
		c.rate=i==1 and getCursorPerCursorCps() or catalog[i][3]*1.0*c.upgrade
		Run.raw=Run.raw+c.rate*c.count
		Run.owned=Run.owned+c.count
		if c.count>0 then Run.types=Run.types+1 end
		c.level=levels[c.upgrade]
		c.avupgrade=c.level -- field retained for legacy saves
		Run.tiers=Run.tiers+c.level
		local tier=c.level+1
		c.need=(i==1 and cursorNeeds or needs)[tier]
		if c.need then
			local base=i==3 and 1100 or catalog[i][2] -- legacy farm pricing
			c.cost=i==1 and cursorCosts[tier] or base*1.0*costs[tier]
			if c.count>=c.need then c.avupgrade=tier end
		end
	end
	for _,up in ipairs(CURSOR_UPGRADES) do
		if up.bought then Run.perks=Run.perks+1 end
	end
	Run.base=nil
	checkGoals()
end

local function trade()
	local c=Run.buildings[STORE.stat+1]
	if pressedOnce(KEY_A) then
		if status=="BUY menu" then
			if COOKIE.count<c.price then return end
			COOKIE.count=COOKIE.count-c.price
			c.count=c.count+Run.bulk
			if c.currency==-1 and STORE.stat>0 and STORE.stat<8 then
				c.currency=justcurrency
				justcurrency=justcurrency+1
			end
		else
			if c.count<1 then return end
			c.count=c.count-1
			COOKIE.count=sanitizeNumber(COOKIE.count+c.sellprice)
		end
		refreshPrices()
	elseif pressedOnce(KEY_Y) and status=="BUY menu" and c.need
		and c.avupgrade>c.level and COOKIE.count>=c.cost then
		COOKIE.count=COOKIE.count-c.cost
		c.upgrade=c.upgrade*2
	else
		return
	end
	refreshProduction()
end



local function earn(amount)
	COOKIE.count=sanitizeNumber(COOKIE.count+amount)
	COOKIE.total=sanitizeNumber(COOKIE.total+amount)
end

local function notifyPlayer(text,seconds)
	Run.notice=text
	Run.noticeTime=seconds
end

local function advance(dt)
	if dt<=0 then return end
	-- Split a long frame at the expiration boundary of the temporary bonus.
	local boosted=math.min(dt,Run.boost)
	earn(Run.base*(dt+2*boosted))
	Run.boost=Run.boost-boosted
	if boosted>0 and Run.boost==0 then CpS=Run.base end
	Run.played=Run.played+dt
	Run.autosave=Run.autosave+dt
	Run.noticeTime=math.max(0,Run.noticeTime-dt)
	if Run.goldLife>0 then
		Run.goldLife=math.max(0,Run.goldLife-dt)
	elseif Run.nextGold>0 then
		Run.nextGold=Run.nextGold-dt
		if Run.nextGold<=0 then
			Run.goldLife=14
			Run.nextGold=math.random(90,180)
			Run.gx=math.random(2)==1 and 39 or 281
			Run.gy=math.random(65,165)
		end
	end
end

local function collectGold()
	local touched=TOUCHx~=0 or TOUCHy~=0
	if Run.goldLife>0 and touched and not Run.wasTouched
		and (TOUCHx-Run.gx)^2+(TOUCHy-Run.gy)^2<=29^2 then
		Run.goldLife=0
		Run.gold=Run.gold+1
		Run.boost=30
		Run.noticeTime=0
		CpS=Run.base*3
		TOUCHYstatus="NOT PRESSED"
	end
	Run.wasTouched=touched
end


local SAVE,BAK,TMP="/ccsave.sav","/ccsave.bak","/ccsave.tmp"

local function hasSave()
	return System.doesFileExist(SAVE) or System.doesFileExist(BAK) or System.doesFileExist(TMP)
end

local function removeSlot(path)
	if System.doesFileExist(path) then System.deleteFile(path) end
	assert(not System.doesFileExist(path))
end

local function resetSave()
	removeSlot(TMP)
	removeSlot(BAK)
	removeSlot(SAVE)
end

local function checksum(text)
	local n=1
	for i=1,#text do n=(n*31+text:byte(i))%65521 end
	return tostring(n)
end

-- Positions 1..36 mirror the original saves. The header and checksum distinguish
-- a damaged new save from an older record with fewer fields.
-- 42..65 store count and multiplier pairs. 66 stores achievement flags.
local function encode(stamp)
	local fields={COOKIE.count,GRANDMA.count,COOKIE.total,CURSOR.count,FARM.count,MINE.count,
		GRANDMA.currency,FARM.currency,MINE.currency,justcurrency,
		FACTORY.count,FACTORY.currency,BANK.count,BANK.currency,
		TEMPLE.count,TEMPLE.currency,WIZARDTWR.count,WIZARDTWR.currency}
	for i=1,8 do
		local c=Run.buildings[i]
		fields[18+i]=c.upgrade
		fields[26+i]=c.avupgrade
	end
	fields[35]=serializeCursorUpgrades()
	fields[36]=CURSOR_UPGRADE_INDEX
	fields[37]=stamp
	fields[38]=Run.taps
	fields[39]=Run.gold
	fields[40]=Run.played
	fields[41]=Run.away
	for i=9,#catalog do
		local c=Run.buildings[i]
		fields[#fields+1]=c.count
		fields[#fields+1]=c.upgrade
	end
	local bits={}
	for i=1,#goals do bits[i]=Run.awards[i] and "1" or "0" end
	fields[66]=table.concat(bits)
	for i,v in ipairs(fields) do
		if type(v)=="number" then fields[i]=string.format("%.17g",v) end
	end
	local body="CC13#"..table.concat(fields,"#")
	return body.."#"..checksum(body)
end

local function decode(raw)
	if not raw then return nil end
	local prefix=raw:sub(1,5)
	local legacy=prefix~="CC12#" and prefix~="CC13#"
	if not legacy then
		local body,hash=raw:match("^(.*)#(%d+)$")
		if not body or hash~=checksum(body) then return nil end
		raw=body:sub(6)
	end
	local f={}
	for v in (raw:gsub("#$","").."#"):gmatch("([^#]*)#") do
		if #f==65 then
			if #v~=#goals or v:find("[^01]") then return nil end
			f[66]=v
		elseif #f==34 then
			if #v~=#CURSOR_UPGRADES or v:find("[^01]") then return nil end
			f[35]=v
		else
			local n=tonumber(v)
			if not n or n~=n or n>MAX_COOKIES or n<0 and n~=-1 then return nil end
			f[#f+1]=n
		end
	end
	if legacy then
		if #f~=34 and #f~=36 then return nil end
	elseif #f~=(prefix=="CC13#" and 66 or 41) then return nil end
	if f[1]<0 or f[3]<0 then return nil end
	for _,i in ipairs({2,4,5,6,11,13,15,17}) do
		if f[i]<0 or f[i]>5000 or f[i]%1~=0 then return nil end
	end
	for _,i in ipairs({7,8,9,12,14,16,18}) do
		if f[i]>6 or f[i]%1~=0 then return nil end
	end
	if f[10]<0 or f[10]>7 or f[10]%1~=0 then return nil end
	for i=19,34 do
		if f[i]<(i<=26 and 1 or 0) or f[i]>32 or f[i]%1~=0 then return nil end
	end
	if f[36] and (f[36]<1 or f[36]>#CURSOR_UPGRADES or f[36]%1~=0) then return nil end
	for i=19,26 do if not levels[f[i]] then return nil end end
	if not legacy then
		for i=37,41 do if f[i]<0 then return nil end end
	end
	if f[66] then
		for i=42,64,2 do
			if f[i]<0 or f[i]>5000 or f[i]%1~=0 or not levels[f[i+1]] then return nil end
		end
	end
	return f
end

local function readSlot(path)
	if not System.doesFileExist(path) then return nil end
	local file=io.open(path,FREAD)
	local ok,result=pcall(function()
		local n=io.size(file)
		if n>0 and n<4096 then return io.read(file,0,n) end
	end)
	io.close(file)
	if not ok then error(result) end
	return result
end

local function moveSlot(from,to)
	System.renameFile(from,to)
	assert(System.doesFileExist(to) and not System.doesFileExist(from))
end

local function writeSave()
	local stamp=math.max(clockSeconds(),Run.stamp)
	local raw=encode(stamp)
	assert(decode(raw))
	-- A crash between rotations can leave the only good file in the temp slot.
	local primary=decode(readSlot(SAVE))
	if not primary and decode(readSlot(TMP)) then
		removeSlot(SAVE)
		moveSlot(TMP,SAVE)
		primary=true
	end
	removeSlot(TMP)
	local file=io.open(TMP,FCREATE)
	local ok=pcall(io.write,file,0,raw,#raw)
	io.close(file)
	assert(ok and readSlot(TMP)==raw)
	if primary then
		removeSlot(BAK)
		moveSlot(SAVE,BAK)
	else
		removeSlot(SAVE)
	end
	moveSlot(TMP,SAVE)
	assert(readSlot(SAVE)==raw)
	Run.stamp=stamp
end

function save()
	Run.autosave=0
	if Run.readOnly then return false end
	checkGoals()
	local ok=pcall(writeSave)
	Run.saveFailed=not ok
	return ok
end

local function findSave()
	for _,path in ipairs({SAVE,TMP,BAK}) do
		local f=decode(readSlot(path))
		if f then return f,path end
	end
	if hasSave() then error("No readable save") end
end

function continue()
	local ok,f,path=pcall(findSave)
	if not ok then
		Run.readOnly=true
		Run.saveFailed=true
	elseif f then
		COOKIE.count,GRANDMA.count,COOKIE.total,CURSOR.count,FARM.count,MINE.count=
			f[1],f[2],f[3],f[4],f[5],f[6]
		GRANDMA.currency,FARM.currency,MINE.currency,justcurrency=f[7],f[8],f[9],f[10]
		for i=5,8 do
			local c=Run.buildings[i]
			c.count,c.currency=f[i*2+1],f[i*2+2]
		end
		for i=1,8 do
			local c=Run.buildings[i]
			c.upgrade,c.avupgrade=f[18+i],f[26+i]
		end
		if f[66] then
			for i=9,#catalog do
				local c=Run.buildings[i]
				local offset=42+(i-9)*2
				c.count,c.upgrade=f[offset],f[offset+1]
			end
			for i=1,#goals do
				if f[66]:sub(i,i)=="1" then
					Run.awards[i]=true
					Run.awardCount=Run.awardCount+1
				end
			end
		end
		loadCursorUpgrades(f[35])
		CURSOR_UPGRADE_INDEX=f[36] or 1
		CURSOR_SUBITEM_INDEX=0
		Run.stamp,Run.taps,Run.gold,Run.played,Run.away=f[37] or 0,f[38] or 0,f[39] or 0,f[40] or 0,f[41] or 0
	end
	refreshPrices()
	refreshProduction()
	local now=clockSeconds()
	if f and Run.stamp>0 and now>Run.stamp then
		Run.credited=Run.base*0.25*math.min(now-Run.stamp,8*3600)
		earn(Run.credited)
		Run.away=sanitizeNumber(Run.away+Run.credited)
		checkGoals()
		if Run.credited>0 then notifyPlayer("AWAY  "..formatRateCompact(Run.credited),8) end
	end
	if f and path~=SAVE then notifyPlayer("SAVE RESTORED",6) end
	if f and (Run.credited>0 or not f[66] or path~=SAVE) then save() end
	Timer.reset(timer)
	Run.lastTick=0
end

local function updateGame()
	local now=Timer.getTime(timer)
	advance((now-Run.lastTick)/1000)
	Run.lastTick=now
	if Run.autosave>=60 then
		if save() then notifyPlayer("SAVED",1.4) end
	end
	collectGold()
	if pressedOnce(KEY_B) then
		Run.stats=not Run.stats
		Run.page=0
		return
	end
	if Run.stats then
		local pages=1+math.ceil(#goals/6)
		if pressedOnce(KEY_DRIGHT) or pressedOnce(KEY_DDOWN) then Run.page=(Run.page+1)%pages end
		if pressedOnce(KEY_DLEFT) or pressedOnce(KEY_DUP) then Run.page=(Run.page-1)%pages end
		return
	end
	if pressedOnce(KEY_SELECT) then
		status=status=="BUY menu" and "SELL menu" or "BUY menu"
		return
	end
	if status=="BUY menu" and CURSOR_SUBITEM_INDEX==0 and pressedOnce(KEY_START) then
		Run.bulk=Run.bulk==1 and 10 or (Run.bulk==10 and 100 or 1)
		refreshPrices()
	end
	local move=0
	if pressedOnce(KEY_DUP) then move=-1 elseif pressedOnce(KEY_DDOWN) then move=1 end
	if math.abs(STICKy)<40 then Run.stick=false
	elseif not Run.stick and math.abs(STICKy)>80 then
		move=STICKy>0 and -5 or 5
		Run.stick=true
	end
	if move~=0 then
		STORE.stat=math.max(0,math.min(STORE.max,STORE.stat+move))
		if STORE.stat==0 then Run.preview=false end
		CURSOR_SUBITEM_INDEX=0
		return
	end
	if pressedOnce(KEY_DLEFT) or pressedOnce(KEY_DRIGHT) then
		if STORE.stat>0 then
			Run.preview=not Run.preview
			return
		end
		if CURSOR_SUBITEM_INDEX==0 then CURSOR_SUBITEM_INDEX=CURSOR_UPGRADE_INDEX
		elseif pressedOnce(KEY_DLEFT) then CURSOR_SUBITEM_INDEX=CURSOR_SUBITEM_INDEX-1
		else CURSOR_SUBITEM_INDEX=math.min(#CURSOR_UPGRADES,CURSOR_SUBITEM_INDEX+1) end
		if CURSOR_SUBITEM_INDEX>0 then CURSOR_UPGRADE_INDEX=CURSOR_SUBITEM_INDEX end
		return
	end
	if CURSOR_SUBITEM_INDEX>0 then
		if pressedOnce(KEY_A) then buyCurrentCursorUpgrade() end
	else
		trade()
	end
end

local ink=Color.new(21,24,39)
local panel=Color.new(39,44,64)
local muted=Color.new(188,203,230)
local amber=Color.new(255,205,86)
local mint=Color.new(121,239,192)
local shade=Color.new(16,20,32,215)
local rim=Color.new(157,82,15)
local chip=Color.new(101,53,23)
local light=Color.new(255,245,171)
local glow=Color.new(255,213,69,95)

-- Align to the measured glyph widths of the bundled font.
local function label(x,y,s,color,maxWidth,alignRight,scale)
	s=string.upper(s)
	local width=0
	for i=1,#s do
		local ch=s:sub(i,i)
		width=width+(ch==" " and 8 or (glyph_w[ch] or 1)-1)
	end
	scale=math.min(scale or 0.78,maxWidth/math.max(1,width))
	if alignRight then x=x-width*scale end
	for i=1,#s do
		local ch=s:sub(i,i)
		local w=glyph_w[ch]
		if ch==" " then
			x=x+8*scale
		elseif w then
			Graphics.drawImageExtended(x+w*scale/2,y,glyph_l[ch],0,w,22,0,scale,scale,img_font,color)
			x=x+(w-1)*scale
		end
	end
end

local function statRow(row,title,value)
	local y=52+row*24
	if row%2==0 then Graphics.fillRect(12,388,y-11,y+11,panel) end
	label(22,y,title,muted,186,false,0.69)
	label(378,y,value,white,163,true)
end

local function drawStats()
	Graphics.fillRect(0,400,0,240,ink)
	Graphics.fillRect(16,20,11,29,amber)
	label(381,20,"D-PAD  PAGES   B  BACK",mint,155,true,0.59)
	if Run.page>0 then
		label(29,20,"ACHIEVEMENTS  "..Run.page.." OF "..math.ceil(#goals/6),amber,179,false,0.72)
		for row=0,5 do
			local i=(Run.page-1)*6+row+1
			local g=goals[i]
			local y=53+row*27
			local done=Run.awards[i]
			local color=done and mint or white
			Graphics.fillRect(12,388,y-12,y+11,panel)
			label(22,y,g[1].."  "..formatNumberCompact(g[3]),color,210,false,0.69)
			label(378,y,done and "EARNED" or formatNumberCompact(Run[g[2]]),color,128,true,0.67)
			local fill=done and 1 or math.min(1,Run[g[2]]/g[3])
			if fill>0 then Graphics.fillRect(12,12+math.ceil(376*fill),y+10,y+12,done and mint or amber) end
		end
		label(16,219,Run.awardCount.." OF "..#goals.." EARNED",white,170,false,0.67)
		label(383,219,string.format("MILK  X%.2f CPS",Run.milk),mint,187,true,0.7)
		return
	end
	label(29,20,"BAKERY STATS",amber,176,false,0.82)

	statRow(0,"TOTAL BAKED",formatNumberCompact(COOKIE.total))
	statRow(1,"PER SECOND",formatRateCompact(CpS))
	statRow(2,"PER TAP",formatRateCompact(getCursorTapAmount()))
	statRow(3,"TAPS",formatNumberCompact(Run.taps))
	statRow(4,"GOLDEN COOKIES",formatNumberCompact(Run.gold))
	statRow(5,"BUILDINGS",tostring(CURSOR.count+getNonCursorOwned()))
	statRow(6,"EARNED AWAY",formatRateCompact(Run.away))
	local mins=math.floor(Run.played/60)
	statRow(7,"TIME PLAYED",string.format("%dH  %02dM",math.floor(mins/60),mins%60))
end

local chips={{-10,-8},{4,-12},{11,2},{-4,3},{-9,12},{5,13}}
local function drawGolden()
	local x,y=Run.gx,Run.gy
	Graphics.drawCircle(x,y,28+math.floor(2*math.sin(Run.played*6)),glow)
	Graphics.drawCircle(x,y+2,23,rim)
	Graphics.drawCircle(x,y,22,light)
	Graphics.drawCircle(x,y+1,20,amber)
	for _,p in ipairs(chips) do Graphics.drawCircle(x+p[1],y+p[2],3,chip) end
	Graphics.fillRect(x+13,x+15,y-24,y-12,white)
	Graphics.fillRect(x+8,x+20,y-19,y-17,white)
	Graphics.fillRect(x-20,x+20,y+28,y+31,ink)
	Graphics.fillRect(x-20,x-20+math.ceil(40*Run.goldLife/14),y+28,y+31,amber)
end

local function drawHud()
	Graphics.fillRect(0,320,0,26,shade)
	label(9,13,Run.stats and "B  BACK" or "B  STATS",white,111,false,0.67)
	label(126,13,string.format("%02d:%02d",Th,Tm),muted,48,false,0.61)
	for i=1,math.min(5,batterylevel) do Graphics.fillRect(175+4*i,177+4*i,9,17,BatteryColor) end
	local caption="START  X"..Run.bulk
	if Run.stats then caption="LIVE"
	elseif status=="SELL menu" then caption="SELL  X1"
	elseif CURSOR_SUBITEM_INDEX>0 then caption="UPGRADE  "..CURSOR_SUBITEM_INDEX end
	label(311,13,caption,amber,109,true,0.68)
	if Run.goldLife>0 then drawGolden() end
	local notice,color
	if Run.readOnly then notice,color="SAVE UNREADABLE",red
	elseif Run.saveFailed then notice,color="SAVE FAILED",red
	elseif Run.boost>0 then notice,color="X3 CPS  X5 TAP   "..math.ceil(Run.boost).."S",amber
	elseif Run.goldLife>0 then notice,color="TAP THE GOLD",amber
	elseif Run.noticeTime>0 then notice,color=Run.notice,mint end
	if notice then
		Graphics.fillRect(5,242,209,235,shade)
		label(13,222,notice,color,221,false,0.7)
	end
end


function ScreenButton(xbut,ybut,i,st)
	Buttons.sizex[i] = Graphics.getImageWidth(Buttons.texture[i])
	Buttons.sizey[i] = Graphics.getImageHeight(Buttons.texture[i])
	if TOUCHx == 0 and TOUCHy==0 then
		if Buttons.dntch[st] == "YES" then
			if st=="LOADALL" then
				-- Keep the game textures resident between plays, including shared cursor icons.
				if not Cookie then loadall() end
				state = st
				elseif st=="SHOWAUTHOR" then
				AUTHOR = 1
				elseif st=="EXIT" then
				Sound.close(bgm)
				Sound.term()
				System.exit()
				freefunction()
				bgm = nil
				elseif st=="OPTIONS" then
				if hasSave() then
					SAVESYSTEM = 0
					else
					SAVESYSTEM = 1
				end
				state = st
				elseif st=="RESET" then
				pcall(resetSave)
				if hasSave() then
					SAVESYSTEM = 0
					else
					SAVESYSTEM = 1
				end
				else
				state=st
			end
			Buttons.dntch[st] = "NO"
			if st=="MENU1" then
				if save() or Run.readOnly then
					holdtoexit=0
					state="MENU"
				else
					state="GAME"
				end
			end
		end
		Graphics.drawImage(xbut,ybut,Buttons.texture[i])
		else
		if TOUCHx > xbut and TOUCHx < xbut+Buttons.sizex[i] and TOUCHy > ybut and TOUCHy < ybut+Buttons.sizey[i] then
			Buttons.dntch[st] = "YES"
			Graphics.drawImage(xbut,ybut,Buttons.texture2[i])
			else
			Buttons.dntch[st] = "NO"
			Graphics.drawImage(xbut,ybut,Buttons.texture[i])
		end
	end
end
local function emblem(i,x,y,size,color)
	for row,bits in ipairs(catalog[i][4]) do
		for col=4,0,-1 do
			if bits%2==1 then
				local left,top=x+col*size,y+(row-1)*size
				Graphics.fillRect(left,left+size,top,top+size,color)
			end
			bits=math.floor(bits/2)
		end
	end
end

local function drawPerk()
	local up=getCurrentCursorUpgrade()
	local icon=CURSOR_UPGRADE_ICONS[CURSOR_UPGRADE_INDEX]
	local w,h=Graphics.getImageWidth(icon),Graphics.getImageHeight(icon)
	local scale=32/math.max(w,h)
	Graphics.drawImageExtended(241,69,0,0,w,h,0,scale,scale,icon)
	label(267,67,"PERK "..CURSOR_UPGRADE_INDEX.." OF "..#CURSOR_UPGRADES,amber,116,false,0.6)
	if #up.name>18 then
		local cut=up.name:sub(1,18):match("^.*() ")
		if cut then
			label(226,94,up.name:sub(1,cut-1),white,159,false,0.65)
			label(226,110,up.name:sub(cut+1),white,159,false,0.65)
		else
			label(226,101,up.name,white,159,false,0.65)
		end
	else
		label(226,101,up.name,white,159,false,0.74)
	end
	local effect=up.kind=="DOUBLE" and "X2 CLICK AND CPS" or
		(up.kind=="FINGER_BASE" and "0.1 PER NONCURSOR" or "FINGERS  X"..up.mult)
	label(226,134,effect,mint,158,false,0.61)
	local prompt="A  BUY"
	if up.bought then prompt="OWNED"
	elseif status~="BUY menu" then prompt="SELECT  BUY MODE"
	elseif CURSOR.count<up.unlock then prompt="NEED "..up.unlock.." CURSORS"
	elseif not isCursorUpgradeUnlocked(up) then prompt="NEED 1000 FINGERS" end
	label(226,162,prompt,amber,159,false,0.7)
	if not up.bought then
		label(226,188,formatNumberCompact(up.price),COOKIE.count>=up.price and white or red,159)
	end
end

local function drawDetail(i)
	local c=Run.buildings[i]
	local selling=status=="SELL menu"
	local price=selling and c.sellprice or c.price
	label(226,61,selling and "A  SELL X1" or "A  BUY X"..Run.bulk,amber,156,false,0.72)
	label(226,86,formatNumberCompact(math.ceil(price)),(selling or COOKIE.count>=price) and mint or red,153,false,0.93)
	label(226,112,"EACH  "..formatRateCompact(c.rate*Run.milk).." CPS",white,158,false,0.6)
	Graphics.fillRect(226,383,130,131,muted)
	for n=1,5 do
		local x=226+(n-1)*32
		Graphics.fillRect(x,x+27,141,146,n<=c.level and mint or ink)
	end
	local title="UPGRADE  X"..c.upgrade
	local hint,color="MAX LEVEL",mint
	if selling then hint,color="SELECT  BUY MODE",muted
	elseif c.need then
		if c.avupgrade<=c.level then hint,color="NEED "..c.need.." OWNED",muted
		else
			title="Y  X"..c.upgrade.." TO X"..(c.upgrade*2)
			hint,color=formatNumberCompact(c.cost),COOKIE.count>=c.cost and mint or red
		end
	end
	label(226,166,title,amber,158,false,0.66)
	label(226,190,hint,color,158,false,0.76)
end

local function drawFacility(i)
	local c=Run.buildings[i]
	Graphics.fillRect(7,207,45,207,panel)
	label(16,65,c.name,amber,181,false,0.76)
	if i<=8 then
		Graphics.drawImageExtended(107,116,0,71*(i-2),241,71,0,0.82,0.82,BackgroundSprites)
		for j=1,math.min(4,c.count) do
			Graphics.drawImageExtended(34+49*(j-1),116,50*(i-2),0,50,50,0,0.9,0.9,ObjectsSheet)
		end
	else
		Graphics.fillRect(10,204,87,145,ink)
		emblem(i,82,91,10,mint)
	end
	label(16,165,"OWNED  "..c.count,white,180,false,0.65)
	label(16,190,"TOTAL  "..formatRateCompact(c.count*c.rate*Run.milk).." CPS",mint,179,false,0.64)
end

local function drawShop()
	Graphics.fillRect(0,400,0,240,ink)
	label(11,21,formatNumberCompact(COOKIE.count).." COOKIES",white,195,false,0.86)
	label(390,21,formatRateCompact(CpS).." CPS",Run.boost>0 and amber or mint,175,true,0.8)
	local selected=STORE.stat+1
	if Run.preview then
		drawFacility(selected)
	else
		local first=math.max(1,math.min(selected-2,#catalog-4))
		for row=0,4 do
			local i=first+row
			local c=Run.buildings[i]
			local y=60+row*33
			local active=i==selected
			Graphics.fillRect(7,207,y-15,y+15,active and mint or panel)
			emblem(i,15,y-8,3,active and ink or amber)
			label(38,y,c.name,active and ink or white,123,false,0.68)
			label(199,y,tostring(c.count),active and ink or muted,33,true,0.68)
		end
	end
	Graphics.fillRect(214,393,45,207,panel)
	if CURSOR_SUBITEM_INDEX>0 then drawPerk() else drawDetail(selected) end
	if Run.flashUntil and Run.played<Run.flashUntil then
		label(10,224,"EARNED  "..Run.lastAward,amber,244,false,0.63)
	else
		local hint=selected==1 and "LEFT RIGHT  PERKS" or (Run.preview and "LEFT RIGHT  LIST" or "LEFT RIGHT  VIEW")
		label(10,224,hint,muted,157,false,0.59)
		label(178,224,string.format("%02d OF %d",selected,#catalog),white,70,false,0.58)
	end
	label(387,224,string.format("MILK  X%.2f",Run.milk),mint,122,true,0.7)
end

pi=3.1415
timer = Timer.new()
Timer.resume(timer)
GetBattery = Timer.new()
Timer.resume(GetBattery)
TapPopupTimer = Timer.new()
Timer.resume(TapPopupTimer)

function System.wait(milliseconds)
	tmp = Timer.new()
	while Timer.getTime(tmp) < milliseconds do end
	Timer.destroy(tmp)
end
loadmussic=1
while System.mainLoop() do
	Screen.refresh()
	Screen.clear(TOP_SCREEN)
	Screen.clear(BOTTOM_SCREEN)

	if loadmussic==1 then
		Screen.debugPrint(0,220,"NOW LOADING...",white,TOP_SCREEN)
		System.wait(1000)
		loadmussic = 0
		loadmusic()
	end
	TOUCHx,TOUCHy = Controls.readTouch()
	STICKx,STICKy = Controls.readCirclePad()
	pad = Controls.read()
	if state=="GAME" then
		normalizeCookieValues()
		updateGame()
		SHINE.rot=SHINE.rot+SHINE.speed
		if SHINE.rot >= 2*pi then SHINE.rot = SHINE.rot-2*pi end
		CURSOR.rot=CURSOR.rot+CURSOR.speed
		if CURSOR.rot >= 2*pi then CURSOR.rot = CURSOR.rot-2*pi end
		alternativeclick()
		TOUCHCHECK()
		checkGoals()
		Graphics.initBlend(TOP_SCREEN)
		if Run.stats then drawStats() else drawShop() end
		Graphics.termBlend()
		Graphics.initBlend(BOTTOM_SCREEN)
		Graphics.drawImage(0, 0, BackgroundBottom)
		Graphics.drawRotateImage(160, 120, Shine, SHINE.rot)
		Graphics.drawRotateImage(160, 120, Shine, -SHINE.rot)
		Graphics.drawImageExtended(160, 120, 0, 0, 128, 128 ,0, COOKIE.size,COOKIE.size, Cookie)
		drawTapPopups()
		Graphics.drawImage(0, 0, Gradient)
		ScreenButton(250,205,1,"MENU1")
		Cursor()
		drawHud()
		Graphics.termBlend()
		if Timer.getTime(GetBattery)/60000>=1 then
			Timer.reset(GetBattery)
			Th,Tm,Ts = System.getTime()
			batterylevel = System.getBatteryLife()
			if batterylevel>=4 then BatteryColor = green end
			if batterylevel>=3 and batterylevel<4 then BatteryColor = yellow end
			if batterylevel>=0 and batterylevel<3 then BatteryColor = red end
		end
		elseif state=="LOADING" then
		Graphics.initBlend(TOP_SCREEN)
		Graphics.drawImage(0, 0, titlecreckeryop)
		Graphics.fillRect(0,400,0,240,Color.new(0,0,0,rota))
		Graphics.termBlend()
		if rota>0 and rotanum==0 then
			rota=rota-5
		end
		if rota==0 and rotanum==0 then
			System.wait(2000)
			rotanum=1
		end
		if rota<255 and rotanum==1 then
			rota=rota+5
		end
		if Controls.check(pad,KEY_A) and Controls.check(oldpad,KEY_A) then
			rotanum=1
			rota=240
		end
		if rota==255 and rotanum==1 then
			rotanum=2
		end
		if startloading==0 and rotanum==2 then
			state="MENU"
			startloading=1
		end
		if Controls.check(pad,KEY_START) and not Controls.check(oldpad,KEY_START) then
			Sound.close(bgm)
			Sound.term()
			System.exit()
			freefunction()
			bgm = nil

		end
		elseif state=="MENU" then
		Graphics.initBlend(TOP_SCREEN)
		cookieshowery=cookieshowery+2
		Graphics.drawImage(backx, backy, BackgroundTop1)
		Graphics.drawImage(0, cookieshowery-512, cookieshower)
		Graphics.drawImage(0, cookieshowery, cookieshower)
		if cookieshowery>512 then cookieshowery=0 end
		Graphics.drawImage(0, 0, menugradient)
		Graphics.drawImage(0, 0, menutitle)
		gpu_drawtext(300,220,"ver: "..version,white,TOP_SCREEN)
		Graphics.termBlend()

		Graphics.initBlend(BOTTOM_SCREEN)
		Graphics.drawImage(backx, backy, BackgroundTop1)
		Graphics.drawImage(-40, cookieshowery-512-275, cookieshower)
		Graphics.drawImage(-40, cookieshowery-275, cookieshower)
		ScreenButton(127,46,2,"LOADALL")
		ScreenButton(0,147,3,"SHOWAUTHOR")
		ScreenButton(130,161,4,"EXIT")
		ScreenButton(116,120,5,"OPTIONS")
		Graphics.drawImage(0, 0, gradient2)
		if AUTHOR==2 then
			Graphics.drawImage(83, 221, AUTHORTEXT)
		end
		Graphics.termBlend()
		--[[backx=backx-2
			backy=backy+1.2
			if backx<=-400 then
			backx = backx + 400
			backy = backy - 240
		end]]--

		if state == "LOADALL" then
			TAP_POPUPS = {}
			justcurrency = 0
			CURSOR_SUBITEM_INDEX = 0
			CURSOR_UPGRADE_INDEX = 1
			loadCursorUpgrades(nil)
			COOKIE = {size=1,count=0,total=0}
			beginSession()
			continue()
			state="GAME"
		end
		elseif state=="OPTIONS" then
		Graphics.initBlend(TOP_SCREEN)
		cookieshowery=cookieshowery+2
		Graphics.drawImage(backx, backy, BackgroundTop1)
		Graphics.drawImage(0, cookieshowery-512, cookieshower)
		Graphics.drawImage(0, cookieshowery, cookieshower)
		if cookieshowery>512 then cookieshowery=0 end
		Graphics.drawImage(0, 0, menugradient)
		Graphics.fillRect(0,400,0,240,ink)
		label(22,20,"CONTROLS  V"..version,amber,340)
		statRow(0,"TAP COOKIE","TOUCH  X  L  R")
		statRow(1,"SELECT BUILDING","UP  DOWN")
		statRow(2,"SKIP FIVE","CIRCLE PAD")
		statRow(3,"BUY OR SELL","A")
		statRow(4,"SWITCH MODE","SELECT")
		statRow(5,"BATCH SIZE","START")
		statRow(6,"UPGRADE","Y")
		statRow(7,"STATS AND GOALS","B  THEN D-PAD")
		Graphics.termBlend()
		Graphics.initBlend(BOTTOM_SCREEN)
		Graphics.drawImage(backx, backy, BackgroundTop1)
		Graphics.drawImage(-40, cookieshowery-512-275, cookieshower)
		Graphics.drawImage(-40, cookieshowery-275, cookieshower)

		if SAVESYSTEM==0 then
			ScreenButton(116,90,6,"RESET")
			else
			Graphics.drawImage(116,90,resetNET)
		end
		ScreenButton(130,131,1,"MENU")
		ScreenButton(0,147,3,"SHOWAUTHOR")
		Graphics.drawImage(0, 0, gradient2)
		if AUTHOR==2 then
			Graphics.drawImage(83, 221, AUTHORTEXT)
		end
		Graphics.termBlend()



	end
	Screen.flip()
	Screen.waitVblankStart()
	oldpad = pad
end
if state=="GAME" and Run then save() end
