---@type string, addonMods
local _, addonMods = ...
if not RaiderIO then return end

local font      = addonMods.defaultFont
local fontFlags = 'OUTLINE, SLUG'
---@cast fontFlags string

local VALID_ZONES = {
	['Dornogal']        = true,
	['Silvermoon City'] = true,
	['Stormwind City']  = true,
	['Orgrimmar'] 			= true,
}
local BASE_TEXT = 'Targeted by:'

local display
local Ticker

-- Create visuals
local TargetedText = UIParent:CreateFontString(nil, 'OVERLAY')

TargetedText:SetPoint('CENTER', 600, 100)
TargetedText:SetFont(font, 24, fontFlags)
TargetedText:SetJustifyH('LEFT')

---@param unit string
local function parseUnit(unit)
	local targetsMe = UnitIsUnit(unit .. 'target', 'player')
	if not issecretvalue(targetsMe) and targetsMe then
		local unitName        = UnitName(unit)
		local _, englishClass = UnitClass(unit)
		local color 					= RAID_CLASS_COLORS[englishClass]['colorStr']

		-- Guild Name/Rank
		local guildName, guildRankName = GetGuildInfo(unit)
		local guildFormatted
		if guildName then
			guildFormatted = ' <' .. guildName .. '>' .. ' - ' .. guildRankName
		else
			guildFormatted = ''
		end

		-- Mythic Prog/M+ Rating
		local rio    = RaiderIO.GetProfile(unit)
		local curMP  = rio and rio.mythicKeystoneProfile and rio.mythicKeystoneProfile.currentScore
		local mainMP = rio and rio.mythicKeystoneProfile and rio.mythicKeystoneProfile.mainCurrentScore

		local curRaid
		if rio and rio.raidProfile and rio.raidProfile.progress then
			for _, tab in pairs(rio.raidProfile.progress) do
				local diffId    = tab.difficulty
				local maxBosses = tab.raid and tab.raid.bossCount
				local ordinal 	= tab.raid and tab.raid.ordinal
				if diffId == 3 and ordinal == 1 and maxBosses then
					curRaid = tab.progressCount .. '/' .. maxBosses .. 'M'
				end
			end
		end

		local mainRaid
		if rio and rio.raidProfile and rio.raidProfile.mainProgress then
			for _, tab in pairs(rio.raidProfile.mainProgress) do
				local diffId    = tab.difficulty
				local maxBosses = tab.raid and tab.raid.bossCount
				local ordinal 	= tab.raid and tab.raid.ordinal
				if diffId == 3 and ordinal == 1 and maxBosses then
					mainRaid = tab.progressCount .. '/' .. maxBosses .. 'M'
				end
			end
		end

		local rioText = ''
		if curMP and curMP > 0   then rioText = 'M+ ' .. curMP																										 end
		if mainMP and mainMP > 0 then rioText = rioText .. (rioText ~= '' and '\n' or '') .. 'M+ Main ' .. mainMP  end
		if curRaid  						 then rioText = rioText .. (rioText ~= '' and '\n' or '') .. curRaid							 end
		if mainRaid     				 then rioText = rioText .. (rioText ~= '' and '\n' or '') .. 'Main ' .. mainRaid   end

		-- Add to display
		if string.len(display) > 0 then
			display = display .. '\n' .. '|c' .. color .. unitName .. '|r' .. guildFormatted .. '\n' .. rioText
		else
			display = '|c' .. color .. unitName .. '|r' .. guildFormatted .. '\n' .. rioText
		end
		display = display .. '\n'
	end
end

local function checkTargets()
	local nameplates = C_NamePlate.GetNamePlates()
  local numUnits   = #nameplates
	display   			 = BASE_TEXT

	for i = 1, numUnits do
		local unit = nameplates[i].unitToken
		parseUnit(unit)
	end

	TargetedText:SetText(display)
end

local function cancelTicker()
  if not Ticker then return end
	Ticker:Cancel()
	Ticker = nil
end

local function startTicker()
	if Ticker then return end
	Ticker = C_Timer.NewTicker(0.1, checkTargets)
end

local function checkZone()
	local zoneName = GetZoneText()

	if VALID_ZONES[zoneName] then
		TargetedText:Show()
		startTicker()
	else
		TargetedText:Hide()
		cancelTicker()
	end
end

-- Event Registration
addonMods.RegisterEventHandler('ZONE_CHANGED', checkZone)
addonMods.RegisterEventHandler('ZONE_CHANGED_NEW_AREA', checkZone)
addonMods.RegisterEventHandler('PLAYER_ENTERING_WORLD', checkZone)