local eventFrame = CreateFrame("Frame")

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("UNIT_AURA")
eventFrame:RegisterEvent("BAG_UPDATE")
eventFrame:RegisterEvent("SPELLS_CHANGED")
eventFrame:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
eventFrame:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
eventFrame:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")

local reportedSpellbookError

function MageHelper:CheckBuffReminders()
    if not MageHelperDB or not MageHelperDB.remindMissingBuffs then
        self:UpdateBuffReminder(nil, nil, false)
        return
    end

    local _, class = UnitClass("player")
    if class ~= "MAGE" then
        self:UpdateBuffReminder(nil, nil, false)
        return
    end

    local knownBuffs, scanError = MageHelper.Spells:GetKnownBuffSpells()
    if not knownBuffs then
        if reportedSpellbookError ~= scanError then
            MageHelper:Print("Buff reminder lookup failed: " .. tostring(scanError))
            reportedSpellbookError = scanError
        end
        self:UpdateBuffReminder(nil, nil, false)
        return
    end

    reportedSpellbookError = nil
    local missingBuffs = {}
    for kind in pairs(knownBuffs) do
        missingBuffs[kind] = not MageHelper.Spells:HasBuff(kind)
    end
    self:UpdateBuffReminder(missingBuffs, knownBuffs, true)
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
            MageHelper:CheckBuffReminders()
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        if MageHelper.LayoutEditor and MageHelper.LayoutEditor.editMode then
            MageHelper:EndLayoutEdit(true)
        end
    elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        MageHelper:ApplyLayout()
        MageHelper:UpdateMinimapButtonPosition()
        if MageHelperDB.showActionPanel then
            MainFrame:Show()
        else
            MainFrame:Hide()
        end
        MageHelper:CheckBuffReminders()
        MageHelper:RefreshActionButtons()
    elseif event == "BAG_UPDATE" or event == "SPELLS_CHANGED" or event == "PLAYER_REGEN_ENABLED" then
        MageHelper:RefreshActionButtons()
        if event == "SPELLS_CHANGED" then
            MageHelper:CheckBuffReminders()
        end
    elseif event == "ACTIONBAR_SLOT_CHANGED"
        or event == "ACTIONBAR_PAGE_CHANGED"
        or event == "UPDATE_BONUS_ACTIONBAR" then
        MageHelper:CheckBuffReminders()
    end
end)
