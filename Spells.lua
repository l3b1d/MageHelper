MageHelper.Spells = {}

local conjureSpellIDs = {
    water = { 27090, 10140, 10139, 10138, 6127, 5506, 5505, 5504 },
    food = { 42955, 33717, 11611, 11419, 3662, 3661, 3370, 990, 597, 587 },
}

local conjuredItemIDs = {
    water = { 22018, 22017, 8079, 19300, 3772, 2288, 2136, 5350 },
    food = { 43523, 43518, 22019, 22895, 8076, 8075, 2287, 1487, 1113, 5349 },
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
    local known = {}

    for tabIndex = 1, GetNumSpellTabs() do
        local _, _, offset, numSpells = GetSpellTabInfo(tabIndex)
        if offset and numSpells then
            for spellIndex = offset + 1, offset + numSpells do
                local itemType, spellID = GetSpellBookItemInfo(spellIndex, BOOKTYPE_SPELL)
                if itemType == "SPELL" and spellID then
                    known[spellID] = true
                end
            end
        end
    end

    return known
end

function MageHelper.Spells:GetBestConjure(kind)
    local spellIDs = conjureSpellIDs[kind]
    if not spellIDs then
        return nil
    end

    local known = self:GetKnownSpellIDs()
    for _, spellID in ipairs(spellIDs) do
        if known[spellID] then
            local spellName = GetSpellInfo(spellID)
            if spellName then
                return spellName
            end
        end
    end

    return nil
end

function MageHelper.Spells:GetConjuredItemInBags(kind)
    local itemIDs = conjuredItemIDs[kind]
    if not itemIDs then
        return nil, 0
    end

    local allowedItems = {}
    for _, itemID in ipairs(itemIDs) do
        allowedItems[itemID] = true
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

    for _, itemID in ipairs(itemIDs) do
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
