local reminderFrame = CreateFrame("Frame", nil, UIParent)
reminderFrame:SetSize(1000, 40)
reminderFrame:SetPoint("TOP", UIParent, "TOP", 0, -100)
reminderFrame:SetFrameStrata("HIGH")

local reminderText = reminderFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
reminderText:SetPoint("CENTER")
reminderText:SetTextColor(1, 0.2, 0.2)
reminderFrame:Hide()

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

    if intellect or armor then
        reminderFrame:Show()
    end
end
