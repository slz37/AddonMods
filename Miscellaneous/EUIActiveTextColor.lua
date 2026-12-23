---@type string, addonMods
local _, addonMods = ...

local ACTIVE_COLOR = {0.52549022436142, 1, 0.46666669845581}
local ALLOWED_BAR_NAMES = {
  ['Cooldowns']         	= true,
  ['Utility']           	= true,
  ['Utility Overlay 1'] 	= true,
  ['Utility Overlay 2'] 	= true,
  ['Defensives']        	= true,
  ['Utility (Hidden)']  	= true,
  ['Cooldowns Overlay 1'] = true,
  ['Cooldowns Overlay 2'] = true,
  ['Cooldowns Overlay 3'] = true,
}

local watched = setmetatable({}, {__mode = 'k'})  -- cooldown widget -> state
local auraCds = setmetatable({}, {__mode = 'k'})  -- aura-slot cooldown -> true

---@return table<string, any>?
local function getCDMModule()
  return EllesmereUI and EllesmereUI._ModuleNS and EllesmereUI._ModuleNS['EllesmereUICooldownManager']
end

local function getFC(ns)
  return ns._ecmeFC or (ns._internals and ns._internals._ecmeFC)
end

local function isSecret(v)
  return issecretvalue and issecretvalue(v)
end

local function findCountdownFontString(cd)
  if not cd then return end
  if cd.GetCountdownFontString then
    local fs = cd:GetCountdownFontString()
    if fs then return fs end
  end
  if not cd.GetRegions then return end
  for i = 1, select('#', cd:GetRegions()) do
    local region = select(i, cd:GetRegions())
    if region and region.GetObjectType and region:GetObjectType() == 'FontString' then
      return region
    end
  end
end

local function isIconOnAllowedBar(ns, icon)
  local cache  = getFC(ns)
  local fc     = cache and cache[icon]
  local barKey = fc and (fc._overflowLayoutBar or fc.barKey)
  if not barKey then return false end

  local bd = ns.barDataByKey and ns.barDataByKey[barKey]
  if not bd then return false end

  return ALLOWED_BAR_NAMES[bd.name] and true or false
end

local function isIconActive(ns, icon, state)
  if state and state.swipeActive then return true end

  local swipeColor = icon and icon.cooldownSwipeColor
  if swipeColor and type(swipeColor) ~= 'number' and swipeColor.GetRGBA then
    local r, g, b = swipeColor:GetRGBA()
    if type(r) == 'number' and not isSecret(r) then
      if r ~= 0 or g ~= 0 or b ~= 0 then return true end
    end
  end
  if ns and icon and not icon._isPlaceholderFrame then
    local cache = getFC(ns)
    local fc    = cache and cache[icon]
    local fd    = ns._hookFrameData and ns._hookFrameData[icon]
    local isHostedBuff = (fc and fc.isHostedBuff) or (fd and fd._isBuffViewerFrame)
    if isHostedBuff then return icon:IsShown() end
  end
  return false
end

-- Single state function for both the swipe hook and the overlay hook.
local function setActive(cd, isActive)
  if not cd then return end
  local state = watched[cd]
  if not state then
    state = {lastActive = false}
    watched[cd] = state
  end

  isActive = isActive and true or false
  if isActive == state.lastActive then return end
  state.lastActive = isActive

  local fs = state.fontString
  if not (fs and fs.IsObjectType and fs:IsObjectType('FontString')) then
    fs = findCountdownFontString(cd)
    state.fontString = fs
  end
  if not fs then return end

  if not state.colorHooked then
    state.colorHooked = true
    hooksecurefunc(fs, 'SetTextColor', function(self, r, g, b)
      if not state.lastActive then return end
      if isSecret(r) or isSecret(g) or isSecret(b)
         or r ~= ACTIVE_COLOR[1] or g ~= ACTIVE_COLOR[2] or b ~= ACTIVE_COLOR[3] then
        self:SetTextColor(ACTIVE_COLOR[1], ACTIVE_COLOR[2], ACTIVE_COLOR[3])
      end
    end)
  end

  if isActive then
    if not state.savedColor then
      local r, g, b = fs:GetTextColor()
      if isSecret(r) or isSecret(g) or isSecret(b) then r, g, b = 1, 1, 1 end
      state.savedColor = { r or 1, g or 1, b or 1 }
    end
    fs:SetTextColor(ACTIVE_COLOR[1], ACTIVE_COLOR[2], ACTIVE_COLOR[3])
  else
    local s = state.savedColor
    if s then fs:SetTextColor(s[1], s[2], s[3]) end
    state.savedColor = nil
  end
end

