local reminderFrame = CreateFrame("Frame", "MageHelperBuffReminder", UIParent)
reminderFrame:SetSize(1000, 40)
reminderFrame:SetPoint("TOP", UIParent, "TOP", 0, -100)
reminderFrame:SetFrameStrata("HIGH")
MageHelper.BuffReminder = reminderFrame

local reminderText = reminderFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
reminderText:SetPoint("CENTER")
reminderText:SetTextColor(1, 0.2, 0.2)
reminderFrame:Hide()
MageHelper.BuffReminderText = reminderText

function MageHelper:ApplyBuffReminderLayout()
    local layout = MageHelperDB and MageHelperDB.layout
    if not layout then return end
    local buff = layout.buffReminder
    if type(buff) ~= "table" then return end

    reminderFrame:ClearAllPoints()
    reminderFrame:SetPoint("CENTER", UIParent, "CENTER", buff.x or 0, buff.y or -120)

    local fontName, _, fontFlags = reminderText:GetFont()
    if fontName then
        reminderText:SetFont(fontName, buff.fontSize or 16, fontFlags)
    end
    local color = buff.color
    if type(color) == "table" then
        reminderText:SetTextColor(color.r or 1, color.g or 0.2, color.b or 0.2)
    end
end

function MageHelper:SetBuffReminderColor(r, g, b)
    r = math.max(0, math.min(1, r))
    g = math.max(0, math.min(1, g))
    b = math.max(0, math.min(1, b))
    MageHelperDB.layout.buffReminder.color = { r = r, g = g, b = b }
    reminderText:SetTextColor(r, g, b)
end

function MageHelper:SetBuffReminderFontSize(size)
    size = math.max(10, math.min(24, size))
    MageHelperDB.layout.buffReminder.fontSize = size
    local fontName, _, fontFlags = reminderText:GetFont()
    if fontName then
        reminderText:SetFont(fontName, size, fontFlags)
    end
end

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

    local textWidth = 100
    if reminderText.GetStringWidth then
        textWidth = reminderText:GetStringWidth()
    end
    if textWidth and textWidth > 0 then
        reminderFrame:SetSize(math.max(100, textWidth + 12), 40)
    end
end
