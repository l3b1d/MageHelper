local frame = CreateFrame("Frame", "MageHelperMainFrame", UIParent)
MainFrame = frame

frame:SetSize(300, 190)
frame:SetPoint("CENTER")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:SetFrameStrata("MEDIUM")
frame:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true,
    tileSize = 32,
    edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
})

local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
title:SetPoint("TOP", 0, -16)
title:SetText("MageHelper")

local instructions = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
instructions:SetPoint("TOP", title, "BOTTOM", 0, -8)
instructions:SetText("Left-click: use | Right-click: conjure")

local closeButton = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
closeButton:SetPoint("TOPRIGHT", -4, -4)

local actionButtons = {}
MageHelper.ActionButtons = actionButtons

local function createActionButton(kind, titleText, point)
    local button = CreateFrame("Button", nil, frame, "SecureActionButtonTemplate")
    button.kind = kind
    button:SetSize(125, 80)
    button:SetPoint(unpack(point))
    button:RegisterForClicks("AnyUp")
    button:SetNormalTexture("Interface\\Buttons\\UI-Panel-Button-Up")
    button:SetPushedTexture("Interface\\Buttons\\UI-Panel-Button-Down")
    button:SetHighlightTexture("Interface\\Buttons\\UI-Panel-Button-Highlight")

    local label = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("CENTER")
    label:SetWidth(115)
    button.label = label

    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(titleText, 1, 1, 1, 1)
        GameTooltip:AddLine("Left-click: use from bags", 1, 1, 1)
        GameTooltip:AddLine("Right-click: conjure", 1, 1, 1)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    actionButtons[kind] = button
    return button
end

createActionButton("water", "Conjured Water", { "LEFT", frame, "LEFT", 18, -8 })
createActionButton("food", "Conjured Food", { "RIGHT", frame, "RIGHT", -18, -8 })

function MageHelper:RefreshActionButtons()
    if InCombatLockdown() then
        return
    end

    for kind, button in pairs(actionButtons) do
        local spellName = MageHelper.Spells:GetBestConjure(kind)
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

        if spellName then
            button.label:SetText(string.format(
                "%s\nIn bags: %d\nRight-click: conjure",
                kind,
                itemCount
            ))
        else
            button.label:SetText(string.format(
                "%s\nConjure spell not learned",
                kind
            ))
        end
    end
end

frame:SetScript("OnShow", function()
    MageHelper:RefreshActionButtons()
end)

frame:Hide()