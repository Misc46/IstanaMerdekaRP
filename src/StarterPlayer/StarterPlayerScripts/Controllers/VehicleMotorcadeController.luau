--!strict
--[[
    VehicleMotorcadeController.luau
    Vehicle Spawner (7 classes), Siren controls, and Motorcade Formation / Route Planner.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MapLocationsConfig = require(Shared.Config.MapLocationsConfig)
local VehiclesConfig = require(Shared.Config.VehiclesConfig)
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
    local modal, content = UIHelper.createModal(screenGui, "PRESIDENTIAL FLEET & MOTORCADE", 720, 470)
    Controller._modal = modal

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.fromScale(1, 1)
    scroll.BackgroundTransparency = 1
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.ScrollBarThickness = 6
    scroll.ZIndex = 23
    scroll.Parent = content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.Parent = scroll

    local vLbl = UIHelper.createLabel(scroll, "SPAWN OFFICIAL VEHICLE", UDim2.new(1, 0, 0, 22), 14, true)
    vLbl.TextColor3 = ThemeConfig.Colors.Gold
    vLbl.ZIndex = 24

    for _, vid in ipairs(VehiclesConfig.ORDERED_IDS) do
        local v = VehiclesConfig.VEHICLES[vid]
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -10, 0, 42)
        row.BackgroundColor3 = ThemeConfig.Colors.NavyLight
        row.ZIndex = 24
        row.Parent = scroll
        UIHelper.addCorner(row, 6)

        local lbl = UIHelper.createLabel(
            row,
            string.format("%s (%s • %d Seats • %d km/h)", v.name, v.platePrefix, v.seats, v.maxSpeed),
            UDim2.new(0.7, 0, 1, 0),
            12,
            true
        )
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.ZIndex = 25

        local spBtn = UIHelper.createButton(row, "SPAWN", ThemeConfig.Colors.Emerald, UDim2.new(0, 96, 0, 30))
        spBtn.AnchorPoint = Vector2.new(1, 0.5)
        spBtn.Position = UDim2.new(1, -8, 0.5, 0)
        spBtn.ZIndex = 25
        spBtn.MouseButton1Click:Connect(function()
            local res = Remotes.getFunction("SpawnVehicle"):InvokeServer(vid)
            onToast("Fleet", if res then res.message else "Failed")
        end)
    end

    local sirenLbl =
        UIHelper.createLabel(scroll, "SIREN & VEHICLE CONTROLS", UDim2.new(1, 0, 0, 22), 14, true)
    sirenLbl.TextColor3 = ThemeConfig.Colors.Gold
    sirenLbl.ZIndex = 24

    local sirenRow = Instance.new("Frame")
    sirenRow.Size = UDim2.new(1, 0, 0, 40)
    sirenRow.BackgroundTransparency = 1
    sirenRow.ZIndex = 24
    sirenRow.Parent = scroll

    local sLayout = Instance.new("UIListLayout")
    sLayout.FillDirection = Enum.FillDirection.Horizontal
    sLayout.Padding = UDim.new(0, 8)
    sLayout.Parent = sirenRow

    for _, mode in ipairs({ "OFF", "ESCORT", "WAIL", "YELP" }) do
        local b = UIHelper.createButton(
            sirenRow,
            "SIREN: " .. mode,
            ThemeConfig.Colors.NavyLight,
            UDim2.new(0, 120, 0, 34)
        )
        b.ZIndex = 25
        b.MouseButton1Click:Connect(function()
            local res = Remotes.getFunction("ToggleVehicleSiren"):InvokeServer(mode)
            onToast("Siren", if res then res.message else "Failed")
        end)
    end

    local despawnBtn =
        UIHelper.createButton(sirenRow, "DESPAWN", ThemeConfig.Colors.Merah, UDim2.new(0, 120, 0, 34))
    despawnBtn.ZIndex = 25
    despawnBtn.MouseButton1Click:Connect(function()
        local res = Remotes.getFunction("DespawnVehicle"):InvokeServer()
        onToast("Fleet", if res then res.message else "Done")
    end)

    local mLbl =
        UIHelper.createLabel(scroll, "MOTORCADE FORMATION & ROUTE DISPATCH", UDim2.new(1, 0, 0, 22), 14, true)
    mLbl.TextColor3 = ThemeConfig.Colors.Gold
    mLbl.ZIndex = 24

    for _, route in ipairs(MapLocationsConfig.MOTORCADE_ROUTES) do
        local b = UIHelper.createButton(
            scroll,
            "ASSEMBLE: " .. route.name,
            ThemeConfig.Colors.Gold,
            UDim2.new(1, -10, 0, 34)
        )
        b.TextColor3 = ThemeConfig.Colors.Navy
        b.ZIndex = 24
        b.MouseButton1Click:Connect(function()
            local res = Remotes.getFunction("MotorcadeAction"):InvokeServer("Assemble", route.id)
            onToast("Motorcade", if res then res.message else "Failed")
        end)
    end

    local disbandBtn =
        UIHelper.createButton(scroll, "DISBAND MOTORCADE", ThemeConfig.Colors.Merah, UDim2.new(0, 200, 0, 34))
    disbandBtn.ZIndex = 24
    disbandBtn.MouseButton1Click:Connect(function()
        local res = Remotes.getFunction("MotorcadeAction"):InvokeServer("Disband")
        onToast("Motorcade", if res then res.message else "Done")
    end)

    Remotes.getEvent("RoadClearingAlert").OnClientEvent:Connect(function(payload)
        if payload and payload.routeName then
            onToast("ROAD CLEARING ALERT", "Motorcade departing: " .. payload.routeName)
        end
    end)
end

return Controller
