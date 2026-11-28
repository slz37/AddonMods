---@type string, addonMods
local _, addonMods = ...

--------------------------------------------------------------------------------
-- Config
--------------------------------------------------------------------------------
local SHADOWMELD_ID    = 58984
local HEADER           = 'Spell CPM'
local PRECOMBAT_WINDOW = 1
local COMBAT_END_GRACE = 30
local VALID_ZONES = {
	['Dornogal']        = true,
	['Silvermoon City'] = true,
}

local blacklist = {
	[15286]   = true, -- Vampiric Embrace
	[1250533] = true, -- Freighrunner's Flask
	[1263768] = true, -- Lightspire Core
	[1245414] = true, -- Voidblade
	[201453]  = true, -- Metamorphosis
	[131347]  = true, -- Glide
	[1246169] = true, -- The Hunt
}

-- Visuals (modelled on Blizzard's damage meter)
local WINDOW_W      = 183
local WINDOW_H      = 184
local HEADER_H      = 24
local ROW_H         = 15
local ROW_GAP       = 1
local SCROLL_ROWS   = 2 -- rows moved per mouse wheel notch
local FONT          = addonMods.defaultFont
local BAR_TEXTURE   = addonMods.defaultTexture
local FONT_SIZE     = 12
local ICON_ZOOM     = 0.3 -- crops Blizzard's icon border (tune if needed)
local DEFAULT_POS   = {point = 'CENTER', relativePoint = 'CENTER', x = -600, y = 100}
local FONT_FLAGS    = 'OUTLINE, SLUG'
---@cast FONT_FLAGS string

local COUNT_COL_W   = 26 -- right aligned "count" column
local CPM_COL_W     = 34 -- right aligned "cpm" column
local TEXT_PAD      = 1

local ROW_STEP      = ROW_H + ROW_GAP
local VIEW_H        = WINDOW_H - HEADER_H

local classColor     = RAID_CLASS_COLORS[addonMods.myClass] or {r = 0.6, g = 0.6, b = 0.6}

local SPELL_GROUPS = {
	{name = 'Eradicate', ids = {1225826, 1279200, 1225827}},
	{name = 'Void Ray',  ids = {473728,  1214595, 1213649}},
	{name = 'Devour',    ids = {1217610, 1297432}},
	{name = 'The Hunt',  ids = {1246167, 1259431}},
}

local mainIdOf   = {} -- any grouped spellId -> main spellId
local groupName  = {} -- main spellId -> display name
local groupIcon  = {} -- main spellId -> optional icon override
for _, group in ipairs(SPELL_GROUPS) do
	local mainId = group.ids[1]
	groupName[mainId] = group.name
	groupIcon[mainId] = group.icon
	for _, id in ipairs(group.ids) do mainIdOf[id] = mainId end
end

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------
local spellCounter  = {}
local trackedSpells = {}
local pendingCasts  = {}
local rows          = {} -- bars acquired from the bar pool, reused for the lifetime of the session
local inGrace       = false
local dbReady       = false
local scrollY       = 0
local contentHeight = 0
local Ticker, combatStartTime, EndTimer

--------------------------------------------------------------------------------
-- Window (single frame, created once)
--------------------------------------------------------------------------------
local Window = CreateFrame('Frame', 'SpellCounterWindow', UIParent)
Window:SetSize(WINDOW_W, WINDOW_H)
Window:SetPoint(DEFAULT_POS.point, UIParent, DEFAULT_POS.relativePoint, DEFAULT_POS.x, DEFAULT_POS.y)
Window:SetMovable(true)
Window:EnableMouse(true)
Window:EnableMouseWheel(true)
Window:SetClampedToScreen(true)
Window:RegisterForDrag('LeftButton')

-- Header
Window.title = Window:CreateFontString(nil, 'OVERLAY')
Window.title:SetFont(FONT, FONT_SIZE, FONT_FLAGS)
Window.title:SetPoint('LEFT', Window, 'TOPLEFT', -1, -HEADER_H + 11)
Window.title:SetTextColor(1, 1, 1, 1)
Window.title:SetText(HEADER)

Window.timer = Window:CreateFontString(nil, 'OVERLAY')
Window.timer:SetFont(FONT, FONT_SIZE, FONT_FLAGS)
Window.timer:SetPoint('RIGHT', Window, 'TOPRIGHT', 2, -HEADER_H + 11)
Window.timer:SetJustifyH('RIGHT')
Window.timer:SetTextColor(1, 1, 1, 1)
Window.timer:SetText('00:00.0')

-- Viewport clips the rows; Content is moved up/down to scroll (no scrollbar)
local Viewport = CreateFrame('Frame', nil, Window)
Viewport:SetPoint('TOPLEFT', Window, 'TOPLEFT', 0, -HEADER_H)
Viewport:SetSize(WINDOW_W, VIEW_H)
Viewport:SetClipsChildren(true)

local Content = CreateFrame('Frame', nil, Viewport)
Content:SetSize(WINDOW_W, VIEW_H)
Content:SetPoint('TOPLEFT', Viewport, 'TOPLEFT', 0, 0)

--------------------------------------------------------------------------------
-- Scrolling
--------------------------------------------------------------------------------
local function setScroll(y)
	local maxScroll = max(0, contentHeight - VIEW_H)
	scrollY = min(max(y, 0), maxScroll)
	Content:ClearAllPoints()
	Content:SetPoint('TOPLEFT', Viewport, 'TOPLEFT', 0, scrollY)
end

Window:SetScript('OnMouseWheel', function(_, delta)
	setScroll(scrollY - delta * ROW_STEP * SCROLL_ROWS)
end)

--------------------------------------------------------------------------------
-- Saved position
--------------------------------------------------------------------------------
local function savePosition()
	local point, _, relativePoint, x, y = Window:GetPoint()
	SpellCounterDB.position = {point = point, relativePoint = relativePoint, x = x, y = y}
end

local function loadSavedVariables()
	if dbReady then return end
	dbReady = true

	SpellCounterDB = SpellCounterDB or {}
	local pos = SpellCounterDB.position or DEFAULT_POS

	Window:ClearAllPoints()
	Window:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y)
