--!strict
--[[
    GPSController.luau
    Central Jakarta Fast-Travel GPS Navigator & live World Landmark Distance Pins.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MapLocationsConfig = require(Shared.Config.MapLocationsConfig)
local Remotes = require(Shared.Network.Remotes)

local UIFolder = script.Parent.Parent:WaitForChild("UI")
local ThemeConfig = require(UIFolder.ThemeConfig)
local UIHelper = require(UIFolder.UIHelper)

local Controller = {}
Controller._modal = nil :: Frame?
Controller._pinsFolder = nil :: Folder?
Controller._pinsVisible = true

local PIN_LANDMARKS = {
    { id = "IstanaMerdeka", short = "Istana Merdeka", color = Color3.fromRGB(234, 184, 64), y = 24 },
    { id = "IstanaNegara", short = "Istana Negara", color = Color3.fromRGB(234, 184, 64), y = 24 },
    { id = "Monas", short = "Monas", color = Color3.fromRGB(250, 204, 21), y = 28 },
    { id = "DPRBuilding", short = "DPR RI", color = Color3.fromRGB(34, 197, 94), y = 36 },
    { id = "MabesPolri", short = "Mabes Polri", color = Color3.fromRGB(59, 130, 246), y = 24 },
    { id = "MabesTNI", short = "Mabes TNI", color = Color3.fromRGB(74, 222, 128), y = 24 },
}

function Controller.toggle()
    if Controller._modal then
        Controller._modal.Visible = not Controller._modal.Visible
    end
end

function Controller.setWaypointsVisible(visible: boolean)
    Controller._pinsVisible = visible
    if Controller._pinsFolder then
        for _, child in ipairs(Controller._pinsFolder:GetChildren()) do
            local gui = child:FindFirstChildOfClass("BillboardGui")
            if gui then
                gui.Enabled = visible
            end
        end
    end
end

function Controller.init(screenGui: ScreenGui, onToast: (string, string) -> ())
    local modal, content =
        UIHelper.createModal(screenGui, "JAKARTA PUSAT GPS • FAST TRAVEL & WAYPOINTS", 640, 470)
    Controller._modal = modal

    local topControls = Instance.new("Frame")
    topControls.Size = UDim2.new(1, 0, 0, 38)
    topControls.BackgroundTransparency = 1
    topControls.ZIndex = 23
    topControls.Parent = content

    local pinToggleBtn = UIHelper.createButton(
        topControls,
        "WORLD WAYPOINTS: ON",
        ThemeConfig.Colors.Emerald,
        UDim2.new(0, 210, 0, 32)
    )
    pinToggleBtn.ZIndex = 24
    pinToggleBtn.MouseButton1Click:Connect(function()
        local nextState = not Controller._pinsVisible
        Controller.setWaypointsVisible(nextState)
        pinToggleBtn.Text = if nextState then "WORLD WAYPOINTS: ON" else "WORLD WAYPOINTS: OFF"
        pinToggleBtn.BackgroundColor3 = if nextState
            then ThemeConfig.Colors.Emerald
            else ThemeConfig.Colors.Slate
    end)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Position = UDim2.new(0, 0, 0, 44)
    scroll.Size = UDim2.new(1, 0, 1, -44)
    scroll.BackgroundTransparency = 1
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.ScrollBarThickness = 6
    scroll.ZIndex = 23
    scroll.Parent = content

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0, 285, 0, 50)
    grid.CellPadding = UDim2.fromOffset(10, 10)
    grid.Parent = scroll

    for _, lm in ipairs(MapLocationsConfig.LANDMARKS) do
        local btn =
            UIHelper.createButton(scroll, lm.name, ThemeConfig.Colors.NavyLight, UDim2.new(0, 285, 0, 50))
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

    -- Build lightweight world landmark distance markers
    local pinLookup: { [string]: Vector3 } = {}
    for _, lm in ipairs(MapLocationsConfig.LANDMARKS) do
        pinLookup[lm.id] = lm.position
    end

    local folder = Instance.new("Folder")
    folder.Name = "GPSLandmarkPins"
    folder.Parent = Workspace
    Controller._pinsFolder = folder

    local trackers: { { pos: Vector3, distLbl: TextLabel } } = {}
    for _, spec in ipairs(PIN_LANDMARKS) do
        local basePos = pinLookup[spec.id]
        if basePos then
            local anchor = Instance.new("Part")
            anchor.Name = "Pin_" .. spec.id
            anchor.Size = Vector3.new(1, 1, 1)
            anchor.Position = Vector3.new(basePos.X, spec.y, basePos.Z)
            anchor.Anchored = true
            anchor.CanCollide = false
            anchor.CanQuery = false
            anchor.CanTouch = false
            anchor.Transparency = 1
            anchor.Parent = folder

            local bb = Instance.new("BillboardGui")
            bb.Size = UDim2.new(0, 118, 0, 42)
            bb.AlwaysOnTop = true
            bb.MaxDistance = 900
            bb.Enabled = Controller._pinsVisible
            bb.Parent = anchor

            local pill = Instance.new("Frame")
            pill.Size = UDim2.fromScale(1, 1)
            pill.BackgroundColor3 = ThemeConfig.Colors.Obsidian
            pill.BackgroundTransparency = 0.25
            pill.Parent = bb
            UIHelper.addCorner(pill, 6)
            UIHelper.addStroke(pill, spec.color, 1)

            local nameLbl = UIHelper.createLabel(pill, spec.short, UDim2.new(1, -8, 0, 18), 11, true)
            nameLbl.Position = UDim2.new(0, 4, 0, 3)
            nameLbl.TextColor3 = spec.color
            nameLbl.TextXAlignment = Enum.TextXAlignment.Center

            local distLbl = UIHelper.createLabel(pill, "-- m", UDim2.new(1, -8, 0, 16), 10, false)
            distLbl.Position = UDim2.new(0, 4, 0, 21)
            distLbl.TextColor3 = ThemeConfig.Colors.TextLight
            distLbl.TextXAlignment = Enum.TextXAlignment.Center

            table.insert(trackers, { pos = basePos, distLbl = distLbl })
        end
    end

    local localPlayer = Players.LocalPlayer
    local acc = 0
    RunService.Heartbeat:Connect(function(dt: number)
        if not Controller._pinsVisible then
            return
        end
        acc += dt
        if acc < 0.25 then
            return
        end
        acc = 0
        local char = localPlayer.Character
        local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
        if not hrp or not hrp:IsA("BasePart") then
            return
        end
        local pPos = hrp.Position
        for _, item in ipairs(trackers) do
            local meters = math.floor(((item.pos - pPos) * Vector3.new(1, 0, 1)).Magnitude * 0.28 + 0.5)
            item.distLbl.Text = string.format("%d m", meters)
        end
    end)
end

return Controller
