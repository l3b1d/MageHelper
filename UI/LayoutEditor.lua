MageHelper.LayoutEditor = MageHelper.LayoutEditor or {}
local editor = MageHelper.LayoutEditor

editor.editMode = false
editor.selected = nil

local editorFrame = CreateFrame("Frame", "MageHelperLayoutEditor", UIParent)
editorFrame:SetAllPoints(UIParent)
editorFrame:SetFrameStrata("FULLSCREEN_DIALOG")
editorFrame:EnableMouse(false)
editorFrame:Hide()
editor.frame = editorFrame

local escapeFrame = CreateFrame("Frame", "MageHelperLayoutEditorEscape", UIParent)
escapeFrame:SetSize(1, 1)
escapeFrame:SetPoint("CENTER", UIParent, "CENTER")
escapeFrame:SetAlpha(0)
escapeFrame:EnableMouse(false)
escapeFrame:Hide()
tinsert(UISpecialFrames, "MageHelperLayoutEditorEscape")

local function setShown(frame, shown)
    if shown then
        frame:Show()
    else
        frame:Hide()
    end
end

local controlPanel = CreateFrame("Frame", nil, editorFrame)
controlPanel:SetSize(360, 64)
controlPanel:SetPoint("TOP", editorFrame, "TOP", 0, -14)
controlPanel:SetFrameStrata("FULLSCREEN_DIALOG")
controlPanel:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true,
    tileSize = 32,
    edgeSize = 16,
    insets = { left = 4, right = 4, top = 4, bottom = 4 },
})

local modeLabel = controlPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
modeLabel:SetPoint("TOPLEFT", controlPanel, "TOPLEFT", 14, -10)
modeLabel:SetText("EDIT MODE")

local hint = controlPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
hint:SetPoint("BOTTOMLEFT", controlPanel, "BOTTOMLEFT", 14, 10)
hint:SetWidth(210)
hint:SetJustifyH("LEFT")
hint:SetText("Drag to move | ESC to finish")

local doneButton = CreateFrame("Button", nil, editorFrame, "UIPanelButtonTemplate")
doneButton:SetSize(120, 22)
doneButton:SetPoint("RIGHT", controlPanel, "RIGHT", -10, 0)
doneButton:SetText("DONE")
doneButton:SetScript("OnClick", function()
    MageHelper:EndLayoutEdit()
end)

local coordinates = editorFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
coordinates:SetPoint("TOP", hint, "BOTTOM", 0, -8)

local grid = CreateFrame("Frame", nil, editorFrame)
grid:SetAllPoints(editorFrame)
grid:SetFrameStrata("FULLSCREEN")
editor.grid = grid

local gridTextures = {}

