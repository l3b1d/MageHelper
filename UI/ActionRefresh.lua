function MageHelper:RefreshActionButtons()
    if InCombatLockdown() then
        return
    end

    local knownSpellIDs = MageHelper.Spells:GetKnownSpellIDs()
    local editing = MageHelper.LayoutEditor and MageHelper.LayoutEditor.editMode
    if not knownSpellIDs then
        knownSpellIDs = {}
    end

    for kind, button in pairs(MageHelper.ActionButtons) do
        local spellName, spellID
        local hasKnownConjure = MageHelper.Spells:HasKnownConjure(kind, knownSpellIDs)
        if knownSpellIDs then
            spellName, spellID = MageHelper.Spells:GetBestConjure(kind, knownSpellIDs)
        end
        if not editing and spellName then
            button:SetAttribute("type2", "spell")
            button:SetAttribute("spell2", spellName)
        elseif not editing then
            button:SetAttribute("type2", nil)
            button:SetAttribute("spell2", nil)
        end

        local itemID, itemCount = MageHelper.Spells:GetConjuredItemInBags(kind)
        if not editing and itemID then
            button:SetAttribute("type1", "item")
            button:SetAttribute("item1", "item:" .. itemID)
        elseif not editing then
            button:SetAttribute("type1", nil)
            button:SetAttribute("item1", nil)
        end

        local icon
        if spellID then
            local _, _, spellIcon = GetSpellInfo(spellID)
            icon = spellIcon
            local ranks = MageHelper.Spells.conjureRanks and MageHelper.Spells.conjureRanks[kind]
            if ranks then
                for _, rank in ipairs(ranks) do
                    if rank.spellID == spellID then
                        local _, _, _, _, _, _, _, _, _, itemIcon = GetItemInfo(rank.itemID)
                        if itemIcon then
                            icon = itemIcon
                        end
                        break
                    end
                end
            end
        end
        if not icon and itemID then
            local _, _, _, _, _, _, _, _, _, itemIcon = GetItemInfo(itemID)
            icon = itemIcon
        end
        if not spellID then
            local ranks = MageHelper.Spells.conjureRanks and MageHelper.Spells.conjureRanks[kind]
            if ranks then
                local fallbackSpellID = ranks[1].spellID
                local _, _, fallbackSpellIcon = GetSpellInfo(fallbackSpellID)
                icon = fallbackSpellIcon or icon
                if not icon then
                    local _, _, _, _, _, _, _, _, _, fallbackItemIcon = GetItemInfo(ranks[1].itemID)
                    icon = fallbackItemIcon
                end
            end
        end

        button.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        if button.icon.SetDesaturated then
            button.icon:SetDesaturated(not hasKnownConjure)
        end
        button.count:SetText(tostring(itemCount))
    end
    MageHelper:UpdateMinimapButtonIcon()
end

MainFrame:SetScript("OnShow", function()
    MageHelper:RefreshActionButtons()
end)
