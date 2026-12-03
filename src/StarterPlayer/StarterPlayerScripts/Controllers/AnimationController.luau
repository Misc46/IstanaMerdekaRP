--!strict
--[[
    AnimationController.luau
    Procedural Motor6D animations for R15 & R6 characters:
    Walkie Talkie, Salute, VIP Escort, Weapon Ready, and Attention Position.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Network.Remotes)

local UIFolder = script.Parent.Parent:WaitForChild("UI")
local ThemeConfig = require(UIFolder.ThemeConfig)
local UIHelper = require(UIFolder.UIHelper)

local Controller = {}
Controller._modal = nil :: Frame?
Controller._activeAnim = {} :: { [number]: string }

local POSES = {
    { id = "None", label = "Clear Pose (0)" },
    { id = "WalkieTalkie", label = "Walkie Talkie (1)" },
    { id = "Salute", label = "Salute / Hormat (2)" },
    { id = "VIPEscort", label = "VIP Escort Stance (3)" },
    { id = "WeaponReady", label = "Weapon Ready (4)" },
    { id = "Attention", label = "Attention / Siap Grak (5)" },
}

local function applyPoseToCharacter(char: Model, poseId: string)
    local rShoulder = char:FindFirstChild("RightShoulder", true)
        or char:FindFirstChild("Right Shoulder", true)
    local lShoulder = char:FindFirstChild("LeftShoulder", true) or char:FindFirstChild("Left Shoulder", true)

    local targetR = CFrame.new()
    local targetL = CFrame.new()

    if poseId == "WalkieTalkie" then
        targetR = CFrame.Angles(math.rad(75), 0, math.rad(-25))
    elseif poseId == "Salute" then
        targetR = CFrame.Angles(math.rad(130), math.rad(-15), math.rad(-20))
    elseif poseId == "VIPEscort" then
        targetR = CFrame.Angles(math.rad(45), 0, math.rad(-22))
        targetL = CFrame.Angles(math.rad(45), 0, math.rad(22))
    elseif poseId == "WeaponReady" then
        targetR = CFrame.Angles(math.rad(72), 0, math.rad(15))
        targetL = CFrame.Angles(math.rad(68), 0, math.rad(-25))
    elseif poseId == "Attention" then
        targetR = CFrame.Angles(0, 0, math.rad(5))
        targetL = CFrame.Angles(0, 0, math.rad(-5))
    end

    if rShoulder and rShoulder:IsA("Motor6D") then
        TweenService:Create(rShoulder, TweenInfo.new(0.22), { Transform = targetR }):Play()
    end
    if lShoulder and lShoulder:IsA("Motor6D") then
        TweenService:Create(lShoulder, TweenInfo.new(0.22), { Transform = targetL }):Play()
    end
end

function Controller.toggle()
    if Controller._modal then
        Controller._modal.Visible = not Controller._modal.Visible
    end
end

function Controller.playPose(poseId: string)
    Remotes.getEvent("PlayRoleplayAnimation"):FireServer(poseId)
end

function Controller.init(screenGui: ScreenGui)
    local modal, content = UIHelper.createModal(screenGui, "TACTICAL & PROTOCOL POSES", 420, 340)
    Controller._modal = modal

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.Parent = content

    for _, pose in ipairs(POSES) do
        local b =
            UIHelper.createButton(content, pose.label, ThemeConfig.Colors.NavyLight, UDim2.new(1, 0, 0, 38))
        b.ZIndex = 25
        b.MouseButton1Click:Connect(function()
            Controller.playPose(pose.id)
            modal.Visible = false
        end)
    end

    Remotes.getEvent("AnimationBroadcast").OnClientEvent:Connect(function(userId: number, poseId: string)
        Controller._activeAnim[userId] = poseId
        local p = Players:GetPlayerByUserId(userId)
        if p and p.Character then
            applyPoseToCharacter(p.Character, poseId)
        end
    end)

    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then
            return
        end
        if input.KeyCode == Enum.KeyCode.One then
            Controller.playPose("WalkieTalkie")
        elseif input.KeyCode == Enum.KeyCode.Two then
            Controller.playPose("Salute")
        elseif input.KeyCode == Enum.KeyCode.Three then
            Controller.playPose("VIPEscort")
        elseif input.KeyCode == Enum.KeyCode.Four then
            Controller.playPose("WeaponReady")
        elseif input.KeyCode == Enum.KeyCode.Five then
            Controller.playPose("Attention")
        elseif input.KeyCode == Enum.KeyCode.Zero then
            Controller.playPose("None")
        end
    end)
end

return Controller
