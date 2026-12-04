MageHelper = MageHelper or {}

function MageHelper:Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff69ccf0MageHelper|r: " .. tostring(message))
end

function MageHelper:GetDefaults()
    return {
        remindMissingBuffs = true,
    }
end

function MageHelper:InitializeDatabase()
    MageHelperDB = MageHelperDB or {}

    local defaults = self:GetDefaults()
    for key, value in pairs(defaults) do
        if MageHelperDB[key] == nil then
            MageHelperDB[key] = value
        end
    end
end

function MageHelper:Toggle()
    if MainFrame then
        if MainFrame:IsShown() then
            MainFrame:Hide()
        else
            MainFrame:Show()
        end
    end
end

SLASH_MAGEHELPER1 = "/magehelper"
SLASH_MAGEHELPER2 = "/mh"

SlashCmdList["MAGEHELPER"] = function(message)
    message = string.lower(message or "")
    message = message:gsub("^%s+", ""):gsub("%s+$", "")

    if message == "toggle" or message == "" then
        MageHelper:Toggle()
    elseif message == "help" then
        MageHelper:Print("Commands:")
        MageHelper:Print("/mh - toggle the main window")
        MageHelper:Print("/mh toggle - toggle the main window")
        MageHelper:Print("/mh status - show addon status")
    elseif message == "status" then
        for _, kind in ipairs({ "water", "food" }) do
            local ok, spellName, spellID, lookupError = pcall(
                MageHelper.Spells.GetBestConjure,
                MageHelper.Spells,
                kind
            )
            if not ok then
                MageHelper:Print(kind .. " spell lookup failed: " .. tostring(spellName))
            elseif lookupError then
                MageHelper:Print(kind .. " spell lookup failed: " .. tostring(lookupError))
            elseif spellName then
                local itemOK, itemID, itemCount = pcall(
                    MageHelper.Spells.GetConjuredItemInBags,
                    MageHelper.Spells,
                    kind
                )
                if not itemOK then
                    MageHelper:Print(kind .. " bag lookup failed: " .. tostring(itemID))
                else
                    MageHelper:Print(string.format(
                        "%s: %s (spell %d); bags: %d of item %s.",
                        kind,
                        spellName,
                        spellID,
                        itemCount,
                        itemID and tostring(itemID) or "none"
                    ))
                end
            else
                MageHelper:Print(kind .. ": no supported conjure spell found in the spellbook.")
            end
        end
    else
        MageHelper:Print("Unknown command. Type /mh help.")
    end
end
