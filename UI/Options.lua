local optionsPanel = CreateFrame("Frame", "MageHelperOptionsPanel", InterfaceOptionsFramePanelContainer)
optionsPanel.name = "MageHelper"

local title = optionsPanel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 16, -16)
title:SetText("MageHelper")

local reminderCheckbox = CreateFrame(
    "CheckButton",
    "MageHelperReminderCheckbox",
    optionsPanel,
    "InterfaceOptionsCheckButtonTemplate"
)
reminderCheckbox:SetPoint("TOPLEFT", 16, -44)
_G.MageHelperReminderCheckboxText:SetText("Remind me about missing mage buffs")
reminderCheckbox:SetScript("OnClick", function(self)
    MageHelperDB.remindMissingBuffs = self:GetChecked() and true or false
    MageHelper:CheckBuffReminders()
end)

local actionPanelCheckbox = CreateFrame(
    "CheckButton",
    "MageHelperActionPanelCheckbox",
    optionsPanel,
    "InterfaceOptionsCheckButtonTemplate"
)
actionPanelCheckbox:SetPoint("TOPLEFT", 16, -72)
_G.MageHelperActionPanelCheckboxText:SetText("Show mana gem, food and water buttons")
actionPanelCheckbox:SetScript("OnClick", function(self)
    if InCombatLockdown() then
        self:SetChecked(MageHelperDB.showActionPanel)
        MageHelper:Print("Change the action panel visibility out of combat.")
        return
    end

    MageHelperDB.showActionPanel = self:GetChecked() and true or false
    if MageHelperDB.showActionPanel then
        MainFrame:Show()
    else
        MainFrame:Hide()
    end
end)

local scaleSlider = CreateFrame(
    "Slider",
    "MageHelperScaleSlider",
    optionsPanel,
    "OptionsSliderTemplate"
)
scaleSlider:SetPoint("TOPLEFT", 24, -130)
scaleSlider:SetWidth(260)
scaleSlider:SetMinMaxValues(64, 180)
scaleSlider:SetValueStep(4)
scaleSlider:SetScript("OnValueChanged", function(self, value)
    if optionsPanel.loading then
        return
    end

    if not MageHelper:SetContainerScale(value) then
        optionsPanel.loading = true
        self:SetValue(MageHelperDB.layout.container.size)
        optionsPanel.loading = false
    end
end)
_G.MageHelperScaleSliderText:SetText("Icon size")
_G.MageHelperScaleSliderLow:SetText("64%")
_G.MageHelperScaleSliderHigh:SetText("180%")

local resetPositionButton = CreateFrame(
    "Button",
    "MageHelperResetPositionButton",
    optionsPanel,
    "UIPanelButtonTemplate"
)
resetPositionButton:SetSize(150, 22)
resetPositionButton:SetPoint("TOPLEFT", 16, -190)
resetPositionButton:SetText("Reset position")
resetPositionButton:SetScript("OnClick", function()
    if InCombatLockdown() then
        MageHelper:Print("Reset the action panel position out of combat.")
        return
    end

    local container = MageHelperDB.layout.container
    container.x = 0
    container.y = 0
    MageHelper:ApplyLayout()
end)

local editButton = CreateFrame("Button", "MageHelperEditLayoutButton", optionsPanel, "UIPanelButtonTemplate")
editButton:SetSize(150, 24)
editButton:SetPoint("TOPRIGHT", -16, -16)
editButton:SetText("EDIT LAYOUT")
editButton:SetScript("OnClick", function()
    if InCombatLockdown() then
        MageHelper:Print("Layout editing is not available during combat.")
        return
    end
    if MageHelper:BeginLayoutEdit() then
        HideUIPanel(InterfaceOptionsFrame)
    end
end)

local spacingSlider = CreateFrame("Slider", "MageHelperSpacingSlider", optionsPanel, "OptionsSliderTemplate")
spacingSlider:SetPoint("TOPLEFT", 24, -220)
spacingSlider:SetWidth(260)
spacingSlider:SetMinMaxValues(0, 16)
spacingSlider:SetValueStep(1)
spacingSlider:SetScript("OnValueChanged", function(self, value)
    if optionsPanel.loading then return end
    if not MageHelper:SetContainerSpacing(value) then
        optionsPanel.loading = true
        self:SetValue(MageHelperDB.layout.container.spacing)
        optionsPanel.loading = false
    end
end)
_G.MageHelperSpacingSliderText:SetText("Button spacing")
_G.MageHelperSpacingSliderLow:SetText("0")
_G.MageHelperSpacingSliderHigh:SetText("16")

