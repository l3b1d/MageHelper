function MageHelper:RefreshActionButtons()
    if InCombatLockdown() then
        return
    end

    for kind, button in pairs(MageHelper.ActionButtons) do
        local spellName, spellID = MageHelper.Spells:GetBestConjure(kind)
        if spellName then
            button:SetAttribute("type2", "spell")
            button:SetAttribute("spell2", spellName)
        else
            button:SetAttribute("type2", nil)
            button:SetAttribute("spell2", nil)
        end

        local itemID, itemCount = MageHelper.Spells:GetConjuredItemInBags(kind)
        if itemID then
            button:SetAttribute("type1", "item")
            button:SetAttribute("item1", "item:" .. itemID)
        else
            button:SetAttribute("type1", nil)
            button:SetAttribute("item1", nil)
        end

        local icon
        if spellID then
            local _, _, spellIcon = GetSpellInfo(spellID)
            icon = spellIcon
        end
        if not icon and itemID then
            local _, _, _, _, _, _, _, _, _, itemIcon = GetItemInfo(itemID)
            icon = itemIcon
        end

        button.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        button.count:SetText(tostring(itemCount))
    end
    MageHelper:UpdateMinimapButtonIcon()
end

MainFrame:SetScript("OnShow", function()
    MageHelper:RefreshActionButtons()
end)
