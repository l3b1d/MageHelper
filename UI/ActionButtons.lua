local actionButtons = {}
MageHelper.ActionButtons = actionButtons

local frame = MainFrame
local actionContainer = CreateFrame("Frame", nil, frame)
actionContainer:SetSize(132, 44)
actionContainer:SetPoint("CENTER", frame, "CENTER", 0, 0)
MageHelper.ActionContainer = actionContainer

local function createActionButton(kind, point)
    local button = CreateFrame("Button", nil, actionContainer, "SecureActionButtonTemplate")
    button.kind = kind
    button:SetSize(44, 44)
    button:SetPoint(unpack(point))
    button:RegisterForClicks("AnyUp")
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(button)
    button.icon = icon

    local count = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    count:SetPoint("BOTTOMRIGHT", -1, 0)
    button.count = count

    actionButtons[kind] = button
    return button
end

createActionButton("water", { "LEFT", actionContainer, "LEFT", 0, 0 })
createActionButton("manaGem", { "CENTER", actionContainer, "CENTER", 0, 0 })
createActionButton("food", { "RIGHT", actionContainer, "RIGHT", 0, 0 })

local function getConjureInfo(kind)
    local ranks = MageHelper.Spells.conjureRanks[kind]
    if not ranks then return nil, nil, nil end

    local knownSpellIDs = MageHelper.Spells:GetKnownSpellIDs()
    local spellName, spellID
    if knownSpellIDs then
        spellName, spellID = MageHelper.Spells:GetBestConjure(kind, knownSpellIDs)
    end

    local itemName
    local itemID = MageHelper.Spells:GetConjuredItemInBags(kind)
    if spellID then
        for _, rank in ipairs(ranks) do
            if rank.spellID == spellID then
                itemName = GetItemInfo(rank.itemID)
                break
            end
        end
    end
    if not itemName then
        itemName = GetItemInfo(ranks[1].itemID)
    end

    return spellName, spellID, itemName or ranks[1] and "Conjured Item"
end

for kind, button in pairs(actionButtons) do
    button:SetScript("OnEnter", function(self)
        if MageHelper.LayoutEditor and MageHelper.LayoutEditor.editMode then
            MageHelper.LayoutEditor:SelectElement(MainFrame)
            return
        end

        local spellName, spellID, itemName = getConjureInfo(kind)
        local knownSpellIDs = MageHelper.Spells:GetKnownSpellIDs()
        local isKnown = false
        if knownSpellIDs then
            isKnown = MageHelper.Spells:HasKnownConjure(kind, knownSpellIDs)
        end

        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if itemName then
            GameTooltip:SetText(itemName)
        else
            GameTooltip:SetText("Conjured Item")
        end
        GameTooltip:AddLine("Left Click - Use " .. itemName)
        GameTooltip:AddLine("Right Click - Conjure " .. itemName)
        if spellName then
            local _, rank = GetSpellInfo(spellID)
            if rank then
                GameTooltip:AddLine("Available rank: " .. rank)
            end
        end
        if not isKnown then
            GameTooltip:AddLine("Conjure spell is not learned.", 1, 0.2, 0.2)
        end
        local itemID, itemCount = MageHelper.Spells:GetConjuredItemInBags(kind)
        if not itemID or itemCount == 0 then
            GameTooltip:AddLine("Item is not in your bags.", 1, 0.2, 0.2)
        end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end