local fontSlider = CreateFrame("Slider", "MageHelperBuffFontSlider", optionsPanel, "OptionsSliderTemplate")
fontSlider:SetPoint("TOPLEFT", 24, -280)
fontSlider:SetWidth(260)
fontSlider:SetMinMaxValues(10, 24)
fontSlider:SetValueStep(1)
fontSlider:SetScript("OnValueChanged", function(self, value)
    if optionsPanel.loading then return end
    MageHelper:SetBuffReminderFontSize(value)
end)
_G.MageHelperBuffFontSliderText:SetText("Buff reminder text size")
_G.MageHelperBuffFontSliderLow:SetText("10")
_G.MageHelperBuffFontSliderHigh:SetText("24")

local colorButton = CreateFrame("Button", "MageHelperBuffColorButton", optionsPanel, "UIPanelButtonTemplate")
colorButton:SetSize(150, 22)
colorButton:SetPoint("TOPLEFT", 16, -330)
colorButton:SetText("Buff Reminder Color")
colorButton:SetScript("OnClick", function()
    local color = MageHelperDB.layout.buffReminder.color
    ColorPickerFrame:SetColorRGB(color.r, color.g, color.b)
    ColorPickerFrame.previousValues = { r = color.r, g = color.g, b = color.b }
    ColorPickerFrame.func = function()
        local r, g, b = ColorPickerFrame:GetColorRGB()
        MageHelper:SetBuffReminderColor(r, g, b)
    end
    ColorPickerFrame.cancelFunc = function(previous)
        local values = previous or ColorPickerFrame.previousValues
        if values then
            MageHelper:SetBuffReminderColor(values.r, values.g, values.b)
        end
    end
    ColorPickerFrame:Show()
end)

local resetColorButton = CreateFrame("Button", "MageHelperResetBuffColorButton", optionsPanel, "UIPanelButtonTemplate")
resetColorButton:SetSize(150, 22)
resetColorButton:SetPoint("LEFT", colorButton, "RIGHT", 8, 0)
resetColorButton:SetText("Reset color")
resetColorButton:SetScript("OnClick", function()
    MageHelper:SetBuffReminderColor(1, 0.2, 0.2)
end)

local gridCheckbox = CreateFrame("CheckButton", "MageHelperGridCheckbox", optionsPanel, "InterfaceOptionsCheckButtonTemplate")
gridCheckbox:SetPoint("TOPLEFT", 16, -370)
_G.MageHelperGridCheckboxText:SetText("Show edit grid")
gridCheckbox:SetScript("OnClick", function(self)
    MageHelperDB.layout.showGrid = self:GetChecked() and true or false
    if MageHelper.LayoutEditor.editMode and MageHelper.LayoutEditor.grid then
        if MageHelperDB.layout.showGrid then
            MageHelper.LayoutEditor.grid:Show()
        else
            MageHelper.LayoutEditor.grid:Hide()
        end
    end
end)

local coordinatesCheckbox = CreateFrame("CheckButton", "MageHelperCoordinatesCheckbox", optionsPanel, "InterfaceOptionsCheckButtonTemplate")
coordinatesCheckbox:SetPoint("TOPLEFT", 220, -370)
_G.MageHelperCoordinatesCheckboxText:SetText("Show coordinates")
coordinatesCheckbox:SetScript("OnClick", function(self)
    MageHelperDB.layout.showCoordinates = self:GetChecked() and true or false
    if MageHelper.LayoutEditor.editMode then
        MageHelper.LayoutEditor:UpdateCoordinates()
    end
end)

optionsPanel:SetScript("OnShow", function()
    optionsPanel.loading = true
    reminderCheckbox:SetChecked(MageHelperDB.remindMissingBuffs)
    actionPanelCheckbox:SetChecked(MageHelperDB.showActionPanel)
    scaleSlider:SetValue(MageHelperDB.layout.container.size)
    spacingSlider:SetValue(MageHelperDB.layout.container.spacing)
    fontSlider:SetValue(MageHelperDB.layout.buffReminder.fontSize)
    gridCheckbox:SetChecked(MageHelperDB.layout.showGrid)
    coordinatesCheckbox:SetChecked(MageHelperDB.layout.showCoordinates)
    optionsPanel.loading = false
end)

function MageHelper:OpenOptions()
    InterfaceOptionsFrame_OpenToCategory(optionsPanel)
    InterfaceOptionsFrame_OpenToCategory(optionsPanel)
end

InterfaceOptions_AddCategory(optionsPanel)