local function hookIconCooldown(icon, cd)
  if not (icon and cd) then return end

  local ns = getCDMModule()
  if ns and ns.CdmSkip and (ns.CdmSkip(icon) or ns.CdmSkip(cd)) then return end

  local state = watched[cd]
  if not state then
    state = {lastActive = false}
    watched[cd] = state
  end
  if not state.swipeHooked then
    state.swipeHooked = true
    hooksecurefunc(cd, 'SetSwipeColor', function(_, r, g, b)
      -- Secret values mean "unknown": keep the last known state.
      if type(r) == 'number' and not isSecret(r) then
        state.swipeActive = (r ~= 0 or g ~= 0 or b ~= 0)
      end
      local n = getCDMModule()
      setActive(cd, isIconActive(n, icon, state))
    end)
  end
  setActive(cd, isIconActive(ns, icon, state))
end

local function resolveCooldownWidget(ns, icon)
  local fd = ns._hookFrameData and ns._hookFrameData[icon]
  if fd and fd.cooldown then return fd.cooldown end
  return icon.Cooldown or icon._cooldown
end

local function scanBars()
  local ns = getCDMModule()
  if not (ns and ns.cdmBarIcons) then return end
  for _, icons in pairs(ns.cdmBarIcons) do
    for _, icon in ipairs(icons) do
      if isIconOnAllowedBar(ns, icon) then
        local cd = resolveCooldownWidget(ns, icon)
        if cd then hookIconCooldown(icon, cd) end
      end
    end
  end
end

-- ApplyActiveOverlays(frame, fd, ss, isActive, bd): isActive is a plain boolean
local fakeActiveHookInstalled = false
local function tryInstallFakeActiveHook()
  if fakeActiveHookInstalled then return true end
  local ns = getCDMModule()
  if not (ns and ns.ApplyActiveOverlays) then return false end

  fakeActiveHookInstalled = true
  hooksecurefunc(ns, 'ApplyActiveOverlays', function(frame, fd, ss, isActive, bd)
    if not (frame and isIconOnAllowedBar(ns, frame)) then return end
    setActive(resolveCooldownWidget(ns, frame), isActive)
  end)
  return true
end

-- Combat countdown: while an aura's time is secret, the twin's own Cooldown is
-- hidden and the visible number is a font string created in an aura slot.
-- Color it at creation.
local auraWrapped = false
local function tryWrapAuraText()
  if auraWrapped then return true end
  local ns = getCDMModule()
  if not (ns and ns.ApplyShapeToOverlay and ns.AnchorCooldownText) then return false end
  auraWrapped = true

  local origShape = ns.ApplyShapeToOverlay
  ns.ApplyShapeToOverlay = function(tw, a, cd, ...)
    if cd and tw and isIconOnAllowedBar(ns, tw) then auraCds[cd] = true end
    return origShape(tw, a, cd, ...)
  end

  local origAnchor = ns.AnchorCooldownText
  ns.AnchorCooldownText = function(fs, cd, ...)
    local r1, r2, r3 = origAnchor(fs, cd, ...)
    if cd and auraCds[cd] and fs and fs.SetTextColor then
      fs:SetTextColor(ACTIVE_COLOR[1], ACTIVE_COLOR[2], ACTIVE_COLOR[3])
    end
    return r1, r2, r3
  end
  return true
end

local hooksInstalled = false
local function tryInstallHooks()
  if hooksInstalled then return true end

  local ns = getCDMModule()
  if not (ns and ns.CollectAndReanchor and ns.BuildAllCDMBars) then return false end

  hooksInstalled = true
  if ns.CdmOnLift then ns.CdmOnLift[#ns.CdmOnLift + 1] = scanBars end

  hooksecurefunc(ns, 'CollectAndReanchor', scanBars)
  hooksecurefunc(ns, 'BuildAllCDMBars', scanBars)
  if ns.RefreshCDMIconAppearance then hooksecurefunc(ns, 'RefreshCDMIconAppearance', scanBars) end
  scanBars()

  return true
end

local retries = 0
local function installAll()
  local ok1 = tryInstallHooks()
  local ok2 = tryInstallFakeActiveHook()
  local ok3 = tryWrapAuraText()
  return ok1 and ok2 and ok3
end

local function playerEnteringWorld()
  if installAll() then
    addonMods.UnregisterEventHandler('PLAYER_ENTERING_WORLD', playerEnteringWorld)
    return
  end
  local function retry()
    retries = retries + 1
    if not installAll() and retries < 10 then C_Timer.After(1, retry) end
  end
  C_Timer.After(1, retry)
end

addonMods.RegisterEventHandler('PLAYER_ENTERING_WORLD', playerEnteringWorld)