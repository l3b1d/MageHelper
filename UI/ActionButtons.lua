local actionButtons = {}
MageHelper.ActionButtons = actionButtons

local frame = MainFrame
local actionContainer = CreateFrame("Frame", nil, frame)
actionContainer:SetSize(132, 44)
actionContainer:SetPoint("CENTER", frame, "CENTER", 0, -20)
MageHelper.ActionContainer = actionContainer

local function createActionButton(kind, point)
    local button = CreateFrame("Button", nil, actionContainer, "SecureActionButtonTemplate")
    button.kind = kind
    button:SetSize(44, 44)
    button:SetPoint(unpack(point))
    button:RegisterForClicks("AnyUp")
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(button)
    button.icon = icon

    local count = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    count:SetPoint("BOTTOMRIGHT", -1, 0)
    button.count = count

    actionButtons[kind] = button
    return button
end

createActionButton("water", { "LEFT", actionContainer, "LEFT", 0, 0 })
createActionButton("manaGem", { "CENTER", actionContainer, "CENTER", 0, 0 })
createActionButton("food", { "RIGHT", actionContainer, "RIGHT", 0, 0 })
