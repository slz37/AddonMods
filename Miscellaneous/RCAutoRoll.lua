---@type string, addonMods
local _, addonMods = ...
if not RCLootCouncil then return end

local lists = addonMods.lootLists[addonMods.myClass]
if not lists then return end

local lootFrame = RCLootCouncil.modules.RCLootFrame
local rolledEntries = {}

local TRACKS = {Adventurer = 1, Veteran = 2, Champion = 3, Hero = 4, Heroic = 4, Myth = 5, Mythic = 5, ['344'] = 6, ['389'] = 6}

local bisList            = lists.bis            or {}
local upgradeList        = lists.upgrade        or {}
local offspecBISList     = lists.offspecBIS     or {}
local offspecUpgradeList = lists.offspecUpgrade or {}
local transmogList       = lists.transmog       or {}
local ignoreList         = lists.ignore         or {}
local trackCache, ownedRanks = {}, {}

---@param link string
---@return string?
local function getTrack(link)
	if not link then return end

	local cached = trackCache[link]
	if cached ~= nil then return cached end

	local data = C_TooltipInfo and C_TooltipInfo.GetHyperlink(link)
	local ilvl = C_Item.GetDetailedItemLevelInfo(link)
	if not data or not ilvl then return end

	local track
	for _, line in ipairs(data.lines or {}) do
		if TooltipUtil and TooltipUtil.SurfaceArgs then TooltipUtil.SurfaceArgs(line) end
		local text = line.leftText

		if text then
			for name in pairs(TRACKS) do
				if not tonumber(name) then
					if text:find(name .. '%s+%d+/%d+') then
						track = name
						break
					elseif text:find('Ascendant Venomforged: ' .. name) then
						track = name
						break
					elseif (text == name or text:find('^|[cC][^|]-' .. name .. '|[rR]$')) and ilvl ~= 344 and ilvl ~= 389 then
						track = name
						break
					end
				end
			end
		end
		if track then break end
	end

	if ilvl == 344 or ilvl == 389 then trackCache[link] = tostring(ilvl) return tostring(ilvl) end

	trackCache[link] = track
	return track
end

---@return table<number, string>?
local function buildOwned()
	local owned = {}
	local function add(link)
		if not link then return end

		local id = C_Item.GetItemInfoInstant(link)
		if not id then return end

		local rank = TRACKS[getTrack(link) or ''] or 0
		if rank > (owned[id] or -1) then owned[id] = rank end
	end

	for slot = 1, 19 do
		add(GetInventoryItemLink('player', slot))
	end
	for bag = 0, NUM_BAG_SLOTS + 1 do
		for slot = 1, C_Container.GetContainerNumSlots(bag) do
			add(C_Container.GetContainerItemLink(bag, slot))
		end
	end
	return owned
end

---@param minRank number?
---@return number
local function countEquippedTier(minRank)
	local _,_, classId = UnitClass('player')
	local specIndex = GetSpecialization()
	local specId = specIndex and GetSpecializationInfo(specIndex)
	if not classId or not specId then return 0 end

	local setId
	local itemSets = C_LootJournal.GetItemSets(classId, specId)
	for _, set in ipairs(itemSets or {}) do setId = set.setID end
	if not setId then return 0 end

	local count = 0
	for slot = 1, 19 do
		local link = GetInventoryItemLink('player', slot)
		if link then
			local itemSetId = select(16, C_Item.GetItemInfo(link))
			local rank = TRACKS[getTrack(link) or ''] or 0
			if itemSetId == setId and rank >= (minRank or 0) then count = count + 1 end
		end
	end
	return count
end

---@param entry table<string, any>
---@param dropRank number
---@return table<string, any>?
local function trackMatches(entry, dropRank)
	if not entry then return end
	local minRank = TRACKS[entry.track or '']
	if minRank and (not dropRank or dropRank < minRank) then return end
	return entry
end

