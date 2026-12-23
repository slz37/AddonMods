---@type string, addonMods
local _, addonMods = ...
if not EllesmereUI then return end

local font 			= addonMods.defaultFont
local fontFlags = 'OUTLINE, SLUG'
---@cast fontFlags string

local VALID_SPECS = {
	[252] = true, -- Unholy
	[265] = true, -- Affliction
	[266] = true, -- Demonology
	[267] = true, -- Destruction
}

local PetTarget = UIParent:CreateFontString()
PetTarget:SetFont(font, 12, fontFlags)

local function checkPetTarget()
	local targetName = UnitName('pettarget')

	if targetName then
		PetTarget:SetText('» ' .. targetName)
	else
		PetTarget:SetText('')
	end
end

local function checkSpec()
	local specIndex 	= C_SpecializationInfo.GetSpecialization()
	local specId 			= C_SpecializationInfo.GetSpecializationInfo(specIndex)
	local isValidSpec = VALID_SPECS[specId]

	if isValidSpec then
		addonMods.RegisterUnitEventHandler('UNIT_TARGET', 'pet', checkPetTarget)
		addonMods.RegisterUnitEventHandler('UNIT_PET', 'player', checkPetTarget)
		checkPetTarget()
	else
		PetTarget:SetText('')
		addonMods.UnregisterUnitEventHandler('UNIT_TARGET', 'pet', checkPetTarget)
		addonMods.UnregisterUnitEventHandler('UNIT_PET', 'player', checkPetTarget)
	end
end

local function playerEnteringWorld()
	local PetFrame = _G['EllesmereUIUnitFrames_Pet']._textOverlay
	PetTarget:SetPoint('CENTER', PetFrame, 'CENTER', 0, 0)
	PetTarget:SetParent(PetFrame)
	checkSpec()

	addonMods.UnregisterEventHandler('PLAYER_ENTERING_WORLD', playerEnteringWorld)
end

-- Event Registration
addonMods.RegisterEventHandler('PLAYER_ENTERING_WORLD', playerEnteringWorld)
addonMods.RegisterEventHandler('ACTIVE_TALENT_GROUP_CHANGED', checkSpec)