---@type string, addonMods
local _, addonMods = ...

local font      = addonMods.defaultFont
local fontFlags = 'OUTLINE, SLUG'

local FLASH_COLOR = {r = 216/255, g = 108/255, b = 108/255}
local SOUND_PATH  = 'Interface\\AddOns\\AddonMods\\Media\\Sounds\\IM.ogg'

local CONTEXT_BY_DIFFICULTY = {
	[23]  = 'MP',
	[15]  = 'Raid',
	[16]  = 'Raid',
	[233] = 'Raid',
}
local DEFAULT_LOADOUTS = {
	MP   = 'M+',
	Raid = {
		['The Tidebound Grotto']      = 'Nymrissa',

		['The Soulcoil Well']         = 'Nekzali',
		['The Venomducts']            = 'Sentinels',
		['The Chamber of Virulence']  = 'Vashnik',
		['Mor\'zahi\'s Tomb']         = 'Explorers',
		['Altar of the Six Winds']    = 'Sszorak',
		['Pit of Fangs']              = 'Fangs',
		['The Coiled Altar']          = 'Altar',
		['The Tomb of Ula\'tek']      = 'Ulatek',

		['The Unbinding of Kith\'ix'] = 'Kithix',

		['Thraegar\'s Breach'] 				 = 'Azhemoth',
		['The Archaedas Gate'] 				 = 'Kethrezar',
		['The Radiant Forge'] 				 = 'Eccutus',
		['Path of the Watcher'] 			 = 'Vixilath',
		[2709]												 = 'Gemellus/Oracle',
		[2710] 												 = 'Archaedas',
		['Precipice of the Worldsoul'] = 'Xalatath',

		['The Gearhold'] = 'Noctinaxx'
	},
}
local SPEC_LOADOUTS = {
	[1480] = {
		Raid = {
			['Thraegar\'s Breach']         = 'VS Cleave',
			['The Archaedas Gate']         = 'VS ST',
			['The Radiant Forge']          = 'VS ST',
			['Path of the Watcher']        = 'Anni Cleave',
			[2709]                         = 'VS Cleave',
			[2710]                         = 'VS Cleave',
			['Precipice of the Worldsoul'] = 'VS Cleave',

			['The Gearhold']               = 'VS Cleave',
		},
	},
}

-- Create visuals
local TalentText = UIParent:CreateFontString(nil, 'OVERLAY')
TalentText:Hide()

---@cast fontFlags string
TalentText:SetFont(font, 18, fontFlags)
TalentText:SetText('Check Talents')

local statusGroup = addonMods.GetOrCreateDynamicGroup('StatusText', {
	point         = 'BOTTOM',
	relativeTo    = UIParent,
	relativePoint = 'CENTER',
	x             = 1,
	y             = -82,
	direction     = 'UP',
	spacing       = -4,
})
statusGroup:AddMember(TalentText, 1)
local talentPulse = addonMods.CreatePulse(TalentText, 0.5, FLASH_COLOR, 1)

---@param loadouts table<string, string>
---@param uiMapId number?
---@param zoneText string?
---@param subzoneText string?
---@return string?
local function lookupRaidLoadout(loadouts, uiMapId, zoneText, subzoneText)
	if not loadouts then return end
	return loadouts[uiMapId] or loadouts[subzoneText] or loadouts[zoneText]
end

local function checkTalents()
	RunNextFrame(function()
		local _,_, difficultyId  = GetInstanceInfo()
		local context = CONTEXT_BY_DIFFICULTY[difficultyId]
		if not context then
			TalentText:Hide()
			addonMods.RemovePulse(talentPulse)
			return
		end 

		local specIndex = C_SpecializationInfo.GetSpecialization()
		if not specIndex then return end

		local specId = C_SpecializationInfo.GetSpecializationInfo(specIndex)
		if not specId or specId == 0 then return end

		local configId = C_ClassTalents.GetLastSelectedSavedConfigID(specId)
		if not configId then return end

		local configInfo = C_Traits.GetConfigInfo(configId)
		if not configInfo then return end

		local currentLoadoutName = configInfo.name
		local specLoadouts       = SPEC_LOADOUTS[specId]

		local loadoutName
		if context == 'MP' then -- Can't change talents in M+, so just look for mythic dungeon
			loadoutName = (specLoadouts and specLoadouts.MP) or DEFAULT_LOADOUTS.MP
		elseif context == 'Raid' then
			local zoneText    = GetZoneText()
			local subzoneText = GetSubZoneText()
			local uiMapId     = C_Map.GetBestMapForUnit('player')
			if not zoneText and not subzoneText or not uiMapId then return end

			loadoutName = lookupRaidLoadout(specLoadouts and specLoadouts.Raid, uiMapId, zoneText, subzoneText)
				or lookupRaidLoadout(DEFAULT_LOADOUTS.Raid, uiMapId, zoneText, subzoneText)
		end

		if loadoutName and currentLoadoutName ~= loadoutName and not InCombatLockdown() then
			if not TalentText:IsShown() then PlaySoundFile(SOUND_PATH, 'Master') end -- Don't spam sounds
			TalentText:Show()
			addonMods.AddPulse(talentPulse)
		else
			TalentText:Hide()
			addonMods.RemovePulse(talentPulse)
		end
	end)
end

-- Event Registration
addonMods.RegisterEventHandler('CHALLENGE_MODE_START', checkTalents)
addonMods.RegisterEventHandler('PLAYER_REGEN_ENABLED', checkTalents)
addonMods.RegisterEventHandler('PLAYER_REGEN_DISABLED', checkTalents)
addonMods.RegisterEventHandler('PLAYER_TALENT_UPDATE', checkTalents)
addonMods.RegisterEventHandler('ACTIVE_TALENT_GROUP_CHANGED', checkTalents)
addonMods.RegisterEventHandler('TRAIT_CONFIG_UPDATED', checkTalents)
addonMods.RegisterEventHandler('ZONE_CHANGED', checkTalents)
addonMods.RegisterEventHandler('ZONE_CHANGED_INDOORS', checkTalents)
addonMods.RegisterEventHandler('ZONE_CHANGED_NEW_AREA', checkTalents)