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

COOKIE = {size=1,count=0,total=0,tableone={},tabletwo={},upgrade=1}
GRANDMA = {price = 100,count=0,currency = -1,name="???",tableone={},tabletwo={},upgrade=1}
CURSOR = {price = 15,count=0,rot=0,speed=0.008,currency = -1,name="???",tableone={},tabletwo={},upgrade=1}
FARM = {price = 1000,count=0,currency = -1,name="???",tableone={},tabletwo={},upgrade=1}
MINE = {price = 12000,count=0,random={},currency = -1,name="???",tableone={},tabletwo={},upgrade=1}
FACTORY = {price = 130000,count=0,currency = -1,name="???",tableone={},tabletwo={},upgrade=1}
BANK = {price = 1400000,count=0,currency = -1,name="???",tableone={},tabletwo={},upgrade=1}
TEMPLE = {price = 20000000,count=0,currency = -1,name="???",tableone={},tabletwo={},upgrade=1}
WIZARDTWR = {price = 330000000,count=0,currency = -1,name="???",tableone={},tabletwo={},upgrade=1}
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
NowPrice = 0
Abig = nil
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
function UPGRADEMENU(a,num,price,levelofup)
	if STORE.stat == num then
		gpu_drawtext(291,40,"x2",white)
		Graphics.drawPartialImage(256, 47, 0+num*24, 0+levelofup*24, 24, 24, icons)
		if COOKIE.count<price then
			Graphics.drawImage(250, 41, frameupgrade2)
			gpu_drawtext(291,58,formatNumberCompact(price),red)
			elseif COOKIE.count>=price then
			Graphics.drawImage(250, 41, frameupgrade)
			gpu_drawtext(291,58,formatNumberCompact(price),green)
		end
		NowPrice = price
		Abig = a
	end
end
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
BackgroundTop = Graphics.loadImage(System.currentDirectory().."data/backgroundtop.png")
BackgroundBottom = Graphics.loadImage(System.currentDirectory().."data/backgroundbottom.png")
BackgroundTop1 = Graphics.loadImage(System.currentDirectory().."data/backgroundtop1.png")
allsoldbanner = Graphics.loadImage(System.currentDirectory().."data/allsoldbanner.png")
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
frameus = Graphics.loadImage(System.currentDirectory().."data/frameus.png")
cookieshower = Graphics.loadImage(System.currentDirectory().."data/cookieShower1.png")
sellborder = Graphics.loadImage(System.currentDirectory().."data/sellborder.png")
icons = Graphics.loadImage(System.currentDirectory().."data/icons.png")
frameupgrade = Graphics.loadImage(System.currentDirectory().."data/frameupgrade.png")
frameupgrade2 = Graphics.loadImage(System.currentDirectory().."data/frameupgrade2.png")
controls = Graphics.loadImage(System.currentDirectory().."data/controls.png")
SAVESYSTEM = 0
cookieshowery = 0
backx=0
backy=0
rota=255
rotanum = 0
version="1.2"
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
	StoreHead = Graphics.loadImage(System.currentDirectory().."data/storehead.png")
	ButtonsSheet = Graphics.loadImage(System.currentDirectory().."data/ButtonsSheet.png")
	pressed = Graphics.loadImage(System.currentDirectory().."data/pressed.png")
	favicon = Graphics.loadImage(System.currentDirectory().."data/favicon.png")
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
STORE={x = 250,y = 86,stat = 0,max = 7}
Shade=Color.new(250,250,250,100)
CpS=0
CpSCursor=0
BACK={x=0,y=64}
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
	Graphics.freeImage(StoreHead)
	Graphics.freeImage(ButtonsSheet)
	Graphics.freeImage(pressed)
	Graphics.freeImage(favicon)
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
	return GRANDMA.count + FARM.count + MINE.count + FACTORY.count + BANK.count + TEMPLE.count + WIZARDTWR.count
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
			CURSOR_FINGER_MULT = 1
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
	Run.taps=Run.taps+1
	COOKIE.count = COOKIE.count + amount
	COOKIE.total = COOKIE.total + amount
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
function BUFF(a,num,quan,b,k)
	local c = a
	if c.count<=quan and c.count>0 then
		for i=1, c.count do
			if i<=quan then
				Graphics.drawPartialImage(b+k*(i-1),12+BACK.y+71*c.currency-4, num, 0, 50, 50, ObjectsSheet)
			end
		end
		elseif c.count>quan then
		for i=1,quan do
			Graphics.drawPartialImage(b+k*(i-1),12+BACK.y+71*c.currency-4, num, 0, 50, 50, ObjectsSheet)
		end
		elseif c.count==0 then
		Graphics.drawImage(81,17+BACK.y+71*c.currency,allsoldbanner)
	end