end

Window:SetScript('OnDragStart', function(self) self:StartMoving() end)
Window:SetScript('OnDragStop', function(self)
	self:StopMovingOrSizing()
	if dbReady then savePosition() end
end)

--------------------------------------------------------------------------------
-- Rows (built with addonMods.NewBar -> BarFramePool, never recreated)
--------------------------------------------------------------------------------
local function rowConfig()
	local textBase = {
		parent            = 'text',
		font              = FONT,
		fontSize          = FONT_SIZE,
		fontFlags         = FONT_FLAGS,
		fontRelativePoint = 'LEFT',
		fontAnchorPoint   = 'LEFT',
		fontXOffset       = 0,
		fontYOffset       = 0,
		fontColor         = {r = 1, g = 1, b = 1, a = 1},
	}
	local function text(overrides)
		local t = {}
		for k, v in pairs(textBase) do t[k] = v end
		for k, v in pairs(overrides) do t[k] = v end
		return t
	end

	return {
		w = WINDOW_W, h = ROW_H,
		texture = BAR_TEXTURE,
		color   = {classColor.r, classColor.g, classColor.b, 1},
		bgColor = {0, 0, 0, 0}, -- no background
		min = 0, max = 1,
		anchorPoint = 'TOPLEFT', relativeFrame = Window, relativePoint = 'TOPLEFT',
		xOffset = 0, yOffset = 0,

		-- Icon sits to the left of the bar (bar width becomes w - icon.w)
		icon = {
			w = ROW_H, h = ROW_H,
			anchorPoint = 'RIGHT', relativePoint = 'LEFT',
			xOffset = 0, yOffset = 0,
			texture = 134400, desaturated = false,
			zoom = ICON_ZOOM, keepAspectRatio = false,
			scaleX = 1, scaleY = 1, texXOffset = 0, texYOffset = 0,
		},

		borders = {
			-- Invisible border frame that holds the text so it renders above the bar
			text = {
				inset = 0, edgeSize = 1, levelOffset = 1,
				borderColor = {r = 0, g = 0, b = 0, a = 0},
			},
		},

		texts = {
			name = text({
				fontAnchorPoint = 'LEFT', fontRelativePoint = 'LEFT', fontXOffset = TEXT_PAD,
			}),
			count = text({
				fontAnchorPoint = 'RIGHT', fontRelativePoint = 'RIGHT',
				fontXOffset = -(TEXT_PAD + CPM_COL_W + 4),
			}),
			cpm = text({
				fontAnchorPoint = 'RIGHT', fontRelativePoint = 'RIGHT', fontXOffset = -TEXT_PAD,
			}),
		},
	}
