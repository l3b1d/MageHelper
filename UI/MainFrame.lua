local frame = CreateFrame("Frame", "MageHelperMainFrame", UIParent)
MainFrame = frame

frame:SetSize(132, 44)
frame:SetPoint("CENTER")
frame:SetFrameStrata("MEDIUM")
frame:Hide()

function MageHelper:ApplyLayout()
    if InCombatLockdown() then
        return false
    end

    local layout = MageHelperDB.layout.container
    self:SetContainerScale(layout.size)
    self:SetContainerSpacing(layout.spacing)
    MainFrame:ClearAllPoints()
    MainFrame:SetPoint("CENTER", UIParent, "CENTER", layout.x, layout.y - 20)
    MageHelper:UpdateMinimapButtonPosition()
    MageHelper:ApplyBuffReminderLayout()
    return true
end

function MageHelper:SetContainerScale(size)
    if InCombatLockdown() then
        return false
    end

    local container = MageHelperDB.layout.container
    container.size = math.max(64, math.min(180, size))
    MainFrame:SetScale(container.size / 100)
    return true
end

function MageHelper:SetContainerSpacing(spacing)
    if InCombatLockdown() then
        return false
    end

    spacing = math.max(0, math.min(16, tonumber(spacing) or 0))
    local container = MageHelperDB.layout.container
    container.spacing = spacing

    local width = 132 + (spacing * 2)
    MainFrame:SetSize(width, 44)
    MageHelper.ActionContainer:SetSize(width, 44)

    MageHelper.ActionButtons.water:ClearAllPoints()
    MageHelper.ActionButtons.water:SetPoint("LEFT", MageHelper.ActionContainer, "LEFT", 0, 0)
    MageHelper.ActionButtons.manaGem:ClearAllPoints()
    MageHelper.ActionButtons.manaGem:SetPoint("CENTER", MageHelper.ActionContainer, "CENTER", 0, 0)
    MageHelper.ActionButtons.food:ClearAllPoints()
    MageHelper.ActionButtons.food:SetPoint("RIGHT", MageHelper.ActionContainer, "RIGHT", 0, 0)
    return true
end

function MageHelper:SaveLayout()
    local point, relativeTo, relativePoint, x, y = MainFrame:GetPoint(1)
    if point == "CENTER"
        and (not relativeTo or relativeTo == UIParent)
        and (not relativePoint or relativePoint == "CENTER")
        and x and y then
        local container = MageHelperDB.layout.container
        container.x = x
        container.y = y + 20
        MageHelper:UpdateMinimapButtonPosition()
    end
end