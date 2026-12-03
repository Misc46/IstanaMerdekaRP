--!strict
--[[
    UniformShopController.luau
    Visual Uniform Variant selector filtered by player department & Gamepasses.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UniformsConfig = require(Shared.Config.UniformsConfig)
local Remotes = require(Shared.Network.Remotes)

local UIFolder = script.Parent.Parent:WaitForChild("UI")
local ThemeConfig = require(UIFolder.ThemeConfig)
local UIHelper = require(UIFolder.UIHelper)

local Controller = {}
Controller._modal = nil :: Frame?

function Controller.toggle()
    if Controller._modal then
        Controller._modal.Visible = not Controller._modal.Visible
    end
end

function Controller.init(screenGui: ScreenGui, _initialState: any, onToast: (string, string) -> ())
    local modal, content = UIHelper.createModal(screenGui, "INDONESIAN STATE UNIFORMS", 660, 440)
    Controller._modal = modal

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.fromScale(1, 1)
    scroll.BackgroundTransparency = 1
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.ScrollBarThickness = 6
    scroll.ZIndex = 23
    scroll.Parent = content

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0, 295, 0, 74)
    grid.CellPadding = UDim2.fromOffset(10, 10)
    grid.Parent = scroll

    for id, variant in pairs(UniformsConfig.VARIANTS) do
        local card = Instance.new("Frame")
        card.BackgroundColor3 = ThemeConfig.Colors.NavyLight
        card.ZIndex = 24
        card.Parent = scroll
        UIHelper.addCorner(card, 8)
        UIHelper.addStroke(card, variant.accentColor, 1.2)

        local nameLbl = UIHelper.createLabel(card, variant.name, UDim2.new(0.65, 0, 0, 24), 12, true)
        nameLbl.Position = UDim2.new(0, 10, 0, 8)
        nameLbl.ZIndex = 25

        local subLbl = UIHelper.createLabel(
            card,
            string.format("%s  •  %s", variant.department, variant.badgeLabel),
            UDim2.new(0.65, 0, 0, 20),
            11,
            false
        )
        subLbl.Position = UDim2.new(0, 10, 0, 34)
        subLbl.TextColor3 = ThemeConfig.Colors.TextMuted
        subLbl.ZIndex = 25

        local equipBtn =
            UIHelper.createButton(card, "EQUIP", ThemeConfig.Colors.Gold, UDim2.new(0, 82, 0, 34))
        equipBtn.AnchorPoint = Vector2.new(1, 0.5)
        equipBtn.Position = UDim2.new(1, -10, 0.5, 0)
        equipBtn.TextColor3 = ThemeConfig.Colors.Navy
        equipBtn.ZIndex = 25
        equipBtn.MouseButton1Click:Connect(function()
            local res = Remotes.getFunction("ApplyUniformVariant"):InvokeServer(id)
            onToast("Uniform", if res then res.message else "Failed")
        end)
    end
end

return Controller