end

local function createRow(index)
	local Row = addonMods.NewBar(rowConfig())
	Row:SetParent(Content)
	Row:ClearAllPoints()
	Row:SetPoint('TOPLEFT', Content, 'TOPLEFT', ROW_H, -((index - 1) * ROW_STEP))
	Row:SetValue(0)
	Row:Show()

	local nameFS  = Row:GetText('name')
	local countFS = Row:GetText('count')
	local cpmFS   = Row:GetText('cpm')

	nameFS:SetJustifyH('LEFT')
	nameFS:SetWordWrap(false)

	-- Space from the name's left edge to the left edge of the count column
	local barW = WINDOW_W - ROW_H
	nameFS:SetWidth(barW - TEXT_PAD) -- - (TEXT_PAD + CPM_COL_W + 4 + COUNT_COL_W) - 3)

	countFS:SetJustifyH('RIGHT')
	countFS:SetWidth(COUNT_COL_W)

	cpmFS:SetJustifyH('RIGHT')
	cpmFS:SetWidth(CPM_COL_W)

	Row.spellId = nil
	return Row
end

local function getRow(index)
	local Row = rows[index]
	if not Row then
		Row = createRow(index)
		rows[index] = Row
	end
	if not Row:IsShown() then Row:Show() end
	return Row
end

local function setRowSpell(Row, spellId)
	if Row.spellId == spellId then return end
	Row.spellId = spellId
	Row.Icon:SetTexture(C_Spell.GetSpellTexture(groupIcon[spellId] or spellId) or 134400)
	Row:GetText('name'):SetText(groupName[spellId] or C_Spell.GetSpellName(spellId) or spellId)
end

local function layoutContent(numRows)
	contentHeight = max(0, numRows * ROW_STEP - ROW_GAP)
	Content:SetHeight(max(contentHeight, VIEW_H))
	setScroll(scrollY) -- re-clamp in case the list shrank
end

local function hideRows(fromIndex)
	for i = fromIndex, #rows do
		rows[i]:Hide()
		rows[i].spellId = nil
	end
end

local function clearDisplay()
	hideRows(1)
	Window.timer:SetText('00:00.0')
	scrollY = 0
	layoutContent(0)
end

--------------------------------------------------------------------------------
-- Counting
--------------------------------------------------------------------------------
---@param spellId number
local function countSpell(spellId)
	spellId = mainIdOf[spellId] or spellId -- merge grouped spells into one entry
	if not spellCounter[spellId] then table.insert(trackedSpells, spellId) end
	spellCounter[spellId] = (spellCounter[spellId] or 0) + 1
end