end
function BUYMENU(a,num,high)
	local c = a
	if status=="BUY menu" and COOKIE.count >= c.price  then
		Graphics.drawPartialImage(STORE.x, STORE.y+high, 150, high, 150, 33, ButtonsSheet)
		elseif status=="SELL menu" and c.count>0 then
		Graphics.drawPartialImage(STORE.x, STORE.y+high, 150, high, 150, 33, ButtonsSheet)
		Graphics.drawImage(STORE.x, STORE.y+high,sellborder)
		elseif COOKIE.total >= num and COOKIE.count<c.price or (status=="SELL menu" and c.count==0 and COOKIE.total > num) then
		Graphics.drawPartialImage(STORE.x, STORE.y+high, 150, high, 150, 33, ButtonsSheet,Shade)
		elseif COOKIE.total < num then
		Graphics.drawPartialImage(STORE.x, STORE.y+high, 0, high, 150, 33, ButtonsSheet,Shade)
	end
end
function drawCursorSubitemInStore()
	if CURSOR_SUBITEM_INDEX <= 0 then return end
	local up = CURSOR_UPGRADES[CURSOR_SUBITEM_INDEX]
	if up == nil then return end
	local rowY = STORE.y
	local canBuy = isCursorUpgradeBuyable(up)
	if canBuy then
		Graphics.drawPartialImage(STORE.x, rowY, 150, 0, 150, 33, ButtonsSheet)
	else
		Graphics.drawPartialImage(STORE.x, rowY, 150, 0, 150, 33, ButtonsSheet,Shade)
	end
	if up.bought then
		Graphics.drawImage(STORE.x, rowY, sellborder)
	end
	local upIcon = CURSOR_UPGRADE_ICONS[CURSOR_SUBITEM_INDEX]
	if upIcon == nil then upIcon = cursor end
	local iconW = Graphics.getImageWidth(upIcon)
	local iconH = Graphics.getImageHeight(upIcon)
	local scale = 1
	if iconW > 0 and iconH > 0 then
		local maxSide = iconW
		if iconH > maxSide then maxSide = iconH end
		scale = 24 / maxSide
	end
	Graphics.fillRect(STORE.x+4, STORE.x+30, rowY+4, rowY+28, Color.new(20,20,20,180))
	Graphics.drawImageExtended(STORE.x+17, rowY+16, 0, 0, iconW, iconH, 0, scale, scale, upIcon)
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

local prices = {15,100,1000,12000,130000,1400000,20000000,330000000}
local rates = {0,1,8,47,260,1400,7800,44000}
local function beginSession()
	Run = {buildings={CURSOR,GRANDMA,FARM,MINE,FACTORY,BANK,TEMPLE,WIZARDTWR},
		taps=0,gold=0,played=0,away=0,credited=0,stamp=0,bulk=1,stats=false,
		autosave=0,boost=0,nextGold=math.random(35,55),goldLife=0,noticeTime=0}
	STORE.stat,STORE.y,BACK.y=0,86,62
	status="BUY menu"
	TOUCHYstatus="NOT PRESSED"
end

local function refreshPrices()
	for i,c in ipairs(Run.buildings) do
		local unit=prices[i]*1.15^c.count
		c.price=Run.bulk==1 and unit or unit*((1.15^Run.bulk-1)/0.15)
		c.sellprice=c.count>0 and math.ceil(prices[i]*1.15^(c.count-1)/2) or 0
	end
end

function refreshProduction()
	local cps=getCursorPerCursorCps()*CURSOR.count
	for i=2,8 do
		local c=Run.buildings[i]
		cps=cps+rates[i]*c.count*c.upgrade
	end
	Run.base=sanitizeNumber(cps)
	CpS=Run.base*(Run.boost>0 and 3 or 1)
end

