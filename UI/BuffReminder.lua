local reminderFrame = CreateFrame("Frame", nil, UIParent)
reminderFrame:SetSize(1000, 40)
reminderFrame:SetPoint("TOP", UIParent, "TOP", 0, -100)
reminderFrame:SetFrameStrata("HIGH")

local reminderText = reminderFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
reminderText:SetPoint("CENTER")
reminderText:SetTextColor(1, 0.2, 0.2)
reminderFrame:Hide()

local actionBars = {
    { prefix = "ActionButton", firstSlot = 1 },
    { prefix = "MultiBarBottomLeftButton", firstSlot = 61 },
    { prefix = "MultiBarBottomRightButton", firstSlot = 49 },
    { prefix = "MultiBarRightButton", firstSlot = 25 },
    { prefix = "MultiBarLeftButton", firstSlot = 37 },
}

local highlightedButtons = {}
local actionButtonGlows = {}

local function clearActionButtonHighlights()
    for button in pairs(highlightedButtons) do
        actionButtonGlows[button]:Hide()
    end
    highlightedButtons = {}
end

local function highlightMissingSpells(missingSpells)
    clearActionButtonHighlights()
    if type(GetActionInfo) ~= "function" or type(GetActionText) ~= "function" then
        return
    end

    local missingNames = {}
    local missingIDs = {}
    for _, spell in pairs(missingSpells) do
        missingNames[spell.name] = true
        missingIDs[spell.spellID] = true
    end

    for _, bar in ipairs(actionBars) do
        for buttonIndex = 1, 12 do
            local button = _G[bar.prefix .. buttonIndex]
            local actionSlot = button and button.action
            if not actionSlot then
                actionSlot = bar.firstSlot + buttonIndex - 1
            end

            if button then
                local actionType, actionID = GetActionInfo(actionSlot)
                if actionType == "spell"
                    and (missingIDs[actionID] or missingNames[GetActionText(actionSlot)]) then
                    local glow = actionButtonGlows[button]
                    if not glow then
                        glow = button:CreateTexture(nil, "OVERLAY")
                        glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
                        glow:SetBlendMode("ADD")
                        glow:SetPoint("CENTER", button, "CENTER", 0, 0)
                        glow:SetSize(64, 64)
                        glow:SetVertexColor(1, 0.2, 0.2, 1)
                        actionButtonGlows[button] = glow
                    end

                    glow:Show()
                    highlightedButtons[button] = true
                end
            end
        end
    end
end

function MageHelper:UpdateBuffReminder(missingBuffs, knownBuffs, enabled)
    local missingSpells = {}
    if enabled and missingBuffs and knownBuffs then
        for _, kind in ipairs({ "intellect", "armor" }) do
            if missingBuffs[kind] and knownBuffs[kind] then
                missingSpells[kind] = knownBuffs[kind]
            end
        end
    end

    local intellect = missingSpells.intellect
    local armor = missingSpells.armor
    if intellect and armor then
        reminderText:SetText(intellect.name .. " AND " .. armor.name .. " ARE MISSING")
    elseif intellect then
        reminderText:SetText(intellect.name .. " IS MISSING")
    elseif armor then
        reminderText:SetText(armor.name .. " IS MISSING")
    else
        reminderFrame:Hide()
    end

    highlightMissingSpells(missingSpells)
    if intellect or armor then
        reminderFrame:Show()
    end
end
