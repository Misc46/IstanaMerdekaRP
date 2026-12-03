--!strict
--[[
    LoadingScreen.client.luau
    Branded Garuda & Istana Merdeka loading screen with animated progress,
    rotating Indonesian state protocol tips, and mobile/PC safe-area support.
]]

local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local TweenService = game:GetService("TweenService")

ReplicatedFirst:RemoveDefaultLoadingScreen()

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "IstanaLoadingScreen"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 100
screenGui.Parent = playerGui

local background = Instance.new("Frame")
background.Size = UDim2.fromScale(1, 1)
background.BackgroundColor3 = Color3.fromRGB(15, 27, 45)
background.BorderSizePixel = 0
background.Parent = screenGui

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 27, 45)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 16, 28)),
})
gradient.Rotation = 135
gradient.Parent = background

local accentBar = Instance.new("Frame")
accentBar.Size = UDim2.new(1, 0, 0, 5)
accentBar.BackgroundColor3 = Color3.fromRGB(185, 28, 28)
accentBar.BorderSizePixel = 0
accentBar.Parent = background

local container = Instance.new("Frame")
container.AnchorPoint = Vector2.new(0.5, 0.5)
container.Position = UDim2.fromScale(0.5, 0.5)
container.Size = UDim2.new(0.86, 0, 0, 290)
container.BackgroundColor3 = Color3.fromRGB(22, 37, 60)
container.BorderSizePixel = 0
container.Parent = background

local containerConstraint = Instance.new("UISizeConstraint")
containerConstraint.MaxSize = Vector2.new(620, 320)
containerConstraint.Parent = container

local containerCorner = Instance.new("UICorner")
containerCorner.CornerRadius = UDim.new(0, 12)
containerCorner.Parent = container

local containerStroke = Instance.new("UIStroke")
containerStroke.Color = Color3.fromRGB(201, 162, 39)
containerStroke.Thickness = 1.5
containerStroke.Parent = container

local sealBadge = Instance.new("TextLabel")
sealBadge.AnchorPoint = Vector2.new(0.5, 0)
sealBadge.Position = UDim2.new(0.5, 0, 0, 24)
sealBadge.Size = UDim2.new(0, 220, 0, 28)
sealBadge.BackgroundColor3 = Color3.fromRGB(201, 162, 39)
sealBadge.Font = Enum.Font.GothamBold
sealBadge.Text = "REPUBLIK INDONESIA"
sealBadge.TextColor3 = Color3.fromRGB(15, 27, 45)
sealBadge.TextSize = 13
sealBadge.Parent = container

local sealCorner = Instance.new("UICorner")
sealCorner.CornerRadius = UDim.new(0, 6)
sealCorner.Parent = sealBadge

local title = Instance.new("TextLabel")
title.AnchorPoint = Vector2.new(0.5, 0)
title.Position = UDim2.new(0.5, 0, 0, 66)
title.Size = UDim2.new(0.9, 0, 0, 44)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "PRESIDEN REPUBLIK INDONESIA"
title.TextColor3 = Color3.fromRGB(248, 247, 244)
title.TextScaled = true
title.Parent = container

local subtitle = Instance.new("TextLabel")
subtitle.AnchorPoint = Vector2.new(0.5, 0)
subtitle.Position = UDim2.new(0.5, 0, 0, 114)
subtitle.Size = UDim2.new(0.9, 0, 0, 24)
subtitle.BackgroundTransparency = 1
subtitle.Font = Enum.Font.GothamMedium
subtitle.Text = "ISTANA MERDEKA ROLEPLAY  •  JAKARTA PUSAT"
subtitle.TextColor3 = Color3.fromRGB(201, 162, 39)
subtitle.TextSize = 14
subtitle.Parent = container

local barBg = Instance.new("Frame")
barBg.AnchorPoint = Vector2.new(0.5, 0)
barBg.Position = UDim2.new(0.5, 0, 0, 164)
barBg.Size = UDim2.new(0.84, 0, 0, 10)
barBg.BackgroundColor3 = Color3.fromRGB(12, 20, 34)
barBg.BorderSizePixel = 0
barBg.Parent = container

local barBgCorner = Instance.new("UICorner")
barBgCorner.CornerRadius = UDim.new(1, 0)
barBgCorner.Parent = barBg

local barFill = Instance.new("Frame")
barFill.Size = UDim2.fromScale(0.1, 1)
barFill.BackgroundColor3 = Color3.fromRGB(201, 162, 39)
barFill.BorderSizePixel = 0
barFill.Parent = barBg

local barFillCorner = Instance.new("UICorner")
barFillCorner.CornerRadius = UDim.new(1, 0)
barFillCorner.Parent = barFill

local statusLabel = Instance.new("TextLabel")
statusLabel.AnchorPoint = Vector2.new(0.5, 0)
statusLabel.Position = UDim2.new(0.5, 0, 0, 186)
statusLabel.Size = UDim2.new(0.84, 0, 0, 22)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.Gotham
statusLabel.Text = "Mempersiapkan Kompleks Istana Kepresidenan..."
statusLabel.TextColor3 = Color3.fromRGB(203, 213, 225)
statusLabel.TextSize = 13
statusLabel.Parent = container

local tipLabel = Instance.new("TextLabel")
tipLabel.AnchorPoint = Vector2.new(0.5, 0)
tipLabel.Position = UDim2.new(0.5, 0, 0, 222)
tipLabel.Size = UDim2.new(0.84, 0, 0, 44)
tipLabel.BackgroundTransparency = 1
tipLabel.Font = Enum.Font.GothamMedium
tipLabel.Text =
    "Protocol: Paspampres maintains perimeter security around Istana Merdeka and RI-1 at all times."
tipLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
tipLabel.TextSize = 12
tipLabel.TextWrapped = true
tipLabel.Parent = container

local tips = {
    "Protocol: Paspampres maintains perimeter security around Istana Merdeka and RI-1 at all times.",
    "Civic Tip: Cabinet Ministers submit policy proposals to the President via the Cabinet Portal.",
    "Press Corps: TVRI, Kompas, and Metro TV journalists cover press conferences in Istana Merdeka.",
    "Elections: Register as a candidate, campaign at Monas, debate, and win the national vote.",
    "Motorcade: Use the Motorcade Panel to coordinate Voorijder, Polri, and Paspampres escort formations.",
}

local running = true
task.spawn(function()
    local tipIdx = 1
    while running and screenGui.Parent do
        tipLabel.Text = tips[tipIdx]
        tipIdx = (tipIdx % #tips) + 1
        task.wait(2.5)
    end
end)

TweenService:Create(
    barFill,
    TweenInfo.new(2.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    { Size = UDim2.fromScale(0.85, 1) }
):Play()

if not game:IsLoaded() then
    game.Loaded:Wait()
end

localPlayer:WaitForChild("PlayerScripts")
statusLabel.Text = "Menghubungkan ke Istana Merdeka..."
TweenService:Create(
    barFill,
    TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    { Size = UDim2.fromScale(1, 1) }
):Play()

task.wait(0.8)
running = false

local fadeTween = TweenService:Create(
    background,
    TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
    { BackgroundTransparency = 1 }
)
TweenService:Create(container, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
fadeTween:Play()
fadeTween.Completed:Wait()
screenGui:Destroy()