local function trade()
	if not pressedOnce(KEY_A) or CURSOR_SUBITEM_INDEX>0 then return end
	local c=Run.buildings[STORE.stat+1]
	if status=="BUY menu" then
		if COOKIE.count<c.price then return end
		COOKIE.count=COOKIE.count-c.price
		c.count=c.count+Run.bulk
		if c.currency==-1 and STORE.stat>0 then
			c.currency=justcurrency
			justcurrency=justcurrency+1
		end
	else
		if c.count<1 then return end
		c.count=c.count-1
		COOKIE.count=COOKIE.count+c.sellprice
	end
	refreshPrices()
	refreshProduction()
	Graphics.drawImage(STORE.x,STORE.y+33*STORE.stat,pressed)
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
local function encode(stamp)
	local fields={COOKIE.count,GRANDMA.count,COOKIE.total,CURSOR.count,FARM.count,MINE.count,
		GRANDMA.currency,FARM.currency,MINE.currency,justcurrency,
		FACTORY.count,FACTORY.currency,BANK.count,BANK.currency,
		TEMPLE.count,TEMPLE.currency,WIZARDTWR.count,WIZARDTWR.currency}
	for i,c in ipairs(Run.buildings) do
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
	for i,v in ipairs(fields) do
		if type(v)=="number" then fields[i]=string.format("%.17g",v) end
	end
	local body="CC12#"..table.concat(fields,"#")
	return body.."#"..checksum(body)
end

local function decode(raw)
	if not raw then return nil end
	local legacy=raw:sub(1,5)~="CC12#"
	if not legacy then
		local body,hash=raw:match("^(.*)#(%d+)$")
		if not body or hash~=checksum(body) then return nil end
		raw=body:sub(6)
	end
	local f={}
	for v in (raw:gsub("#$","").."#"):gmatch("([^#]*)#") do
		if #f==34 then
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
	elseif #f~=41 then return nil end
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
	for i=37,#f do if f[i]<0 then return nil end end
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
		for i,c in ipairs(Run.buildings) do c.upgrade,c.avupgrade=f[18+i],f[26+i] end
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
		Run.away=Run.away+Run.credited
		if Run.credited>0 then notifyPlayer("AWAY  "..formatRateCompact(Run.credited),8) end
	end
	if f and path~=SAVE then notifyPlayer("SAVE RESTORED",6) end
	if f and (Run.credited>0 or not f[37] or path~=SAVE) then save() end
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
	if pressedOnce(KEY_B) then
		Run.stats=not Run.stats
		Abig=nil
	end
	if not Run.stats and pressedOnce(KEY_SELECT) then
		status=status=="BUY menu" and "SELL menu" or "BUY menu"
		Abig=nil
	end
	if not Run.stats and status=="BUY menu" and CURSOR_SUBITEM_INDEX==0 and pressedOnce(KEY_START) then
		Run.bulk=Run.bulk==1 and 10 or (Run.bulk==10 and 100 or 1)
		refreshPrices()
	end
	collectGold()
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
	label(29,20,"BAKERY STATS",amber,235,false,0.92)
	label(381,20,"B  BACK",mint,94,true,0.64)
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
	local caption="START  X"..Run.bulk
	if Run.stats then caption="LIVE"
	elseif status=="SELL menu" then caption="SELL  X1"
	elseif CURSOR_SUBITEM_INDEX>0 then caption="UPGRADE  "..CURSOR_SUBITEM_INDEX end
	label(311,13,caption,amber,181,true,0.68)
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
function COUNTING(a,num)
	local c = a
	if STORE.stat==num then
		if num==0 and CURSOR_SUBITEM_INDEX>0 then
			local up = CURSOR_UPGRADES[CURSOR_SUBITEM_INDEX]
			if up ~= nil then
				if up.bought then
					gpu_drawtext(125,210,"BOUGHT", blue)
				elseif not isCursorUpgradeUnlocked(up) then
					gpu_drawtext(125,210,"LOCKED", red)
				else
					gpu_drawtext(125,210,"UP "..CURSOR_SUBITEM_INDEX, white)
				end
				if status=="BUY menu" then
					Price = up.price
				else
					Price = 0
				end
			end
		else
			gpu_drawtext(125,210,"# "..c.count, white)
			if status=="BUY menu" then
				Price = c.price
				elseif status=="SELL menu" then
				Price = c.sellprice
			end
		end
	end
