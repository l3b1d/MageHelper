MageHelper = MageHelper or {}

function MageHelper:Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff69ccf0MageHelper|r: " .. tostring(message))
end

function MageHelper:GetDefaults()
    return {
        remindMissingBuffs = true,
        showActionPanel = true,
        minimapAngle = 220,
        layout = {
            container = { x = 0, y = 0, size = 100 },
        },
    }
end

function MageHelper:InitializeDatabase()
    MageHelperDB = type(MageHelperDB) == "table" and MageHelperDB or {}

    local defaults = self:GetDefaults()
    for key, value in pairs(defaults) do
        if key ~= "layout" and type(MageHelperDB[key]) ~= type(value) then
            MageHelperDB[key] = value
        end
    end

    MageHelperDB.layout = type(MageHelperDB.layout) == "table" and MageHelperDB.layout or {}

    local oldLayout = MageHelperDB.layout
    local container = oldLayout.container
    if type(container) ~= "table" then
        local water = type(oldLayout.water) == "table" and oldLayout.water or {}
        local food = type(oldLayout.food) == "table" and oldLayout.food or {}
        local waterX = type(water.x) == "number" and water.x or -75
        local foodX = type(food.x) == "number" and food.x or 75
        local waterY = type(water.y) == "number" and water.y or 0
        local foodY = type(food.y) == "number" and food.y or 0
        local waterSize = ((type(water.width) == "number" and water.width or 100)
            + (type(water.height) == "number" and water.height or 100)) / 2
        local foodSize = ((type(food.width) == "number" and food.width or 100)
            + (type(food.height) == "number" and food.height or 100)) / 2
        container = {
            x = (waterX + foodX) / 2,
            y = (waterY + foodY) / 2,
            size = (waterSize + foodSize) / 2,
        }
        oldLayout.container = container
    end

    local defaultContainer = defaults.layout.container
    for key, value in pairs(defaultContainer) do
        if type(container[key]) ~= "number" then
            container[key] = value
        end
    end
    container.size = math.max(64, math.min(180, container.size))
end

SLASH_MAGEHELPER1 = "/magehelper"
SLASH_MAGEHELPER2 = "/mh"

SlashCmdList["MAGEHELPER"] = function(message)
    message = string.lower(message or "")
    message = message:gsub("^%s+", ""):gsub("%s+$", "")

    if message == "" then
        MageHelper:OpenOptions()
    elseif message == "options" then
        MageHelper:OpenOptions()
    elseif message == "help" then
        MageHelper:Print("Commands:")
        MageHelper:Print("/mh - open addon settings")
        MageHelper:Print("/mh options - open addon settings")
        MageHelper:Print("/mh status - show addon status")
    elseif message == "status" then
        for _, kind in ipairs({ "manaGem", "water", "food" }) do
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