local function addGridLine(vertical, x, y, major)
    local width = major and 2 or 1
    local shadow = grid:CreateTexture(nil, "BACKGROUND")
    local line = grid:CreateTexture(nil, "BACKGROUND")
    shadow:SetTexture(0, 0, 0, major and 0.6 or 0.45)
    line:SetTexture(0.3, 0.82, 1, major and 0.82 or 0.58)

    if vertical then
        shadow:SetSize(width + 2, UIParent:GetHeight())
        line:SetSize(width, UIParent:GetHeight())
        shadow:SetPoint("CENTER", grid, "BOTTOMLEFT", x, UIParent:GetHeight() / 2)
        line:SetPoint("CENTER", grid, "BOTTOMLEFT", x, UIParent:GetHeight() / 2)
    else
        shadow:SetSize(UIParent:GetWidth(), width + 2)
        line:SetSize(UIParent:GetWidth(), width)
        shadow:SetPoint("CENTER", grid, "BOTTOMLEFT", UIParent:GetWidth() / 2, y)
        line:SetPoint("CENTER", grid, "BOTTOMLEFT", UIParent:GetWidth() / 2, y)
    end
    gridTextures[#gridTextures + 1] = shadow
    gridTextures[#gridTextures + 1] = line
end

for x = -2000, 2000, 50 do
    addGridLine(true, UIParent:GetWidth() / 2 + x, nil, x % 250 == 0)
end
for y = -2000, 2000, 50 do
    addGridLine(false, nil, UIParent:GetHeight() / 2 + y, y % 250 == 0)
end

local borders = {}

local function createBorder(name, owner)
    local border = CreateFrame("Button", nil, owner)
    border:SetAllPoints(owner)
    border:SetFrameLevel(owner:GetFrameLevel() + 20)
    border:RegisterForDrag("LeftButton")
    border:EnableMouse(true)
    border.ownerName = name
    border.owner = owner
    border:Hide()

    local function edge(point)
        local texture = border:CreateTexture(nil, "OVERLAY")
        texture:SetTexture(0.2, 0.8, 1, 1)
        return texture, point
    end

    local top = border:CreateTexture(nil, "OVERLAY")
    top:SetPoint("TOPLEFT", border, "TOPLEFT", 0, 0)
    top:SetPoint("TOPRIGHT", border, "TOPRIGHT", 0, 0)
    top:SetHeight(2)
    top:SetTexture(0.2, 0.8, 1, 1)
    local bottom = border:CreateTexture(nil, "OVERLAY")
    bottom:SetPoint("BOTTOMLEFT", border, "BOTTOMLEFT", 0, 0)
    bottom:SetPoint("BOTTOMRIGHT", border, "BOTTOMRIGHT", 0, 0)
    bottom:SetHeight(2)
    bottom:SetTexture(0.2, 0.8, 1, 1)
    local left = border:CreateTexture(nil, "OVERLAY")
    left:SetPoint("TOPLEFT", border, "TOPLEFT", 0, 0)
    left:SetPoint("BOTTOMLEFT", border, "BOTTOMLEFT", 0, 0)
    left:SetWidth(2)
    left:SetTexture(0.2, 0.8, 1, 1)
    local right = border:CreateTexture(nil, "OVERLAY")
    right:SetPoint("TOPRIGHT", border, "TOPRIGHT", 0, 0)
    right:SetPoint("BOTTOMRIGHT", border, "BOTTOMRIGHT", 0, 0)
    right:SetWidth(2)
    right:SetTexture(0.2, 0.8, 1, 1)

    border:SetScript("OnEnter", function()
        editor:SelectElement(owner)
    end)
    borders[name] = border
    return border
end

local mainBorder = createBorder("container", MainFrame)
local buffBorder = createBorder("buff", MageHelper.BuffReminder)
local minimapBorder = createBorder("minimap", MageHelper.MinimapButton)

local function setTargetPosition(target, x, y)
    target:ClearAllPoints()
    target:SetPoint("CENTER", UIParent, "CENTER", x, y)
end

local function getCenterAnchorOffset(target)
    local point, relativeTo, relativePoint, x, y = target:GetPoint(1)
    if point == "CENTER"
        and (not relativeTo or relativeTo == UIParent)
        and (not relativePoint or relativePoint == "CENTER") then
        return x or 0, y or 0
    end

    local centerX, centerY = target:GetCenter()
    if not centerX or not centerY then
        return nil
    end
    return centerX - UIParent:GetWidth() / 2,
        centerY - UIParent:GetHeight() / 2
end

function editor:SelectElement(target)
    if not editor.editMode then return end
    editor.selected = target
    local name = "Element"
    if target == MainFrame then name = "Conjure Panel"
    elseif target == MageHelper.BuffReminder then name = "Buff Reminder"
    elseif target == MageHelper.MinimapButton then name = "Minimap Button"
    end
    editor.selectedName = name
    self:UpdateCoordinates()
end

function editor:GetUICursorPosition()
    local cursorX, cursorY = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    local uiWidth = UIParent:GetWidth()
    local uiHeight = UIParent:GetHeight()
    return cursorX / scale - uiWidth / 2, cursorY / scale - uiHeight / 2
end

function editor:UpdateCoordinates()
    if not editor.editMode then return end
    setShown(coordinates, MageHelperDB.layout.showCoordinates)
    if not MageHelperDB.layout.showCoordinates then
        coordinates:SetText("")
        return
    end

    local target = editor.selected
    if target then
        local centerX, centerY = target:GetCenter()
        if centerX and centerY then
            local scale = UIParent:GetEffectiveScale()
            centerX = centerX - UIParent:GetWidth() / 2
            centerY = centerY - UIParent:GetHeight() / 2
            coordinates:SetText(string.format("%s | X: %.0f  Y: %.0f", editor.selectedName or "Element", centerX, centerY))
            return
        end
    end

    local cursorX, cursorY = self:GetUICursorPosition()
    coordinates:SetText(string.format("Cursor | X: %.0f  Y: %.0f", cursorX, cursorY))
end

local function beginDrag(border)
    if InCombatLockdown() then return end
    local target = border.owner
    editor:SelectElement(target)

    if target == MageHelper.MinimapButton then
        border:SetScript("OnUpdate", function()
            if InCombatLockdown() then
                editor:EndLayoutEdit(true)
                return
            end
            local cursorX, cursorY = editor:GetUICursorPosition()
            local centerX, centerY = Minimap:GetCenter()
            local scale = UIParent:GetEffectiveScale()
            centerX = centerX - UIParent:GetWidth() / 2
            centerY = centerY - UIParent:GetHeight() / 2
            MageHelperDB.minimapAngle = math.deg(math.atan2(cursorY - centerY, cursorX - centerX))
            MageHelper:UpdateMinimapButtonPosition()
            editor:UpdateCoordinates()
        end)
        return
    end

    local cursorX, cursorY = editor:GetUICursorPosition()
    local targetX, targetY = getCenterAnchorOffset(target)
    if not targetX or not targetY then return end
    border.startX = cursorX
    border.startY = cursorY
    border.targetX = targetX
    border.targetY = targetY
    border:SetScript("OnUpdate", function()
        if InCombatLockdown() then
            editor:EndLayoutEdit(true)
            return
        end
        local x, y = editor:GetUICursorPosition()
        setTargetPosition(target, border.targetX + x - border.startX, border.targetY + y - border.startY)
        editor:UpdateCoordinates()
    end)
end

for _, border in pairs(borders) do
    border:SetScript("OnDragStart", function(self)
        beginDrag(self)
    end)
    border:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        if self.owner == MainFrame then
            MageHelper:SaveLayout()
        elseif self.owner == MageHelper.BuffReminder then
            local point, relativeTo, relativePoint, x, y = MageHelper.BuffReminder:GetPoint(1)
            if point == "CENTER"
                and (not relativeTo or relativeTo == UIParent)
                and (not relativePoint or relativePoint == "CENTER")
                and x and y then
                MageHelperDB.layout.buffReminder.x = x
                MageHelperDB.layout.buffReminder.y = y
            end
        end
    end)
end

function MageHelper:ClearActionSecureAttributes()
    if InCombatLockdown() then return false end
    for _, button in pairs(MageHelper.ActionButtons) do
        button:SetAttribute("type1", nil)
        button:SetAttribute("item1", nil)
        button:SetAttribute("type2", nil)
        button:SetAttribute("spell2", nil)
    end
    return true
end

function MageHelper:BeginLayoutEdit()
    if InCombatLockdown() then
        MageHelper:Print("Layout editing is not available during combat.")
        return false
    end
    if editor.editMode then return true end

    editorFrame:Show()
    setShown(grid, MageHelperDB.layout.showGrid)
    controlPanel:Show()
    hint:Show()
    setShown(coordinates, MageHelperDB.layout.showCoordinates)
    mainBorder:Show()
    buffBorder:Show()
    minimapBorder:Show()

    MageHelper:ClearActionSecureAttributes()

    editor.editMode = true
    escapeFrame:Show()
    editor:SelectElement(MainFrame)
    editorFrame:SetScript("OnUpdate", function()
        editor:UpdateCoordinates()
    end)
    return true
end

function MageHelper:EndLayoutEdit(combatStop)
    if not editor.editMode then return end
    editor.editMode = false

    escapeFrame:Hide()
    for _, border in pairs(borders) do
        border:SetScript("OnUpdate", nil)
    end
    editorFrame:SetScript("OnUpdate", nil)
    editorFrame:Hide()
    controlPanel:Hide()
    mainBorder:Hide()
    buffBorder:Hide()
    minimapBorder:Hide()

    if not InCombatLockdown() then
        MageHelper:RefreshActionButtons()
    else
        editor.restoreAfterCombat = true
    end
    MageHelper:SaveLayout()
    local point, relativeTo, relativePoint, x, y = MageHelper.BuffReminder:GetPoint(1)
    if point == "CENTER"
        and (not relativeTo or relativeTo == UIParent)
        and (not relativePoint or relativePoint == "CENTER")
        and x and y then
        MageHelperDB.layout.buffReminder.x = x
        MageHelperDB.layout.buffReminder.y = y
    end
    MageHelper:ApplyBuffReminderLayout()
    MageHelper:Print(combatStop and "Layout edit stopped safely at combat." or "Layout saved.")
end

escapeFrame:SetScript("OnHide", function()
    if editor.editMode then
        MageHelper:EndLayoutEdit()
    end
end)
