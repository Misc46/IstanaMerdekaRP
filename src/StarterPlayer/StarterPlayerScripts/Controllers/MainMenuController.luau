--!strict
--[[
    MainMenuController.luau
    Full-screen government portal with 6 tabs:
    Play, Jobs (34 roles / 7 departments), Shop (8 Gamepasses), Elections, Leaderboards, Settings.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local GamepassesConfig = require(Shared.Config.GamepassesConfig)
local RolesConfig = require(Shared.Config.RolesConfig)
local Remotes = require(Shared.Network.Remotes)
local MathUtil = require(Shared.Utils.MathUtil)

local UIFolder = script.Parent.Parent:WaitForChild("UI")
local ThemeConfig = require(UIFolder.ThemeConfig)
local UIHelper = require(UIFolder.UIHelper)

local Controller = {}
Controller._root = nil :: Frame?
Controller._tabFrames = {} :: { [string]: Frame }
Controller._slotCounts = {} :: { [string]: number }
Controller._ownedPasses = {} :: { [string]: boolean }

local function switchTab(tabName: string)
    for name, frame in pairs(Controller._tabFrames) do
        frame.Visible = (name == tabName)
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
    onOpenElections: (() -> ())?
)
    Controller._slotCounts = initialState.slotCounts or {}
    Controller._ownedPasses = initialState.ownedPasses or {}

    local root = Instance.new("Frame")
    root.Name = "MainMenuPortal"
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundColor3 = ThemeConfig.Colors.Overlay
    root.BackgroundTransparency = 0.12
    root.ZIndex = 40
    root.Parent = screenGui
    Controller._root = root

    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 68)
    topBar.BackgroundColor3 = ThemeConfig.Colors.Navy
    topBar.BorderSizePixel = 0
    topBar.ZIndex = 41
    topBar.Parent = root
    UIHelper.addStroke(topBar, ThemeConfig.Colors.Gold, 1.5)

    local brand = UIHelper.createLabel(
        topBar,
        "PRESIDEN REPUBLIK INDONESIA  •  ISTANA MERDEKA",
        UDim2.new(0.45, 0, 1, 0),
        16,
        true
    )
    brand.Position = UDim2.new(0, 20, 0, 0)
    brand.TextColor3 = ThemeConfig.Colors.Gold
    brand.ZIndex = 42

    local navRow = Instance.new("Frame")
    navRow.AnchorPoint = Vector2.new(1, 0.5)
    navRow.Position = UDim2.new(1, -16, 0.5, 0)
    navRow.Size = UDim2.new(0.54, 0, 0, 40)
    navRow.BackgroundTransparency = 1
    navRow.ZIndex = 42
    navRow.Parent = topBar

    local navLayout = Instance.new("UIListLayout")
    navLayout.FillDirection = Enum.FillDirection.Horizontal
    navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    navLayout.Padding = UDim.new(0, 6)
    navLayout.Parent = navRow

    local body = Instance.new("Frame")
    body.Position = UDim2.new(0, 20, 0, 82)
    body.Size = UDim2.new(1, -40, 1, -100)
    body.BackgroundTransparency = 1
    body.ZIndex = 41
    body.Parent = root

    local tabs = { "Play", "Jobs", "Shop", "Elections", "Leaderboards", "Settings" }
    for _, tabName in ipairs(tabs) do
        local btn = UIHelper.createButton(
            navRow,
            string.upper(tabName),
            if tabName == "Play" then ThemeConfig.Colors.Merah else ThemeConfig.Colors.NavyLight,
            UDim2.new(0, 102, 0, 36)
        )
        btn.ZIndex = 43
        btn.MouseButton1Click:Connect(function()
            switchTab(tabName)
        end)

        local tabFrame = Instance.new("Frame")
        tabFrame.Name = tabName .. "Tab"
        tabFrame.Size = UDim2.fromScale(1, 1)
        tabFrame.BackgroundTransparency = 1
        tabFrame.Visible = (tabName == "Play")
        tabFrame.ZIndex = 41
        tabFrame.Parent = body
        Controller._tabFrames[tabName] = tabFrame
    end

    -- 1. PLAY TAB
    local playTab = Controller._tabFrames.Play
    local heroCard = Instance.new("Frame")
    heroCard.AnchorPoint = Vector2.new(0.5, 0.5)
    heroCard.Position = UDim2.fromScale(0.5, 0.5)
    heroCard.Size = UDim2.new(0.88, 0, 0, 360)
    heroCard.BackgroundColor3 = ThemeConfig.Colors.Navy
    heroCard.ZIndex = 42
    heroCard.Parent = playTab
    UIHelper.addCorner(heroCard, 14)
    UIHelper.addStroke(heroCard, ThemeConfig.Colors.Gold, 2)

    local heroSize = Instance.new("UISizeConstraint")
    heroSize.MaxSize = Vector2.new(720, 380)
    heroSize.Parent = heroCard

    local hTitle =
        UIHelper.createLabel(heroCard, "ISTANA MERDEKA ROLEPLAY", UDim2.new(1, -40, 0, 44), 28, true)
    hTitle.Position = UDim2.new(0, 24, 0, 28)
    hTitle.TextColor3 = ThemeConfig.Colors.Marble
    hTitle.ZIndex = 43

    local hSub = UIHelper.createLabel(
        heroCard,
        "Serve the Republic of Indonesia across Istana Merdeka, Istana Negara, Monas, DPR RI, Mabes Polri, and Mabes TNI. Lead the Cabinet, command Paspampres escorts, or campaign for the Presidency.",
        UDim2.new(1, -48, 0, 80),
        14,
        false
    )
    hSub.Position = UDim2.new(0, 24, 0, 82)
    hSub.TextColor3 = ThemeConfig.Colors.TextMuted
    hSub.ZIndex = 43

    local playBtn = UIHelper.createButton(
        heroCard,
        "ENTER JAKARTA PUSAT",
        ThemeConfig.Colors.Merah,
        UDim2.new(0, 230, 0, 48)
    )
    playBtn.Position = UDim2.new(0, 24, 0, 200)
    playBtn.ZIndex = 43
    playBtn.MouseButton1Click:Connect(function()
        Controller.setVisible(false)
    end)

    local jobsQuickBtn = UIHelper.createButton(
        heroCard,
        "CHOOSE GOVERNMENT ROLE",
        ThemeConfig.Colors.Gold,
        UDim2.new(0, 230, 0, 48)
    )
    jobsQuickBtn.Position = UDim2.new(0, 270, 0, 200)
    jobsQuickBtn.TextColor3 = ThemeConfig.Colors.Navy
    jobsQuickBtn.ZIndex = 43
    jobsQuickBtn.MouseButton1Click:Connect(function()
        switchTab("Jobs")
    end)

    -- 2. JOBS TAB (All 34 roles)
    local jobsTab = Controller._tabFrames.Jobs
    local jobsScroll = Instance.new("ScrollingFrame")
    jobsScroll.Size = UDim2.fromScale(1, 1)
    jobsScroll.BackgroundTransparency = 1
    jobsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    jobsScroll.ScrollBarThickness = 6
    jobsScroll.ZIndex = 42
    jobsScroll.Parent = jobsTab

    local jobsGrid = Instance.new("UIGridLayout")
    jobsGrid.CellSize = UDim2.new(0, 290, 0, 132)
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
        UIHelper.addStroke(card, role.teamColor, 1.5)

        local rName = UIHelper.createLabel(card, role.name, UDim2.new(1, -16, 0, 22), 14, true)
        rName.Position = UDim2.new(0, 10, 0, 8)
        rName.ZIndex = 44

        local deptMeta = (GameConfig.DEPARTMENT_META :: any)[role.department]
        local slotText = if role.maxSlots == 0
            then "Unlimited Slots"
            else string.format("Slots: %d / %d", Controller._slotCounts[roleId] or 0, role.maxSlots)
        local rMeta = UIHelper.createLabel(
            card,
            string.format(
                "%s  •  %s\nSalary: %s  •  Clearance L%d",
                deptMeta.displayName,
                slotText,
                MathUtil.formatRupiah(role.baseSalary),
                role.clearanceLevel
            ),
            UDim2.new(1, -20, 0, 44),
            11,
            false
        )
        rMeta.Position = UDim2.new(0, 10, 0, 32)
        rMeta.TextColor3 = ThemeConfig.Colors.TextMuted
        rMeta.ZIndex = 44
        slotLabels[roleId] = { label = rMeta, role = role }

        local joinBtn =
            UIHelper.createButton(card, "JOIN ROLE", ThemeConfig.Colors.Emerald, UDim2.new(1, -20, 0, 32))
        joinBtn.Position = UDim2.new(0, 10, 1, -40)
        joinBtn.ZIndex = 44
        joinBtn.MouseButton1Click:Connect(function()
            local res = Remotes.getFunction("SelectRole"):InvokeServer(roleId)
            if res and res.success then
                onToast("Role Joined", res.message)
                Controller.setVisible(false)
            else
                onToast("Cannot Join", if res then res.message else "Failed")
            end
        end)
    end

    -- 3. SHOP TAB (All 8 Gamepasses)
    local shopTab = Controller._tabFrames.Shop
    local shopScroll = Instance.new("ScrollingFrame")
    shopScroll.Size = UDim2.fromScale(1, 1)
    shopScroll.BackgroundTransparency = 1
    shopScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    shopScroll.ScrollBarThickness = 6
    shopScroll.ZIndex = 42
    shopScroll.Parent = shopTab

    local shopGrid = Instance.new("UIGridLayout")
    shopGrid.CellSize = UDim2.new(0, 300, 0, 185)
    shopGrid.CellPadding = UDim2.fromOffset(12, 12)
    shopGrid.Parent = shopScroll

    for _, key in ipairs(GamepassesConfig.ORDERED_KEYS) do
        local pass = GamepassesConfig.PASSES[key]
        local card = Instance.new("Frame")
        card.BackgroundColor3 = ThemeConfig.Colors.Navy
        card.ZIndex = 43
        card.Parent = shopScroll
        UIHelper.addCorner(card, 10)
        UIHelper.addStroke(card, ThemeConfig.Colors.Gold, 1.5)

        local pTitle = UIHelper.createLabel(
            card,
            string.format("%s  (%d R$)", pass.name, pass.robuxPrice),
            UDim2.new(1, -20, 0, 24),
            14,
            true
        )
        pTitle.Position = UDim2.new(0, 10, 0, 10)
        pTitle.TextColor3 = ThemeConfig.Colors.Gold
        pTitle.ZIndex = 44

        local pBenefits = UIHelper.createLabel(
            card,
            "• " .. table.concat(pass.benefits, "\n• "),
            UDim2.new(1, -20, 0, 96),
            11,
            false
        )
        pBenefits.Position = UDim2.new(0, 10, 0, 38)
        pBenefits.TextColor3 = ThemeConfig.Colors.TextLight
        pBenefits.ZIndex = 44

        local owned = Controller._ownedPasses[key] == true
        local buyBtn = UIHelper.createButton(
            card,
            if owned then "OWNED" else string.format("BUY (%d ROBUX)", pass.robuxPrice),
            if owned then ThemeConfig.Colors.Emerald else ThemeConfig.Colors.Gold,
            UDim2.new(1, -20, 0, 34)
        )
        buyBtn.Position = UDim2.new(0, 10, 1, -42)
        if not owned then
            buyBtn.TextColor3 = ThemeConfig.Colors.Navy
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

    -- 4. ELECTIONS TAB
    local elecTab = Controller._tabFrames.Elections
    local elecPhase = if initialState.election then initialState.election.phase else "TERM_ACTIVE"
    local elecLabel = UIHelper.createLabel(
        elecTab,
        string.format(
            "PEMILU PRESIDEN REPUBLIK INDONESIA\nCurrent Election Phase: %s\nRegister as a Presidential Candidate, deliver speeches at Monas, participate in debates, and cast your ballot.",
            elecPhase
        ),
        UDim2.new(1, -20, 0, 100),
        15,
        true
    )
    elecLabel.Position = UDim2.new(0, 12, 0, 12)
    elecLabel.ZIndex = 43

    local openElecBtn = UIHelper.createButton(
        elecTab,
        "OPEN ELECTION CENTER",
        ThemeConfig.Colors.Gold,
        UDim2.new(0, 230, 0, 42)
    )
    openElecBtn.Position = UDim2.new(0, 12, 0, 124)
    openElecBtn.TextColor3 = ThemeConfig.Colors.Navy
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
            local r = entry.role
            local dMeta = (GameConfig.DEPARTMENT_META :: any)[r.department]
            local sTxt = if r.maxSlots == 0
                then "Unlimited Slots"
                else string.format("Slots: %d / %d", counts[rId] or 0, r.maxSlots)
            entry.label.Text = string.format(
                "%s  •  %s\nSalary: %s  •  Clearance L%d",
                dMeta.displayName,
                sTxt,
                MathUtil.formatRupiah(r.baseSalary),
                r.clearanceLevel
            )
        end
    end)

    -- 5. LEADERBOARDS TAB
    local lbTab = Controller._tabFrames.Leaderboards
    local lbText = UIHelper.createLabel(
        lbTab,
        "Loading Central Jakarta Leaderboards...",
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

    -- 6. SETTINGS TAB
    local setTab = Controller._tabFrames.Settings
    local setInfo = UIHelper.createLabel(setTab, "SYSTEM SETTINGS", UDim2.new(0.5, 0, 0, 30), 18, true)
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
end

return Controller
