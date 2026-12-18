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
local slopbrewCredit=Graphics.loadImage(System.currentDirectory().."data/SLOPBREW.png")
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
version="1.5"
Sound.init()
function loadmusic()
	bgm = Sound.openOgg(System.currentDirectory().."data/bgm.ogg", false)
	Sound.play(bgm,LOOP)
end
R12=0
BatteryColor = green
batterylevel = System.getBatteryLife()

local goldenCookie
local shop={}
local shopTextures={"backgroundtop","storehead","ButtonsSheet","ObjectsSheet","BackgroundSprites",
	"frameus","frameupgrade","frameupgrade2","icons","sellborder","pressed","allsoldbanner",
	"ExtraBuildings","ExtraScenes","Endgame","MiniIcons","MiniScenes"}
function loadall()
	Cookie = Graphics.loadImage(System.currentDirectory().."data/cookie.png")
	goldenCookie = Graphics.loadImage(System.currentDirectory().."data/goldenCookie.png")
	Shine = Graphics.loadImage(System.currentDirectory().."data/shine.png")
	Gradient = Graphics.loadImage(System.currentDirectory().."data/Gradient.png")
	cursor = Graphics.loadImage(System.currentDirectory().."data/cursor.png")
	for _,key in ipairs(shopTextures) do
		shop[key]=Graphics.loadImage(System.currentDirectory().."data/"..key..".png")
	end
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
	Graphics.freeImage(goldenCookie)
	goldenCookie=nil
	Graphics.freeImage(Shine)
	Graphics.freeImage(Gradient)
	for i=1,#CURSOR_UPGRADE_ICONS do
		if CURSOR_UPGRADE_ICONS[i] ~= nil and CURSOR_UPGRADE_ICONS[i] ~= cursor then
			Graphics.freeImage(CURSOR_UPGRADE_ICONS[i])
		end
		CURSOR_UPGRADE_ICONS[i] = nil
	end
	Graphics.freeImage(cursor)
	for _,key in ipairs(shopTextures) do
		Graphics.freeImage(shop[key])
		shop[key]=nil
	end
	Cookie=nil
end
function getNonCursorOwned()
	local count=0
	for i=2,#Run.buildings do count=count+Run.buildings[i].count end
	return count
end
local Mini={}
function getCursorTapAmount()
	local amount = 1 * CURSOR.upgrade * CURSOR_CLICK_MULT
	if CURSOR_FINGER_MULT > 0 then
		amount = amount + 0.1 * getNonCursorOwned() * CURSOR_FINGER_MULT
	end
	return amount * (1+Mini.bonus(2)) * (Run.permanent[1] and 2 or 1) * (Run.boost>0 and 5 or 1)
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

