--!strict
--[[
    AtmosphericClient.client.luau
    Client environmental polish: subtle tropical canopy sway and quick HUD/Sprint shortcuts.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local sprinting = false

-- Subtle foliage sway within camera proximity
local canopyOrigins: { [BasePart]: CFrame } = {}
local function registerCanopy(inst: Instance)
    if inst:IsA("BasePart") and not canopyOrigins[inst] then
        canopyOrigins[inst] = inst.CFrame
    end
end

for _, tagged in ipairs(CollectionService:GetTagged("CanopySway")) do
    registerCanopy(tagged)
end
CollectionService:GetInstanceAddedSignal("CanopySway"):Connect(registerCanopy)
CollectionService:GetInstanceRemovedSignal("CanopySway"):Connect(function(inst)
    if inst:IsA("BasePart") then
        canopyOrigins[inst] = nil
    end
end)

local elapsed = 0
RunService.Heartbeat:Connect(function(dt: number)
    elapsed += dt
    local cam = Workspace.CurrentCamera
    if not cam then
        return
    end
    local camPos = cam.CFrame.Position
    for part, origin in pairs(canopyOrigins) do
        if part.Parent and (origin.Position - camPos).Magnitude < 240 then
            local phase = origin.Position.X * 0.13 + origin.Position.Z * 0.17
            local swayX = math.sin(elapsed * 1.45 + phase) * 0.012
            local swayZ = math.cos(elapsed * 1.15 + phase) * 0.010
            part.CFrame = origin * CFrame.Angles(swayX, 0, swayZ)
        end
    end
end)

-- Sprint & Global HUD Hotkeys (Shift = Sprint, F1 = Toggle HUD)
local function setSprint(active: boolean)
    sprinting = active
    local char = localPlayer.Character
    local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
    if hum and hum.SeatPart == nil then
        hum.WalkSpeed = if active then 24 else 16
    end
end

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then
        return
    end
    if input.KeyCode == Enum.KeyCode.LeftShift then
        setSprint(true)
    elseif input.KeyCode == Enum.KeyCode.F1 then
        local pg = localPlayer:FindFirstChildOfClass("PlayerGui")
        local ui = if pg then pg:FindFirstChild("IstanaMerdekaUI") else nil
        if ui and ui:IsA("ScreenGui") then
            ui.Enabled = not ui.Enabled
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.LeftShift and sprinting then
        setSprint(false)
    end
end)
