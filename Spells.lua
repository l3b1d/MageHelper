MageHelper.Spells = {}

local conjureRanks = {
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

local buffSpellIDs = {
    armor = {
        43023, 27125, 22783, 22782, 6117,
        43046, 30482,
        27124, 10220, 10219, 7320, 7302, 7301, 7300, 168,
    },
    intellect = {
        43002, 27127, 23028,
        42995, 27126, 10157, 10156, 1461, 1460, 1459,
    },
}

function MageHelper.Spells:GetKnownSpellIDs()
    local getSpellName = GetSpellName or GetSpellBookItemName
    if type(GetNumSpellTabs) ~= "function"
        or type(GetSpellTabInfo) ~= "function"
        or type(getSpellName) ~= "function" then
        return nil, "spellbook API is unavailable"
    end

    local bookType = BOOKTYPE_SPELL or "spell"
    local known = {}
    local knownSpellNames = {}

    for tabIndex = 1, GetNumSpellTabs() do
        local _, _, offset, numSpells = GetSpellTabInfo(tabIndex)
        if offset and numSpells then
            for spellIndex = offset + 1, offset + numSpells do
                local spellName, spellRank = getSpellName(spellIndex, bookType)
                if spellName then
                    knownSpellNames[spellName .. (spellRank or "")] = true
                end
            end
        end
    end

    for _, ranks in pairs(conjureRanks) do
        for _, rank in ipairs(ranks) do
            local spellName, spellRank = GetSpellInfo(rank.spellID)
            if spellName and knownSpellNames[spellName .. (spellRank or "")] then
                known[rank.spellID] = true
            end
        end
    end

    return known
end

function MageHelper.Spells:GetBestConjure(kind)
    local ranks = conjureRanks[kind]
    if not ranks then
        return nil
    end

    local known, scanError = self:GetKnownSpellIDs()
    if not known then
        return nil, nil, scanError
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
