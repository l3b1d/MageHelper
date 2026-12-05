MageHelper.Spells = {}

local conjureRanks = {
    manaGem = {
        { spellID = 42985, itemID = 33312 },
        { spellID = 27101, itemID = 22044 },
        { spellID = 10054, itemID = 8008 },
        { spellID = 10053, itemID = 8007 },
        { spellID = 3552, itemID = 5513 },
        { spellID = 759, itemID = 5514 },
    },
    water = {
        { spellID = 27090, itemID = 22018 },
        { spellID = 10140, itemID = 8079 },
        { spellID = 10139, itemID = 8078 },
        { spellID = 10138, itemID = 8077 },
        { spellID = 6127, itemID = 3772 },
        { spellID = 5506, itemID = 2136 },
        { spellID = 5505, itemID = 2288 },
        { spellID = 5504, itemID = 5350 },
    },
    food = {
        { spellID = 42956, itemID = 43523 },
        { spellID = 42955, itemID = 43518 },
        { spellID = 33717, itemID = 22019 },
        { spellID = 28612, itemID = 22895 },
        { spellID = 10145, itemID = 8076 },
        { spellID = 10144, itemID = 8075 },
        { spellID = 6129, itemID = 1487 },
        { spellID = 990, itemID = 1114 },
        { spellID = 597, itemID = 1113 },
        { spellID = 587, itemID = 5349 },
    },
}
MageHelper.Spells.conjureRanks = conjureRanks

MageHelper.Spells.lastKnownSpellIDs = nil
MageHelper.Spells.lastKnownBuffSpells = nil

local buffSpellIDs = {
    armor = {
        43023, 27125, 22783, 22782, 6117,
        43046, 43045, 30482,
        43008, 27124, 10220, 10219, 7320, 7302, 7301, 7300, 168,
    },
    intellect = {
        43002, 27127, 23028,
        42995, 27126, 10157, 10156, 1461, 1460, 1459,
    },
}

local function getSpellbookNames()
    local getSpellName = GetSpellName or GetSpellBookItemName
    if type(GetNumSpellTabs) ~= "function"
        or type(GetSpellTabInfo) ~= "function"
        or type(getSpellName) ~= "function" then
        return nil, "spellbook API is unavailable"
    end

    local bookType = BOOKTYPE_SPELL or "spell"
    local knownSpellNames = {}
    local knownSpellIDs = {}
    local hasSpellbookIDs = type(GetSpellBookItemInfo) == "function"
    local inspectedSpells = 0

    for tabIndex = 1, GetNumSpellTabs() do
        local _, _, offset, numSpells = GetSpellTabInfo(tabIndex)
        if offset and numSpells then
            for spellIndex = offset + 1, offset + numSpells do
                inspectedSpells = inspectedSpells + 1
                local spellName, spellRank = getSpellName(spellIndex, bookType)
                if spellName then
                    knownSpellNames[spellName .. (spellRank or "")] = true
                end
                if hasSpellbookIDs then
                    local spellType, spellID = GetSpellBookItemInfo(spellIndex, bookType)
                    if spellType == "SPELL" and spellID then
                        knownSpellIDs[spellID] = true
                    end
                end
            end
        end
    end

    if inspectedSpells == 0 then
        return nil, "spellbook returned no entries"
    end

    return knownSpellNames, knownSpellIDs, hasSpellbookIDs
end

function MageHelper.Spells:GetKnownSpellIDs()
    local knownSpellNames, knownSpellIDs, hasSpellbookIDs = getSpellbookNames()
    if not knownSpellNames then
        if MageHelper.Spells.lastKnownSpellIDs then
            return MageHelper.Spells.lastKnownSpellIDs, knownSpellIDs
        end
        return nil, knownSpellIDs
    end

    local known = {}
    for _, ranks in pairs(conjureRanks) do
        for _, rank in ipairs(ranks) do
            local isKnown = knownSpellIDs[rank.spellID]
            if not hasSpellbookIDs then
                local spellName, spellRank = GetSpellInfo(rank.spellID)
                isKnown = spellName and knownSpellNames[spellName .. (spellRank or "")]
            end
            if isKnown then
                known[rank.spellID] = true
            end
        end
    end

    MageHelper.Spells.lastKnownSpellIDs = known
    return known