-- Stable save order. name, initial price, production per unit.
local catalog={
	{"Cursor",15,0},
	{"Grandma",100,1},
	{"Farm",1000,8},
	{"Mine",12000,47},
	{"Factory",130000,260},
	{"Bank",1400000,1400},
	{"Temple",20000000,7800},
	{"Wizard Tower",330000000,44000},
	{"Star Freighter",4.8e9,2.6e5},
	{"Alchemy Lab",7.2e10,1.55e6},
	{"Dusk Gate",1.1e12,9.6e6},
	{"Time Loom",1.8e13,6.4e7},
	{"Antimatter",3.2e14,4.8e8},
	{"Prism Mill",6e15,4e9},
	{"Lucky Wheel",1.2e17,3.6e10},
	{"Fractal Kiln",2.6e18,3.6e11},
	{"Byte Works",6.2e19,4e12},
	{"Pocket Cosmos",1.6e21,5e13},
	{"Dream Oven",4.5e22,7e14},
	{"Mirror Bakery",1.4e24,1.1e16}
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
-- The first level costs one trillion lifetime cookies. Integer search avoids
-- rounding down an exact cube, and the cap fits on the handheld.
local prestigeCap=1000000
local function prestigeCost(level)
	return 1e12*level*level*level
end

local function earnedPrestige(total)
	local lo,hi=0,prestigeCap
	while lo<hi do
		local mid=math.floor((lo+hi+1)/2)
		if prestigeCost(mid)<=total then lo=mid else hi=mid-1 end
	end
	return lo
end

-- Save order. Chips are calculated from prestige and purchases, never minted on load.
local permanent={
	{"Double tap",1,"X2 COOKIES PER TAP"},
	{"Hot ovens",2,"X1.25 PASSIVE PRODUCTION"},
	{"Night shift",3,"50 PERCENT CPS WHILE AWAY"},
	{"Long shine",5,"45 SECOND GOLDEN BOOST"},
	{"Full pockets",8,"X2 WRINKLER PAYOUT"},
	{"Sugar rush",13,"ONE LUMP EVERY 4 HOURS"}
}
local function chipsLeft()
	local chips=Run.prestige
	for i,p in ipairs(permanent) do if Run.permanent[i] then chips=chips-p[2] end end
	return chips
end

local function lumpPeriod()
	return Run.permanent[6] and 14400 or 28800
end

local function growSugar(seconds)
	if Run.growth>=0 then
		Run.growth=math.min(3,Run.growth+seconds/lumpPeriod())
	end
end

local seasons={
	{"Sweethearts",2,1,14,"FEB 1-14"},
	{"Spring bloom",4,1,14,"APR 1-14"},
	{"Spooky harvest",10,18,31,"OCT 18-31"},
	{"Winter lights",12,15,31,"DEC 15-31"}
}
local function seasonToday()
	local _,day,month=System.getDate()
	for i,s in ipairs(seasons) do
		if month==s[2] and day>=s[3] and day<=s[4] then return i end
	end
	return 0
end

local function checkSeason()
	local active=seasonToday()
	if active~=Run.season then
		Run.season=active
		Run.eventLife,Run.nextEvent=0,60
	end
end

-- Minigames share one state per bakery. A facility slot survives selling
-- the last unit, so a player can always retrieve a crop or sell a holding.
local rooms={"Garden","Grimoire","Pantheon","Stock market"}
local buildings={3,8,7,6}
local crops={
	-- name, seconds to grow, seed cost in seconds of production, harvest
	{"Goldroot",60,3,12},{"Moonmint",180,8,36},{"Starberry",480,18,100}
}
local spells={
	{"Bakers windfall",30,"Earn 45 seconds of base CPS"},
	{"Green pulse",25,"Grow all plants by 60 seconds"},
	{"Sun call",55,"Summon a golden cookie"},
	{"Sugar rain",80,"Grow one quarter of a lump"}
}
local spirits={
	{"Ember","CPS",10},{"Echo","Tap power",50},{"Dew","Growth speed",50},
	{"Rune","Mana speed",50},{"Luna","Away bonus",20}
}
local strength={1,0.6,0.3}
local goods={{"Flour",10},{"Cocoa",20},{"Vanilla",30}}
local historySize=12
local function newGames(seed)
	local g={page=0,item=1,slot=1,seed=1,plot=1,lot=1,plots={},mana=100,
		seats={0,0,0},market={},unit=0,untilTick=30,harvests=0,casts=0,random=seed or math.random(1,65520),messageTime=0}
	for i,item in ipairs(goods) do
		g.market[i]={held=0,paid=0,prices={item[2]}}
	end
	return g
end

function Mini.unlocked(page)
	return Run.buildings[buildings[page]].currency>=0
end

function Mini.bonus(id)
	for slot,spirit in ipairs(Run.games.seats) do
		if spirit==id then return strength[slot]*spirits[id][3]/100 end
	end
	return 0
end

function Mini.grow(seconds)
	local g=Run.games
	local progress=seconds*(1+Mini.bonus(3))
	for i=1,9 do
		local p=g.plots[i]
		if p then p.left=math.max(0,p.left-progress) end
	end
	if Mini.unlocked(2) then
		g.mana=math.min(100,g.mana+seconds*(1+Mini.bonus(4))/4)
	end
end

local function price(stock)
	return stock.prices[#stock.prices]
end

local function marketTick(g)
	for i,stock in ipairs(g.market) do
		-- A separate deterministic stream keeps reloading from rerolling quotes.
		g.random=(g.random*25173+13849)%65521
		local mid=goods[i][2]
		local last=price(stock)
		local noise=(g.random%13-6)*mid/30
		local nextPrice=math.floor(last+(mid-last)*0.16+noise+0.5)
		table.insert(stock.prices,math.max(math.floor(mid/2),math.min(mid*2,nextPrice)))
		if #stock.prices>historySize then table.remove(stock.prices,1) end
	end
end

function Mini.advance(dt)
	local g=Run.games
	Mini.grow(dt)
	g.messageTime=math.max(0,g.messageTime-dt)
	if Mini.unlocked(4) then
		g.untilTick=g.untilTick-dt
		-- Cap catch-up on exceptionally long suspended frames.
		if g.untilTick < -3600 then g.untilTick=g.untilTick%30-3600 end
		while g.untilTick<=0 do
			marketTick(g)
			g.untilTick=g.untilTick+30
		end
	end
end

-- Fields 81..89 hold mana, seats, the market clock and price scale, and
-- session counters. Nine plots and three portfolios follow in fixed order.
function Mini.encode(fields,ascending)
	local g=ascending and newGames() or Run.games
	fields[81]=g.mana
	for i=1,3 do fields[81+i]=g.seats[i] end
	fields[85],fields[86],fields[87]=g.untilTick,g.random,g.unit
	fields[88],fields[89]=g.harvests,g.casts
	for i=1,9 do
		local p=g.plots[i]
		local n=90+(i-1)*3
		fields[n],fields[n+1],fields[n+2]=p and p.kind or 0,p and p.left or 0,p and p.rate or 0
	end
	for i,stock in ipairs(g.market) do
		local n=117+(i-1)*(historySize+2)
		fields[n],fields[n+1]=stock.held,stock.paid
		for j=1,historySize do fields[n+1+j]=stock.prices[j] or 0 end
	end
end

local function whole(v,upper)
	return v>=0 and v<=upper and v%1==0
end
function Mini.decode(f)
	local g=newGames(f[86])
	g.mana,g.untilTick,g.random,g.unit=f[81],f[85],f[86],f[87]
	g.harvests,g.casts=f[88],f[89]
	if g.mana<0 or g.mana>100 or g.untilTick<=0 or g.untilTick>30 or
		not whole(g.random,65520) or g.unit<0 or not whole(g.harvests,1e15) or not whole(g.casts,1e15) then return nil end
	local seen={}
	for i=1,3 do
		local id=f[81+i]
		if not whole(id,#spirits) or (id>0 and (seen[id] or f[16]<0)) then return nil end
		g.seats[i],seen[id]=id,true
	end
	for i=1,9 do
		local n=90+(i-1)*3
		local kind,left,rate=f[n],f[n+1],f[n+2]
		if kind==0 then
			if left~=0 or rate~=0 then return nil end
		elseif not crops[kind] or f[8]<0 or left<0 or left>crops[kind][2] or rate<1 then return nil
		else g.plots[i]={kind=kind,left=left,rate=rate} end
	end
	local total=0
	for i,item in ipairs(goods) do
		local n=117+(i-1)*(historySize+2)
		local held,paid=f[n],f[n+1]
		if not whole(held,100) or paid<0 or (held==0)~=(paid==0) then return nil end
		local basis=1.05*g.unit*held*item[2]
		if paid<basis*(0.5-1e-8) or paid>basis*(2+1e-8) then return nil end
		local stock={held=held,paid=paid,prices={}}
		total=total+held
		for j=1,historySize do
			local p=f[n+1+j]
			if p~=0 then
				if #stock.prices~=j-1 or not whole(p,item[2]*2) or p<item[2]/2 then return nil end
				stock.prices[j]=p
			end
		end
		if #stock.prices==0 then return nil end
		g.market[i]=stock
	end
	if (total==0 and g.unit~=0) or (total>0 and (g.unit<1 or f[14]<0)) then return nil end
	return g
end

local function initLegacy()
	Run.legacy,Run.choice,Run.confirm=0,1,false
	Run.prestige,Run.ascensions,Run.permanent=0,0,{}
	Run.lumps,Run.growth=0,-1
	Run.banks,Run.spawn,Run.attached={-1,-1,-1},120,0
	Run.finds,Run.eventLife,Run.nextEvent,Run.calendar={0,0,0,0},0,60,0
	checkSeason()
end

local function productionBonus()
	local complete=0
	for _,count in ipairs(Run.finds) do if count==5 then complete=complete+1 end end
	return (1+Run.prestige*0.01)*(Run.permanent[2] and 1.25 or 1)*(1+complete*0.05)
end

local function updateRate()
	Run.attached=0
	for _,bank in ipairs(Run.banks) do if bank>=0 then Run.attached=Run.attached+1 end end
	Run.net=Run.base*(1-0.05*Run.attached)
	CpS=Run.net*(Run.boost>0 and 3 or 1)
end

local function beginSession()
	Run = {buildings={},awards={},awardCount=0,page=0,taps=0,gold=0,played=0,
		away=0,credited=0,stamp=0,bulk=1,stats=false,autosave=0,boost=0,
		nextGold=math.random(35,55),goldLife=0,noticeTime=0}
	initLegacy()
	Run.games=newGames()
	for i,def in ipairs(catalog) do
		Run.buildings[i]={name=def[1],sugar=0,count=0,currency=-1,upgrade=1,avupgrade=0}
	end
	CURSOR,GRANDMA,FARM,MINE,FACTORY,BANK,TEMPLE,WIZARDTWR=table.unpack(Run.buildings,1,8)
	CURSOR.rot,CURSOR.speed=0,0.008
	STORE.stat,STORE.max,STORE.slide=0,#catalog-1,0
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
	if Run.growth<0 and COOKIE.total>=1e6 then
		Run.growth=1
	end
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
		Run.multiplier=Run.milk*productionBonus()*(1+Mini.bonus(1))
		Run.base=sanitizeNumber(Run.raw*Run.multiplier)
		updateRate()
	end
end

function refreshProduction()
	Run.raw,Run.owned,Run.types,Run.tiers,Run.perks=0,0,0,0,0
	for i,c in ipairs(Run.buildings) do
		c.rate=i==1 and getCursorPerCursorCps() or catalog[i][3]*1.0*c.upgrade
		c.rate=c.rate*(1+0.1*c.sugar)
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

-- Only the original facilities in the CC13 format have
-- persistent display slots. Restore later owned rows in catalog order.
local function restoreFacilities()
	Run.facilities,Run.scroll={},0
	for i=2,#catalog do
		local c=Run.buildings[i]
		if c.count>0 or c.currency>=0 then table.insert(Run.facilities,i) end
	end
	table.sort(Run.facilities,function(i,j)
		local a,b=Run.buildings[i].currency,Run.buildings[j].currency
		local x,y=a>=0 and a or i+8,b>=0 and b or j+8
		if x==y then return i<j end
		return x<y
	end)
end

local function maxScroll()
	return math.max(0,71*#Run.facilities-131)
end

local function showFacility(i)
	if i==1 then return end
	for _,row in ipairs(Run.facilities) do if row==i then return end end
	table.insert(Run.facilities,i)
	Run.scroll=maxScroll()
end

local function trade()
	local c=Run.buildings[STORE.stat+1]
	if pressedOnce(KEY_A) then
		if status=="BUY menu" then
			if COOKIE.count<c.price then return end
			COOKIE.count=COOKIE.count-c.price
			c.count=c.count+Run.bulk
			showFacility(STORE.stat+1)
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

local function message(text)
	local g=Run.games
	g.message,g.messageTime=text,2.6
end

local function plantRate()
	return math.max(1,Run.base)
end

local function adjacent(g,i)
	local count=0
	for _,d in ipairs({-3,-1,1,3}) do
		local other=g.plots[i+d]
		if other and other.kind~=g.plots[i].kind and
			(math.abs(d)==3 or math.floor((i-1)/3)==math.floor((i+d-1)/3)) then count=count+1 end
	end
	return count
end

local function yieldFor(g,i)
	local p=g.plots[i]
	return (1+adjacent(g,i)*0.1)*p.rate*crops[p.kind][4]
end

local function tendPlot(g)
	local p=g.plots[g.plot]
	if not p then
		local crop=crops[g.seed]
		local cost=crop[3]*plantRate()
		if COOKIE.count<cost then message("Need "..formatNumberCompact(math.ceil(cost))) return end
		COOKIE.count=COOKIE.count-cost
		g.plots[g.plot]={kind=g.seed,left=crop[2],rate=plantRate()}
		message("Planted "..crop[1])
	elseif p.left>0 then
		message("Growing  "..math.ceil(p.left/(1+Mini.bonus(3))).."s")
	else
		local amount=yieldFor(g,g.plot)
		g.plots[g.plot]=nil
		g.harvests=g.harvests+1
		earn(amount)
		message("Harvest  "..formatNumberCompact(amount))
	end
end

local function changeRoom(n)
	local g=Run.games
	g.page,g.item,g.messageTime=n,1,0
	Run.pickupTouch=TOUCHx~=0 or TOUCHy~=0
	Run.wasTouched=Run.pickupTouch
	TOUCHYstatus="NOT PRESSED"
	Buttons.dntch.MENU1="NO"
	COOKIE.size=1
end

local function spellBlock(g,i)
	if g.mana<spells[i][2] then return "Need more mana" end
	if i==1 and Run.base<=0 then return "Need active production" end
	if i==2 then
		for k=1,9 do
			if g.plots[k] and g.plots[k].left>0 then return end
		end
		return "No growing plants"
	elseif i==3 and (Run.boost>0 or Run.goldLife>0) then return "Gold already active"
	elseif i==4 and Run.growth<0 then return "Bake 1 million first"
	elseif i==4 and Run.growth>=3 then return "Harvest sugar first" end
end

local function cast(g)
	local i=g.item
	local blocked=spellBlock(g,i)
	if blocked then message(blocked) return end
	g.mana=g.mana-spells[i][2]
	g.casts=g.casts+1
	if i==1 then
		local amount=Run.base*45
		earn(amount)
		message("Baked  "..formatNumberCompact(amount))
	elseif i==2 then
		for k=1,9 do
			local p=g.plots[k]
			if p then p.left=math.max(0,p.left-60) end
		end
		message("Garden advanced 60s")
	elseif i==3 then
		Run.goldLife,Run.gx,Run.gy=14,281,120
		Run.nextGold=math.random(90,180)
		Run.stats=false
		changeRoom(0)
	else
		Run.growth=math.min(3,Run.growth+0.25)
		message("Sugar advanced")
	end
end

local function seatSpirit(g)
	local old=g.seats[g.slot]
	if old==g.item then
		g.seats[g.slot]=0
		message("Spirit removed")
	else
		for i,id in ipairs(g.seats) do
			if id==g.item then g.seats[i]=old end
		end
		g.seats[g.slot]=g.item
		message(spirits[g.item][1].." seated")
	end
	refreshProduction()
end

-- Lock the value of a quote point until the entire portfolio is sold.
-- Changes to CPS must not reprice shares already held.
local function unitValue(g)
	return g.unit>0 and g.unit or plantRate()
end
local function quote(g,i)
	return 1.0*price(g.market[i])*unitValue(g)
end
local function order(g,sell)
	local stock=g.market[g.item]
	local n=g.lot
	local total=quote(g,g.item)*n
	if sell then
		if stock.held<n then message("Not enough shares") return end
		local cost=stock.paid*(n/stock.held)
		stock.held=stock.held-n
		stock.paid=stock.held==0 and 0 or stock.paid-cost
		COOKIE.count=sanitizeNumber(COOKIE.count+total)
		COOKIE.total=sanitizeNumber(COOKIE.total+math.max(0,total-cost))
		if g.market[1].held+g.market[2].held+g.market[3].held==0 then g.unit=0 end
		local diff=total-cost
		message((diff<0 and "Loss  " or "Profit  ")..formatNumberCompact(math.abs(diff)))
	else
		if stock.held+n>100 then message("Max 100 per stock") return end
		local cost=total*1.05
		if COOKIE.count<cost then message("Need "..formatNumberCompact(math.ceil(cost))) return end
		g.unit=unitValue(g)
		COOKIE.count=COOKIE.count-cost
		stock.held,stock.paid=stock.held+n,stock.paid+cost
		message("Bought "..n.." "..goods[g.item][1])
	end
end

local function inside(x,y,w,h)
	return TOUCHx>=x and TOUCHx<x+w and TOUCHy>=y and TOUCHy<y+h
end

local function cycle(n,delta,count)
	return (n-1+delta)%count+1
end

local function roomInput(g)
	local touched=TOUCHx~=0 or TOUCHy~=0
	local tap=touched and not Run.wasTouched
	Run.wasTouched=touched
	if pressedOnce(KEY_B) or (tap and inside(244,212,76,28)) then changeRoom(0) return end
	if tap and TOUCHy<38 then changeRoom(math.min(4,math.floor(TOUCHx/80)+1)) return end
	if pressedOnce(KEY_L) then changeRoom(cycle(g.page,-1,4)) return end
	if pressedOnce(KEY_R) then changeRoom(cycle(g.page,1,4)) return end
	if not Mini.unlocked(g.page) or Run.readOnly then return end
	local dx=(pressedOnce(KEY_DRIGHT) and 1 or 0)-(pressedOnce(KEY_DLEFT) and 1 or 0)
	local dy=(pressedOnce(KEY_DDOWN) and 1 or 0)-(pressedOnce(KEY_DUP) and 1 or 0)
	local a,y=pressedOnce(KEY_A),pressedOnce(KEY_Y)
	if g.page==1 then
		local col=(g.plot-1)%3
		local row=math.floor((g.plot-1)/3)
		g.plot=1+(row+dy)%3*3+(col+dx)%3
		if y then g.seed=cycle(g.seed,1,3) end
		if tap then
			for i=1,3 do
				if inside(184,44+(i-1)*56,128,52) then g.seed=i return end
			end
			for i=1,9 do
				if inside(8+((i-1)%3)*56,44+math.floor((i-1)/3)*56,52,52) then
					g.plot=i
					tendPlot(g)
					return
				end
			end
		elseif a then tendPlot(g) end
	elseif g.page==2 then
		g.item=cycle(g.item,dy,#spells)
		if tap then
			for i=1,4 do
				if inside(8,43+(i-1)*33,304,31) then g.item=i return end
			end
		end
		if a or (tap and inside(8,177,304,31)) then cast(g) end
	elseif g.page==3 then
		g.slot=cycle(g.slot,dx,3)
		g.item=cycle(g.item,dy,#spirits)
		if tap then
			for i=1,3 do
				if inside(8+(i-1)*102,44,100,48) then g.slot=i return end
			end
			for i=1,5 do
				if inside(8+(i-1)*61,100,59,68) then g.item=i return end
			end
		end
		if a or (tap and inside(8,177,304,31)) then seatSpirit(g) end
	else
		g.item=cycle(g.item,dy,3)
		if tap then
			for i=1,3 do
				if inside(8,43+(i-1)*34,304,32) then g.item=i return end
			end
		end
		if pressedOnce(KEY_START) or (tap and inside(8,147,304,28)) then
			g.lot=g.lot==1 and 10 or (g.lot==10 and 100 or 1)
		elseif a or (tap and inside(8,178,149,30)) then order(g,false)
		elseif y or (tap and inside(163,178,149,30)) then order(g,true) end
	end
end

function Mini.input()
	local g=Run.games
	Run.roomFrame=g.page>0
	if Run.roomFrame then roomInput(g) return true end
	if Run.legacy>0 then return false end
	if (Run.stats and pressedOnce(KEY_SELECT)) or (not Run.wasTouched and inside(113,1,94,26)) then
		local page=1
		for i,building in ipairs(buildings) do
			if STORE.stat+1==building then page=i end
		end
		changeRoom(page)
		Run.roomFrame=true
		return true
	end
	return false
end

-- Settle elapsed time at each spawn and boost boundary. Wrinklers sleep offline.
local function produce(dt)
	local remaining=dt
	while remaining>0 do
		local spawning=COOKIE.total>=1e9 and Run.base>0 and Run.attached<3 and not Run.confirm
		local span=spawning and math.min(remaining,Run.spawn) or remaining
		local boosted=math.min(span,Run.boost)
		local gross=Run.base*(span+2*boosted)
		for i,bank in ipairs(Run.banks) do
			if bank>=0 then Run.banks[i]=sanitizeNumber(bank+gross*0.05) end
		end
		earn(gross*(1-0.05*Run.attached))
		Run.boost=Run.boost-boosted
		remaining=remaining-span
		if spawning then
			Run.spawn=Run.spawn-span
			if Run.spawn<=0 then
				for i,bank in ipairs(Run.banks) do
					if bank<0 then Run.banks[i]=0 break end
				end
				Run.spawn=120
				updateRate()
			end
		end
		if boosted>0 and Run.boost==0 then updateRate() end
	end
end

local function advanceExtras(dt)
	growSugar(dt)
	Mini.advance(dt)
	Run.calendar=Run.calendar+dt
	if Run.calendar>=30 then
		Run.calendar=0
		checkSeason()
	end
	if Run.season>0 and Run.games.page==0 then
		if Run.eventLife>0 then
			Run.eventLife=math.max(0,Run.eventLife-dt)
		else
			Run.nextEvent=Run.nextEvent-dt
			if Run.nextEvent<=0 then Run.eventLife,Run.nextEvent=15,90 end
		end
	end
end

local slots={{93,183},{227,183},{227,53}}
local function payout(bank)
	return bank*(Run.permanent[5] and 2 or 1.5)
end
local function popWrinklers(slot)
	local reward=0
	for i,bank in ipairs(Run.banks) do
		if bank>=0 and (not slot or i==slot) then
			reward=reward+payout(bank)
			Run.banks[i]=-1
		end
	end
	updateRate()
	earn(reward)
	notifyPlayer("POPPED  "..formatRateCompact(reward),3)
end

local function collectEvent()
	local i=Run.season
	Run.eventLife=0
	Run.finds[i]=math.min(5,Run.finds[i]+1)
	local amount=math.max(25*getCursorTapAmount(),Run.base*60)
	earn(amount)
	refreshProduction()
	notifyPlayer(seasons[i][1].."  "..formatNumberCompact(amount),4)
end

local function hit(x,y,r)
	return (TOUCHx-x)^2+(TOUCHy-y)^2<=r*r
end

local function collectPickup()
	local touched=TOUCHx~=0 or TOUCHy~=0
	local first=touched and not Run.wasTouched
	Run.wasTouched=touched
	if not touched then Run.pickupTouch=false end
	if not first or Run.confirm then return end
	if Run.goldLife>0 and hit(Run.gx,Run.gy,29) then
		Run.goldLife=0
		Run.gold=Run.gold+1
		Run.boost=Run.permanent[4] and 45 or 30
		Run.noticeTime=0
		updateRate()
	elseif Run.eventLife>0 and hit(93,53,17) then
		collectEvent()
	else
		local slot
		for i,pos in ipairs(slots) do
			if Run.banks[i]>=0 and hit(pos[1],pos[2],17) then slot=i break end
		end
		if not slot then return end
		popWrinklers(slot)
	end
	Run.pickupTouch=true
	TOUCHYstatus="NOT PRESSED"
end

local function advance(dt)
	if dt<=0 then return end
	produce(dt)
	advanceExtras(dt)
	Run.played=Run.played+dt
	Run.autosave=Run.autosave+dt
	Run.noticeTime=math.max(0,Run.noticeTime-dt)
	if Run.games.page>0 then return end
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

local function legacyFields(fields,ascending)
	fields[67]=ascending and earnedPrestige(COOKIE.total) or Run.prestige
	fields[68]=Run.ascensions+(ascending and 1 or 0)
	local flags,levels={},{}
	for i=1,#permanent do flags[i]=Run.permanent[i] and "1" or "0" end
	fields[69]=table.concat(flags)
	fields[70],fields[71]=Run.lumps,Run.growth
	for i,c in ipairs(Run.buildings) do levels[i]=tostring(c.sugar) end
	fields[72]=table.concat(levels)
	for i=1,3 do fields[72+i]=Run.banks[i] end
	fields[76]=ascending and 120 or Run.spawn
	for i=1,4 do fields[76+i]=Run.finds[i] end
	if not ascending then return end
	-- Build the reset as a new save before mutating the live bakery.
	for _,i in ipairs({1,2,4,5,6,10,11,13,15,17}) do fields[i]=0 end
	for _,i in ipairs({7,8,9,12,14,16,18}) do fields[i]=-1 end
	for i=19,26 do fields[i],fields[i+8]=1,0 end
	fields[35],fields[36]=string.rep("0",#CURSOR_UPGRADES),1
	for i=42,64,2 do fields[i],fields[i+1]=0,1 end
end

local function validLegacy(f)
	if f[67]<0 or f[67]%1~=0 or f[67]>earnedPrestige(f[3]) then return false end
	if f[68]<0 or f[68]%1~=0 or f[68]>f[67] or (f[67]>0 and f[68]==0) then return false end
	local spent=0
	for i,p in ipairs(permanent) do
		if f[69]:sub(i,i)=="1" then spent=spent+p[2] end
	end
	if spent>f[67] or f[70]<0 or f[70]>1e9 or f[70]%1~=0 or f[71]>3 then return false end
	if (f[71]==-1)~=(f[3]<1e6) then return false end
	for i=73,75 do if f[i]~=-1 and f[3]<1e9 then return false end end
	if f[76]<=0 or f[76]>120 then return false end
	for i=77,80 do if f[i]<0 or f[i]>5 or f[i]%1~=0 then return false end end
	return true
end

local function restoreLegacy(f)
	Run.prestige,Run.ascensions=f[67],f[68]
	for i=1,#permanent do Run.permanent[i]=f[69]:sub(i,i)=="1" end
	Run.lumps,Run.growth=f[70],f[71]
	for i,c in ipairs(Run.buildings) do c.sugar=tonumber(f[72]:sub(i,i)) end
	for i=1,3 do Run.banks[i]=f[72+i] end
	Run.spawn=f[76]
	for i=1,4 do Run.finds[i]=f[76+i] end
end

-- Positions 1..36 mirror the original saves. The header and checksum distinguish
-- a damaged new save from an older record with fewer fields.
-- 42..65 store count and multiplier pairs. 66 stores achievement flags.
-- 67..80 store prestige, permanent perks, sugar, wrinklers and seasonal finds.
local function encode(stamp,ascending)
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
	legacyFields(fields,ascending)
	Mini.encode(fields,ascending)
	for i,v in ipairs(fields) do
		if type(v)=="number" then fields[i]=string.format("%.17g",v) end
	end
	local body="CC15#"..table.concat(fields,"#")
	return body.."#"..checksum(body)
end

local function decode(raw)
	if not raw then return nil end
	local prefix=raw:sub(1,5)
	local sizes={["CC12#"]=41,["CC13#"]=66,["CC14#"]=80,["CC15#"]=158}
	local legacy=not sizes[prefix]
	if not legacy then
		local body,hash=raw:match("^(.*)#(%d+)$")
		if not body or hash~=checksum(body) then return nil end
		raw=body:sub(6)
	end
	local f={}
	for v in (raw:gsub("#$","").."#"):gmatch("([^#]*)#") do
		if #f==68 then
			if #v~=#permanent or v:find("[^01]") then return nil end
			f[69]=v
		elseif #f==71 then
			if #v~=#catalog or v:find("[^0-9]") then return nil end
			f[72]=v
		elseif #f==65 then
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
	elseif #f~=sizes[prefix] then return nil end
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
	if f[67] and not validLegacy(f) then return nil end
	if f[81] then
		f.games=Mini.decode(f)
		if not f.games then return nil end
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

local function writeSave(ascending)
	local stamp=math.max(clockSeconds(),Run.stamp)
	local raw=encode(stamp,ascending)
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
		if f[67] then restoreLegacy(f) end
		if f.games then Run.games=f.games end
		loadCursorUpgrades(f[35])
		CURSOR_UPGRADE_INDEX=f[36] or 1
		CURSOR_SUBITEM_INDEX=0
		Run.stamp,Run.taps,Run.gold,Run.played,Run.away=f[37] or 0,f[38] or 0,f[39] or 0,f[40] or 0,f[41] or 0
	end
	refreshPrices()
	refreshProduction()
	restoreFacilities()
	local now=clockSeconds()
	if f and Run.stamp>0 and now>Run.stamp then
		if f[67] then growSugar(now-Run.stamp) end
		if f.games then Mini.grow(now-Run.stamp) end
		Run.credited=Run.base*((Run.permanent[3] and 0.5 or 0.25)+Mini.bonus(5))*math.min(now-Run.stamp,8*3600)
		earn(Run.credited)
		Run.away=sanitizeNumber(Run.away+Run.credited)
		checkGoals()
		if Run.credited>0 then notifyPlayer("AWAY  "..formatRateCompact(Run.credited),8) end
	end
	if f and path~=SAVE then notifyPlayer("SAVE RESTORED",6) end
	if f and (Run.credited>0 or not f.games or path~=SAVE or (now>Run.stamp and (Run.growth>=0 or Mini.unlocked(1) or Mini.unlocked(2)))) then save() end
	Timer.reset(timer)
	Run.lastTick=0
end

local function startBakery()
	TAP_POPUPS={}
	justcurrency=0
	CURSOR_SUBITEM_INDEX,CURSOR_UPGRADE_INDEX=0,1
	loadCursorUpgrades(nil)
	COOKIE={size=1,count=0,total=0}
	beginSession()
	continue()
end

local function ascend()
	Run.confirm=false
	if Run.attached>0 or earnedPrestige(COOKIE.total)<=Run.prestige or not save() then return end
	-- The first save checkpoints the old run. A successful rotation retains it as BAK.
	if not pcall(writeSave,true) then
		Run.saveFailed=true
		pcall(function()
			removeSlot(TMP)
			if not System.doesFileExist(SAVE) then moveSlot(BAK,SAVE) end
		end)
		return
	end
	startBakery()
	Run.stats,Run.legacy=true,2
	notifyPlayer("ASCENDED  LV "..Run.prestige,4)
end

local function buyPermanent()
	local i=Run.choice
	if Run.permanent[i] or chipsLeft()<permanent[i][2] then return end
	Run.permanent[i]=true
	if not save() then Run.permanent[i]=nil end
	refreshProduction()
end

local function tendSugar()
	local c=Run.buildings[Run.choice]
	local balance,growth,level=Run.lumps,Run.growth,c.sugar
	if pressedOnce(KEY_Y) and growth>=1 then
		local ripe=math.floor(growth)
		Run.lumps,Run.growth=balance+ripe,growth-ripe
	elseif pressedOnce(KEY_A) and level<9 and balance>=level+1 then
		Run.lumps,c.sugar=balance-level-1,level+1
	else return end
	if not save() then Run.lumps,Run.growth,c.sugar=balance,growth,level end
	refreshProduction()
end

local function legacyInput()
	if Run.confirm then
		if pressedOnce(KEY_B) then Run.confirm=false
		elseif pressedOnce(KEY_START) then ascend() end
		return
	end
	if pressedOnce(KEY_B) then Run.legacy=0 return end
	local page=Run.legacy
	if pressedOnce(KEY_DLEFT) or pressedOnce(KEY_DRIGHT) then
		Run.legacy=(page-1+(pressedOnce(KEY_DLEFT) and -1 or 1))%4+1
		Run.choice=Run.legacy==3 and STORE.stat+1 or 1
		return
	end
	local rows=page==2 and #permanent or (page==3 and #catalog or 1)
	if pressedOnce(KEY_DUP) then Run.choice=(Run.choice-2)%rows+1 return end
	if pressedOnce(KEY_DDOWN) then Run.choice=Run.choice%rows+1 return end
	if Run.readOnly then return end
	if (page==1 or page==4) and pressedOnce(KEY_Y) and Run.attached>0 then
		popWrinklers()
	elseif page==1 and pressedOnce(KEY_A) and Run.attached==0 and earnedPrestige(COOKIE.total)>Run.prestige then
		Run.confirm=true
		TOUCHYstatus="NOT PRESSED"
	elseif page==2 and pressedOnce(KEY_A) then buyPermanent()
	elseif page==3 then tendSugar() end
end

local function updateGame()
	local now=Timer.getTime(timer)
	advance((now-Run.lastTick)/1000)
	Run.lastTick=now
	if Run.autosave>=60 then
		if save() then notifyPlayer("SAVED",1.4) end
	end
	if Mini.input() then return end
	collectPickup()
	if Run.legacy>0 then
		legacyInput()
		return
	end
	if pressedOnce(KEY_B) then
		Run.stats=not Run.stats
		Run.page=0
		return
	end
	if Run.stats then
		if pressedOnce(KEY_START) then Run.legacy,Run.choice=1,1 return end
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
	if math.abs(STICKx)<40 then Run.stick=false
	elseif not Run.stick and math.abs(STICKx)>80 and math.abs(STICKx)>math.abs(STICKy) then
		move=STICKx<0 and -5 or 5
		Run.stick=true
	end
	if math.abs(STICKy)>20 and math.abs(STICKy)>math.abs(STICKx) then
		Run.preview=false
		Run.scroll=math.min(maxScroll(),math.max(0,Run.scroll-STICKy*0.05))
	end
	STORE.slide=STORE.slide>0 and math.max(0,STORE.slide-11) or math.min(0,STORE.slide+11)
	if move~=0 then
		local previous=STORE.stat
		STORE.stat=math.max(0,math.min(STORE.max,STORE.stat+move))
		STORE.slide=math.abs(move)==1 and (STORE.stat-previous)*22 or 0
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
local shimmer={}
for i=0,15 do shimmer[i]=Color.new(255,255,255,150+7*i) end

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

local themes={mint,Color.new(200,174,255),amber,Color.new(114,210,255)}
local dim=Color.new(62,69,96)
local tabs={"Garden","Magic","Temple","Market"}
local function tile(id,x,y)
	local offset=id-1
	Graphics.drawPartialImage(x-12,y-12,(offset%10)*24,math.floor(offset/10)*24,24,24,shop.MiniIcons)
end

local function card(x,y,w,h,selected)
	Graphics.fillRect(x,x+w-1,y,y+h-1,selected and themes[Run.games.page] or panel)
	if selected then Graphics.fillRect(x+2,x+w-3,y+2,y+h-3,dim) end
end

local function bar(x,y,w,f,color)
	Graphics.fillRect(x,x+w-1,y,y+4,dim)
	if f>0 then Graphics.fillRect(x,x+math.ceil(w*math.min(1,f))-1,y,y+4,color) end
end

local function detail(y,name,value,color)
	label(16,y,name,muted,175,false,0.67)
	label(384,y,value,color or white,192,true,0.72)
end

local function gardenInfo(g)
	local p=g.plots[g.plot]
	local kind=p and p.kind or g.seed
	local crop=crops[kind]
	local ready=0
	for i=1,9 do if g.plots[i] and g.plots[i].left==0 then ready=ready+1 end end
	tile(kind,27,88)
	label(47,88,crop[1],mint,168,false,0.86)
	label(384,88,g.harvests.." PICKED   "..ready.." RIPE",amber,165,true,0.63)
	detail(116,"PLOT "..g.plot,p and (p.left==0 and "READY" or "GROWING") or "EMPTY")
	local left=p and p.left or crop[2]
	local eta=math.ceil(left/(1+Mini.bonus(3)))
	detail(140,p and "READY IN" or "GROW TIME",string.format("%02dM %02dS",math.floor(eta/60),eta%60))
	bar(16,155,368,1-left/crop[2],mint)
	detail(178,p and "HARVEST" or "BASE HARVEST",formatNumberCompact(p and yieldFor(g,g.plot) or plantRate()*crop[4]))
	label(16,198,"10 PCT EXTRA PER DIFFERENT NEIGHBOR",muted,364,false,0.61)
end

local function magicInfo(g)
	local i=g.item
	local spell=spells[i]
	tile(i+6,27,91)
	label(47,91,spell[1],themes[2],308,false,0.81)
	label(16,121,spell[3],white,367,false,0.74)
	detail(151,"MANA  "..math.floor(g.mana).." OF 100","COST  "..spell[2])
	bar(16,166,368,g.mana/100,themes[2])
	local reason=spellBlock(g,i)
	if g.mana<spell[2] then
		reason="READY IN "..math.ceil((spell[2]-g.mana)*4/(1+Mini.bonus(4))).."S"
	end
	label(16,192,reason or "READY TO CAST",reason and amber or mint,246,false,0.69)
	label(384,192,g.casts.." CAST",muted,112,true,0.64)
end

local function templeInfo(g)
	local item=spirits[g.item]
	tile(10+g.item,27,89)
	label(47,89,item[1],amber,165,false,0.86)
	label(384,89,item[2].."  "..formatRateCompact(item[3]*strength[g.slot]).." PCT",mint,228,true,0.66)
	for i,id in ipairs(g.seats) do
		local y=91+i*31
		card(12,y-14,376,29,i==g.slot)
		label(21,y,"SLOT "..i,white,68,false,0.62)
		if id>0 then
			tile(10+id,112,y)
			label(133,y,spirits[id][1],white,111,false,0.67)
		else label(104,y,"EMPTY",muted,105,false,0.65) end
		label(377,y,math.floor(strength[i]*100).." PCT POWER",muted,124,true,0.59)
	end
end

local function marketInfo(g)
	local stock=g.market[g.item]
	local value=quote(g,g.item)
	local history=stock.prices
	label(15,85,goods[g.item][1],themes[4],155,false,0.8)
	label(384,85,"NEXT QUOTE  "..math.ceil(g.untilTick).."S",muted,195,true,0.64)
	Graphics.fillRect(14,386,102,159,panel)
	for j=1,3 do Graphics.fillRect(16,383,100+15*j,101+15*j,dim) end
	local mid=goods[g.item][2]
	local lastY=0
	for j,p in ipairs(history) do
		local x=25+(historySize-#history+j-1)*31
		local y=154-math.floor((p/mid-0.5)*30)
		local tint=(j==1 or p>=history[j-1]) and mint or red
		if j>1 then
			Graphics.fillRect(x-31,x, lastY-1,lastY+1,tint)
			Graphics.fillRect(x-1,x+1,math.min(lastY,y)-1,math.max(lastY,y)+1,tint)
		end
		Graphics.fillRect(x-2,x+2,y-2,y+2,tint)
		lastY=y
	end
	detail(176,"SHARE PRICE",formatNumberCompact(value))
	local net=stock.held*value-stock.paid
	detail(198,net<0 and "OPEN LOSS" or "OPEN PROFIT",formatNumberCompact(math.abs(net)),net<0 and red or mint)
end

local tips={"Y  SEED    D-PAD  PLOT    A  PLANT OR PICK","UP DOWN  SPELL    A  CAST",
	"LEFT RIGHT  SLOT    UP DOWN  SPIRIT","UP DOWN  STOCK    START  LOT    5 PCT BUY FEE"}
function Mini.drawTop()
	local g=Run.games
	local page=g.page
	Graphics.fillRect(0,399,0,239,ink)
	Graphics.drawPartialImage(0,0,0,(page-1)*68,400,68,shop.MiniScenes)
	label(14,20,rooms[page],themes[page],205,false,1.02)
	label(14,49,formatNumberCompact(COOKIE.count).." COOKIES",white,193,false,0.71)
	if not Mini.unlocked(page) then
		label(20,107,"BUY A "..catalog[buildings[page]][1],amber,355,false,0.89)
		label(20,141,"UNLOCK THIS GAME FOR THE RUN",white,357,false,0.68)
		label(20,179,"B  GO BACK",muted,354,false,0.64)
	elseif page==1 then gardenInfo(g)
	elseif page==2 then magicInfo(g)
	elseif page==3 then templeInfo(g)
	else marketInfo(g) end
	Graphics.fillRect(0,399,212,239,panel)
	local tip=Mini.unlocked(page) and tips[page] or "L AND R  SWITCH GAMES"
	if Run.readOnly then tip="SAVE UNREADABLE"
	elseif Run.saveFailed then tip="SAVE FAILED"
	elseif g.messageTime>0 then tip=g.message end
	label(12,226,tip,(Run.readOnly or Run.saveFailed) and red or themes[page],375,false,0.63)
end

local function gardenBoard(g)
	for i=1,9 do
		local x,y=8+(i-1)%3*56,44+math.floor((i-1)/3)*56
		card(x,y,52,52,i==g.plot)
		Graphics.drawPartialImage(x+4,y+4,0,48,44,44,shop.MiniIcons)
		local p=g.plots[i]
		if p then
			local ratio=1-p.left/crops[p.kind][2]
			tile(p.left==0 and p.kind or (ratio<0.5 and 4 or 5),x+26,y+23)
			bar(x+6,y+41,40,ratio,p.left==0 and amber or mint)
		else tile(6,x+26,y+25) end
	end
	for i,item in ipairs(crops) do
		local y=44+(i-1)*56
		card(184,y,128,52,g.seed==i)
		tile(i,201,y+25)
		label(217,y+15,item[1],white,89,false,0.61)
		label(217,y+35,formatNumberCompact(math.ceil(plantRate()*item[3])),amber,88,false,0.6)
	end
end

local function spellList(g)
	for i,item in ipairs(spells) do
		local y=43+(i-1)*33
		card(8,y,304,31,g.item==i)
		tile(i+6,27,y+15)
		label(46,y+15,item[1],white,193,false,0.67)
		label(301,y+15,tostring(item[2]),g.mana>=item[2] and mint or muted,51,true,0.69)
	end
	card(8,177,304,31,false)
	label(18,192,"A  CAST",themes[2],108,false,0.68)
	label(300,192,math.floor(g.mana).." MANA",white,143,true,0.65)
end

local function spiritBoard(g)
	for i,id in ipairs(g.seats) do
		local x=8+(i-1)*102
		card(x,44,100,48,g.slot==i)
		tile(id==0 and 6 or 10+id,x+21,68)
		label(x+39,68,"SLOT "..i,white,55,false,0.56)
	end
	for i,item in ipairs(spirits) do
		local x=8+(i-1)*61
		card(x,100,59,68,g.item==i)
		tile(10+i,x+29,123)
		label(x+5,150,item[1],white,49,false,0.54)
	end
	card(8,177,304,31,false)
	label(18,192,g.seats[g.slot]==g.item and "A  REMOVE" or "A  ASSIGN",amber,133,false,0.68)
	label(301,192,spirits[g.item][1],white,146,true,0.69)
end

local function orderBook(g)
	for i,item in ipairs(goods) do
		local y=43+(i-1)*34
		card(8,y,304,32,g.item==i)
		tile(15+i,27,y+16)
		label(45,y+16,item[1],white,90,false,0.64)
		label(217,y+16,formatNumberCompact(quote(g,i)),mint,82,true,0.62)
		label(302,y+16,"X"..g.market[i].held,white,68,true,0.64)
	end
	card(8,147,304,28,false)
	label(18,161,"START  LOT X"..g.lot,themes[4],154,false,0.63)
	label(302,161,"MAX 100",muted,110,true,0.59)
	local amount=quote(g,g.item)*g.lot
	card(8,178,149,30,false)
	card(163,178,149,30,false)
	label(14,193,"A BUY  "..formatNumberCompact(math.ceil(amount*1.05)),mint,137,false,0.63)
	label(169,193,"Y SELL  "..formatNumberCompact(amount),amber,137,false,0.63)
end

function Mini.drawBottom()
	local g=Run.games
	Graphics.fillRect(0,319,0,239,ink)
	for i,name in ipairs(tabs) do
		local x=(i-1)*80
		card(x+1,2,78,35,i==g.page)
		label(x+8,19,name,i==g.page and white or muted,65,false,0.6)
	end
	if not Mini.unlocked(g.page) then
		local building=buildings[g.page]
		local names={"Grow and harvest crops","Spend mana on spells","Assign passive bonuses","Trade three ingredients"}
		Graphics.drawImageExtended(160,91,50*(building-2),0,50,50,0,1.4,1.4,shop.ObjectsSheet)
		label(22,151,names[g.page],themes[g.page],274,false,0.7)
		label(22,183,"PRICE  "..formatNumberCompact(catalog[building][2]),white,274,false,0.65)
	elseif g.page==1 then gardenBoard(g)
	elseif g.page==2 then spellList(g)
	elseif g.page==3 then spiritBoard(g)
	else orderBook(g) end
	label(9,226,"L R  GAMES",muted,97,false,0.55)
	label(225,226,formatRateCompact(CpS).." CPS",white,111,true,0.56)
	label(310,226,"B BACK",mint,64,true,0.64)
end

local function drawSplash()
	-- Shift the port credit up, keeping both credits under the same fade.
	Graphics.fillRect(0,400,0,240,white)
	Graphics.drawPartialImage(0,0,0,34,400,206,titlecreckeryop)
	Graphics.drawImage(40,132,slopbrewCredit)
	Graphics.fillRect(0,400,0,240,Color.new(0,0,0,rota))
end

local function statRow(row,title,value)
	local y=52+row*24
	if row%2==0 then Graphics.fillRect(12,388,y-11,y+11,panel) end
	label(22,y,title,muted,186,false,0.69)
	label(378,y,value,white,163,true)
end

-- Icons 1..4 are legacy rewards. 5..8 mark annual events.
local function icon(i,x,y)
	Graphics.drawPartialImage(x-16,y-16,(i-1)*32,0,32,32,shop.Endgame)
end

local function drawPickups()
	for i,pos in ipairs(slots) do
		if Run.banks[i]>=0 then
			icon(4,pos[1],pos[2]+math.floor(1.5*math.sin(4*Run.played+i)))
		end
	end
	if Run.eventLife>0 then
		icon(4+Run.season,93,53)
		Graphics.fillRect(79,107,70,73,ink)
		Graphics.fillRect(79,79+math.ceil(28*Run.eventLife/15),70,73,mint)
	end
end

local function footer(hint)
	Graphics.fillRect(0,400,209,240,panel)
	label(13,224,Run.readOnly and "SAVE UNREADABLE" or hint,Run.readOnly and red or mint,294,false,0.62)
	label(387,224,Run.confirm and "B CANCEL" or "B BACK",white,74,true,0.61)
end

local function meter(y,progress)
	Graphics.fillRect(18,382,y,y+5,panel)
	if progress>0 then Graphics.fillRect(18,18+math.ceil(364*math.min(1,progress)),y,y+5,amber) end
end

local function drawAscension()
	local level=earnedPrestige(COOKIE.total)
	local gain=level-Run.prestige
	if Run.confirm then
		label(20,61,"START A NEW BAKERY",amber,355,false,0.9)
		label(20,92,"RESET COOKIES AND BUILDINGS",white,355,false,0.72)
		label(20,114,"RESET SHOP  PERKS AND MINIGAMES",white,355,false,0.72)
		label(20,146,"KEEP STATS  MILK  LUMPS AND LEVELS",mint,355,false,0.66)
		label(20,167,"KEEP PERMANENT AND EVENT BONUSES",mint,355,false,0.66)
		label(20,192,"GAIN "..gain.." PRESTIGE AND "..gain..(gain==1 and " CHIP" or " CHIPS"),amber,355,false,0.7)
		footer("START  CONFIRM ASCENSION")
		return
	end
	statRow(0,"PRESTIGE LEVEL",tostring(Run.prestige))
	statRow(1,"CHIPS TO SPEND",tostring(chipsLeft()))
	statRow(2,"ASCENSIONS",tostring(Run.ascensions))
	statRow(3,"LIFETIME BAKED",formatNumberCompact(COOKIE.total))
	local nextCost=prestigeCost(level+1)
	statRow(4,"NEXT LEVEL",level==prestigeCap and "MAX" or formatNumberCompact(nextCost))
	meter(164,level==prestigeCap and 1 or COOKIE.total/nextCost)
	label(18,189,"EACH LEVEL ADDS 1 PERCENT CPS",muted,360,false,0.62)
	if Run.attached>0 and gain>0 then footer("Y  POP WRINKLERS FIRST")
	elseif gain>0 then footer("A  REVIEW ASCENSION   GAIN "..gain)
	else footer("RIGHT  PERMANENT UPGRADES") end
end

local function drawPermanent()
	label(18,53,"CHIPS  "..chipsLeft(),amber,170,false,0.72)
	label(382,53,"UP DOWN  CHOOSE",muted,180,true,0.6)
	for i,p in ipairs(permanent) do
		local y=51+i*21
		local active=i==Run.choice
		if active then Graphics.fillRect(12,388,y-10,y+10,panel) end
		if active then Graphics.fillRect(12,15,y-10,y+10,mint) end
		label(23,y,p[1],active and mint or white,218,false,0.66)
		label(378,y,Run.permanent[i] and "OWNED" or tostring(p[2]),Run.permanent[i] and mint or amber,110,true,0.66)
	end
	local item=permanent[Run.choice]
	label(18,197,item[3],white,365,false,0.61)
	footer(Run.permanent[Run.choice] and "PERMANENTLY OWNED" or
		(chipsLeft()>=item[2] and "A  BUY FOR "..item[2] or "NEED "..item[2]..(item[2]==1 and " CHIP" or " CHIPS")))
end

local function drawSugar()
	local c=Run.buildings[Run.choice]
	local ripe=math.max(0,math.floor(Run.growth))
	statRow(0,"SUGAR LUMPS",tostring(Run.lumps))
	local seconds=math.ceil((1-Run.growth+ripe)*lumpPeriod())
	local minutes=math.ceil(seconds/60)
	local eta=string.format("%02dH %02dM",math.floor(minutes/60),minutes%60)
	statRow(1,"NEXT LUMP",Run.growth<0 and "BAKE 1 MILLION" or (ripe==3 and "FULL" or eta))
	meter(92,ripe==3 and 1 or math.max(0,Run.growth-ripe))
	label(18,115,"UP DOWN  CHOOSE A BUILDING",muted,360,false,0.61)
	statRow(4,c.name,"LEVEL "..c.sugar)
	statRow(5,"PERMANENT CPS",string.format("X%.1f",1+c.sugar*0.1))
	label(20,193,c.sugar==9 and "MAX LEVEL" or "NEXT LEVEL COST  "..(c.sugar+1),amber,360,false,0.65)
	footer("Y  HARVEST "..ripe.."     A  LEVEL UP")
end

local function drawEvents()
	local bank=0
	for _,n in ipairs(Run.banks) do if n>=0 then bank=bank+payout(n) end end
	for i,s in ipairs(seasons) do
		local y=57+(i-1)*35
		if Run.season==i then Graphics.fillRect(10,390,y-17,y+16,panel) end
		icon(4+i,30,y)
		label(52,y,s[1],Run.season==i and mint or white,140,false,0.62)
		label(202,y,s[5],muted,92,false,0.57)
		label(382,y,Run.finds[i]==5 and "EARNED" or Run.finds[i].." OF 5",amber,72,true,0.62)
	end
	label(15,191,Run.attached.." WRINKLERS",white,145,false,0.65)
	local hint=COOKIE.total<1e9 and "BAKE 1 BILLION" or (Run.attached==0 and (Run.base>0 and "NEXT  "..math.ceil(Run.spawn).."S" or "NEEDS ACTIVE CPS") or "Y  POP  "..formatRateCompact(bank))
	label(385,191,hint,mint,209,true,0.62)
	footer("5 FINDS  EARN 5 PERCENT CPS")
end

local pageNames={"Ascension","Permanent upgrades","Sugar lumps","Seasonal events"}
local function drawLegacy()
	Graphics.fillRect(0,400,0,240,ink)
	icon(Run.legacy,24,20)
	label(48,20,pageNames[Run.legacy],amber,235,false,0.76)
	if not Run.confirm then label(386,20,"D-PAD  "..Run.legacy.." OF 4",muted,99,true,0.6) end
	if Run.legacy==1 then drawAscension()
	elseif Run.legacy==2 then drawPermanent()
	elseif Run.legacy==3 then drawSugar()
	else drawEvents() end
end

local function drawStats()
	if Run.legacy>0 then drawLegacy() return end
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

local function drawGolden()
	local x,y=Run.gx,Run.gy
	-- Keep the cookie fixed on the touch target. Only the glints pulse.
	local pulse=math.floor(8+7.5*math.sin(Run.played*5))
	Graphics.drawPartialImage(x-32,y-32,0,0,64,64,goldenCookie)
	Graphics.drawPartialImage(x-32,y-32,0,64,64,64,goldenCookie,shimmer[pulse])
	Graphics.fillRect(x-20,x+20,y+28,y+31,ink)
	Graphics.fillRect(x-20,x-20+math.ceil(40*Run.goldLife/14),y+28,y+31,amber)
end

local function drawHud()
	Graphics.fillRect(0,320,0,26,shade)
	label(9,13,Run.stats and "B  BACK" or "B  STATS",white,111,false,0.67)
	local caption="START  X"..Run.bulk
	if Run.confirm then caption="START  CONFIRM"
	elseif Run.legacy>0 then caption="LEFT RIGHT  PAGES"
	elseif Run.stats then caption="START  LEGACY"
	elseif status=="SELL menu" then caption="SELL  X1"
	elseif CURSOR_SUBITEM_INDEX>0 then caption="UPGRADE  "..CURSOR_SUBITEM_INDEX end
	if Run.legacy==0 then
		Graphics.fillRect(113,206,1,25,panel)
		label(126,13,"GAMES",mint,71,false,0.68)
	end
	label(311,13,caption,amber,Run.legacy==0 and 98 or 181,true,0.68)
	if Run.confirm then return end
	drawPickups()
	if Run.goldLife>0 then drawGolden() end
	local notice,color
	if Run.readOnly then notice,color="SAVE UNREADABLE",red
	elseif Run.saveFailed then notice,color="SAVE FAILED",red
	elseif Run.boost>0 then notice,color="X3 CPS  X5 TAP   "..math.ceil(Run.boost).."S",amber
	elseif Run.goldLife>0 then notice,color="TAP THE GOLD",amber
	elseif Run.noticeTime>0 then notice,color=Run.notice,mint
	elseif Run.eventLife>0 then notice,color=seasons[Run.season][1].."  TAP",amber
	elseif Run.growth>=1 and not Run.stats then notice,color="SUGAR READY  B THEN START",mint
	elseif Run.legacy==3 and Run.growth>=1 then notice,color="Y  HARVEST SUGAR",mint
	elseif Run.attached>0 then notice,color="TAP WRINKLERS TO POP",amber end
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
-- The first eight buttons and seven non-cursor facilities use the original
-- sheets. ExtraScenes and ExtraBuildings follow the remaining catalog order.
local function drawFacility(i,y,preview)
	local c=Run.buildings[i]
	local classic=i<=8
	local row=classic and i-2 or i-9
	Graphics.drawPartialImage(0,y,0,71*row,241,71,classic and shop.BackgroundSprites or shop.ExtraScenes)
	local count=preview and math.max(1,c.count) or c.count
	if count==0 then
		Graphics.drawImage(81,y+17,shop.allsoldbanner)
		return
	end
	local start,spacing,limit=10,55,4
	if i==2 then start,spacing,limit=2,40,6 end
	for n=0,math.min(count,limit)-1 do
		local x=start+n*spacing
		if classic then
			Graphics.drawPartialImage(x,y+8,50*row,0,50,50,shop.ObjectsSheet)
		else
			Graphics.drawPartialImage(x,y+8,0,50*row,50,50,shop.ExtraBuildings)
		end
	end
end

local function drawFacilities(selected)
	Graphics.drawImage(0,65,shop.backgroundtop)
	if Run.preview then
		drawFacility(selected,65,true)
		local c=Run.buildings[selected]
		Graphics.fillRect(0,240,136,196,shade)
		label(6,146,c.name,amber,151,false,0.72)
		label(235,146,"X"..c.upgrade,white,65,true,0.65)
		label(6,166,"EACH  "..formatRateCompact(c.rate*Run.multiplier).." CPS",white,227,false,0.65)
		label(6,185,"TOTAL  "..formatRateCompact(c.count*c.rate*Run.multiplier).." CPS",mint,227,false,0.65)
	else
		local first=math.floor(Run.scroll/71)+1
		for n=first,math.min(first+2,#Run.facilities) do
			local y=65+(n-1)*71-math.floor(Run.scroll)
			if y<196 then drawFacility(Run.facilities[n],y,false) end
		end
	end
end

local function extraIcon(i,x,y,scale,tint)
	Graphics.drawImageExtended(x,y,0,(i-9)*50,50,50,0,scale,scale,shop.ExtraBuildings,tint)
end

local function perkIcon(x,y,size)
	local icon=CURSOR_UPGRADE_ICONS[CURSOR_SUBITEM_INDEX] or cursor
	local w,h=Graphics.getImageWidth(icon),Graphics.getImageHeight(icon)
	local scale=size/math.max(w,h)
	Graphics.drawImageExtended(x,y,0,0,w,h,0,scale,scale,icon)
end

local function drawButton(i,y,selling)
	local c=Run.buildings[i]
	local visible=c.count>0 or COOKIE.total>=catalog[i][2] or COOKIE.count>=catalog[i][2]
	local active=(selling and c.count>0) or (not selling and COOKIE.count>=c.price)
	local perk=i==1 and CURSOR_SUBITEM_INDEX>0
	if perk then
		visible=true
		active=isCursorUpgradeBuyable(getCurrentCursorUpgrade())
	end
	local tint=active and white or Shade
	if i<=8 then
		Graphics.drawPartialImage(250,y,visible and 150 or 0,(i-1)*33,150,33,shop.ButtonsSheet,tint)
	else
		-- Extend the empty stone edge of the Cursor button behind each new label.
		Graphics.drawImageExtended(325,y+16.5,270,0,30,33,0,5,1,shop.ButtonsSheet,tint)
		extraIcon(i,266,y+16,0.66,visible and tint or black)
		if visible then
			label(283,y+16,c.name,tint,102,false,0.93)
		else
			Graphics.drawPartialImage(303,y,53,0,50,33,shop.ButtonsSheet,tint)
		end
	end
	if perk then
		Graphics.fillRect(254,280,y+4,y+28,shade)
		perkIcon(267,y+16,24)
	end
	if (selling and active) or (perk and getCurrentCursorUpgrade().bought) then
		Graphics.drawImage(250,y,shop.sellborder)
	end
end

local function drawUpgrade(i,selling)
	local c=Run.buildings[i]
	if CURSOR_SUBITEM_INDEX>0 then
		local up=getCurrentCursorUpgrade()
		local split=#up.name>18 and up.name:sub(1,17):match("^.*() ")
		if split then
			label(254,46,up.name:sub(1,split-1),white,142,false,0.56)
			label(254,58,up.name:sub(split+1),white,142,false,0.56)
		else
			label(254,50,up.name,white,142,false,0.67)
		end
		local hint="A  BUY"
		if up.bought then hint="OWNED"
		elseif selling then hint="BUY MODE ONLY"
		elseif c.count<up.unlock then hint="NEED "..up.unlock.." CURSORS"
		elseif not isCursorUpgradeUnlocked(up) then hint="NEED 1000 FINGERS"
		elseif up.kind=="DOUBLE" then hint="X2 CLICK AND CPS"
		elseif up.kind=="FINGER_BASE" then hint="0.1 PER NONCURSOR"
		else hint="FINGERS X"..up.mult end
		label(254,split and 72 or 69,hint,amber,142,false,0.61)
		return
	end
	if i<=8 then
		Graphics.drawPartialImage(256,47,(i-1)*24,math.min(c.level,4)*24,24,24,shop.icons)
	else
		extraIcon(i,268,59,0.50,white)
	end
	local unlocked=c.need and c.avupgrade>c.level
	local ready=unlocked and not selling and COOKIE.count>=c.cost
	Graphics.drawImage(250,41,ready and shop.frameupgrade or shop.frameupgrade2)
	local title,hint,color="X"..c.upgrade,"MAX",mint
	if selling then hint,color="SELL X1",white
	elseif unlocked then
		title,hint,color="Y  X2",formatNumberCompact(c.cost),ready and green or red
	elseif c.need then hint,color="NEED "..c.need,muted end
	label(291,49,title,white,105,false,0.8)
	label(291,69,hint,color,105,false,0.79)
end

local function drawShop()
	local selected=STORE.stat+1
	local c=Run.buildings[selected]
	local selling=status=="SELL menu"
	drawFacilities(selected)
	for i=math.max(1,selected-2),math.min(#catalog,selected+3) do
		local y=86+33*(i-selected)+STORE.slide
		if y>53 and y<183 then drawButton(i,y,selling) end
	end
	if pressedOnce(KEY_A) then Graphics.drawImage(250,86,shop.pressed) end
	Graphics.drawImage(0,0,shop.storehead)
	if selling then Graphics.drawImage(250,86,shop.frameus) end
	gpu_drawtext(265,187,"BUY",selling and gray or white)
	gpu_drawtext(332,187,"SELL",selling and white or gray)
	gpu_drawtext(290,5,"STORE",white)
	drawUpgrade(selected,selling)
	label(6,16,formatNumberCompact(COOKIE.count).." COOKIES",white,230,false,0.88)
	label(6,41,"CPS  "..formatRateCompact(CpS),Run.boost>0 and amber or white,230)

	gpu_drawtext(5,204,string.format("%d:%02d",Th,Tm),blue)
	for n=1,math.min(batterylevel,5) do
		Graphics.fillRect(7+4*(n-1),10+4*(n-1),227,235,BatteryColor)
	end
	local price=selling and c.sellprice or c.price
	local owned="# "..c.count
	if CURSOR_SUBITEM_INDEX>0 then
		local up=getCurrentCursorUpgrade()
		owned=up.bought and "BOUGHT" or ("UP "..CURSOR_SUBITEM_INDEX)
		price=(up.bought or selling) and 0 or up.price
	end
	label(125,216,owned,white,110,false,0.87)
	label(254,228,formatNumberCompact(math.ceil(price)),selling and blue or (COOKIE.count>=price and green or red),141,false,0.82)
	if Run.flashUntil and Run.played<Run.flashUntil then
		label(38,232,"EARNED  "..Run.lastAward,amber,198,false,0.54)
	else
		label(38,232,string.format("MILK X%.2f",Run.milk),mint,108,false,0.56)
		if Run.prestige>0 then label(232,232,"LV "..Run.prestige,amber,84,true,0.56)
		elseif COOKIE.total>=1e12 then label(232,232,"B  START",amber,84,true,0.56) end
	end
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
		if not Run.confirm and not Run.roomFrame then
			alternativeclick()
			if not Run.pickupTouch then TOUCHCHECK() end
		end
		checkGoals()
		Graphics.initBlend(TOP_SCREEN)
		if Run.games.page>0 then Mini.drawTop()
		elseif Run.stats then drawStats() else drawShop() end
		Graphics.termBlend()
		Graphics.initBlend(BOTTOM_SCREEN)
		if Run.games.page>0 then
			Mini.drawBottom()
		else
			Graphics.drawImage(0, 0, BackgroundBottom)
			Graphics.drawRotateImage(160, 120, Shine, SHINE.rot)
			Graphics.drawRotateImage(160, 120, Shine, -SHINE.rot)
			Graphics.drawImageExtended(160, 120, 0, 0, 128, 128 ,0, COOKIE.size,COOKIE.size, Cookie)
			drawTapPopups()
			Graphics.drawImage(0, 0, Gradient)
			if not Run.confirm and not Run.pickupTouch then ScreenButton(250,205,1,"MENU1") end
			Cursor()
			drawHud()
		end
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
		drawSplash()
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
		label(390,229,"VER: "..version,white,140,true,0.82)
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
			startBakery()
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
		label(22,20,"CONTROLS  V"..version,amber,174)
		label(378,20,"B SELECT  GAMES",mint,166,true,0.64)
		statRow(0,"TAP COOKIE","TOUCH  X  L  R")
		statRow(1,"SELECT BUILDING","UP  DOWN")
		statRow(2,"PAD UP DOWN","SCROLL SCENES")
		statRow(3,"PAD LEFT RIGHT","SKIP FIVE")
		statRow(4,"A  BUY OR SELL","SELECT  MODE")
		statRow(5,"BATCH SIZE","START")
		statRow(6,"UPGRADE","Y")
		statRow(7,"B  STATS","START  LEGACY")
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
