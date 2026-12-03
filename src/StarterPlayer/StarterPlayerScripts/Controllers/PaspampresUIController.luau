--!strict
--[[
    PaspampresUIController.luau
    VIP Escort Formation toggle, Weapon Authorization, Building Sweep status,
    Checkpoint Gate controls, and Live Multi-Camera CCTV Monitor.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MapLocationsConfig = require(Shared.Config.MapLocationsConfig)
local Remotes = require(Shared.Network.Remotes)

local UIFolder = script.Parent.Parent:WaitForChild("UI")
local ThemeConfig = require(UIFolder.ThemeConfig)
local UIHelper = require(UIFolder.UIHelper)

local Controller = {}
Controller._modal = nil :: Frame?
Controller._cctvOverlay = nil :: Frame?

function Controller.toggle()
    if Controller._modal then
        Controller._modal.Visible = not Controller._modal.Visible
    end
end

function Controller.init(screenGui: ScreenGui, initialState: any, onToast: (string, string) -> ())
    local modal, content = UIHelper.createModal(screenGui, "PASPAMPRES & SECURITY COMMAND", 720, 460)
    Controller._modal = modal

    -- Live CCTV Floating Exit Bar
    local cctvOverlay = Instance.new("Frame")
    cctvOverlay.AnchorPoint = Vector2.new(0.5, 0)
    cctvOverlay.Position = UDim2.new(0.5, 0, 0, 62)
    cctvOverlay.Size = UDim2.new(0, 420, 0, 48)
    cctvOverlay.BackgroundColor3 = ThemeConfig.Colors.Navy
    cctvOverlay.Visible = false
    cctvOverlay.ZIndex = 35
    cctvOverlay.Parent = screenGui
    UIHelper.addCorner(cctvOverlay, 8)
    UIHelper.addStroke(cctvOverlay, ThemeConfig.Colors.Merah, 1.5)
    Controller._cctvOverlay = cctvOverlay

    local cctvTitle = UIHelper.createLabel(cctvOverlay, "LIVE CCTV", UDim2.new(0.7, 0, 1, 0), 13, true)
    cctvTitle.Position = UDim2.new(0, 12, 0, 0)
    cctvTitle.ZIndex = 36

    local exitCctvBtn =
        UIHelper.createButton(cctvOverlay, "EXIT CCTV", ThemeConfig.Colors.Merah, UDim2.new(0, 104, 0, 32))
    exitCctvBtn.AnchorPoint = Vector2.new(1, 0.5)
    exitCctvBtn.Position = UDim2.new(1, -8, 0.5, 0)
    exitCctvBtn.ZIndex = 36
    exitCctvBtn.MouseButton1Click:Connect(function()
        local cam = Workspace.CurrentCamera
        if cam then
            cam.CameraType = Enum.CameraType.Custom
        end
        cctvOverlay.Visible = false
    end)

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

    -- Protection Controls
    local actRow = Instance.new("Frame")
    actRow.Size = UDim2.new(1, 0, 0, 42)
    actRow.BackgroundTransparency = 1
    actRow.ZIndex = 24
    actRow.Parent = scroll

    local actLayout = Instance.new("UIListLayout")
    actLayout.FillDirection = Enum.FillDirection.Horizontal
    actLayout.Padding = UDim.new(0, 8)
    actLayout.Parent = actRow

    local escortBtn =
        UIHelper.createButton(actRow, "TOGGLE VIP ESCORT", ThemeConfig.Colors.Merah, UDim2.new(0, 168, 0, 36))
    escortBtn.ZIndex = 25
    escortBtn.MouseButton1Click:Connect(function()
        local res = Remotes.getFunction("PaspampresToggleEscort"):InvokeServer()
        onToast("VIP Escort", if res then res.message else "Failed")
    end)

    local weaponOnBtn =
        UIHelper.createButton(actRow, "AUTH WEAPONS ON", ThemeConfig.Colors.Amber, UDim2.new(0, 160, 0, 36))
    weaponOnBtn.ZIndex = 25
    weaponOnBtn.MouseButton1Click:Connect(function()
        local res = Remotes.getFunction("PaspampresToggleWeaponAuth"):InvokeServer(true)
        onToast("Weapon Auth", if res then res.message else "Failed")
    end)

    local weaponOffBtn = UIHelper.createButton(
        actRow,
        "AUTH WEAPONS OFF",
        ThemeConfig.Colors.NavyLight,
        UDim2.new(0, 160, 0, 36)
    )
    weaponOffBtn.ZIndex = 25
    weaponOffBtn.MouseButton1Click:Connect(function()
        local res = Remotes.getFunction("PaspampresToggleWeaponAuth"):InvokeServer(false)
        onToast("Weapon Auth", if res then res.message else "Failed")
    end)

    -- Checkpoint Gates
    local gateLbl = UIHelper.createLabel(scroll, "CHECKPOINT GATE CONTROL", UDim2.new(1, 0, 0, 22), 14, true)
    gateLbl.TextColor3 = ThemeConfig.Colors.Gold
    gateLbl.ZIndex = 24

    local gateRow = Instance.new("Frame")
    gateRow.Size = UDim2.new(1, 0, 0, 40)
    gateRow.BackgroundTransparency = 1
    gateRow.ZIndex = 24
    gateRow.Parent = scroll

    local gateLayout = Instance.new("UIListLayout")
    gateLayout.FillDirection = Enum.FillDirection.Horizontal
    gateLayout.Padding = UDim.new(0, 8)
    gateLayout.Parent = gateRow

    for _, gateName in ipairs({ "Checkpoint_South", "Checkpoint_East", "Checkpoint_North" }) do
        local openState = false
        local b =
            UIHelper.createButton(gateRow, gateName, ThemeConfig.Colors.NavyLight, UDim2.new(0, 175, 0, 34))
        b.ZIndex = 25
        b.MouseButton1Click:Connect(function()
            openState = not openState
            local res = Remotes.getFunction("PaspampresControlGate"):InvokeServer(gateName, openState)
            onToast("Checkpoint", if res then res.message else "Failed")
        end)
    end

    -- Building Sweeps
    local sweepLbl = UIHelper.createLabel(
        scroll,
        "BUILDING SWEEP CHECKPOINTS (STAND NEAR ZONE & CLICK)",
        UDim2.new(1, 0, 0, 22),
        14,
        true
    )
    sweepLbl.TextColor3 = ThemeConfig.Colors.Gold
    sweepLbl.ZIndex = 24

    for _, zone in ipairs(MapLocationsConfig.SWEEP_ZONES) do
        local b = UIHelper.createButton(
            scroll,
            "SWEEP: " .. zone.name,
            ThemeConfig.Colors.NavyLight,
            UDim2.new(1, -12, 0, 34)
        )
        b.ZIndex = 24
        b.MouseButton1Click:Connect(function()
            local res = Remotes.getFunction("PaspampresCompleteSweepPoint"):InvokeServer(zone.id)
            onToast("Building Sweep", if res then res.message else "Failed")
        end)
    end

    -- CCTV Monitor
    local cctvLbl =
        UIHelper.createLabel(scroll, "LIVE CCTV SURVEILLANCE GRID", UDim2.new(1, 0, 0, 22), 14, true)
    cctvLbl.TextColor3 = ThemeConfig.Colors.Gold
    cctvLbl.ZIndex = 24

    local loadCamsBtn = UIHelper.createButton(
        scroll,
        "LOAD PALACE & JAKARTA CCTV FEEDS",
        ThemeConfig.Colors.Emerald,
        UDim2.new(0, 290, 0, 36)
    )
    loadCamsBtn.ZIndex = 24

    local camGridHolder = Instance.new("Frame")
    camGridHolder.Size = UDim2.new(1, 0, 0, 140)
    camGridHolder.BackgroundTransparency = 1
    camGridHolder.ZIndex = 24
    camGridHolder.Parent = scroll

    local camGrid = Instance.new("UIGridLayout")
    camGrid.CellSize = UDim2.new(0, 210, 0, 34)
    camGrid.CellPadding = UDim2.fromOffset(6, 6)
    camGrid.Parent = camGridHolder

    loadCamsBtn.MouseButton1Click:Connect(function()
        for _, ch in ipairs(camGridHolder:GetChildren()) do
            if ch:IsA("TextButton") then
                ch:Destroy()
            end
        end
        local res = Remotes.getFunction("GetCCTVCameras"):InvokeServer()
        if not res or not res.success then
            onToast("CCTV", if res then res.message else "Access Denied")
            return
        end
        for _, camData in ipairs(res.cameras or {}) do
            local btn = UIHelper.createButton(
                camGridHolder,
                camData.label,
                ThemeConfig.Colors.NavyLight,
                UDim2.new(0, 210, 0, 34)
            )
            btn.ZIndex = 25
            btn.MouseButton1Click:Connect(function()
                local cam = Workspace.CurrentCamera
                if cam and camData.cframe then
                    cam.CameraType = Enum.CameraType.Scriptable
                    cam.CFrame = camData.cframe
                    cctvTitle.Text = "CCTV: " .. camData.label
                    cctvOverlay.Visible = true
                    modal.Visible = false
                end
            end)
        end
    end)

    -- Silence unused initialState warning
    local _ = initialState
end

return Controller