end

function MageHelper.Spells:GetKnownBuffSpells()
    local knownSpellNames, knownSpellIDs, hasSpellbookIDs = getSpellbookNames()
    if not knownSpellNames then
        if MageHelper.Spells.lastKnownBuffSpells then
            return MageHelper.Spells.lastKnownBuffSpells, knownSpellIDs
        end
        return nil, knownSpellIDs
    end

    local known = {}
    for kind, spellIDs in pairs(buffSpellIDs) do
        for _, spellID in ipairs(spellIDs) do
            local spellName, spellRank, spellIcon = GetSpellInfo(spellID)
            local isKnown = knownSpellIDs[spellID]
            if not hasSpellbookIDs then
                isKnown = spellName and knownSpellNames[spellName .. (spellRank or "")]
            end
            if spellName and isKnown then
                known[kind] = {
                    name = spellName,
                    spellID = spellID,
                    icon = spellIcon,
                }
                break
            end
        end
    end

    MageHelper.Spells.lastKnownBuffSpells = known
    return known
end

function MageHelper.Spells:GetBestConjure(kind, knownSpellIDs)
    local ranks = conjureRanks[kind]
    if not ranks then
        return nil
    end

    local known = knownSpellIDs
    local scanError
    if not known then
        known, scanError = self:GetKnownSpellIDs()
        if not known then
            return nil, nil, scanError
        end
    end
    for _, rank in ipairs(ranks) do
        if known[rank.spellID] then
            local spellName = GetSpellInfo(rank.spellID)
            if spellName then
                return spellName, rank.spellID
            end
        end
    end

    return nil
end

function MageHelper.Spells:HasKnownConjure(kind, knownSpellIDs)
    local ranks = conjureRanks[kind]
    if not ranks then
        return false
    end

    local known = knownSpellIDs
    if not known then
        known = self:GetKnownSpellIDs()
    end
    if not known then
        return false
    end

    for _, rank in ipairs(ranks) do
        if known[rank.spellID] then
            return true
        end
    end

    return false
end

function MageHelper.Spells:GetConjuredItemInBags(kind)
    local ranks = conjureRanks[kind]
    if not ranks then
        return nil, 0
    end

    local allowedItems = {}
    for _, rank in ipairs(ranks) do
        allowedItems[rank.itemID] = true
    end

    local itemCounts = {}
    for bag = 0, NUM_BAG_SLOTS do
        for slot = 1, GetContainerNumSlots(bag) do
            local itemLink = GetContainerItemLink(bag, slot)
            local itemID = itemLink and tonumber(itemLink:match("item:(%d+)"))
            if itemID and allowedItems[itemID] then
                local _, count = GetContainerItemInfo(bag, slot)
                itemCounts[itemID] = (itemCounts[itemID] or 0) + (count or 0)
            end
        end
    end

    for _, rank in ipairs(ranks) do
        local itemID = rank.itemID
        if itemCounts[itemID] then
            return itemID, itemCounts[itemID]
        end
    end

    return nil, 0
end

function MageHelper.Spells:HasBuff(kind)
    local spellIDs = buffSpellIDs[kind]
    if not spellIDs then
        return false
    end

    local spellNames = {}
    for _, spellID in ipairs(spellIDs) do
        local spellName = GetSpellInfo(spellID)
        if spellName then
            spellNames[spellName] = true
        end
    end

    for index = 1, 40 do
        local buffName = UnitBuff("player", index)
        if not buffName then
            break
        end
        if spellNames[buffName] then
            return true
        end
    end

    return false
end
