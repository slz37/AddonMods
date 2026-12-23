---@type string, addonMods
local _, addonMods = ...

local font      = addonMods.defaultFont
local fontFlags = 'OUTLINE, SLUG'
---@cast fontFlags string

local SHORT        = true
local POS_X, POS_Y = 0, 0
local ANCHOR_POINT = 'TOPLEFT'

local ns = EllesmereUI and EllesmereUI._ModuleNS and EllesmereUI._ModuleNS['EllesmereUICooldownManager']
if not ns then return end

local STATS = {
	{cr = 9,  name = STAT_CRITICAL_STRIKE, short = 'C', color = {1, 0.820, 0}},
	{cr = 18, name = STAT_HASTE,           short = 'H', color = {0.180, 0.800, 0.443}},
	{cr = 26, name = STAT_MASTERY,         short = 'M', color = {0.333, 0.667, 1}},
	{cr = 29, name = STAT_VERSATILITY,     short = 'V', color = {0.780, 0.490, 1}},
}
local N = #STATS

-- Every pair (i, j); stat i must win the pair, stat j must lose it.
local PAIRS, COND = {}, {}
for i = 1, N do COND[i] = {} end
for i = 1, N - 1 do
	for j = i + 1, N do
		local p = #PAIRS + 1
		PAIRS[p] = { i, j }
		COND[i][#COND[i] + 1] = { p, false }
		COND[j][#COND[j] + 1] = { p, true }
	end
end

-- Ruler geometry (only used when ratings are secret)
local MAXR, K, FAR, SETTLE = 50000, 4, 1e7, 0.1
local W = (MAXR + 1) * K
local X0 = -(W + 400)

local holder = CreateFrame('Frame', nil, UIParent)
holder:SetSize(1, 1)
holder:SetPoint('CENTER', UIParent, 'CENTER', 0, 0)
holder:SetFrameStrata('HIGH')
holder:SetFrameLevel(100)
holder:Hide() -- stays hidden until a potion icon is found

local labels = {}
for i, s in ipairs(STATS) do
	local fs = holder:CreateFontString(nil, 'OVERLAY')
	fs:SetFont(font, 12, fontFlags)
	fs:SetText(SHORT and s.short or s.name)
	fs:SetTextColor(s.color[1], s.color[2], s.color[3])
	fs:SetPoint(ANCHOR_POINT)
	fs:SetAlpha(0)
	labels[i] = fs
end

local lastShown
local function Show(i)
	if i == lastShown then return end
	lastShown = i
	for s = 1, N do labels[s]:SetAlpha(s == i and 1 or 0) end
end

local vals, ge, alphas = {}, {}, {}
local bars, revs, probes

local function Bar(parent, reverse)
	local s = CreateFrame('StatusBar', nil, parent)
	s:SetStatusBarTexture('Interface\\Buttons\\WHITE8X8')
	s:SetStatusBarColor(0, 0, 0, 0)
	s:SetReverseFill(reverse)
	s:SetMinMaxValues(-1, MAXR)
	s:SetSize(W, 1)
	s:EnableMouse(false)
	s.tex = s:GetStatusBarTexture()
	return s
end

local function BuildRuler()
	bars, revs, probes = {}, {}, {}
	for i = 1, N do
		bars[i] = Bar(holder, false)
		bars[i]:SetPoint('LEFT', UIParent, 'LEFT', X0, 0)
	end
	for p, pr in ipairs(PAIRS) do
		revs[p] = Bar(holder, true)
		revs[p]:SetPoint('RIGHT', bars[pr[1]].tex, 'RIGHT', 0, 0)
		local f = CreateFrame('Frame', nil, holder)
		f:SetHeight(1)
		f:SetPoint('LEFT', UIParent, 'LEFT', -FAR, 0)
		f:SetPoint('RIGHT', revs[p].tex, 'LEFT', 0, 0)
		probes[p] = f
	end
end

-- Turns a (possibly secret) boolean into `rest` or 0 without reading it
local function Gate(b, neg, rest)
	if issecretvalue(b) then
		if neg then return C_CurveUtil.EvaluateColorValueFromBoolean(b, 0, rest) end
		return C_CurveUtil.EvaluateColorValueFromBoolean(b, rest, 0)
	end
	if neg then b = not b end
	return b and rest or 0
end

local function ReadHidden()
	local x = GetCursorPosition()
	local off = x / probes[1]:GetEffectiveScale() - (X0 - K / 2)
	for p = 1, #PAIRS do
		ge[p] = probes[p]:IsMouseOver(FAR, -FAR, -FAR, off)
	end
	for s = 1, N do
		local a = 1
		for _, c in ipairs(COND[s]) do a = Gate(ge[c[1]], c[2], a) end
		alphas[s] = a
	end
	for s = 1, N do labels[s]:SetAlpha(alphas[s]) end
end

local waiting, queued = false, false

local function Settle()
	waiting = false
	-- Skip if a normal comparison has run since this was scheduled
	if not lastShown then pcall(ReadHidden) end
end

local function Update()
	queued = false
	if not holder:IsShown() then return end

	local hidden = false
	for i = 1, N do
		local v = GetCombatRating(STATS[i].cr)
		vals[i] = v
		if issecretvalue(v) then hidden = true end
	end

	if not hidden then
		local best = 1
		for i = 2, N do
			if vals[i] > vals[best] then best = i end
		end
		Show(best)
		return
	end

	-- Ratings are secret: let the game's layout engine compare them.
	lastShown = nil
	if not bars then BuildRuler() end
	for i = 1, N do bars[i]:SetValue(vals[i]) end
	for p, pr in ipairs(PAIRS) do revs[p]:SetValue(vals[pr[2]]) end
	if not waiting then
		waiting = true
		C_Timer.After(SETTLE, Settle)
	end
end

local function Queue()
	if queued or not holder:IsShown() then return end
	queued = true
	C_Timer.After(0.05, Update)
end

local potionIds
local function isPotionKey(id)
	if not potionIds then
		if not ns.CDM_ITEM_PRESETS then return false end
		potionIds = {}
		for _, p in ipairs(ns.CDM_ITEM_PRESETS) do
			if p.potFamily and p.itemID then potionIds[-p.itemID] = true end
		end
	end
	return potionIds[id]
end

local function findPotionIn(barKey)
	local icons = ns.cdmBarIcons and ns.cdmBarIcons[barKey]
	if not icons then return end
	for _, icon in ipairs(icons) do
		local fc = icon._isItemPresetFrame and ns._ecmeFC[icon]
		local sid = fc and fc.spellID
		if type(sid) == 'number' and not issecretvalue(sid) and isPotionKey(sid) then
			return icon
		end
	end
end

local currentIcon, currentBar

local function setIcon(icon, barKey)
	currentBar = icon and barKey
	if icon == currentIcon then return end
	currentIcon = icon
	holder:ClearAllPoints()
	if not icon then
		holder:Hide()
		return
	end
	holder:SetPoint(ANCHOR_POINT, icon, ANCHOR_POINT, POS_X, POS_Y)
	holder:Show()
	Queue()
end

local function findAnywhere()
	for barKey in pairs(ns.cdmBarIcons or {}) do
		local icon = findPotionIn(barKey)
		if icon then return setIcon(icon, barKey) end
	end
	setIcon(nil)
end

local function onLayout(barKey)
	-- Already anchored: only the potion's own bar matters
	if currentBar and barKey ~= currentBar then return end

	local icon = findPotionIn(barKey)
	if icon then
		setIcon(icon, barKey)
	elseif currentBar then
		findAnywhere() -- it left this bar
	end
end

local function onEnteringWorld()
	findAnywhere()
	Queue()
end

-- Event Registration
hooksecurefunc(ns, 'LayoutCDMBar', onLayout)
addonMods.RegisterEventHandler('PLAYER_ENTERING_WORLD', onEnteringWorld)

local events = {
	'COMBAT_RATING_UPDATE', 'MASTERY_UPDATE', 'PLAYER_EQUIPMENT_CHANGED',
	'TRAIT_CONFIG_UPDATED', 'PLAYER_REGEN_ENABLED', 'PLAYER_REGEN_DISABLED',
	'ACTIVE_TALENT_GROUP_CHANGED',
}
for _, event in ipairs(events) do addonMods.RegisterEventHandler(event, Queue) end
addonMods.RegisterUnitEventHandler('UNIT_AURA', 'player', Queue)