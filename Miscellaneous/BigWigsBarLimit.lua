---@type string, addonMods
local _, addonMods = ...
if not BigWigsAPI then return end

local TOTAL_LIMIT

local candy = LibStub('LibCandyBar-3.0')
local owner = {}
local bars, hiddenByUs = {}, {}
local pending = false

local function Enforce()
	pending = false
	local list = {}
	for bar in next, bars do
		list[#list + 1] = bar
	end
	table.sort(list, function(a, b) return a:GetRemainingTime() < b:GetRemainingTime() end)

	for i = 1, #list do
		local bar = list[i]
		if i > TOTAL_LIMIT then
			bar:SetAlpha(0)
			if bar:Get('bigwigs:tooltip') then
				bar.candyBarIconFrame:EnableMouse(false)
			end
			bar:Set('bigwigs:notvisible', true)
			hiddenByUs[bar] = true
		elseif hiddenByUs[bar] then
			bar:SetAlpha(1)
			if bar:Get('bigwigs:tooltip') then
				bar.candyBarIconFrame:EnableMouse(true)
			end
			bar:Set('bigwigs:notvisible', nil)
			hiddenByUs[bar] = nil
		end
	end
end

local function Queue()
	if not pending then
		pending = true
		C_Timer.After(0, Enforce)
	end
end

---@param bar string
local function OnBar(_,_, bar)
	bars[bar] = true
	Queue()
end

local function loadDB()
	local barsPlugin  = BigWigs:GetPlugin('Bars')
	local db          = barsPlugin.db.profile
	TOTAL_LIMIT = db.visibleBarLimit
end

---@param self table<string, any>
---@param addonName string
local function addonLoaded(self, addonName)
	if addonName ~= 'BigWigs_Plugins' then return end

	-- DB can only be read once plugins module has loaded, don't want to prematurely load it
	addonMods.UnregisterEventHandler('ADDON_LOADED', addonLoaded)
	C_Timer.After(2, loadDB)
end

BigWigsLoader.RegisterMessage(owner, 'BigWigs_BarCreated', OnBar)
BigWigsLoader.RegisterMessage(owner, 'BigWigs_BarEmphasized', OnBar)

candy.RegisterCallback(owner, 'LibCandyBar_Stop', function(_, bar)
	bars[bar] = nil
	hiddenByUs[bar] = nil
	Queue()
end)

-- Event Registration
addonMods.RegisterEventHandler('ADDON_LOADED', addonLoaded)