---@param items table<string, any>
---@param tierCount number
local function setNoteEquipped(items, tierCount)
	local setItems = {}

	for _, itemData in pairs(items) do
		if itemData.isSet then setItems[#setItems + 1] = itemData end
	end

	local note = tierCount .. '/4'
	for i = 1, #setItems do
		if setItems[i].note == '' then
			setItems[i].setNote = note
		else
			setItems[i].setNote = setItems[i].note .. ' - ' .. note
		end
	end
end

---@param list table<string, any>
---@param owned table<number, string>
---@param tierCount number
local function updateList(list, owned, tierCount)
	for _, entry in pairs(list) do
		local ids = type(entry.id) == 'table' and entry.id or {entry.id}
		local minRank = TRACKS[entry.track or ''] or 0

		-- Require all id's for entry to be equipped
		local allOwned = #ids > 0
		for _, itemId in ipairs(ids) do
			local rank = owned[itemId]
			if not rank or rank < minRank then
				allOwned = false
				break
			end
		end
		entry.equipped = allOwned
	end
	setNoteEquipped(list, tierCount)
end

---@param entry table<string, any>
---@param dropRank number
---@return boolean
local function hasAtRank(entry, dropRank)
	local ids  = type(entry.id) == 'table' and entry.id or {entry.id}
	local need = math.max(TRACKS[entry.track or ''] or 0, dropRank or 0)
	for _, itemId in ipairs(ids) do
		local rank = ownedRanks[itemId]
		if not rank or rank < need then return false end
	end
	return true
end

local function updateGear()
	local owned     = buildOwned()
	local tierCount = countEquippedTier()
	ownedRanks = owned

	updateList(bisList, owned, tierCount)
	updateList(upgradeList, owned, tierCount)
	updateList(offspecBISList, owned, tierCount)
	updateList(offspecUpgradeList, owned, tierCount)
	updateList(transmogList, owned, tierCount)
end

---@param matchText string
---@param default number
---@param buttons table<string, any>
---@param numButtons number
---@return number
local function findButtonIndex(matchText, default, buttons, numButtons)
	for i = 1, numButtons do
		local text = buttons[i].text
		if text and text:find(matchText, 1, true) then return i end
	end
	return default
end

---@param entry table<string, any>
---@param button number|string
---@param msg string
---@param note string?
---@param itemLink string
local function autoRoll(entry, button, msg, note, itemLink)
	print(msg .. itemLink)
	if note and note ~= '' then entry.item.note = note end

	rolledEntries[entry.item.sessions] = true -- This seems to be unique to each entry in the session
	lootFrame:OnRoll(entry, button)
end


---@param entry table<string, any>
---@param bis table<string, any>
---@param upgrade table<string, any>
---@return boolean
local function shouldRollUpgrade(entry, bis, upgrade, dropRank)
	-- Tier pieces/curios are gated by the tier count check
	if entry.isSet or type(entry.slot) == 'table' then return true end

	local slot    = entry.slot
	local twoSlot = (slot == 'Ring' or slot == 'Trinket')

	local mine = {}
	for _, id in ipairs(type(entry.id) == 'table' and entry.id or {entry.id}) do mine[id] = true end

	-- One value per distinct item, even if it is in both BIS and upgrade lists
	local best = {}
	local function consider(v, value)
		if v == entry or v.slot ~= slot or not hasAtRank(v, dropRank) then return end
		local ids = type(v.id) == 'table' and v.id or {v.id}
		if mine[ids[1]] then return end
		local key = table.concat(ids, ',')
		if not best[key] or value < best[key] then best[key] = value end
	end

	for _, v in pairs(bis)     do consider(v, 0) end
	for _, v in pairs(upgrade) do consider(v, v.priority or math.huge) end

	local ranks = {}
	for _, value in pairs(best) do ranks[#ranks + 1] = value end
	table.sort(ranks)

	local needed = twoSlot and 2 or 1
	if #ranks < needed then return true end
	return (entry.priority or math.huge) < ranks[needed]
end

-- Override RCLC update method for loot frame
hooksecurefunc(RCLootCouncil, 'OnLootTableReceived', function() wipe(rolledEntries) end)
hooksecurefunc(lootFrame, 'Update', function(self)
	if IsShiftKeyDown() then return end
	if not self.EntryManager or not self.EntryManager.entries then return end

	for _, entry in ipairs(self.EntryManager.entries) do
		if entry and not entry.rolled and entry.item and not rolledEntries[entry.item.sessions] then
			rolledEntries[entry.item.sessions] = true
			C_Timer.After(1, function()
				if not entry or entry.rolled or not entry.item then return end
				if not lootFrame.EntryManager or not lootFrame.EntryManager.entries then return end

				local stillExists = false
				for _, activeEntry in ipairs(lootFrame.EntryManager.entries) do
					if activeEntry == entry then
						stillExists = true
						break
					end
				end
				if not stillExists then return end

				local itemLink = entry.item.link
				local itemName = C_Item.GetItemInfo(itemLink)
				local dropRank = itemName and TRACKS[getTrack(itemLink) or '']

				if not (itemName and dropRank) then
					entry.tries = (entry.tries or 0) + 1
					if entry.tries < 5 then
						rolledEntries[entry.item.sessions] = nil
						C_Timer.After(1, function() lootFrame:Update() end)
					else
						print('|Cffff0000Could not read item data, not auto-rolling|r ' .. itemLink)
					end
					return
				end

				local numButtons = RCLootCouncil:GetNumButtons(entry.type)
				local buttons    = RCLootCouncil:GetButtons(entry.type)

				-- Skip curios when 4-set complete
				local tierComplete = countEquippedTier(dropRank) >= 4
				local function skipIfTierDone(e)
					if tierComplete and e and e.isSet then return end
					return e
				end

				local bisEntry            = skipIfTierDone(trackMatches(bisList[itemName], dropRank))
				local upgradeEntry        = skipIfTierDone(trackMatches(upgradeList[itemName], dropRank))
				local transmogEntry       = skipIfTierDone(trackMatches(transmogList[itemName], dropRank))
				local offspecBISEntry     = skipIfTierDone(trackMatches(offspecBISList[itemName], dropRank))
				local offspecUpgradeEntry = skipIfTierDone(trackMatches(offspecUpgradeList[itemName], dropRank))
				local ignoreEntry         = ignoreList[itemName]

				-- Ignore
				if ignoreEntry then return end
				-- BIS
				if bisEntry then
					if not bisEntry.equipped then
						local button = findButtonIndex('BIS (Have Crests)', 1, buttons, numButtons)
						autoRoll(entry, button, '|Cff00ff00Auto-need on|r ', bisEntry.setNote or bisEntry.note, itemLink)
						return
					end
				end
				-- UPGRADE
				if upgradeEntry then
					if not hasAtRank(upgradeEntry, dropRank) and shouldRollUpgrade(upgradeEntry, bisList, upgradeList, dropRank) then
						local button = findButtonIndex('Upgrade', 3, buttons, numButtons)
						autoRoll(entry, button, '|CffFFFFC5Auto-upgrade on |r ', upgradeEntry.setNote or upgradeEntry.note, itemLink)
						return
					end
				end
				-- OFFSPEC BIS
				if offspecBISEntry then
					if not offspecBISEntry.equipped then
						local button = findButtonIndex('Offspec', 5, buttons, numButtons)
						autoRoll(entry, button, '|CffFFFFC5Auto-offspec BIS on |r ', offspecBISEntry.setNote or offspecBISEntry.note, itemLink)
						return
					end
				end
				-- OFFSPEC UPGRADE
				if offspecUpgradeEntry then
					if not hasAtRank(offspecUpgradeEntry, dropRank) and shouldRollUpgrade(offspecUpgradeEntry, offspecBISList, offspecUpgradeList, dropRank) then
						local button = findButtonIndex('Offspec', 5, buttons, numButtons)
						autoRoll(entry, button, '|CffFFFFC5Auto-offspec Upgrade on |r ', offspecUpgradeEntry.setNote or offspecUpgradeEntry.note, itemLink)
						return
					end
				end
				-- TRANSMOG
				if transmogEntry then
					if not transmogEntry.equipped then
						local button = findButtonIndex('Misc', 6, buttons, numButtons)
						autoRoll(entry, button, '|Cff90D5FFAuto-roll Misc on|r ', transmogEntry.note, itemLink)
						return
					end
				end
				autoRoll(entry, 'PASS', '|Cffff0000Auto-passed on|r ', nil, itemLink)
			end)
			return
		end
	end
end)

-- Event Registration
addonMods.RegisterEventHandler('PLAYER_EQUIPMENT_CHANGED', updateGear)
addonMods.RegisterEventHandler('BAG_UPDATE_DELAYED', updateGear)
updateGear()