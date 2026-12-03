--!strict
--[[
    UIHelper.luau
    Responsive UIScale, styled frames, buttons, modal shells, and corner/stroke builders.
]]

local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ThemeConfig = require(script.Parent.ThemeConfig)

local UIHelper = {}

function UIHelper.applyResponsiveScale(screenGui: ScreenGui)
    local scale = Instance.new("UIScale")
    scale.Name = "ResponsiveScale"
    scale.Parent = screenGui

    local function update()
        local cam = Workspace.CurrentCamera
        if not cam then
            return
        end
        local vp = cam.ViewportSize
        if vp.X < 750 then
            scale.Scale = 0.78
        elseif vp.X < 1100 then
            scale.Scale = 0.90
        else
            scale.Scale = 1.0
        end
    end

    update()
    local cam = Workspace.CurrentCamera
    if cam then
        cam:GetPropertyChangedSignal("ViewportSize"):Connect(update)
    end
end

function UIHelper.addCorner(inst: GuiObject, radius: number?)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = inst
    return c
end

function UIHelper.addStroke(inst: GuiObject, color: Color3?, thickness: number?)
    local s = Instance.new("UIStroke")
    s.Color = color or ThemeConfig.Colors.Border
    s.Thickness = thickness or 1
    s.Parent = inst
    return s
end

function UIHelper.createButton(parent: Instance, text: string, bgColor: Color3?, size: UDim2?): TextButton
    local btn = Instance.new("TextButton")
    btn.Size = size or UDim2.new(0, 140, 0, 38)
    btn.BackgroundColor3 = bgColor or ThemeConfig.Colors.NavyLight
    btn.Font = ThemeConfig.Fonts.Header
    btn.Text = text
    btn.TextColor3 = ThemeConfig.Colors.TextLight
    btn.TextSize = 13
    btn.AutoButtonColor = false
    btn.BorderSizePixel = 0
    btn.Parent = parent

    UIHelper.addCorner(btn, 7)
    UIHelper.addStroke(btn, ThemeConfig.Colors.Border, 1)

    local baseColor = btn.BackgroundColor3
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {
            BackgroundColor3 = baseColor:Lerp(Color3.new(1, 1, 1), 0.12),
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = baseColor }):Play()
    end)

    return btn
end

function UIHelper.createLabel(
    parent: Instance,
    text: string,
    size: UDim2,
    textSize: number?,
    bold: boolean?
): TextLabel
    local lbl = Instance.new("TextLabel")
    lbl.Size = size
    lbl.BackgroundTransparency = 1
    lbl.Font = if bold then ThemeConfig.Fonts.Header else ThemeConfig.Fonts.Body
    lbl.Text = text
    lbl.TextColor3 = ThemeConfig.Colors.TextLight
    lbl.TextSize = textSize or 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextWrapped = true
    lbl.Parent = parent
    return lbl
end

function UIHelper.createModal(
    screenGui: ScreenGui,
    titleText: string,
    width: number,
    height: number
): (Frame, Frame, TextButton)
    local backdrop = Instance.new("Frame")
    backdrop.Size = UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
    backdrop.BackgroundTransparency = 0.45
    backdrop.Visible = false
    backdrop.ZIndex = 20
    backdrop.Parent = screenGui

    local panel = Instance.new("Frame")
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.Size = UDim2.new(0.92, 0, 0.86, 0)
    panel.BackgroundColor3 = ThemeConfig.Colors.Navy
    panel.BorderSizePixel = 0
    panel.ZIndex = 21
    panel.Parent = backdrop

    local constraint = Instance.new("UISizeConstraint")
    constraint.MaxSize = Vector2.new(width, height)
    constraint.Parent = panel

    UIHelper.addCorner(panel, 12)
    UIHelper.addStroke(panel, ThemeConfig.Colors.Gold, 1.5)

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 50)
    header.BackgroundColor3 = ThemeConfig.Colors.NavyLight
    header.BorderSizePixel = 0
    header.ZIndex = 22
    header.Parent = panel
    UIHelper.addCorner(header, 12)

    local title = UIHelper.createLabel(header, titleText, UDim2.new(1, -60, 1, 0), 17, true)
    title.Position = UDim2.new(0, 18, 0, 0)
    title.TextColor3 = ThemeConfig.Colors.Gold
    title.ZIndex = 23

    local closeBtn = UIHelper.createButton(header, "X", ThemeConfig.Colors.Merah, UDim2.new(0, 36, 0, 32))
    closeBtn.AnchorPoint = Vector2.new(1, 0.5)
    closeBtn.Position = UDim2.new(1, -10, 0.5, 0)
    closeBtn.ZIndex = 23
    closeBtn.MouseButton1Click:Connect(function()
        backdrop.Visible = false
    end)

    local content = Instance.new("Frame")
    content.Position = UDim2.new(0, 14, 0, 58)
    content.Size = UDim2.new(1, -28, 1, -72)
    content.BackgroundTransparency = 1
    content.ZIndex = 22
    content.Parent = panel

    return backdrop, content, closeBtn
end

return UIHelper
