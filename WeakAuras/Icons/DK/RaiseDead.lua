---@type string, addonMods
local _, addonMods = ...
if addonMods.myClass ~= 'DEATHKNIGHT' then return end

local texture	= addonMods.defaultTexture
local font		= addonMods.defaultFont
local fontFlags = 'OUTLINE, SLUG'
---@cast fontFlags string

local ns = EllesmereUI and EllesmereUI._ModuleNS and EllesmereUI._ModuleNS['EllesmereUICooldownManager']
if not ns then return end

local SPELL_ID = 46585
local ICON_ID  = 1100170
local DURATION = 60

local currentIcon, endTime, totemUpdates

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

---@param displayName string
---@return string?
local function findBarKeyByName(displayName)
  for key, barData in pairs(ns.barDataByKey) do
    if barData.name == displayName then return key end
  end
end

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

local function anchorToIcon()
  local barKey = findBarKeyByName('Utility')
  if not barKey then return end

  local icon = findIconForSpell(barKey)
  if not icon then return end

  if icon ~= currentIcon then
    Icon:ClearAllPoints()
    Icon:SetPoint('BOTTOM', icon, 'BOTTOM', 0, 0)
		Icon:SetFrameLevel(icon:GetFrameLevel() + 100)
    currentIcon = icon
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

	self:GetText('duration'):SetText(math.ceil(remaining))
end

---@param spellId number
local function checkCast(_,_,_, spellId)
	if spellId ~= SPELL_ID then return end

	endTime = GetTime() + DURATION
	totemUpdates = 0

	local text = Icon:GetText('duration')
	text:SetText(DURATION)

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
	local specId 		= C_SpecializationInfo.GetSpecializationInfo(specIndex)

	-- Only show for blood/frost
	if specId == 250 or specId == 251 then
		anchorToIcon()
		addonMods.RegisterUnitEventHandler('UNIT_SPELLCAST_SUCCEEDED', 'player', checkCast)
		addonMods.RegisterEventHandler('PLAYER_TOTEM_UPDATE', checkTotem)
	else
		stopCountdown()
		addonMods.UnregisterUnitEventHandler('UNIT_SPELLCAST_SUCCEEDED', 'player', checkCast)
		addonMods.UnregisterEventHandler('PLAYER_TOTEM_UPDATE', checkTotem)
	end
end

-- Event Registration
hooksecurefunc(ns, 'LayoutCDMBar', function(calledBarKey) checkSpecialization() end)
addonMods.RegisterEventHandler('PLAYER_ENTERING_WORLD', checkSpecialization)
addonMods.RegisterEventHandler('ACTIVE_TALENT_GROUP_CHANGED', checkSpecialization)