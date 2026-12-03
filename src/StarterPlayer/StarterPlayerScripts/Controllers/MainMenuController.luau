--!strict
--[[
    MainMenuController.luau
    Modern Nusantara government portal inspired by sleek dark-slate sidebar dashboards
    and 3D ViewportFrame team-card role grids:
    Play, Karier (34 roles with 3D ViewportFrame avatar previews), Misi (Apel Pagi streak & daily duties),
    Shop, Elections, Leaderboards, and Settings.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local GamepassesConfig = require(Shared.Config.GamepassesConfig)
local RanksConfig = require(Shared.Config.RanksConfig)
local RolesConfig = require(Shared.Config.RolesConfig)
local Remotes = require(Shared.Network.Remotes)
local MathUtil = require(Shared.Utils.MathUtil)

local UIFolder = script.Parent.Parent:WaitForChild("UI")
local ThemeConfig = require(UIFolder.ThemeConfig)
local UIHelper = require(UIFolder.UIHelper)

local Controller = {}
Controller._root = nil :: Frame?
Controller._tabFrames = {} :: { [string]: Frame }
Controller._navButtons = {} :: { [string]: TextButton }
Controller._slotCounts = {} :: { [string]: number }
Controller._ownedPasses = {} :: { [string]: boolean }

local function buildCharacterBustPreview(viewport: ViewportFrame, jacketColor: Color3)
    local wm = Instance.new("WorldModel")
    wm.Parent = viewport

    local function part(name: string, size: Vector3, cf: CFrame, color: Color3)
        local p = Instance.new("Part")
        p.Name = name
        p.Size = size
        p.CFrame = cf
        p.Color = color
        p.Anchored = true
        p.Material = Enum.Material.SmoothPlastic
        p.Parent = wm
        return p
    end

    local skin = Color3.fromRGB(224, 184, 152)
    local hair = Color3.fromRGB(28, 24, 22)
    local darkTrouser = Color3.fromRGB(22, 26, 36)
    part("Torso", Vector3.new(2, 2, 1), CFrame.new(0, 0, 0), jacketColor)
    part("TieStrip", Vector3.new(0.28, 1.4, 0.12), CFrame.new(0, 0.1, -0.52), Color3.fromRGB(245, 245, 245))
    part("Head", Vector3.new(1.25, 1.25, 1.25), CFrame.new(0, 1.65, 0), skin)
    part("HairTop", Vector3.new(1.32, 0.36, 1.32), CFrame.new(0, 2.22, 0.04), hair)
    part(
        "LeftArm",
        Vector3.new(0.9, 1.9, 0.9),
        CFrame.new(-1.5, -0.05, 0) * CFrame.Angles(0, 0, math.rad(6)),
        jacketColor
    )
    part(
        "RightArm",
        Vector3.new(0.9, 1.9, 0.9),
        CFrame.new(1.5, -0.05, 0) * CFrame.Angles(0, 0, math.rad(-6)),
        jacketColor
    )
    part("Legs", Vector3.new(1.9, 1.6, 0.95), CFrame.new(0, -1.8, 0), darkTrouser)

    viewport.Ambient = Color3.fromRGB(190, 196, 210)
    viewport.LightDirection = Vector3.new(-0.4, -0.8, 0.5)
    local cam = Instance.new("Camera")
    cam.CFrame = CFrame.lookAt(Vector3.new(1.05, 1.45, -5.25), Vector3.new(0, 0.78, 0))
    cam.FieldOfView = 36
    cam.Parent = viewport
    viewport.CurrentCamera = cam
end

local function switchTab(tabName: string)
    for name, frame in pairs(Controller._tabFrames) do
        frame.Visible = (name == tabName)
    end
    for name, btn in pairs(Controller._navButtons) do
        btn.BackgroundColor3 = if name == tabName
            then ThemeConfig.Colors.NavyLight
            else ThemeConfig.Colors.Obsidian
        btn.TextColor3 = if name == tabName then ThemeConfig.Colors.Gold else ThemeConfig.Colors.TextMuted
    end
end

function Controller.setVisible(visible: boolean)
    if Controller._root then
        Controller._root.Visible = visible
    end
end

function Controller.toggle()
    if Controller._root then
        Controller._root.Visible = not Controller._root.Visible
    end
end

function Controller.init(
    screenGui: ScreenGui,
    initialState: any,
    onToast: (string, string) -> (),
    onOpenElections: (() -> ())?,
    onOpenGPS: (() -> ())?
)
    local localPlayer = Players.LocalPlayer
    Controller._slotCounts = initialState.slotCounts or {}
    Controller._ownedPasses = initialState.ownedPasses or {}

    local root = Instance.new("Frame")
    root.Name = "MainMenuPortal"
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundColor3 = ThemeConfig.Colors.Overlay
    root.BackgroundTransparency = 0.08
    root.ZIndex = 40
    root.Parent = screenGui
    Controller._root = root

    -- LEFT NAVIGATION SIDEBAR RAIL (matching Nusantara dashboard layout)
    local sidebar = Instance.new("Frame")
    sidebar.Position = UDim2.new(0, 16, 0, 16)
    sidebar.Size = UDim2.new(0, 246, 1, -32)
    sidebar.BackgroundColor3 = ThemeConfig.Colors.Obsidian
    sidebar.ZIndex = 41
    sidebar.Parent = root
    UIHelper.addCorner(sidebar, 12)
    UIHelper.addStroke(sidebar, ThemeConfig.Colors.Border, 1)

    local brandSub =
        UIHelper.createLabel(sidebar, "[RI-1] REPUBLIK INDONESIA", UDim2.new(1, -24, 0, 16), 10, true)
    brandSub.Position = UDim2.new(0, 14, 0, 14)
    brandSub.TextColor3 = ThemeConfig.Colors.Gold
    brandSub.ZIndex = 42

    local brandTitle = UIHelper.createLabel(sidebar, "ISTANA MERDEKA", UDim2.new(1, -24, 0, 26), 20, true)
    brandTitle.Position = UDim2.new(0, 14, 0, 30)
    brandTitle.ZIndex = 42

    -- Player Header Box
    local profBox = Instance.new("Frame")
    profBox.Position = UDim2.new(0, 12, 0, 68)
    profBox.Size = UDim2.new(1, -24, 0, 74)
    profBox.BackgroundColor3 = ThemeConfig.Colors.Navy
    profBox.ZIndex = 42
    profBox.Parent = sidebar
    UIHelper.addCorner(profBox, 8)
    UIHelper.addStroke(profBox, ThemeConfig.Colors.Border, 1)

    local pName = UIHelper.createLabel(profBox, localPlayer.Name, UDim2.new(1, -16, 0, 18), 13, true)
    pName.Position = UDim2.new(0, 10, 0, 8)
    pName.ZIndex = 43

    local profile = initialState.profile
    local roleIdNow = if profile then profile.lastRoleId or "Citizen" else "Citizen"
    local pRole = UIHelper.createLabel(
        profBox,
        roleIdNow .. "  •  JAKARTA PUSAT",
        UDim2.new(1, -16, 0, 15),
        10,
        false
    )
    pRole.Position = UDim2.new(0, 10, 0, 27)
    pRole.TextColor3 = ThemeConfig.Colors.Gold
    pRole.ZIndex = 43

    local xpCount = if profile then profile.xp or 0 else 0
    local pXp = UIHelper.createLabel(
        profBox,
        string.format("%s EXP", MathUtil.formatNumber(xpCount)),
        UDim2.new(1, -16, 0, 14),
        10,
        false
    )
    pXp.Position = UDim2.new(0, 10, 0, 48)
    pXp.TextColor3 = ThemeConfig.Colors.TextMuted
    pXp.ZIndex = 43

    local navList = Instance.new("Frame")
    navList.Position = UDim2.new(0, 12, 0, 156)
    navList.Size = UDim2.new(1, -24, 1, -214)
    navList.BackgroundTransparency = 1
    navList.ZIndex = 42
    navList.Parent = sidebar

    local navLayout = Instance.new("UIListLayout")
    navLayout.Padding = UDim.new(0, 6)
    navLayout.Parent = navList

    -- MAIN BODY AREA
    local topClose =
        UIHelper.createButton(root, "CLOSE  [M]", ThemeConfig.Colors.NavyLight, UDim2.new(0, 118, 0, 34))
    topClose.AnchorPoint = Vector2.new(1, 0)
    topClose.Position = UDim2.new(1, -20, 0, 16)
    topClose.ZIndex = 43
    topClose.MouseButton1Click:Connect(function()
        Controller.setVisible(false)
    end)

    local body = Instance.new("Frame")
    body.Position = UDim2.new(0, 280, 0, 60)
    body.Size = UDim2.new(1, -300, 1, -76)
    body.BackgroundTransparency = 1
    body.ZIndex = 41
    body.Parent = root

    local tabDefs = {
        { id = "Play", label = "PLAY & DEPLOY" },
        { id = "Jobs", label = "ROLES & KARIER" },
        { id = "Missions", label = "MISI HARIAN" },
        { id = "Shop", label = "PASS SHOP" },
        { id = "Elections", label = "PEMILU" },
        { id = "Leaderboards", label = "LEADERBOARDS" },
        { id = "Settings", label = "SETTINGS" },
    }
    for _, td in ipairs(tabDefs) do
        local btn = UIHelper.createButton(
            navList,
            "  " .. td.label,
            ThemeConfig.Colors.Obsidian,
            UDim2.new(1, 0, 0, 36)
        )
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.ZIndex = 43
        Controller._navButtons[td.id] = btn
        btn.MouseButton1Click:Connect(function()
            switchTab(td.id)
        end)

        local tabFrame = Instance.new("Frame")
        tabFrame.Name = td.id .. "Tab"
        tabFrame.Size = UDim2.fromScale(1, 1)
        tabFrame.BackgroundTransparency = 1
        tabFrame.Visible = (td.id == "Play")
        tabFrame.ZIndex = 41
        tabFrame.Parent = body
        Controller._tabFrames[td.id] = tabFrame
    end

    local statusFoot = UIHelper.createLabel(
        sidebar,
        "• Central Jakarta Server Active",
        UDim2.new(1, -24, 0, 22),
        11,
        false
    )
    statusFoot.Position = UDim2.new(0, 14, 1, -32)
    statusFoot.TextColor3 = ThemeConfig.Colors.Emerald
    statusFoot.ZIndex = 42

    -- 1. PLAY TAB
    local playTab = Controller._tabFrames.Play
    local heroCard = Instance.new("Frame")
    heroCard.Position = UDim2.new(0, 0, 0, 8)
    heroCard.Size = UDim2.new(1, 0, 0, 320)
    heroCard.BackgroundColor3 = ThemeConfig.Colors.Navy
    heroCard.ZIndex = 42
    heroCard.Parent = playTab
    UIHelper.addCorner(heroCard, 12)
    UIHelper.addStroke(heroCard, ThemeConfig.Colors.Border, 1.2)

    local hTitle =
        UIHelper.createLabel(heroCard, "ISTANA MERDEKA ROLEPLAY", UDim2.new(1, -48, 0, 42), 28, true)
    hTitle.Position = UDim2.new(0, 24, 0, 24)
    hTitle.ZIndex = 43

    local hSub = UIHelper.createLabel(
        heroCard,
        "Serve the Republic of Indonesia across Istana Merdeka, Istana Negara, Monas, DPR RI, Mabes Polri, and Mabes TNI.\nCoordinate Cabinet decrees, guard RI-1 with Paspampres motorcades, or run in the Presidential Election.",
        UDim2.new(1, -48, 0, 74),
        14,
        false
    )
    hSub.Position = UDim2.new(0, 24, 0, 76)
    hSub.TextColor3 = ThemeConfig.Colors.TextMuted
    hSub.ZIndex = 43

    local playBtn = UIHelper.createButton(
        heroCard,
        "ENTER JAKARTA PUSAT",
        ThemeConfig.Colors.Merah,
        UDim2.new(0, 220, 0, 46)
    )
    playBtn.Position = UDim2.new(0, 24, 0, 185)
    playBtn.ZIndex = 43
    playBtn.MouseButton1Click:Connect(function()
        Controller.setVisible(false)
    end)

    local jobsQuickBtn = UIHelper.createButton(
        heroCard,
        "CHOOSE YOUR TEAM / ROLE",
        ThemeConfig.Colors.Gold,
        UDim2.new(0, 240, 0, 46)
    )
    jobsQuickBtn.Position = UDim2.new(0, 258, 0, 185)
    jobsQuickBtn.TextColor3 = ThemeConfig.Colors.Obsidian
    jobsQuickBtn.ZIndex = 43
    jobsQuickBtn.MouseButton1Click:Connect(function()
        switchTab("Jobs")
    end)

    -- 2. ROLES & KARIER TAB (3D ViewportFrame cards like White House Roleplay ref)
    local jobsTab = Controller._tabFrames.Jobs
    local jobsScroll = Instance.new("ScrollingFrame")
    jobsScroll.Size = UDim2.fromScale(1, 1)
    jobsScroll.BackgroundTransparency = 1
    jobsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    jobsScroll.ScrollBarThickness = 6
    jobsScroll.ZIndex = 42
    jobsScroll.Parent = jobsTab

    local jobsGrid = Instance.new("UIGridLayout")
    jobsGrid.CellSize = UDim2.new(0, 250, 0, 220)
    jobsGrid.CellPadding = UDim2.fromOffset(12, 12)
    jobsGrid.Parent = jobsScroll

    local slotLabels: { [string]: { label: TextLabel, role: any } } = {}
    for _, roleId in ipairs(RolesConfig.ORDERED_IDS) do
        local role = RolesConfig.ROLES[roleId]
        local card = Instance.new("Frame")
        card.BackgroundColor3 = ThemeConfig.Colors.Navy
        card.ZIndex = 43
        card.Parent = jobsScroll
        UIHelper.addCorner(card, 10)
        UIHelper.addStroke(card, ThemeConfig.Colors.Border, 1)

        local vp = Instance.new("ViewportFrame")
        vp.Position = UDim2.new(0, 8, 0, 8)
        vp.Size = UDim2.new(1, -16, 0, 96)
        vp.BackgroundColor3 = ThemeConfig.Colors.Obsidian
        vp.ZIndex = 44
        vp.Parent = card
        UIHelper.addCorner(vp, 7)
        buildCharacterBustPreview(vp, role.teamColor)

        local slotTxt = if role.maxSlots == 0
            then "OPEN"
            else string.format("%d/%d", Controller._slotCounts[roleId] or 0, role.maxSlots)
        local badgeColor = if role.requiredGamepass
            then ThemeConfig.Colors.Gold
            elseif role.minRankIndex > 1 then ThemeConfig.Colors.Amber
            else ThemeConfig.Colors.Emerald
        local badge = UIHelper.createLabel(
            vp,
            if role.requiredGamepass then "GAMEPASS" else slotTxt,
            UDim2.new(0, 74, 0, 18),
            9,
            true
        )
        badge.AnchorPoint = Vector2.new(1, 0)
        badge.Position = UDim2.new(1, -6, 0, 6)
        badge.BackgroundColor3 = badgeColor
        badge.BackgroundTransparency = 0
        badge.TextColor3 = ThemeConfig.Colors.Obsidian
        badge.TextXAlignment = Enum.TextXAlignment.Center
        badge.ZIndex = 45
        UIHelper.addCorner(badge, 4)

        local rName = UIHelper.createLabel(card, role.name, UDim2.new(1, -16, 0, 20), 13, true)
        rName.Position = UDim2.new(0, 10, 0, 110)
        rName.ZIndex = 44

        local deptMeta = (GameConfig.DEPARTMENT_META :: any)[role.department]
        local rMeta = UIHelper.createLabel(
            card,
            string.format(
                "%s  •  %s\nClearance L%d",
                deptMeta.displayName,
                MathUtil.formatRupiah(role.baseSalary),
                role.clearanceLevel
            ),
            UDim2.new(1, -20, 0, 34),
            10,
            false
        )
        rMeta.Position = UDim2.new(0, 10, 0, 132)
        rMeta.TextColor3 = ThemeConfig.Colors.TextMuted
        rMeta.ZIndex = 44
        slotLabels[roleId] = { label = badge, role = role }

        local joinBtn =
            UIHelper.createButton(card, "DEPLOY", ThemeConfig.Colors.NavyLight, UDim2.new(1, -20, 0, 30))
        joinBtn.Position = UDim2.new(0, 10, 1, -38)
        joinBtn.ZIndex = 44
        joinBtn.MouseButton1Click:Connect(function()
            local res = Remotes.getFunction("SelectRole"):InvokeServer(roleId)
            if res and res.success then
                onToast("Role Deployed", res.message)
                Controller.setVisible(false)
            else
                onToast("Cannot Join", if res then res.message else "Locked or Full")
            end
        end)
    end

    -- 3. MISI HARIAN TAB (matching Republic of Nusantara screenshot ref)
    local misiTab = Controller._tabFrames.Missions
    local apelCard = Instance.new("Frame")
    apelCard.Size = UDim2.new(1, 0, 0, 112)
    apelCard.BackgroundColor3 = ThemeConfig.Colors.Navy
    apelCard.ZIndex = 42
    apelCard.Parent = misiTab
    UIHelper.addCorner(apelCard, 10)
    UIHelper.addStroke(apelCard, ThemeConfig.Colors.GoldMuted, 1)

    local aTitle = UIHelper.createLabel(
        apelCard,
        "APEL PAGI  •  DAILY STATE STREAK",
        UDim2.new(0.6, 0, 0, 24),
        16,
        true
    )
    aTitle.Position = UDim2.new(0, 16, 0, 14)
    aTitle.TextColor3 = ThemeConfig.Colors.Gold
    aTitle.ZIndex = 43

    local aSub = UIHelper.createLabel(
        apelCard,
        "Check in daily for Rupiah salary stipend and +40 EXP progression toward higher rank tracks.",
        UDim2.new(0.65, 0, 0, 32),
        11,
        false
    )
    aSub.Position = UDim2.new(0, 16, 0, 42)
    aSub.TextColor3 = ThemeConfig.Colors.TextMuted
    aSub.ZIndex = 43

    local claimBtn = UIHelper.createButton(
        apelCard,
        "IKUTI APEL (CLAIM)",
        ThemeConfig.Colors.Gold,
        UDim2.new(0, 180, 0, 38)
    )
    claimBtn.AnchorPoint = Vector2.new(1, 0.5)
    claimBtn.Position = UDim2.new(1, -16, 0.5, 0)
    claimBtn.TextColor3 = ThemeConfig.Colors.Obsidian
    claimBtn.ZIndex = 43
    claimBtn.MouseButton1Click:Connect(function()
        local res = Remotes.getFunction("ClaimDailyReward"):InvokeServer()
        if res then
            onToast("Apel Pagi", res.message or "Processed")
        end
    end)

    local missions = {
        {
            name = "Jaga Pos Istana Merdeka",
            desc = "Patrol South Gate & perform security scans.",
            xp = "+80 EXP",
        },
        {
            name = "Rapat Paripurna DPR RI",
            desc = "Participate in plenary sessions at Gedung Nusantara.",
            xp = "+60 EXP",
        },
        {
            name = "Apel & Parade Monas",
            desc = "Gather at Merdeka Square & Mimbar Kehormatan.",
            xp = "+40 EXP",
        },
        {
            name = "Sidang Kabinet RI-1",
            desc = "Review Cabinet decrees in Istana Merdeka West Wing.",
            xp = "+100 EXP",
        },
    }
    for i, ms in ipairs(missions) do
        local row = Instance.new("Frame")
        row.Position = UDim2.new(0, 0, 0, 126 + (i - 1) * 66)
        row.Size = UDim2.new(1, 0, 0, 58)
        row.BackgroundColor3 = ThemeConfig.Colors.Navy
        row.ZIndex = 42
        row.Parent = misiTab
        UIHelper.addCorner(row, 8)
        UIHelper.addStroke(row, ThemeConfig.Colors.Border, 1)

        local mT = UIHelper.createLabel(row, ms.name, UDim2.new(0.55, 0, 0, 20), 13, true)
        mT.Position = UDim2.new(0, 14, 0, 8)
        mT.ZIndex = 43
        local mD = UIHelper.createLabel(row, ms.desc, UDim2.new(0.55, 0, 0, 18), 11, false)
        mD.Position = UDim2.new(0, 14, 0, 30)
        mD.TextColor3 = ThemeConfig.Colors.TextMuted
        mD.ZIndex = 43

        local xpTag = UIHelper.createLabel(row, ms.xp, UDim2.new(0, 80, 0, 24), 12, true)
        xpTag.AnchorPoint = Vector2.new(1, 0.5)
        xpTag.Position = UDim2.new(1, -134, 0.5, 0)
        xpTag.TextColor3 = ThemeConfig.Colors.Gold
        xpTag.ZIndex = 43

        local guideBtn =
            UIHelper.createButton(row, "PANDU GPS", ThemeConfig.Colors.Gold, UDim2.new(0, 108, 0, 32))
        guideBtn.AnchorPoint = Vector2.new(1, 0.5)
        guideBtn.Position = UDim2.new(1, -14, 0.5, 0)
        guideBtn.TextColor3 = ThemeConfig.Colors.Obsidian
        guideBtn.ZIndex = 43
        guideBtn.MouseButton1Click:Connect(function()
            Controller.setVisible(false)
            if onOpenGPS then
                onOpenGPS()
            end
        end)
    end

    -- 4. SHOP TAB
    local shopTab = Controller._tabFrames.Shop
    local shopScroll = Instance.new("ScrollingFrame")
    shopScroll.Size = UDim2.fromScale(1, 1)
    shopScroll.BackgroundTransparency = 1
    shopScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    shopScroll.ScrollBarThickness = 6
    shopScroll.ZIndex = 42
    shopScroll.Parent = shopTab

    local shopGrid = Instance.new("UIGridLayout")
    shopGrid.CellSize = UDim2.new(0, 290, 0, 180)
    shopGrid.CellPadding = UDim2.fromOffset(12, 12)
    shopGrid.Parent = shopScroll

    for _, key in ipairs(GamepassesConfig.ORDERED_KEYS) do
        local pass = GamepassesConfig.PASSES[key]
        local card = Instance.new("Frame")
        card.BackgroundColor3 = ThemeConfig.Colors.Navy
        card.ZIndex = 43
        card.Parent = shopScroll
        UIHelper.addCorner(card, 10)
        UIHelper.addStroke(card, ThemeConfig.Colors.GoldMuted, 1)

        local pTitle = UIHelper.createLabel(
            card,
            string.format("%s (%d R$)", pass.name, pass.robuxPrice),
            UDim2.new(1, -20, 0, 24),
            13,
            true
        )
        pTitle.Position = UDim2.new(0, 10, 0, 10)
        pTitle.TextColor3 = ThemeConfig.Colors.Gold
        pTitle.ZIndex = 44

        local pBenefits = UIHelper.createLabel(
            card,
            "• " .. table.concat(pass.benefits, "\n• "),
            UDim2.new(1, -20, 0, 92),
            11,
            false
        )
        pBenefits.Position = UDim2.new(0, 10, 0, 36)
        pBenefits.ZIndex = 44

        local owned = Controller._ownedPasses[key] == true
        local buyBtn = UIHelper.createButton(
            card,
            if owned then "OWNED" else string.format("UNLOCK (%d R$)", pass.robuxPrice),
            if owned then ThemeConfig.Colors.Emerald else ThemeConfig.Colors.Gold,
            UDim2.new(1, -20, 0, 32)
        )
        buyBtn.Position = UDim2.new(0, 10, 1, -40)
        if not owned then
            buyBtn.TextColor3 = ThemeConfig.Colors.Obsidian
        end
        buyBtn.ZIndex = 44
        buyBtn.MouseButton1Click:Connect(function()
            if pass.passId > 0 then
                MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, pass.passId)
            else
                onToast(
                    "Studio Configuration",
                    "Set Gamepass PassId in GamepassesConfig.luau for Creator Hub purchase."
                )
            end
        end)
    end

    -- 5. ELECTIONS TAB
    local elecTab = Controller._tabFrames.Elections
    local elecPhase = if initialState.election then initialState.election.phase else "TERM_ACTIVE"
    local elecLabel = UIHelper.createLabel(
        elecTab,
        string.format(
            "PEMILU PRESIDEN REPUBLIK INDONESIA\nCurrent Election Phase: %s\nRegister as a Presidential Candidate, deliver speeches at Monas, and cast your ballot.",
            elecPhase
        ),
        UDim2.new(1, -20, 0, 96),
        14,
        true
    )
    elecLabel.Position = UDim2.new(0, 12, 0, 12)
    elecLabel.ZIndex = 43

    local openElecBtn = UIHelper.createButton(
        elecTab,
        "OPEN ELECTION CENTER",
        ThemeConfig.Colors.Gold,
        UDim2.new(0, 220, 0, 42)
    )
    openElecBtn.Position = UDim2.new(0, 12, 0, 118)
    openElecBtn.TextColor3 = ThemeConfig.Colors.Obsidian
    openElecBtn.ZIndex = 43
    openElecBtn.MouseButton1Click:Connect(function()
        Controller.setVisible(false)
        if onOpenElections then
            onOpenElections()
        end
    end)

    Remotes.getEvent("SlotCountsUpdated").OnClientEvent:Connect(function(counts)
        if typeof(counts) ~= "table" then
            return
        end
        Controller._slotCounts = counts
        for rId, entry in pairs(slotLabels) do
            if not entry.role.requiredGamepass and entry.role.maxSlots > 0 then
                entry.label.Text = string.format("%d/%d", counts[rId] or 0, entry.role.maxSlots)
            end
        end
    end)

    -- 6. LEADERBOARDS TAB
    local lbTab = Controller._tabFrames.Leaderboards
    local lbText = UIHelper.createLabel(
        lbTab,
        "Click refresh to view top Jakarta officials.",
        UDim2.new(1, -20, 1, -60),
        14,
        false
    )
    lbText.Position = UDim2.new(0, 12, 0, 56)
    lbText.ZIndex = 43

    local refreshLbBtn = UIHelper.createButton(
        lbTab,
        "REFRESH LEADERBOARDS",
        ThemeConfig.Colors.NavyLight,
        UDim2.new(0, 210, 0, 38)
    )
    refreshLbBtn.Position = UDim2.new(0, 12, 0, 10)
    refreshLbBtn.ZIndex = 43
    refreshLbBtn.MouseButton1Click:Connect(function()
        local data = Remotes.getFunction("GetLeaderboards"):InvokeServer()
        if data then
            local lines = { "TOP XP OFFICIALS:" }
            for i, row in ipairs(data.topXP or {}) do
                table.insert(
                    lines,
                    string.format("%d. %s — %s XP", i, row.name, MathUtil.formatNumber(row.value))
                )
            end
            table.insert(lines, "\nTOP WEALTH (RUPIAH):")
            for i, row in ipairs(data.topCash or {}) do
                table.insert(
                    lines,
                    string.format("%d. %s — %s", i, row.name, MathUtil.formatRupiah(row.value))
                )
            end
            lbText.Text = table.concat(lines, "\n")
        end
    end)

    -- 7. SETTINGS TAB
    local setTab = Controller._tabFrames.Settings
    local setInfo =
        UIHelper.createLabel(setTab, "SYSTEM & GRAPHICS SETTINGS", UDim2.new(0.7, 0, 0, 30), 18, true)
    setInfo.Position = UDim2.new(0, 16, 0, 16)
    setInfo.ZIndex = 43

    local langBtn = UIHelper.createButton(
        setTab,
        "Toggle Language (ID / EN)",
        ThemeConfig.Colors.NavyLight,
        UDim2.new(0, 240, 0, 42)
    )
    langBtn.Position = UDim2.new(0, 16, 0, 62)
    langBtn.ZIndex = 43
    local currentLang = "ID"
    langBtn.MouseButton1Click:Connect(function()
        currentLang = if currentLang == "ID" then "EN" else "ID"
        Remotes.getFunction("UpdateSettings"):InvokeServer({ language = currentLang })
        onToast("Settings Saved", "Language preference: " .. currentLang)
    end)

    local function syncBannerRank(prof: any)
        if not prof then
            return
        end
        local rId = prof.lastRoleId or "Citizen"
        local role = RolesConfig.getRole(rId) or RolesConfig.ROLES.Citizen
        local rankIdx = (prof.trackRanks and prof.trackRanks[role.rankTrack]) or 1
        local rankDef = RanksConfig.getRank(role.rankTrack, rankIdx)
        pRole.Text = string.format("%s  •  %s", role.name, rankDef.name)
        pXp.Text = string.format("%s EXP", MathUtil.formatNumber(prof.xp or 0))
    end
    syncBannerRank(profile)
    Remotes.getEvent("ProfileSynced").OnClientEvent:Connect(syncBannerRank)
    switchTab("Play")
end

return Controller
