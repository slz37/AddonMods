---@type string, addonMods
local _, addonMods = ...
if addonMods.myClass ~= 'WARLOCK' then return end

local font      = addonMods.defaultFont
local fontFlags = 'OUTLINE, SLUG'

local BR_SPELL_ID = 111400
local FLASH_COLOR = {r = 255/255, g = 108/255, b = 108/255}

-- Create visuals
local BurningRushText = UIParent:CreateFontString(nil, 'OVERLAY')
BurningRushText:Hide()

---@cast fontFlags string
BurningRushText:SetFont(font, 18, fontFlags)
BurningRushText:SetText('Burning Rush')

local statusGroup = addonMods.GetOrCreateDynamicGroup('StatusText', {
	point         = 'BOTTOM',
	relativeTo    = UIParent,
	relativePoint = 'CENTER',
	x             = 1,
	y             = -82,
	direction     = 'UP',
	spacing       = -4,
})
statusGroup:AddMember(BurningRushText, 3)
local formPulse = addonMods.CreatePulse(BurningRushText, 0.5, FLASH_COLOR, 1)

---@param spellId number
local function checkBR(_, spellId)
  if spellId ~= 111400 then return end
  local isActive = C_UnitAuras.GetPlayerAuraBySpellID(BR_SPELL_ID) ~= nil

	BurningRushText:SetShown(isActive)
	if isActive then
		addonMods.AddPulse(formPulse)
	else
		addonMods.RemovePulse(formPulse)
	end
end

-- Event Registration
addonMods.RegisterEventHandler('PLAYER_ENTERING_WORLD', function() checkBR(nil, 111400) end)
addonMods.RegisterEventHandler('SPELL_ACTIVATION_OVERLAY_GLOW_SHOW', checkBR)
addonMods.RegisterEventHandler('SPELL_ACTIVATION_OVERLAY_GLOW_HIDE', checkBR)