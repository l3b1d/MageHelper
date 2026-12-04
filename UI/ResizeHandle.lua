local container = MageHelper.ActionContainer
local resizeHandle = CreateFrame("Button", nil, container)
resizeHandle:SetSize(12, 12)
resizeHandle:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", 12, -12)
resizeHandle:RegisterForDrag("LeftButton")

local texture = resizeHandle:CreateTexture(nil, "OVERLAY")
texture:SetAllPoints(resizeHandle)
texture:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")

local function stopResizing(self)
    self:SetScript("OnUpdate", nil)
end

resizeHandle:SetScript("OnDragStart", function(self)
    if InCombatLockdown() then
        return
    end

    local centerX, centerY = container:GetCenter()
    local cursorX, cursorY = GetCursorPosition()
    local uiScale = UIParent:GetEffectiveScale()
    centerX = centerX * uiScale
    centerY = centerY * uiScale
    self.centerX = centerX
    self.centerY = centerY
    self.startDistance = math.sqrt(
        (cursorX - centerX) ^ 2 + (cursorY - centerY) ^ 2
    )
    self.startSize = MageHelperDB.layout.container.size

    if self.startDistance > 0 then
        self:SetScript("OnUpdate", function(handle)
            if InCombatLockdown() then
                stopResizing(handle)
                return
            end

            local x, y = GetCursorPosition()
            local distance = math.sqrt(
                (x - handle.centerX) ^ 2 + (y - handle.centerY) ^ 2
            )
            local size = handle.startSize * distance / handle.startDistance
            MageHelper:SetContainerScale(size)
        end)
    end
end)

resizeHandle:SetScript("OnDragStop", function(self)
    stopResizing(self)
    local slider = _G.MageHelperScaleSlider
    if slider then
        slider:SetValue(MageHelperDB.layout.container.size)
    end
end)
