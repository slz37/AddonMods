---@type string, addonMods
local _, addonMods = ...
if addonMods.myClass ~= 'DEATHKNIGHT' then return end

local texture	= addonMods.defaultTexture
local font		= addonMods.defaultFont

local ns = EllesmereUI and EllesmereUI._ModuleNS and EllesmereUI._ModuleNS['EllesmereUICooldownManager']
if not ns then return end

local SPELL_ID = 46585
local ICON_ID  = 1100170
local DURATION = 60

local currentIcon, endTime, totemUpdates, isActive, lastSecond

local Icon = addonMods.NewIcon({
	w               = 31,
	h               = 25,
	zoom            = 0.16,
	keepAspectRatio = true,
	scaleX          = 1,
	scaleY          = 1,
	texXOffset 			= 0,
	texYOffset 			= 0,
	anchorPoint     = 'CENTER',
	relativeFrame   = UIParent,
	relativePoint   = 'CENTER',
	xOffset         = 0,
	yOffset         = 0,
	texture 				= ICON_ID,
	desaturated			= false,
	borders = {
		{
			inset       = 0,
			edgeFile    = texture,
			edgeSize    = 2,
			borderColor = {r = 0, g = 0, b = 0, a = 1},
			levelOffset = 2,
		},
	},
	texts = {
		duration = {
			font              = font,
			fontSize          = 12,
			fontFlags         = 'OUTLINE, SLUG',
			fontAnchorPoint   = 'BOTTOM',
			fontRelativePoint = 'BOTTOM',
			fontXOffset       = 0,
			fontYOffset       = 0,
			fontColor         = {r = 134/255, g = 255/255, b = 119/255, a = 1},
			parent						= 1
		},
	},
})

---@param barKey string
---@return table<string, any>?
local function findIconForSpell(barKey)
  local icons = ns.cdmBarIcons and ns.cdmBarIcons[barKey]
  if not icons then return end

  for _, icon in ipairs(icons) do
    local fc = ns._ecmeFC[icon]
    if fc and (fc.spellID == SPELL_ID or fc.baseSpellID == SPELL_ID or fc.resolvedSid == SPELL_ID) then
      return icon
    end
  end
end

---@param barKey string
local function anchorToIcon(barKey)
  local barData = ns.barDataByKey[barKey]
  if not (barData and barData.name == 'Utility') then return end

  local icon = findIconForSpell(barKey)
  if icon == currentIcon then return end

  currentIcon = icon
  Icon:ClearAllPoints()
  if icon then
    Icon:SetPoint('BOTTOM', icon, 'BOTTOM', 0, 0)
    Icon:SetFrameLevel(icon:GetFrameLevel() + 100)
  end
end

local function stopCountdown()
  totemUpdates = nil
  Icon:RemoveCallback()
  Icon:GetText('duration'):SetText('')
  Icon:Hide()
end

---@param self table<string, any>
local function onUpdate(self)
  local remaining = endTime - GetTime()
  if remaining <= 0 then
    stopCountdown()
    return
  end

  -- Only write the text when the displayed number changes
  local second = math.ceil(remaining)
  if second ~= lastSecond then
    lastSecond = second
    self:GetText('duration'):SetText(second)
  end
end

---@param spellId number
local function checkCast(_,_,_, spellId)
  if spellId ~= SPELL_ID then return end

  endTime = GetTime() + DURATION
  totemUpdates = 0
  lastSecond = DURATION
  Icon:GetText('duration'):SetText(DURATION)
  Icon:Show()
  Icon:AddCallback(onUpdate)
end

local function checkTotem()
  if not totemUpdates then return end

  totemUpdates = totemUpdates + 1
  if totemUpdates >= 2 then stopCountdown() end
end

local function checkSpecialization()
  local specIndex = C_SpecializationInfo.GetSpecialization()
  local specId    = C_SpecializationInfo.GetSpecializationInfo(specIndex)
  local eligible  = specId == 250 or specId == 251 -- blood/frost
  if eligible == isActive then return end
  isActive = eligible

  if eligible then
    addonMods.RegisterUnitEventHandler('UNIT_SPELLCAST_SUCCEEDED', 'player', checkCast)
    addonMods.RegisterEventHandler('PLAYER_TOTEM_UPDATE', checkTotem)
    for barKey in pairs(ns.barDataByKey) do anchorToIcon(barKey) end
  else
    currentIcon = nil
    Icon:ClearAllPoints()
    stopCountdown()
    addonMods.UnregisterUnitEventHandler('UNIT_SPELLCAST_SUCCEEDED', 'player', checkCast)
    addonMods.UnregisterEventHandler('PLAYER_TOTEM_UPDATE', checkTotem)
  end
end

-- Event Registration
hooksecurefunc(ns, 'LayoutCDMBar', function(barKey) if isActive then anchorToIcon(barKey) end end)
addonMods.RegisterEventHandler('PLAYER_ENTERING_WORLD', checkSpecialization)
addonMods.RegisterEventHandler('ACTIVE_TALENT_GROUP_CHANGED', checkSpecialization)