---@type string, addonMods
local _, addonMods = ...

local font      = addonMods.defaultFont
local fontFlags = 'OUTLINE, SLUG'

local FLASH_COLOR       = {r = 216/255, g = 108/255, b = 108/255}
local DISPLAY_TYPE_NONE = 0

local currentDisplayText

local LossText = UIParent:CreateFontString(nil, 'OVERLAY')
LossText:SetFont(font, 18, fontFlags)
LossText:SetJustifyH('CENTER')
LossText:SetPoint('CENTER', UIParent, 'CENTER', 0, 0)
LossText:SetAlpha(0)
LossText:Show()

local LossTextSolo = UIParent:CreateFontString(nil, 'OVERLAY')
LossTextSolo:SetFont(font, 18, fontFlags)
LossTextSolo:SetJustifyH('CENTER')
LossTextSolo:SetPoint('CENTER', UIParent, 'CENTER', 0, 0)
LossTextSolo:SetAlpha(0)
LossTextSolo:Show()

-- Hidden FontString that only receives the formatted timer text from the binding
local LossDuration = UIParent:CreateFontString(nil, 'OVERLAY')
LossDuration:SetFont(font, 18, fontFlags)
LossDuration:SetText('')
LossDuration:SetAlpha(0)
LossDuration:Show()

local textPulse = addonMods.CreatePulse(LossText, 0.5, FLASH_COLOR, 1)
local soloPulse = addonMods.CreatePulse(LossTextSolo, 0.5, FLASH_COLOR, 1)

local SecondsFormatter = C_StringUtil.CreateSecondsFormatter()
SecondsFormatter:SetDefaultAbbreviation(Enum.SecondsFormatterAbbreviation.OneLetter)
SecondsFormatter:SetStripIntervalWhitespace(Enum.SecondsFormatterIntervalWhitespace.Strip)

local DurationBinding = C_DurationUtil.CreateDurationTextBinding()
DurationBinding:SetFontString(LossDuration)
DurationBinding:SetFormatter(SecondsFormatter)
DurationBinding:SetExpiredText('')
DurationBinding:SetZeroDurationText('')
DurationBinding:SetEnabled(false)

local function updateCombinedText()
  local displayText = currentDisplayText
  if displayText == nil then displayText = '' end

  local timerText = LossDuration:GetText()
  if timerText == nil then timerText = '' end

  LossText:SetFormattedText('%s - %s', displayText, timerText)
end

-- Rebuilds the combined string every frame so the timer stays live
local Updater = CreateFrame('Frame')
Updater:Hide()
Updater:SetScript('OnUpdate', updateCombinedText)

---@return table<string, any>?, number?
local function getDisplayedEffect()
  local count = C_LossOfControl.GetActiveLossOfControlDataCount()
  for i = 1, count do
    local data = C_LossOfControl.GetActiveLossOfControlData(i)
    if data and data.displayType ~= DISPLAY_TYPE_NONE then return data, i end
  end
end

local function refresh()
  -- Must delay for C_LossOfControl to update
  RunNextFrame(function()
    local locData, index = getDisplayedEffect()
    if not locData then
      Updater:Hide()
      DurationBinding:SetEnabled(false)
      addonMods.RemovePulse(textPulse)
      addonMods.RemovePulse(soloPulse)

      -- On hide, must set alpha after pulse
      LossText:SetAlpha(0)
      LossTextSolo:SetAlpha(0)
      return
    end

    currentDisplayText = locData.displayText
    LossTextSolo:SetFormattedText('%s', currentDisplayText)

    local duration = C_LossOfControl.GetActiveLossOfControlDuration('player', index)
    if duration then
      DurationBinding:SetDuration(duration)
      DurationBinding:SetEnabled(true)
      updateCombinedText()
      Updater:Show()

      local isZero = duration:IsZero()
      LossText:SetAlphaFromBoolean(isZero, 0, 1)
      LossTextSolo:SetAlphaFromBoolean(isZero, 1, 0)
    else
      Updater:Hide()
      DurationBinding:SetEnabled(false)
      LossText:SetAlpha(0)
      LossTextSolo:SetAlpha(1)
    end

    -- On show, must set alpha before pulse
    addonMods.AddPulse(textPulse)
    addonMods.AddPulse(soloPulse)
  end)
end

addonMods.RegisterEventHandler('PLAYER_ENTERING_WORLD', refresh)
addonMods.RegisterEventHandler('PLAYER_CONTROL_GAINED', refresh)
addonMods.RegisterEventHandler('PLAYER_CONTROL_LOST', refresh)
addonMods.RegisterEventHandler('LOSS_OF_CONTROL_ADDED', refresh)
addonMods.RegisterEventHandler('LOSS_OF_CONTROL_UPDATE', refresh)