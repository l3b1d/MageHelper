local reminderFrame = CreateFrame("Frame", nil, UIParent)
reminderFrame:SetSize(1000, 40)
reminderFrame:SetPoint("TOP", UIParent, "TOP", 0, -100)
reminderFrame:SetFrameStrata("HIGH")

local reminderText = reminderFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
reminderText:SetPoint("CENTER")
reminderText:SetTextColor(1, 0.2, 0.2)
reminderFrame:Hide()

local function getInlineIcon(spell)
    if spell and spell.icon then
        return "|T" .. tostring(spell.icon) .. ":18:18:0:0|t "
    end
    return ""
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
        reminderText:SetText(
            getInlineIcon(intellect) .. intellect.name
            .. " AND "
            .. getInlineIcon(armor) .. armor.name
            .. " ARE MISSING"
        )
    elseif intellect then
        reminderText:SetText(getInlineIcon(intellect) .. intellect.name .. " IS MISSING")
    elseif armor then
        reminderText:SetText(getInlineIcon(armor) .. armor.name .. " IS MISSING")
    else
        reminderFrame:Hide()
    end

    if intellect or armor then
        reminderFrame:Show()
    end
end
