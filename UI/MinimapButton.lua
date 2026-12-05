local button = CreateFrame("Button", "MageHelperMinimapButton", Minimap)
button:SetSize(32, 32)
button:SetFrameStrata("MEDIUM")
button:SetMovable(true)
button:EnableMouse(true)
button:RegisterForClicks("LeftButtonUp")
button:RegisterForDrag("LeftButton")
MageHelper.MinimapButton = button

local icon = button:CreateTexture(nil, "BACKGROUND")
icon:SetSize(20, 20)
icon:SetPoint("CENTER")
icon:SetTexture("Interface\\Icons\\Spell_Frost_FrostBolt02")
button.icon = icon

local border = button:CreateTexture(nil, "OVERLAY")
border:SetSize(54, 54)
border:SetPoint("CENTER")
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText("MageHelper settings")
    GameTooltip:Show()
end)
button:SetScript("OnLeave", function()
    GameTooltip:Hide()
end)

button:SetScript("OnClick", function(self)
    if MageHelper.LayoutEditor and MageHelper.LayoutEditor.editMode then
        return
    end
    if self.dragged then
        self.dragged = nil
        return
    end
    MageHelper:OpenOptions()
end)

button:SetScript("OnDragStart", function(self)
    if MageHelper.LayoutEditor and MageHelper.LayoutEditor.editMode then
        if InCombatLockdown() then return end
        self.dragged = true
        if MageHelper.LayoutEditor.SelectElement then
            MageHelper.LayoutEditor:SelectElement(MageHelper.MinimapButton)
        end
        return
    end
    self.dragged = true
    self:SetScript("OnUpdate", function()
        local cursorX, cursorY = GetCursorPosition()
        local centerX, centerY = Minimap:GetCenter()
        local scale = Minimap:GetEffectiveScale()
        local x = cursorX / scale - centerX
        local y = cursorY / scale - centerY
        MageHelperDB.minimapAngle = math.deg(math.atan2(y, x))
        MageHelper:UpdateMinimapButtonPosition()
    end)
end)

button:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", function(handle)
        handle.dragged = nil
        handle:SetScript("OnUpdate", nil)
    end)
end)

function MageHelper:UpdateMinimapButtonIcon()
    button.icon:SetTexture(MageHelper.ActionButtons.food.icon:GetTexture())
end

function MageHelper:UpdateMinimapButtonPosition()
    local angle = math.rad(MageHelperDB.minimapAngle or 220)
    local radius = math.min(Minimap:GetWidth(), Minimap:GetHeight()) / 2
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end