local function updateText()
	if not combatStartTime then return end

	local elapsed = GetTime() - combatStartTime
	local minutes = max(elapsed, 1) / 60 -- avoid absurd CPM in the first second

	Window.timer:SetText(format('%02d:%04.1f', floor(elapsed / 60), elapsed % 60))

	-- Sort by CPM (spellId as tiebreaker so equal rows don't flicker)
	table.sort(trackedSpells, function(a, b)
		local countA, countB = spellCounter[a], spellCounter[b]
		if countA ~= countB then return countA > countB end
		return a < b
	end)

	local numRows = #trackedSpells
	local maxCpm  = numRows > 0 and (spellCounter[trackedSpells[1]] / minutes) or 0
	local minCpm  = numRows > 0 and (spellCounter[trackedSpells[numRows]] / minutes) or 0
	local range   = maxCpm - minCpm

	for i = 1, numRows do
		local spellId = trackedSpells[i]
		local count   = spellCounter[spellId]
		local cpm     = count / minutes
		local Row     = getRow(i)

		setRowSpell(Row, spellId)
		-- Highest CPM = full bar, lowest CPM = empty bar
		Row:SetValue(range > 0 and ((cpm - minCpm) / range) or 1)
		Row:GetText('count'):SetText(count)
		Row:GetText('cpm'):SetText(format('%.1f', cpm))
	end

	hideRows(numRows + 1)
	layoutContent(numRows)
end

local function resetText()
	wipe(spellCounter)
	wipe(trackedSpells)

	if Ticker then Ticker:Cancel() end

	local now = GetTime()
	combatStartTime = now

	-- Check spell buffer
	for _, cast in ipairs(pendingCasts) do
		if now - cast.t <= PRECOMBAT_WINDOW then
			countSpell(cast.id)
			if cast.t < combatStartTime then combatStartTime = cast.t end
		end
	end
	wipe(pendingCasts)

	clearDisplay()
	Ticker = C_Timer.NewTicker(0.1, updateText)
	updateText()
end

local function stopCombat()
	if Ticker then
		Ticker:Cancel()
		Ticker = nil
	end
	combatStartTime = nil
	wipe(pendingCasts)
end

local function enterCombat()
	if inGrace then return end
	resetText()
end

local function leaveCombat()
	if inGrace then return end

	inGrace = true
	if Ticker then
		Ticker:Cancel()
		Ticker = nil
	end

	-- Set grace timer to prevent entering/leaving combat multiple times and wiping counter
	EndTimer = C_Timer.NewTimer(COMBAT_END_GRACE, function()
		EndTimer = nil
		inGrace  = false
		stopCombat()
	end)
end

---@param unit string
---@param spellId number
local function addSpell(_, unit, _, spellId)
	if inGrace or unit ~= 'player' or blacklist[spellId] then return end

	-- Force stop counter if shadowmeld is cast
	if spellId == SHADOWMELD_ID then
		leaveCombat()
		return
	end

	-- Buffer spells cast 1s before PLAYER_REGEN_DISABLED
	if not combatStartTime then
		local now = GetTime()
		for i = #pendingCasts, 1, -1 do
			if now - pendingCasts[i].t > PRECOMBAT_WINDOW then
				table.remove(pendingCasts, i)
			end
		end
		table.insert(pendingCasts, {id = spellId, t = now})
		return
	end

	countSpell(spellId)
end

--------------------------------------------------------------------------------
-- Zone handling
--------------------------------------------------------------------------------
local function checkZone()
	loadSavedVariables()

	local zoneName = GetZoneText()

	if VALID_ZONES[zoneName] then
		addonMods.RegisterUnitEventHandler('UNIT_SPELLCAST_SUCCEEDED', 'player', addSpell)
		addonMods.RegisterEventHandler('PLAYER_REGEN_DISABLED', enterCombat)
		addonMods.RegisterEventHandler('PLAYER_REGEN_ENABLED', leaveCombat)
		Window:Show()
	else
		addonMods.UnregisterUnitEventHandler('UNIT_SPELLCAST_SUCCEEDED', 'player', addSpell)
		addonMods.UnregisterEventHandler('PLAYER_REGEN_DISABLED', enterCombat)
		addonMods.UnregisterEventHandler('PLAYER_REGEN_ENABLED', leaveCombat)
		Window:Hide()

		inGrace = false

		wipe(spellCounter)
		wipe(trackedSpells)
		wipe(pendingCasts)

		if Ticker then
			Ticker:Cancel()
			Ticker = nil
		end
		if EndTimer then
			EndTimer:Cancel()
			EndTimer = nil
		end
		combatStartTime = nil

		clearDisplay()
	end
end

-- Event Registration
addonMods.RegisterEventHandler('ZONE_CHANGED', checkZone)
addonMods.RegisterEventHandler('ZONE_CHANGED_NEW_AREA', checkZone)
addonMods.RegisterEventHandler('PLAYER_ENTERING_WORLD', checkZone)