---@type string, addonMods
local _, addonMods = ...
if addonMods.myClass ~= 'PRIEST' then return end

local texture   = addonMods.defaultTexture
local font      = addonMods.defaultFont
local fontFlags = 'OUTLINE, SLUG'
---@cast fontFlags string

local ns = EllesmereUI and EllesmereUI._ModuleNS and EllesmereUI._ModuleNS['EllesmereUICooldownManager']
if not ns then return end

local BASE_SPELL_ID = 121536
local AURA_ID       = 121557
local ICON_ID       = 642580

local currentIcon

local DurationFormatter = C_StringUtil.CreateNumericRuleFormatter()
DurationFormatter:SetBreakpoints({
	{threshold = 0,     format = '%d'},
})

local Container = CreateFrame('AuraContainer', nil, UIParent, 'CustomAuraContainerTemplate')
Container:SetSize(1, 1)
Container:SetUnit('player')

Container:AddAuraGroup('angelicfeather', 'HELPFUL|PLAYER', {
	maxFrameCount = 1,
	sortMethod    = AuraContainerSortMethod.Expiration,
	candidateFilters = {
		includeSpellIDs = {[AURA_ID] = true},
	},
	layout = {
		elementSpacing = 1,
	},
	initializeFrame = function(auraButton)
		PixelUtil.SetSize(auraButton, 31, 25)
    auraButton:SetMouseMotionEnabled(false)
		auraButton:SetFrameStrata('HIGH')

		-- Icon
		local Icon = auraButton:CreateTexture(nil, 'ARTWORK')
		Icon:SetAllPoints(auraButton)
		Icon:SetTexture(ICON_ID)
    Icon:SetTexCoord(0.04, 1 - 0.04, (0.04 + 0.1), 1 - (0.04 + 0.1))

		-- Text frame
		local TextFrame = CreateFrame('Frame', nil, auraButton)
		TextFrame:SetAllPoints(auraButton)
		TextFrame:SetFrameLevel(auraButton:GetFrameLevel() + 6)

		-- Duration text
		local Duration = TextFrame:CreateFontString(nil, 'OVERLAY')
		Duration:SetPoint('BOTTOM', auraButton, 'BOTTOM', 0, 0)
		Duration:SetFont(font, 12, fontFlags)
    Duration:SetTextColor(0.52549022436142, 1, 0.46666669845581, 1)
		auraButton:SetDurationText(Duration, {textFormatter = DurationFormatter})

		-- Border
		local inset       = 0
		local edgeFile    = texture
		local edgeSize    = 2
		local borderColor = {r = 0, g = 0, b = 0, a = 1}

		local Border = CreateFrame('Frame', nil, auraButton, 'BackdropTemplate')
		Border:SetBackdrop({
			edgeFile = edgeFile,
			edgeSize = edgeSize,
			insets   = {left = inset, right = inset, top = inset, bottom = inset},
		})
		Border:SetBackdropColor(0, 0, 0, 0)
		Border:SetBackdropBorderColor(borderColor.r, borderColor.g, borderColor.b, borderColor.a)
		Border:ClearAllPoints()
		Border:SetPoint('BOTTOMLEFT', auraButton, 'BOTTOMLEFT', 0, 0)
		Border:SetPoint('TOPRIGHT', auraButton, 'TOPRIGHT', 0, 0)
		Border:SetFrameStrata('HIGH')

		-- Stack levels so multiple borders layer predictably instead of z-fighting.
		local levelOffset = 2
		Border:SetFrameLevel(auraButton:GetFrameLevel() + 2 + levelOffset)
	end,
})

local StacksFrame = CreateFrame('Frame', nil, Container)
StacksFrame:SetSize(31, 25)

local StacksText = StacksFrame:CreateFontString(nil, 'OVERLAY')
StacksText:SetPoint('TOPRIGHT', StacksFrame, 'TOPRIGHT', 3, 0)
StacksText:SetFont(font, 12, fontFlags)

---@param barKey string
---@return table<string, any>?
local function findIconForSpell(barKey)
  local icons = ns.cdmBarIcons and ns.cdmBarIcons[barKey]
  if not icons then return end

  for _, icon in ipairs(icons) do
    local fc = ns._ecmeFC[icon]
    if fc and (fc.spellID == BASE_SPELL_ID or fc.baseSpellID == BASE_SPELL_ID or fc.resolvedSid == BASE_SPELL_ID) then
      return icon
    end
  end
end

---@param barKey string
local function anchorToIcon(barKey)
  local barData = ns.barDataByKey[barKey]
  if not (barData and barData.name == 'Utility (Hidden)') then return end

  local icon = findIconForSpell(barKey)
  if icon == currentIcon then return end
  currentIcon = icon

  Container:ClearAllPoints()
  StacksFrame:ClearAllPoints()
  if not icon then
    StacksFrame:Hide()
    return
  end

  Container:SetPoint('BOTTOM', icon, 'BOTTOM', 0, 0)

  StacksFrame:SetParent(icon)
  StacksFrame:SetAllPoints(icon)
  StacksFrame:SetFrameStrata('HIGH')
  StacksFrame:SetFrameLevel(100)

  -- Required to force stacks above aura container
  StacksFrame:SetFixedFrameStrata(true)
  StacksFrame:SetFixedFrameLevel(true)
end

local function updateCharges()
  local info = C_Spell.GetSpellCharges(BASE_SPELL_ID)
  if info then StacksText:SetText(tostring(info.currentCharges)) end
end

local function onEnteringWorld()
  for barKey in pairs(ns.barDataByKey) do anchorToIcon(barKey) end
  updateCharges()
end

hooksecurefunc(ns, 'LayoutCDMBar', anchorToIcon)
addonMods.RegisterEventHandler('PLAYER_ENTERING_WORLD', onEnteringWorld)
addonMods.RegisterEventHandler('SPELL_UPDATE_CHARGES', updateCharges)