--!strict
--[[
    HUDController.luau
    Persistent in-game HUD: Rank & Role badge, Siaga Alert banner, active Event bar,
    Salary/Rupiah + Daily Reward, XP Bar, Notifications toast stack, and Quick Action Dock.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
    toast.Size = UDim2.new(1, 0, 0, 54)
    toast.BackgroundColor3 = ThemeConfig.Colors.Navy
    toast.BorderSizePixel = 0
    toast.Parent = Controller._toastHolder
    UIHelper.addCorner(toast, 8)
    UIHelper.addStroke(toast, ThemeConfig.Colors.Gold, 1)

    local tLbl = UIHelper.createLabel(toast, title, UDim2.new(1, -16, 0, 20), 12, true)
    tLbl.Position = UDim2.new(0, 8, 0, 4)
    tLbl.TextColor3 = ThemeConfig.Colors.Gold

    local mLbl = UIHelper.createLabel(toast, message, UDim2.new(1, -16, 0, 26), 11, false)
    mLbl.Position = UDim2.new(0, 8, 0, 24)

    task.delay(4.5, function()
        if toast.Parent then
            toast:Destroy()
        end
    end)
end

function Controller.init(screenGui: ScreenGui, initialState: any, callbacks: { [string]: () -> () })
    local localPlayer = Players.LocalPlayer

    -- Top-Left: Role & Rank Card
    local roleCard = Instance.new("Frame")
    roleCard.Position = UDim2.new(0, 14, 0, 12)
    roleCard.Size = UDim2.new(0, 270, 0, 66)
    roleCard.BackgroundColor3 = ThemeConfig.Colors.Navy
    roleCard.Parent = screenGui
    UIHelper.addCorner(roleCard, 10)
    UIHelper.addStroke(roleCard, ThemeConfig.Colors.Gold, 1.2)

    local roleLabel = UIHelper.createLabel(roleCard, "Citizen", UDim2.new(1, -16, 0, 24), 14, true)
    roleLabel.Position = UDim2.new(0, 10, 0, 8)
    roleLabel.TextColor3 = ThemeConfig.Colors.Gold

    local rankLabel =
        UIHelper.createLabel(roleCard, "Rank: Warga Negara", UDim2.new(1, -16, 0, 22), 12, false)
    rankLabel.Position = UDim2.new(0, 10, 0, 34)

    -- Top-Center: Security Alert & Active Event
    local alertBanner = Instance.new("Frame")
    alertBanner.AnchorPoint = Vector2.new(0.5, 0)
    alertBanner.Position = UDim2.new(0.5, 0, 0, 12)
    alertBanner.Size = UDim2.new(0, 320, 0, 42)
    alertBanner.BackgroundColor3 = ThemeConfig.Colors.Emerald
    alertBanner.Parent = screenGui
    UIHelper.addCorner(alertBanner, 8)

    local alertText = UIHelper.createLabel(alertBanner, "SIAGA IV - NORMAL", UDim2.fromScale(1, 1), 13, true)
    alertText.TextXAlignment = Enum.TextXAlignment.Center

    -- Top-Right: Rupiah & Daily Reward
    local cashCard = Instance.new("Frame")
    cashCard.AnchorPoint = Vector2.new(1, 0)
    cashCard.Position = UDim2.new(1, -14, 0, 12)
    cashCard.Size = UDim2.new(0, 250, 0, 66)
    cashCard.BackgroundColor3 = ThemeConfig.Colors.Navy
    cashCard.Parent = screenGui
    UIHelper.addCorner(cashCard, 10)
    UIHelper.addStroke(cashCard, ThemeConfig.Colors.Border, 1)

    local cashLabel = UIHelper.createLabel(cashCard, "Rp 2.500.000", UDim2.new(1, -16, 0, 24), 15, true)
    cashLabel.Position = UDim2.new(0, 10, 0, 8)
    cashLabel.TextColor3 = ThemeConfig.Colors.Emerald

    local dailyBtn =
        UIHelper.createButton(cashCard, "CLAIM DAILY", ThemeConfig.Colors.Gold, UDim2.new(0, 110, 0, 24))
    dailyBtn.Position = UDim2.new(0, 10, 0, 36)
    dailyBtn.TextColor3 = ThemeConfig.Colors.Navy
    dailyBtn.MouseButton1Click:Connect(function()
        local res = Remotes.getFunction("ClaimDailyReward"):InvokeServer()
        if res then
            Controller.pushToast("Daily Reward", res.message or "Processed")
        end
    end)

    local paydayLabel = UIHelper.createLabel(cashCard, "Payday: 03:00", UDim2.new(0, 110, 0, 24), 11, true)
    paydayLabel.Position = UDim2.new(0, 130, 0, 36)
    paydayLabel.TextColor3 = ThemeConfig.Colors.TextMuted

    task.spawn(function()
        local secs = GameConfig.SALARY_TICK_SECONDS
        while screenGui.Parent do
            paydayLabel.Text = "Payday: " .. MathUtil.formatDuration(secs)
            task.wait(1)
            secs -= 1
            if secs <= 0 then
                secs = GameConfig.SALARY_TICK_SECONDS
            end
        end
    end)

    -- Left-Side Mission & Event Panel
    local missionCard = Instance.new("Frame")
    missionCard.Position = UDim2.new(0, 14, 0, 88)
    missionCard.Size = UDim2.new(0, 270, 0, 108)
    missionCard.BackgroundColor3 = ThemeConfig.Colors.Navy
    missionCard.Parent = screenGui
    UIHelper.addCorner(missionCard, 10)
    UIHelper.addStroke(missionCard, ThemeConfig.Colors.Border, 1)

    local missionTitle =
        UIHelper.createLabel(missionCard, "ACTIVE DUTY MISSION", UDim2.new(1, -16, 0, 20), 11, true)
    missionTitle.Position = UDim2.new(0, 10, 0, 8)
    missionTitle.TextColor3 = ThemeConfig.Colors.Gold

    local missionBody = UIHelper.createLabel(
        missionCard,
        "Tour Monas, attend public speeches, and vote in the Presidential Election.",
        UDim2.new(1, -18, 0, 44),
        11,
        false
    )
    missionBody.Position = UDim2.new(0, 10, 0, 28)

    local eventStatus =
        UIHelper.createLabel(missionCard, "Event: None Active", UDim2.new(1, -18, 0, 22), 11, true)
    eventStatus.Position = UDim2.new(0, 10, 0, 78)
    eventStatus.TextColor3 = ThemeConfig.Colors.TextMuted

    -- Bottom XP Bar
    local xpBg = Instance.new("Frame")
    xpBg.AnchorPoint = Vector2.new(0.5, 1)
    xpBg.Position = UDim2.new(0.5, 0, 1, -134)
    xpBg.Size = UDim2.new(0, 460, 0, 20)
    xpBg.BackgroundColor3 = ThemeConfig.Colors.Navy
    xpBg.Parent = screenGui
    UIHelper.addCorner(xpBg, 8)
    UIHelper.addStroke(xpBg, ThemeConfig.Colors.Border, 1)

    local xpFill = Instance.new("Frame")
    xpFill.Size = UDim2.fromScale(0.15, 1)
    xpFill.BackgroundColor3 = ThemeConfig.Colors.Gold
    xpFill.BorderSizePixel = 0
    xpFill.Parent = xpBg
    UIHelper.addCorner(xpFill, 8)

    local xpText = UIHelper.createLabel(xpBg, "0 XP", UDim2.fromScale(1, 1), 11, true)
    xpText.TextXAlignment = Enum.TextXAlignment.Center

    -- Bottom Quick Action Dock (Role-Aware, Auto-Sized)
    local dock = Instance.new("Frame")
    dock.AnchorPoint = Vector2.new(0.5, 1)
    dock.Position = UDim2.new(0.5, 0, 1, -84)
    dock.Size = UDim2.new(0, 0, 0, 44)
    dock.AutomaticSize = Enum.AutomaticSize.X
    dock.BackgroundColor3 = ThemeConfig.Colors.Navy
    dock.Parent = screenGui
    UIHelper.addCorner(dock, 10)
    UIHelper.addStroke(dock, ThemeConfig.Colors.Gold, 1)

    local dockPad = Instance.new("UIPadding")
    dockPad.PaddingLeft = UDim.new(0, 8)
    dockPad.PaddingRight = UDim.new(0, 8)
    dockPad.Parent = dock

    local dockLayout = Instance.new("UIListLayout")
    dockLayout.FillDirection = Enum.FillDirection.Horizontal
    dockLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    dockLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    dockLayout.Padding = UDim.new(0, 6)
    dockLayout.Parent = dock

    local dockButtons: { [string]: TextButton } = {}
    local dockItems = {
        { label = "MENU", key = "Menu" },
        { label = "GPS", key = "GPS" },
        { label = "PRESIDENT", key = "President" },
        { label = "CABINET", key = "Cabinet" },
        { label = "PASPAMPRES", key = "Paspampres" },
        { label = "VEHICLES", key = "Vehicles" },
        { label = "ELECTIONS", key = "Elections" },
        { label = "UNIFORMS", key = "Uniforms" },
        { label = "POSES", key = "Animations" },
    }
    for _, item in ipairs(dockItems) do
        local b =
            UIHelper.createButton(dock, item.label, ThemeConfig.Colors.NavyLight, UDim2.new(0, 82, 0, 32))
        dockButtons[item.key] = b
        b.MouseButton1Click:Connect(function()
            if callbacks[item.key] then
                callbacks[item.key]()
            end
        end)
    end

    -- Toast Stack (Right)
    local toastHolder = Instance.new("Frame")
    toastHolder.AnchorPoint = Vector2.new(1, 0)
    toastHolder.Position = UDim2.new(1, -14, 0, 90)
    toastHolder.Size = UDim2.new(0, 270, 0, 280)
    toastHolder.BackgroundTransparency = 1
    toastHolder.Parent = screenGui
    Controller._toastHolder = toastHolder

    local tLayout = Instance.new("UIListLayout")
    tLayout.Padding = UDim.new(0, 6)
    tLayout.Parent = toastHolder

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
        rankLabel.Text = string.format("%s (%s)", rankDef.name, role.rankTrack)
        cashLabel.Text = MathUtil.formatRupiah(profile.rupiah or 0)

        local deptMissions = {
            HighGovernment = "Lead Cabinet tasks, review policy proposals, and direct state ceremonies.",
            Security = "Join VIP Diamond Escort around RI-1 and clear the 6 Palace sweep zones.",
            Police = "Staff perimeter checkpoints, respond to scanner alerts, and escort motorcades.",
            Military = "Maintain parade readiness, Helipad control, and capital defense.",
            Political = "Debate bills at DPR RI, endorse coalitions, and campaign at Monas.",
            Media = "Cover Istana press briefings, state visits, and broadcast breaking news.",
            Public = "Tour Monas, attend public speeches, and vote in the Presidential Election.",
        }
        missionBody.Text = deptMissions[role.department] or deptMissions.Public

        local isPres = role.id == "President" or role.id == "VicePresident"
        local isGov = role.department == "HighGovernment"
        local isSec = role.department == "Security"
        local isForce = isSec or role.department == "Police" or role.department == "Military"
        local canVeh = isGov or isForce or role.department == "Political"

        dockButtons.President.Visible = isPres
        dockButtons.Cabinet.Visible = isGov
        dockButtons.Paspampres.Visible = isForce
        dockButtons.Paspampres.Text = if isSec then "PASPAMPRES" else "SECURITY"
        dockButtons.Vehicles.Visible = canVeh

        local denom = math.max(100, nextRank.xpRequired - rankDef.xpRequired)
        local ratio = math.clamp((profile.xp - rankDef.xpRequired) / denom, 0.05, 1)
        xpFill.Size = UDim2.fromScale(ratio, 1)
        xpText.Text =
            string.format("%s XP  •  Next: %s", MathUtil.formatNumber(profile.xp or 0), nextRank.name)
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
            eventStatus.Text = "Event: None Active"
            eventStatus.TextColor3 = ThemeConfig.Colors.TextMuted
        end
    end)
    Remotes.getEvent("BuildingSweepUpdated").OnClientEvent:Connect(function(progress)
        if typeof(progress) == "table" then
            local cleared = 0
            local total = 0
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
