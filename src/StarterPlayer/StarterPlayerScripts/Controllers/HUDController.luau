--!strict
--[[
    HUDController.luau
    Modern capital-roleplay HUD layout:
    - Top-center compact SIAGA status pill & event chip (leaves top-left Chat unobstructed)
    - Bottom-left stack: Collapsible Radio Dispatch, Central Jakarta Minimap Radar,
      and Identity / Rupiah / XP / Quick-Icon card (leaves bottom-center Backpack hotbar unobstructed)
    - Bottom-right compact Keybind chips & Top-right Toast feed
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local RanksConfig = require(Shared.Config.RanksConfig)
local RolesConfig = require(Shared.Config.RolesConfig)
local Remotes = require(Shared.Network.Remotes)
local MathUtil = require(Shared.Utils.MathUtil)

local UIFolder = script.Parent.Parent:WaitForChild("UI")
local ThemeConfig = require(UIFolder.ThemeConfig)
local UIHelper = require(UIFolder.UIHelper)

local Controller = {}
Controller._toastHolder = nil :: Frame?

function Controller.pushToast(title: string, message: string)
    if not Controller._toastHolder then
        return
    end
    local toast = Instance.new("Frame")
    toast.Size = UDim2.new(1, 0, 0, 52)
    toast.BackgroundColor3 = ThemeConfig.Colors.Obsidian
    toast.BackgroundTransparency = 0.08
    toast.BorderSizePixel = 0
    toast.Parent = Controller._toastHolder
    UIHelper.addCorner(toast, 8)
    UIHelper.addStroke(toast, ThemeConfig.Colors.Gold, 1)

    local tLbl = UIHelper.createLabel(toast, title, UDim2.new(1, -16, 0, 18), 11, true)
    tLbl.Position = UDim2.new(0, 8, 0, 5)
    tLbl.TextColor3 = ThemeConfig.Colors.Gold

    local mLbl = UIHelper.createLabel(toast, message, UDim2.new(1, -16, 0, 24), 11, false)
    mLbl.Position = UDim2.new(0, 8, 0, 23)

    task.delay(4.5, function()
        if toast.Parent then
            toast:Destroy()
        end
    end)
end

local function worldToRadar(wx: number, wz: number): (number, number)
    local nx = math.clamp((wx + 430) / 860, 0.04, 0.96)
    local ny = math.clamp((wz + 330) / 820, 0.04, 0.96)
    return nx, ny
end

function Controller.init(screenGui: ScreenGui, initialState: any, callbacks: { [string]: () -> () })
    local localPlayer = Players.LocalPlayer

    -- 1. TOP-CENTER: Compact SIAGA Banner & Active Event Chip
    local topHolder = Instance.new("Frame")
    topHolder.AnchorPoint = Vector2.new(0.5, 0)
    topHolder.Position = UDim2.new(0.5, 0, 0, 8)
    topHolder.Size = UDim2.new(0, 290, 0, 56)
    topHolder.BackgroundTransparency = 1
    topHolder.Parent = screenGui

    local alertBanner = Instance.new("Frame")
    alertBanner.AnchorPoint = Vector2.new(0.5, 0)
    alertBanner.Position = UDim2.new(0.5, 0, 0, 0)
    alertBanner.Size = UDim2.new(0, 244, 0, 30)
    alertBanner.BackgroundColor3 = ThemeConfig.Colors.Emerald
    alertBanner.Parent = topHolder
    UIHelper.addCorner(alertBanner, 7)

    local alertText =
        UIHelper.createLabel(alertBanner, "SIAGA IV • NORMAL", UDim2.fromScale(1, 1), 12, true)
    alertText.TextXAlignment = Enum.TextXAlignment.Center

    local eventChip = Instance.new("Frame")
    eventChip.AnchorPoint = Vector2.new(0.5, 0)
    eventChip.Position = UDim2.new(0.5, 0, 0, 34)
    eventChip.Size = UDim2.new(0, 286, 0, 22)
    eventChip.BackgroundColor3 = ThemeConfig.Colors.Obsidian
    eventChip.BackgroundTransparency = 0.12
    eventChip.Parent = topHolder
    UIHelper.addCorner(eventChip, 6)
    UIHelper.addStroke(eventChip, ThemeConfig.Colors.Border, 1)

    local eventStatus = UIHelper.createLabel(
        eventChip,
        "Duty: Citizen Tour  •  Jakarta Pusat",
        UDim2.fromScale(1, 1),
        10,
        true
    )
    eventStatus.TextXAlignment = Enum.TextXAlignment.Center
    eventStatus.TextColor3 = ThemeConfig.Colors.TextMuted

    -- 2. BOTTOM-LEFT: Collapsible Govt Radio Dispatch + Live Minimap Radar + Identity Card
    local radioFrame = Instance.new("Frame")
    radioFrame.AnchorPoint = Vector2.new(0, 1)
    radioFrame.Position = UDim2.new(0, 14, 1, -280)
    radioFrame.Size = UDim2.new(0, 282, 0, 114)
    radioFrame.BackgroundColor3 = ThemeConfig.Colors.Obsidian
    radioFrame.BackgroundTransparency = 0.1
    radioFrame.ClipsDescendants = true
    radioFrame.Parent = screenGui
    UIHelper.addCorner(radioFrame, 8)
    UIHelper.addStroke(radioFrame, ThemeConfig.Colors.Border, 1)

    local radioHeader = Instance.new("Frame")
    radioHeader.Size = UDim2.new(1, 0, 0, 26)
    radioHeader.BackgroundColor3 = ThemeConfig.Colors.Navy
    radioHeader.BorderSizePixel = 0
    radioHeader.Parent = radioFrame

    local radioTitle =
        UIHelper.createLabel(radioHeader, "RADIO RI  •  CH 01", UDim2.new(1, -96, 1, 0), 10, true)
    radioTitle.Position = UDim2.new(0, 8, 0, 0)
    radioTitle.TextColor3 = ThemeConfig.Colors.Emerald

    local panicBtn =
        UIHelper.createButton(radioHeader, "PANIC", ThemeConfig.Colors.Merah, UDim2.new(0, 50, 0, 18))
    panicBtn.Position = UDim2.new(1, -78, 0, 4)
    panicBtn.TextSize = 9
    panicBtn.MouseButton1Click:Connect(function()
        Controller.pushToast("RADIO DISPATCH", "Emergency backup requested at your coordinates!")
    end)

    local radioMinBtn =
        UIHelper.createButton(radioHeader, "—", ThemeConfig.Colors.Slate, UDim2.new(0, 20, 0, 18))
    radioMinBtn.Position = UDim2.new(1, -24, 0, 4)
    radioMinBtn.TextSize = 10
    local radioCollapsed = false

    local radioLog = UIHelper.createLabel(
        radioFrame,
        "Tuned to Republik Indonesia Dispatch.\nAll Istana checkpoints nominal (Siaga IV).",
        UDim2.new(1, -16, 0, 48),
        10,
        false
    )
    radioLog.Position = UDim2.new(0, 8, 0, 30)
    radioLog.TextColor3 = Color3.fromRGB(203, 213, 225)

    local quickCodes = Instance.new("Frame")
    quickCodes.Position = UDim2.new(0, 8, 1, -30)
    quickCodes.Size = UDim2.new(1, -16, 0, 24)
    quickCodes.BackgroundTransparency = 1
    quickCodes.Parent = radioFrame

    local qLayout = Instance.new("UIListLayout")
    qLayout.FillDirection = Enum.FillDirection.Horizontal
    qLayout.Padding = UDim.new(0, 5)
    qLayout.Parent = quickCodes

    for _, codeTxt in ipairs({ "10-4", "RI-1 Secure", "Clear", "Escort" }) do
        local qb =
            UIHelper.createButton(quickCodes, codeTxt, ThemeConfig.Colors.NavyLight, UDim2.new(0, 62, 0, 22))
        qb.TextSize = 9
        qb.MouseButton1Click:Connect(function()
            radioLog.Text =
                string.format("[YOU]: %s reported on CH 01\nAll Istana checkpoints nominal.", codeTxt)
            Controller.pushToast("Radio CH 01", "Transmitted: " .. codeTxt)
        end)
    end

    -- Tactical Minimap Radar
    local radarFrame = Instance.new("Frame")
    radarFrame.AnchorPoint = Vector2.new(0, 1)
    radarFrame.Position = UDim2.new(0, 14, 1, -124)
    radarFrame.Size = UDim2.new(0, 212, 0, 148)
    radarFrame.BackgroundColor3 = Color3.fromRGB(22, 30, 40)
    radarFrame.ClipsDescendants = true
    radarFrame.Parent = screenGui
    UIHelper.addCorner(radarFrame, 8)
    UIHelper.addStroke(radarFrame, ThemeConfig.Colors.Border, 1.2)

    radioMinBtn.MouseButton1Click:Connect(function()
        radioCollapsed = not radioCollapsed
        radioFrame.Size = if radioCollapsed then UDim2.new(0, 282, 0, 26) else UDim2.new(0, 282, 0, 114)
        radioMinBtn.Text = if radioCollapsed then "+" else "—"
    end)

    -- Schematic Jakarta avenues & landmarks on Minimap
    local function addMapRoad(x1: number, z1: number, x2: number, z2: number)
        local rx1, ry1 = worldToRadar(x1, z1)
        local rx2, ry2 = worldToRadar(x2, z2)
        local bar = Instance.new("Frame")
        bar.Position = UDim2.fromScale(math.min(rx1, rx2), math.min(ry1, ry2))
        bar.Size = UDim2.fromScale(math.max(0.025, math.abs(rx2 - rx1)), math.max(0.025, math.abs(ry2 - ry1)))
        bar.BackgroundColor3 = Color3.fromRGB(64, 76, 94)
        bar.BorderSizePixel = 0
        bar.Parent = radarFrame
    end
    addMapRoad(-240, -210, 240, -210)
    addMapRoad(-240, 112, 240, 112)
    addMapRoad(-240, 420, 240, 420)
    addMapRoad(-240, -250, -240, 440)
    addMapRoad(240, -250, 240, 440)

    local mapBlocks = {
        { x = 0, z = -26, sx = 0.22, sz = 0.14, col = Color3.fromRGB(234, 184, 64), tag = "IST" },
        { x = 0, z = -148, sx = 0.18, sz = 0.10, col = Color3.fromRGB(205, 198, 180), tag = "NEG" },
        { x = 0, z = 265, sx = 0.28, sz = 0.24, col = Color3.fromRGB(72, 130, 74), tag = "MONAS" },
        { x = -340, z = 360, sx = 0.13, sz = 0.11, col = Color3.fromRGB(34, 197, 94), tag = "DPR" },
        { x = 350, z = -60, sx = 0.11, sz = 0.09, col = Color3.fromRGB(96, 165, 250), tag = "POL" },
        { x = 350, z = 120, sx = 0.12, sz = 0.10, col = Color3.fromRGB(74, 222, 128), tag = "TNI" },
    }
    for _, b in ipairs(mapBlocks) do
        local rx, ry = worldToRadar(b.x, b.z)
        local block = Instance.new("Frame")
        block.AnchorPoint = Vector2.new(0.5, 0.5)
        block.Position = UDim2.fromScale(rx, ry)
        block.Size = UDim2.fromScale(b.sx, b.sz)
        block.BackgroundColor3 = b.col
        block.BackgroundTransparency = 0.2
        block.BorderSizePixel = 0
        block.Parent = radarFrame
        UIHelper.addCorner(block, 3)
        local t = UIHelper.createLabel(block, b.tag, UDim2.fromScale(1, 1), 8, true)
        t.TextXAlignment = Enum.TextXAlignment.Center
        t.TextColor3 = Color3.fromRGB(15, 23, 42)
    end

    local northBadge = UIHelper.createLabel(radarFrame, "N", UDim2.new(0, 18, 0, 18), 10, true)
    northBadge.AnchorPoint = Vector2.new(1, 0)
    northBadge.Position = UDim2.new(1, -6, 0, 6)
    northBadge.BackgroundColor3 = ThemeConfig.Colors.Obsidian
    northBadge.BackgroundTransparency = 0
    northBadge.TextColor3 = ThemeConfig.Colors.Gold
    northBadge.TextXAlignment = Enum.TextXAlignment.Center
    UIHelper.addCorner(northBadge, 9)

    local playerDot = Instance.new("Frame")
    playerDot.AnchorPoint = Vector2.new(0.5, 0.5)
    playerDot.Size = UDim2.new(0, 9, 0, 9)
    playerDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    playerDot.ZIndex = 6
    playerDot.Parent = radarFrame
    UIHelper.addCorner(playerDot, 5)
    UIHelper.addStroke(playerDot, ThemeConfig.Colors.Merah, 1.5)

    -- Identity, Rupiah, XP & Compact Dock Stack (Bottom-Left — Zero Hotbar Collision)
    local idCard = Instance.new("Frame")
    idCard.AnchorPoint = Vector2.new(0, 1)
    idCard.Position = UDim2.new(0, 14, 1, -12)
    idCard.Size = UDim2.new(0, 294, 0, 106)
    idCard.BackgroundColor3 = ThemeConfig.Colors.Obsidian
    idCard.BackgroundTransparency = 0.08
    idCard.Parent = screenGui
    UIHelper.addCorner(idCard, 10)
    UIHelper.addStroke(idCard, ThemeConfig.Colors.Border, 1)

    local avatarImg = Instance.new("ImageLabel")
    avatarImg.Position = UDim2.new(0, 8, 0, 8)
    avatarImg.Size = UDim2.new(0, 44, 0, 44)
    avatarImg.BackgroundColor3 = ThemeConfig.Colors.NavyLight
    avatarImg.Parent = idCard
    UIHelper.addCorner(avatarImg, 7)
    UIHelper.addStroke(avatarImg, ThemeConfig.Colors.Gold, 1)
    task.spawn(function()
        local ok, img = pcall(function()
            return Players:GetUserThumbnailAsync(
                localPlayer.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size100x100
            )
        end)
        if ok and img then
            avatarImg.Image = img
        end
    end)

    local roleLabel = UIHelper.createLabel(idCard, "Citizen", UDim2.new(0, 120, 0, 18), 12, true)
    roleLabel.Position = UDim2.new(0, 60, 0, 7)
    roleLabel.TextColor3 = ThemeConfig.Colors.Gold

    local cashLabel = UIHelper.createLabel(idCard, "Rp 2.500.000", UDim2.new(0, 112, 0, 18), 12, true)
    cashLabel.AnchorPoint = Vector2.new(1, 0)
    cashLabel.Position = UDim2.new(1, -8, 0, 7)
    cashLabel.TextXAlignment = Enum.TextXAlignment.Right
    cashLabel.TextColor3 = ThemeConfig.Colors.Emerald

    local rankLabel = UIHelper.createLabel(idCard, "Warga Negara • L1", UDim2.new(0, 145, 0, 15), 10, false)
    rankLabel.Position = UDim2.new(0, 60, 0, 26)
    rankLabel.TextColor3 = ThemeConfig.Colors.TextMuted

    local paydayLabel = UIHelper.createLabel(idCard, "Pay: 03:00", UDim2.new(0, 80, 0, 15), 10, true)
    paydayLabel.AnchorPoint = Vector2.new(1, 0)
    paydayLabel.Position = UDim2.new(1, -8, 0, 26)
    paydayLabel.TextXAlignment = Enum.TextXAlignment.Right
    paydayLabel.TextColor3 = ThemeConfig.Colors.TextMuted

    local xpBg = Instance.new("Frame")
    xpBg.Position = UDim2.new(0, 60, 0, 44)
    xpBg.Size = UDim2.new(1, -68, 0, 12)
    xpBg.BackgroundColor3 = ThemeConfig.Colors.NavyLight
    xpBg.Parent = idCard
    UIHelper.addCorner(xpBg, 6)

    local xpFill = Instance.new("Frame")
    xpFill.Size = UDim2.fromScale(0.15, 1)
    xpFill.BackgroundColor3 = ThemeConfig.Colors.Gold
    xpFill.BorderSizePixel = 0
    xpFill.Parent = xpBg
    UIHelper.addCorner(xpFill, 6)

    local xpText = UIHelper.createLabel(xpBg, "0 XP", UDim2.fromScale(1, 1), 8, true)
    xpText.TextXAlignment = Enum.TextXAlignment.Center

    -- Sleek Quick Action Toolbar Row inside Bottom-Left Card
    local dock = Instance.new("Frame")
    dock.Position = UDim2.new(0, 8, 1, -36)
    dock.Size = UDim2.new(1, -16, 0, 28)
    dock.BackgroundTransparency = 1
    dock.Parent = idCard

    local dockLayout = Instance.new("UIListLayout")
    dockLayout.FillDirection = Enum.FillDirection.Horizontal
    dockLayout.Padding = UDim.new(0, 4)
    dockLayout.Parent = dock

    local dockButtons: { [string]: TextButton } = {}
    local dockItems = {
        { label = "MENU", key = "Menu", w = 42 },
        { label = "GPS", key = "GPS", w = 34 },
        { label = "VOTE", key = "Elections", w = 38 },
        { label = "FIT", key = "Uniforms", w = 32 },
        { label = "POSE", key = "Animations", w = 38 },
        { label = "RI-1", key = "President", w = 34 },
        { label = "CAB", key = "Cabinet", w = 34 },
        { label = "SEC", key = "Paspampres", w = 34 },
        { label = "CAR", key = "Vehicles", w = 34 },
    }
    for _, item in ipairs(dockItems) do
        local b =
            UIHelper.createButton(dock, item.label, ThemeConfig.Colors.NavyLight, UDim2.new(0, item.w, 0, 26))
        b.TextSize = 9
        dockButtons[item.key] = b
        b.MouseButton1Click:Connect(function()
            if callbacks[item.key] then
                callbacks[item.key]()
            end
        end)
    end

    -- 3. BOTTOM-RIGHT: Compact Keybind Reference Pills (matching image.png)
    local bindStack = Instance.new("Frame")
    bindStack.AnchorPoint = Vector2.new(1, 1)
    bindStack.Position = UDim2.new(1, -14, 1, -12)
    bindStack.Size = UDim2.new(0, 150, 0, 146)
    bindStack.BackgroundTransparency = 1
    bindStack.Parent = screenGui

    local bindLayout = Instance.new("UIListLayout")
    bindLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    bindLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    bindLayout.Padding = UDim.new(0, 4)
    bindLayout.Parent = bindStack

    for _, kb in ipairs({
        { act = "Portal Menu", key = "M" },
        { act = "Jakarta GPS", key = "G" },
        { act = "Hide HUD", key = "F1" },
        { act = "Sprint", key = "Shift" },
        { act = "Interact", key = "E" },
    }) do
        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(0, 134, 0, 22)
        pill.BackgroundColor3 = ThemeConfig.Colors.Obsidian
        pill.BackgroundTransparency = 0.18
        pill.Parent = bindStack
        UIHelper.addCorner(pill, 5)
        UIHelper.addStroke(pill, ThemeConfig.Colors.Border, 1)

        local aLbl = UIHelper.createLabel(pill, kb.act, UDim2.new(1, -44, 1, 0), 10, false)
        aLbl.Position = UDim2.new(0, 7, 0, 0)
        aLbl.TextColor3 = Color3.fromRGB(203, 213, 225)

        local kBox = UIHelper.createLabel(pill, kb.key, UDim2.new(0, 34, 0, 16), 9, true)
        kBox.AnchorPoint = Vector2.new(1, 0.5)
        kBox.Position = UDim2.new(1, -4, 0.5, 0)
        kBox.BackgroundColor3 = ThemeConfig.Colors.Slate
        kBox.BackgroundTransparency = 0
        kBox.TextColor3 = ThemeConfig.Colors.Gold
        kBox.TextXAlignment = Enum.TextXAlignment.Center
        UIHelper.addCorner(kBox, 4)
    end

    -- 4. TOP-RIGHT: Notification Toast Stack
    local toastHolder = Instance.new("Frame")
    toastHolder.AnchorPoint = Vector2.new(1, 0)
    toastHolder.Position = UDim2.new(1, -14, 0, 12)
    toastHolder.Size = UDim2.new(0, 260, 0, 260)
    toastHolder.BackgroundTransparency = 1
    toastHolder.Parent = screenGui
    Controller._toastHolder = toastHolder

    local tLayout = Instance.new("UIListLayout")
    tLayout.Padding = UDim.new(0, 6)
    tLayout.Parent = toastHolder

    task.spawn(function()
        local secs = GameConfig.SALARY_TICK_SECONDS
        while screenGui.Parent do
            paydayLabel.Text = "Pay: " .. MathUtil.formatDuration(secs)
            task.wait(1)
            secs -= 1
            if secs <= 0 then
                secs = GameConfig.SALARY_TICK_SECONDS
            end
        end
    end)

    -- Live Minimap tracking loop
    local radarAcc = 0
    RunService.Heartbeat:Connect(function(dt: number)
        radarAcc += dt
        if radarAcc < 0.08 then
            return
        end
        radarAcc = 0
        local char = localPlayer.Character
        local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
        if hrp and hrp:IsA("BasePart") then
            local rx, ry = worldToRadar(hrp.Position.X, hrp.Position.Z)
            playerDot.Position = UDim2.fromScale(rx, ry)
        end
    end)

    local function refreshProfile(profile: any)
        if not profile then
            return
        end
        local roleId = (localPlayer:GetAttribute("RoleId") :: string?) or profile.lastRoleId or "Citizen"
        local role = RolesConfig.getRole(roleId) or RolesConfig.ROLES.Citizen
        local rankIdx = (profile.trackRanks and profile.trackRanks[role.rankTrack]) or 1
        local rankDef = RanksConfig.getRank(role.rankTrack, rankIdx)
        local nextRank = RanksConfig.getRank(role.rankTrack, rankIdx + 1)

        roleLabel.Text = role.name
        rankLabel.Text = string.format("%s • L%d", rankDef.name, role.clearanceLevel)
        cashLabel.Text = MathUtil.formatRupiah(profile.rupiah or 0)

        local isPres = role.id == "President" or role.id == "VicePresident"
        local isGov = role.department == "HighGovernment"
        local isSec = role.department == "Security"
        local isForce = isSec or role.department == "Police" or role.department == "Military"
        local canVeh = isGov or isForce or role.department == "Political"

        dockButtons.President.Visible = isPres
        dockButtons.Cabinet.Visible = isGov
        dockButtons.Paspampres.Visible = isForce
        dockButtons.Vehicles.Visible = canVeh

        local denom = math.max(100, nextRank.xpRequired - rankDef.xpRequired)
        local ratio = math.clamp((profile.xp - rankDef.xpRequired) / denom, 0.08, 1)
        xpFill.Size = UDim2.fromScale(ratio, 1)
        xpText.Text =
            string.format("%s XP • Next: %s", MathUtil.formatNumber(profile.xp or 0), nextRank.name)
    end

    refreshProfile(initialState.profile)

    Remotes.getEvent("ProfileSynced").OnClientEvent:Connect(refreshProfile)
    Remotes.getEvent("NotifyPlayer").OnClientEvent:Connect(function(payload)
        if payload then
            Controller.pushToast(payload.title or "Notification", payload.message or "")
        end
    end)
    Remotes.getEvent("BroadcastAnnouncement").OnClientEvent:Connect(function(payload)
        if payload then
            Controller.pushToast(payload.title or "STATE ANNOUNCEMENT", payload.message or "")
        end
    end)
    Remotes.getEvent("SecurityAlertChanged").OnClientEvent:Connect(function(payload)
        if payload and payload.level then
            local meta = (GameConfig.SECURITY_LEVELS :: any)[payload.level]
            alertText.Text = payload.label or payload.level
            if meta then
                alertBanner.BackgroundColor3 = meta.color
            end
        end
    end)
    Remotes.getEvent("RoleplayEventUpdated").OnClientEvent:Connect(function(ev)
        if ev and ev.name then
            eventStatus.Text = string.format("Event: %s (%s)", ev.name, ev.venueName or "Istana")
            eventStatus.TextColor3 = ThemeConfig.Colors.Gold
        else
            eventStatus.Text = "Duty: Active Patrol  •  Jakarta Pusat"
            eventStatus.TextColor3 = ThemeConfig.Colors.TextMuted
        end
    end)
    Remotes.getEvent("BuildingSweepUpdated").OnClientEvent:Connect(function(progress)
        if typeof(progress) == "table" then
            local cleared, total = 0, 0
            for _, v in pairs(progress) do
                total += 1
                if v then
                    cleared += 1
                end
            end
            eventStatus.Text = string.format("Palace Sweep: %d / %d Zones", cleared, total)
        end
    end)
end

return Controller