end
local function drawShop()
	Graphics.drawImage(0, 65, BackgroundTop)
	if STORE.y>=86-32 then
		BUYMENU(CURSOR,15,0)
		drawCursorSubitemInStore()
	end
	if STORE.y>=86-65 and STORE.y<183-32 then
		BUYMENU(GRANDMA,100,33)
	end
	if STORE.y>=86-98 and STORE.y<183-65 then
		BUYMENU(FARM,1000,66)
	end
	if STORE.y>=86-131 and STORE.y<183-98 then
		BUYMENU(MINE,12000,99)
	end
	if STORE.y>=86-164 and STORE.y<183-131 then
		BUYMENU(FACTORY,130000,132)
	end
	if STORE.y>=86-197 and STORE.y<183-164 then
		BUYMENU(BANK,1400000,165)
	end
	if STORE.y>=86-230 and STORE.y<183-197 then
		BUYMENU(TEMPLE,20000000,198)
	end
	if STORE.y>=86-263 and STORE.y<183-230 then
		BUYMENU(WIZARDTWR,330000000,231)
	end
	if BACK.y>=-7-71*GRANDMA.currency and BACK.y<196-71*GRANDMA.currency and GRANDMA.currency ~= -1 then
		Graphics.drawPartialImage(BACK.x, BACK.y+71*GRANDMA.currency,0,0,242,71,BackgroundSprites)
		BUFF(GRANDMA,0,6,2,40)
	end
	if BACK.y>=-7-71*FARM.currency and BACK.y<196-71*FARM.currency and FARM.currency ~= -1 then
		Graphics.drawPartialImage(BACK.x, BACK.y+71*FARM.currency,0,71,242,71,BackgroundSprites)
		BUFF(FARM,50,4,10,55)
	end
	if BACK.y>=-7-71*MINE.currency and BACK.y<196-71*MINE.currency and MINE.currency ~= -1 then
		Graphics.drawPartialImage(BACK.x, BACK.y+71*MINE.currency,0,142,242,71,BackgroundSprites)
		BUFF(MINE,100,4,10,55)
	end
	if BACK.y>=-7-71*FACTORY.currency and BACK.y<196-71*FACTORY.currency and  FACTORY.currency ~= -1 then
		Graphics.drawPartialImage(BACK.x, BACK.y+71*FACTORY.currency,0,213,242,71,BackgroundSprites)
		BUFF(FACTORY,150,4,10,55)
	end
	if BACK.y>=-7-71*BANK.currency and BACK.y<196-71*BANK.currency and BANK.currency ~= -1 then
		Graphics.drawPartialImage(BACK.x, BACK.y+71*BANK.currency,0,284,242,71,BackgroundSprites)
		BUFF(BANK,200,4,10,55)
	end
	if BACK.y>=-7-71*TEMPLE.currency and BACK.y<196-71*TEMPLE.currency and TEMPLE.currency ~= -1 then
		Graphics.drawPartialImage(BACK.x, BACK.y+71*TEMPLE.currency,0,355,242,71,BackgroundSprites)
		BUFF(TEMPLE,250,4,10,55)
	end
	if BACK.y>=-7-71*WIZARDTWR.currency and BACK.y<196-71*WIZARDTWR.currency and WIZARDTWR.currency ~= -1 then
		Graphics.drawPartialImage(BACK.x, BACK.y+71*WIZARDTWR.currency,0,426,242,71,BackgroundSprites)
		BUFF(WIZARDTWR,300,4,10,55)
	end
	Graphics.drawImage(0, 0, StoreHead)
	for i=1, batterylevel do
		Graphics.fillRect(7+4*(i-1),10+4*(i-1),227,235,BatteryColor)
	end
	if (STICKy<-10 and BACK.y>-9-71*(justcurrency-3)+1) or (STICKy>10 and BACK.y<62) then
		BACK.y=BACK.y+STICKy*0.05
	end
	if BACK.y<-9-71*(justcurrency-3)+1 then
		BACK.y=-9-71*(justcurrency-3)+1
	end
	if BACK.y>62 then
		BACK.y=62
	end
	trade()
	if status=="SELL menu" then
		Graphics.drawImage(250, 86, frameus)
	end

	if status=="BUY menu" then
		gpu_drawtext(265, 187,"BUY", white)
		gpu_drawtext(332, 187,"SELL", gray)
		elseif status=="SELL menu" then
		gpu_drawtext(332, 187,"SELL", white)
		gpu_drawtext(265, 187,"BUY", gray)
	end
	COUNTING(CURSOR,0)
	COUNTING(GRANDMA,1)
	COUNTING(FARM,2)
	COUNTING(MINE,3)
	COUNTING(FACTORY,4)
	COUNTING(BANK,5)
	COUNTING(TEMPLE,6)
	COUNTING(WIZARDTWR,7)
	if Controls.check(pad,KEY_Y) and not Controls.check(oldpad,KEY_Y) and Abig ~= nil and status=="BUY menu" then
		if COOKIE.count >= NowPrice then
			Abig.upgrade = Abig.upgrade*2
			refreshProduction()
			COOKIE.count = COOKIE.count-NowPrice
			Abig=nil
		end
	end
	if CURSOR.avupgrade == 0 and CURSOR.count>0 and CURSOR.upgrade == 1 then
		CURSOR.avupgrade = 1
	elseif CURSOR.avupgrade == 1 and CURSOR.count>0 and CURSOR.upgrade == 2 then
		CURSOR.avupgrade = 2
	elseif CURSOR.avupgrade == 2 and CURSOR.count>9 and CURSOR.upgrade == 4 then
		CURSOR.avupgrade = 3
	elseif CURSOR.avupgrade == 3 and CURSOR.count>19 and CURSOR.upgrade == 8 then
		CURSOR.avupgrade = 4
	elseif CURSOR.avupgrade == 4 and CURSOR.count>39 and CURSOR.upgrade == 16 then
		CURSOR.avupgrade = 5
	end
	if GRANDMA.avupgrade == 0 and GRANDMA.count>0 and GRANDMA.upgrade == 1 then
		GRANDMA.avupgrade = 1
	elseif GRANDMA.avupgrade == 1 and GRANDMA.count>4 and GRANDMA.upgrade == 2 then
		GRANDMA.avupgrade = 2
	elseif GRANDMA.avupgrade == 2 and GRANDMA.count>24 and GRANDMA.upgrade == 4 then
		GRANDMA.avupgrade = 3
	elseif GRANDMA.avupgrade == 3 and GRANDMA.count>49 and GRANDMA.upgrade == 8 then
		GRANDMA.avupgrade = 4
	end
	if FARM.avupgrade == 0 and FARM.count>0 and FARM.upgrade == 1 then
		FARM.avupgrade = 1
	elseif FARM.avupgrade == 1 and FARM.count>4 and FARM.upgrade == 2 then
		FARM.avupgrade = 2
	elseif FARM.avupgrade == 2 and FARM.count>24 and FARM.upgrade == 4 then
		FARM.avupgrade = 3
	elseif FARM.avupgrade == 3 and FARM.count>49 and FARM.upgrade == 8 then
		FARM.avupgrade = 4
	end
	if MINE.avupgrade == 0 and MINE.count>0 and MINE.upgrade == 1 then
		MINE.avupgrade = 1
	elseif MINE.avupgrade == 1 and MINE.count>4 and MINE.upgrade == 2 then
		MINE.avupgrade = 2
	elseif MINE.avupgrade == 2 and MINE.count>24 and MINE.upgrade == 4 then
		MINE.avupgrade = 3
	end
	if FACTORY.avupgrade == 0 and FACTORY.count>0 and FACTORY.upgrade == 1 then
		FACTORY.avupgrade = 1
	elseif FACTORY.avupgrade == 1 and FACTORY.count>4 and FACTORY.upgrade == 2 then
		FACTORY.avupgrade = 2
	elseif FACTORY.avupgrade == 2 and FACTORY.count>24 and FACTORY.upgrade == 4 then
		FACTORY.avupgrade = 3
	end
	if BANK.avupgrade == 0 and BANK.count>0 and BANK.upgrade == 1 then
		BANK.avupgrade = 1
	elseif BANK.avupgrade == 1 and BANK.count>4 and BANK.upgrade == 2 then
		BANK.avupgrade = 2
	end
	if TEMPLE.avupgrade == 0 and TEMPLE.count>0 and TEMPLE.upgrade == 1 then
		TEMPLE.avupgrade = 1
	end
	if CURSOR.avupgrade == 1 and CURSOR.upgrade == 1 then
		if CURSOR_SUBITEM_INDEX == 0 then UPGRADEMENU(CURSOR,0,100,0) end
	end
	if CURSOR.avupgrade == 2 and CURSOR.upgrade == 2 then
		if CURSOR_SUBITEM_INDEX == 0 then UPGRADEMENU(CURSOR,0,500,1) end
	end
	if CURSOR.avupgrade == 3 and CURSOR.upgrade == 4 then
		if CURSOR_SUBITEM_INDEX == 0 then UPGRADEMENU(CURSOR,0,10000,2) end
	end
	if CURSOR.avupgrade == 4 and CURSOR.upgrade == 8 then
		if CURSOR_SUBITEM_INDEX == 0 then UPGRADEMENU(CURSOR,0,100000,3) end
	end
	if CURSOR.avupgrade == 5 and CURSOR.upgrade == 16 then
		if CURSOR_SUBITEM_INDEX == 0 then UPGRADEMENU(CURSOR,0,10000000,4) end
	end
	if GRANDMA.avupgrade == 1 and GRANDMA.upgrade == 1 then
		UPGRADEMENU(GRANDMA,1,1000,0)
	end
	if GRANDMA.avupgrade == 2 and GRANDMA.upgrade == 2 then
		UPGRADEMENU(GRANDMA,1,5000,1)
	end
	if GRANDMA.avupgrade == 3 and GRANDMA.upgrade == 4 then
		UPGRADEMENU(GRANDMA,1,50000,2)
	end
	if GRANDMA.avupgrade == 4 and GRANDMA.upgrade == 8 then
		UPGRADEMENU(GRANDMA,1,5000000,3)
	end
	if FARM.avupgrade == 1 and FARM.upgrade == 1 then
		UPGRADEMENU(FARM,2,11000,0)
	end
	if FARM.avupgrade == 2 and FARM.upgrade == 2 then
		UPGRADEMENU(FARM,2,55000,1)
	end
	if FARM.avupgrade == 3 and FARM.upgrade == 4 then
		UPGRADEMENU(FARM,2,550000,2)
	end
	if FARM.avupgrade == 4 and FARM.upgrade == 8 then
		UPGRADEMENU(FARM,2,55000000,3)
	end
	if MINE.avupgrade == 1 and MINE.upgrade == 1 then
		UPGRADEMENU(MINE,3,120000,0)
	end
	if MINE.avupgrade == 2 and MINE.upgrade == 2 then
		UPGRADEMENU(MINE,3,600000,1)
	end
	if MINE.avupgrade == 3 and MINE.upgrade == 4 then
		UPGRADEMENU(MINE,3,6000000,2)
	end
	if FACTORY.avupgrade == 1 and FACTORY.upgrade == 1 then
		UPGRADEMENU(FACTORY,4,1300000,0)
	end
	if FACTORY.avupgrade == 2 and FACTORY.upgrade == 2 then
		UPGRADEMENU(FACTORY,4,6500000,1)
	end
	if FACTORY.avupgrade == 3 and FACTORY.upgrade == 4 then
		UPGRADEMENU(FACTORY,4,65000000,2)
	end
	if BANK.avupgrade == 1 and BANK.upgrade == 1 then
		UPGRADEMENU(BANK,5,14000000,0)
	end
	if BANK.avupgrade == 2 and BANK.upgrade == 2 then
		UPGRADEMENU(BANK,5,70000000,1)
	end
	if TEMPLE.avupgrade == 1 and TEMPLE.upgrade == 1 then
		UPGRADEMENU(TEMPLE,6,200000000,0)
	end

	local priceColor=status=="SELL menu" and blue or (Price>COOKIE.count and red or green)
	label(254,228,formatNumberCompact(Price),priceColor,141,false,0.82)
	label(6,16,formatNumberCompact(COOKIE.count).." COOKIES",white,230,false,0.88)
	label(6,41,"CPS  "..formatRateCompact(CpS),Run.boost>0 and amber or white,230)
	if string.len(Tm)==2 then
		gpu_drawtext(5, 204,Th..": "..Tm, blue)
		else
		gpu_drawtext(5, 204,Th..": 0"..Tm, blue)
	end
	gpu_drawtext(290, 5,"STORE",white)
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
		if STORE.stat ~= 0 and CURSOR_SUBITEM_INDEX > 0 then
			CURSOR_SUBITEM_INDEX = 0
		end
		if not Run.stats and STORE.stat == 0 then
			if Controls.check(pad,KEY_DLEFT) and not Controls.check(oldpad,KEY_DLEFT) then
				if CURSOR_SUBITEM_INDEX == 0 then
					CURSOR_SUBITEM_INDEX = CURSOR_UPGRADE_INDEX
				elseif CURSOR_SUBITEM_INDEX > 0 then
					CURSOR_SUBITEM_INDEX = CURSOR_SUBITEM_INDEX - 1
				end
			end
			if Controls.check(pad,KEY_DRIGHT) and not Controls.check(oldpad,KEY_DRIGHT) then
				if CURSOR_SUBITEM_INDEX == 0 then
					CURSOR_SUBITEM_INDEX = CURSOR_UPGRADE_INDEX
				elseif CURSOR_SUBITEM_INDEX < #CURSOR_UPGRADES then
					CURSOR_SUBITEM_INDEX = CURSOR_SUBITEM_INDEX + 1
				end
			end
			if CURSOR_SUBITEM_INDEX > 0 then
				Abig = nil
				CURSOR_UPGRADE_INDEX = CURSOR_SUBITEM_INDEX
				if Controls.check(pad,KEY_A) and not Controls.check(oldpad,KEY_A) then
					buyCurrentCursorUpgrade()
				end
			end
		end
		SHINE.rot=SHINE.rot+SHINE.speed
		if SHINE.rot >= 2*pi then SHINE.rot = SHINE.rot-2*pi end
		CURSOR.rot=CURSOR.rot+CURSOR.speed
		if CURSOR.rot >= 2*pi then CURSOR.rot = CURSOR.rot-2*pi end
		alternativeclick()
		TOUCHCHECK()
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
		if STORE.y<86+33*(-STORE.stat) then
			STORE.y=STORE.y+11
		end
		if STORE.y>86+33*(-STORE.stat) then
			STORE.y=STORE.y-11
		end
		if not Run.stats and pressedOnce(KEY_DUP) and STORE.stat>0 then
			STORE.stat=STORE.stat-1
			Abig=nil
		end
		if not Run.stats and pressedOnce(KEY_DDOWN) and STORE.stat<STORE.max and CURSOR_SUBITEM_INDEX==0 then
			STORE.stat=STORE.stat+1
			Abig=nil
		end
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
			Abig = nil
			TAP_POPUPS = {}
			justcurrency = 0
			CURSOR_SUBITEM_INDEX = 0
			CURSOR_UPGRADE_INDEX = 1
			loadCursorUpgrades(nil)
			COOKIE = {size=1,count=0,total=0,tableone={},tabletwo={},upgrade=1,avupgrade=0}
			GRANDMA = {price = 100,count=0,currency = -1,name="???",tableone={},tabletwo={},upgrade=1,avupgrade=0}
			CURSOR = {price = 15,count=0,rot=0,speed=0.008,currency = -1,name="???",tableone={},tabletwo={},upgrade=1,avupgrade=0}
			FARM = {price = 1000,count=0,currency = -1,name="???",tableone={},tabletwo={},upgrade=1,avupgrade=0}
			MINE = {price = 12000,count=0,random={},currency = -1,name="???",tableone={},tabletwo={},upgrade=1,avupgrade=0}
			FACTORY = {price = 130000,count=0,currency = -1,name="???",tableone={},tabletwo={},upgrade=1,avupgrade=0}
			BANK = {price = 1400000,count=0,currency = -1,name="???",tableone={},tabletwo={},upgrade=1,avupgrade=0}
			TEMPLE = {price = 20000000,count=0,currency = -1,name="???",tableone={},tabletwo={},upgrade=1,avupgrade=0}
			WIZARDTWR = {price = 330000000,count=0,currency = -1,name="???",tableone={},tabletwo={},upgrade=1,avupgrade=0}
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
		Graphics.drawPartialImage(0, 0, 0, 0, 400, 40, controls)
		Graphics.drawPartialImage(0, 40, 0, 40, 145, 40, controls)
		Graphics.drawPartialImage(240, 40, 240, 40, 160, 40, controls)
		Graphics.drawPartialImage(0, 80, 0, 80, 400, 160, controls)
		gpu_drawtext(155,47,"L R X",white)
		Graphics.fillRect(241,398,120,171,ink)
		label(250,134,"B  STATS",amber,137,false,0.68)
		label(250,157,"START  BULK",white,137,false,0.62)
		gpu_drawtext(300,220,"ver: "..version,white,TOP_SCREEN)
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
