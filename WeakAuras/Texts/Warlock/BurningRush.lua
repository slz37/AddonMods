---@type string, addonMods
local _, addonMods = ...
if addonMods.myClass ~= 'WARLOCK' then return end

local font      = addonMods.defaultFont
local fontFlags = 'OUTLINE, SLUG'

local BR_SPELL_ID = 111400
local FLASH_COLOR = {r = 216/255, g = 108/255, b = 108/255}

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
local function showBR(_, spellId)
  if spellId ~= 111400 then return end

	BurningRushText:Show()
	addonMods.AddPulse(formPulse)
end

---@param spellId number
local function hideBR(_, spellId)
  if spellId ~= 111400 then return end

	BurningRushText:Hide()
	addonMods.RemovePulse(formPulse)
end

local function checkBR()
  local isActive = C_UnitAuras.GetPlayerAuraBySpellID(BR_SPELL_ID) ~= nil

	BurningRushText:SetShown(isActive)
	if isActive then
		addonMods.AddPulse(formPulse)
	else
		addonMods.RemovePulse(formPulse)
	end
end

-- Event Registration
addonMods.RegisterEventHandler('PLAYER_ENTERING_WORLD', checkBR)
addonMods.RegisterEventHandler('SPELL_ACTIVATION_OVERLAY_GLOW_SHOW', showBR)
addonMods.RegisterEventHandler('SPELL_ACTIVATION_OVERLAY_GLOW_HIDE', hideBR)