local frame = CreateFrame("Frame", "MageHelperMainFrame", UIParent)
MainFrame = frame

frame:SetSize(150, 110)
frame:SetPoint("CENTER")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", function(self)
    if not InCombatLockdown() then
        self:StartMoving()
    end
end)
frame:SetScript("OnDragStop", function(self)
    if InCombatLockdown() then
        self.pendingDragStop = true
        return
    end

    self:StopMovingOrSizing()
    MageHelper:SaveLayout()
end)
frame:SetFrameStrata("MEDIUM")
frame:Hide()

function MageHelper:ApplyLayout()
    if InCombatLockdown() then
        return false
    end

    local layout = MageHelperDB.layout.container
    MageHelper.ActionContainer:SetScale(layout.size / 100)
    MainFrame:ClearAllPoints()
    MainFrame:SetPoint("CENTER", UIParent, "CENTER", layout.x, layout.y)
    MageHelper:UpdateMinimapButtonPosition()
    return true
end

function MageHelper:SetContainerScale(size)
    if InCombatLockdown() then
        return false
    end

    local container = MageHelperDB.layout.container
    container.size = math.max(64, math.min(180, size))
    MageHelper.ActionContainer:SetScale(container.size / 100)
    return true
end

function MageHelper:SaveLayout()
    local centerX, centerY = MainFrame:GetCenter()
    if centerX and centerY then
        local container = MageHelperDB.layout.container
        container.x = centerX - UIParent:GetWidth() / 2
        container.y = centerY - UIParent:GetHeight() / 2
        MageHelper:UpdateMinimapButtonPosition()
    end
end