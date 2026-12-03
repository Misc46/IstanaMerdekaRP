--!strict
--[[
    GPSController.luau
    Central Jakarta Fast-Travel GPS Navigator allowing players to jump cleanly
    between Istana Merdeka, Monas, DPR RI, Mabes Polri, Mabes TNI, and other landmarks.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MapLocationsConfig = require(Shared.Config.MapLocationsConfig)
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

function Controller.init(screenGui: ScreenGui, onToast: (string, string) -> ())
    local modal, content = UIHelper.createModal(screenGui, "JAKARTA PUSAT GPS • FAST TRAVEL", 620, 440)
    Controller._modal = modal

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.fromScale(1, 1)
    scroll.BackgroundTransparency = 1
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.ScrollBarThickness = 6
    scroll.ZIndex = 23
    scroll.Parent = content

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0, 275, 0, 52)
    grid.CellPadding = UDim2.fromOffset(10, 10)
    grid.Parent = scroll

    for _, lm in ipairs(MapLocationsConfig.LANDMARKS) do
        local btn =
            UIHelper.createButton(scroll, lm.name, ThemeConfig.Colors.NavyLight, UDim2.new(0, 275, 0, 52))
        btn.ZIndex = 24
        btn.MouseButton1Click:Connect(function()
            local res = Remotes.getFunction("FastTravelLandmark"):InvokeServer(lm.id)
            if res and res.success then
                modal.Visible = false
                onToast("Jakarta GPS", res.message or ("Arrived at " .. lm.name))
            else
                onToast("Restricted Area", if res then res.message else "Cannot travel there.")
            end
        end)
    end
end

return Controller
