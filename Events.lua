local eventFrame = CreateFrame("Frame")

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("UNIT_AURA")
eventFrame:RegisterEvent("BAG_UPDATE")
eventFrame:RegisterEvent("SPELLS_CHANGED")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")

local missingBuffs = {}

local function checkBuffReminders()
    if not MageHelperDB or not MageHelperDB.remindMissingBuffs then
        return
    end

    local _, class = UnitClass("player")
    if class ~= "MAGE" then
        return
    end

    local trackedBuffs = {
        { key = "armor", message = "Mage armor is missing." },
        { key = "intellect", message = "Arcane Intellect/Brilliance is missing." },
    }

    for _, buff in ipairs(trackedBuffs) do
        local missing = not MageHelper.Spells:HasBuff(buff.key)
        if missing and missingBuffs[buff.key] ~= true then
            MageHelper:Print(buff.message)
        end
        missingBuffs[buff.key] = missing
    end
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        local addonName = ...
        if addonName == "MageHelper" then
            MageHelper:InitializeDatabase()
        end
    elseif event == "UNIT_AURA" then
        local unit = ...
        if unit == "player" then
            checkBuffReminders()
        end
    elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        MageHelper:ApplyLayout()
        MageHelper:UpdateMinimapButtonPosition()
        if MageHelperDB.showActionPanel then
            MainFrame:Show()
        else
            MainFrame:Hide()
        end
        checkBuffReminders()
        MageHelper:RefreshActionButtons()
    elseif event == "PLAYER_REGEN_DISABLED" then
        if MageHelper.LayoutEditing then
            MageHelper:SetLayoutEditing(false)
        end
    elseif event == "BAG_UPDATE" or event == "SPELLS_CHANGED" or event == "PLAYER_REGEN_ENABLED" then
        MageHelper:RefreshActionButtons()
    end
end)
