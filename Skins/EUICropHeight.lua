---@type string, addonMods
local _, addonMods = ...
if not EllesmereUI then return end

local ns = EllesmereUI._ModuleNS and EllesmereUI._ModuleNS['EllesmereUICooldownManager']
if not ns then return end

local overrideCache
local PP    = EllesmereUI.PP
local onePx = PP.mult

local heightRatios = {
  ['Cooldowns']         	= 68,
  ['Utility']           	= 80,
  ['Utility Overlay 1'] 	= 80,
  ['Utility Overlay 2'] 	= 80,
  ['Buffs']             	= 80.4,
  ['Defensives']        	= 65,
  ['Trinkets']          	= 66,
  ['Utility (Hidden)']  	= 80,
  ['Cooldowns Overlay 1'] = 68,
  ['Cooldowns Overlay 2'] = 68,
  ['Cooldowns Overlay 3'] = 68,
  ['Floating Center']   	= 77.6,
  ['Floating Left']     	= 77.6,
  ['Floating Right']    	= 77.6,
}

local specGroupOverrides  = {
  ['Frost'] = {
		['Defensives'] = 75,
	},
}

---@return table<string, any>?
local function specGroupOverride()
  if overrideCache ~= nil then return overrideCache or nil end

  local specIndex = C_SpecializationInfo.GetSpecialization()
  if not specIndex then return end

  local specId  = C_SpecializationInfo.GetSpecializationInfo(specIndex)
  local profile = EllesmereUI.GetActiveProfileData()
  if not (specId and profile) then return end

  overrideCache = false
  for _, group in ipairs(profile.specOverrideGroups or {}) do
    local override = specGroupOverrides[group.name]
    if override then
      for _, id in ipairs(group.specs) do
        if id == specId then
          overrideCache = override
          return override
        end
      end
    end
  end
end

---@param barName string
---@return number
local function getRatio(barName, iconCount)
  if barName == 'Defensives' and iconCount == 7 then
    local override = specGroupOverride()
    if override and override[barName] then return override[barName] end
  end
  return heightRatios[barName]
end

---@param icon Frame
---@return boolean
local function isDropped(icon)
  local fc = ns._ecmeFC and ns._ecmeFC[icon]
  return fc and (fc._cdStateShiftHidden or fc._missingActiveHidden)
end

---@param icon Frame
---@return number
local function scaleOf(icon)
  local s = icon:GetScale() or 1
  return s < 0.01 and 1 or s
end

---@param barKey string
local function applyBar(barKey)
  local barData = ns.barDataByKey and ns.barDataByKey[barKey]
  if not (barData and barData.enabled and barData.iconShape == 'cropped') then return end

  local frame    = ns.cdmBarFrames and ns.cdmBarFrames[barKey]
  local allIcons = ns.cdmBarIcons and ns.cdmBarIcons[barKey]
  if not (frame and allIcons and #allIcons > 0) then return end

  local grow = barData.growDirection or 'CENTER'
  if not (grow == 'RIGHT' or grow == 'LEFT' or (grow == 'CENTER' and not barData.verticalOrientation)) then return end

  local pct = getRatio(barData.name, #allIcons)
  if not pct then return end

  local rawH  = math.floor((barData.iconSize or 36) * pct / 100 + 0.5)
  local iconH = math.floor(rawH / onePx + 0.5) * onePx

  local dirty = false
  for i = 1, #allIcons do
    local icon = allIcons[i]
    if EllesmereUI.IS_122 == true and ns.CdmSkip(icon) then return end
    if not isDropped(icon)
      and math.abs(icon:GetHeight() * scaleOf(icon) - iconH) > onePx / 2 then
      dirty = true
    end
  end
  if not dirty then return end

  local icons = {}
  for i = 1, #allIcons do
    if not isDropped(allIcons[i]) then icons[#icons + 1] = allIcons[i] end
  end

  local iconW   = math.floor(icons[1]:GetWidth() * scaleOf(icons[1]) / onePx + 0.5) * onePx
  local spacing = math.floor((barData.spacing or 2) / onePx + 0.5) * onePx

  local stride, rows, topCount = ns.ComputeTopRowStride(barData, #icons)
  local reversed     = ns.CDMRowsReversed(barData)
  local stepW, stepH = iconW + spacing, iconH + spacing

  for i, icon in ipairs(icons) do
    local col, row, rowCount
    if i <= topCount then
      col, row, rowCount = i - 1, 0, topCount
    else
      local idx = i - topCount - 1
      col, row, rowCount = idx % stride, 1 + math.floor(idx / stride), #icons - topCount
    end

    local vRow   = reversed and (rows - 1 - row) or row
    local offset = rowCount < stride and math.floor((stride - rowCount) * stepW / 2 + 0.5) or 0
    local s      = scaleOf(icon)

    icon:SetHeight(iconH / s)
    icon:ClearAllPoints()
    icon:SetPoint('TOPLEFT', frame, 'TOPLEFT', (col * stepW + offset) / s, -(vRow * stepH) / s)
  end

  frame:SetHeight(rows * iconH + (rows - 1) * spacing)
end

local function applyAll()
  if not ns.cdmBarIcons then return end
  for barKey in pairs(ns.cdmBarIcons) do applyBar(barKey) end
end

local function rebuilt()
  overrideCache = nil
  applyAll()
end

if ns.LayoutCDMBar then hooksecurefunc(ns, 'LayoutCDMBar', applyBar) end
if ns.CollectAndReanchor then hooksecurefunc(ns, 'CollectAndReanchor', applyAll) end
if ns.BuildAllCDMBars then hooksecurefunc(ns, 'BuildAllCDMBars', rebuilt) end
if ns.FullCDMRebuild then hooksecurefunc(ns, 'FullCDMRebuild', rebuilt) end

if ns.QueueShiftLayout then
  hooksecurefunc(ns, 'QueueShiftLayout', function(barKey) if barKey then C_Timer.After(0, function() applyBar(barKey) end) end end)
end

local function playerEnteringWorld()
  addonMods.UnregisterEventHandler('PLAYER_ENTERING_WORLD', playerEnteringWorld)
  C_Timer.After(2, rebuilt)
end

local function specChanged()
  overrideCache = nil
  C_Timer.After(0.5, applyAll)
  C_Timer.After(2, rebuilt)
end

addonMods.RegisterEventHandler('PLAYER_ENTERING_WORLD', playerEnteringWorld)
addonMods.RegisterEventHandler('ACTIVE_TALENT_GROUP_CHANGED', specChanged)