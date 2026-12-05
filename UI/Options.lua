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

optionsPanel:SetScript("OnShow", function()
    optionsPanel.loading = true
    reminderCheckbox:SetChecked(MageHelperDB.remindMissingBuffs)
    actionPanelCheckbox:SetChecked(MageHelperDB.showActionPanel)
    scaleSlider:SetValue(MageHelperDB.layout.container.size)
    optionsPanel.loading = false
end)

function MageHelper:OpenOptions()
    InterfaceOptionsFrame_OpenToCategory(optionsPanel)
    InterfaceOptionsFrame_OpenToCategory(optionsPanel)
end

InterfaceOptions_AddCategory(optionsPanel)
