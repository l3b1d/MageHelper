local actionButtons = {}
MageHelper.ActionButtons = actionButtons

local frame = MainFrame

local function createActionButton(kind, point)
    local button = CreateFrame("Button", nil, frame, "SecureActionButtonTemplate")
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

createActionButton("water", { "LEFT", frame, "LEFT", 31, -20 })
createActionButton("food", { "RIGHT", frame, "RIGHT", -31, -20 })
