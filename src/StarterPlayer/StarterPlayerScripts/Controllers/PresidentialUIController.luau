--!strict
--[[
    PresidentialUIController.luau
    Custom Presidential Dashboard modal: Appointments, Decrees, Proposals,
    Siaga Security Level, National Events, and State Awards.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RoleplayEventsConfig = require(Shared.Config.RoleplayEventsConfig)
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

function Controller.init(screenGui: ScreenGui, initialState: any, onToast: (string, string) -> ())
    local modal, content = UIHelper.createModal(screenGui, "PRESIDENTIAL DASHBOARD (RI-1)", 760, 500)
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

    -- Section 1: Security Level (SIAGA 4 - SIAGA 1)
    local secLbl =
        UIHelper.createLabel(scroll, "1. NATIONAL SECURITY POSTURE", UDim2.new(1, 0, 0, 22), 14, true)
    secLbl.TextColor3 = ThemeConfig.Colors.Gold
    secLbl.ZIndex = 24

    local secRow = Instance.new("Frame")
    secRow.Size = UDim2.new(1, 0, 0, 40)
    secRow.BackgroundTransparency = 1
    secRow.ZIndex = 24
    secRow.Parent = scroll

    local secLayout = Instance.new("UIListLayout")
    secLayout.FillDirection = Enum.FillDirection.Horizontal
    secLayout.Padding = UDim.new(0, 8)
    secLayout.Parent = secRow

    for _, lvl in ipairs({ "SIAGA_4", "SIAGA_3", "SIAGA_2", "SIAGA_1" }) do
        local b = UIHelper.createButton(secRow, lvl, ThemeConfig.Colors.NavyLight, UDim2.new(0, 140, 0, 36))
        b.ZIndex = 25
        b.MouseButton1Click:Connect(function()
            local res = Remotes.getFunction("PresidentSetSecurityLevel"):InvokeServer(lvl)
            onToast("Security Level", if res then res.message else "Failed")
        end)
    end

    -- Section 2: Presidential Decree
    local decLbl = UIHelper.createLabel(
        scroll,
        "2. ISSUE PRESIDENTIAL DECREE (KEPPRES)",
        UDim2.new(1, 0, 0, 22),
        14,
        true
    )
    decLbl.TextColor3 = ThemeConfig.Colors.Gold
    decLbl.ZIndex = 24

    local titleBox = Instance.new("TextBox")
    titleBox.Size = UDim2.new(1, -10, 0, 34)
    titleBox.BackgroundColor3 = ThemeConfig.Colors.NavyLight
    titleBox.PlaceholderText = "Decree Title (e.g., National Infrastructure Acceleration)"
    titleBox.Text = ""
    titleBox.TextColor3 = ThemeConfig.Colors.TextLight
    titleBox.Font = ThemeConfig.Fonts.Body
    titleBox.TextSize = 13
    titleBox.ZIndex = 24
    titleBox.Parent = scroll
    UIHelper.addCorner(titleBox, 6)

    local bodyBox = Instance.new("TextBox")
    bodyBox.Size = UDim2.new(1, -10, 0, 56)
    bodyBox.BackgroundColor3 = ThemeConfig.Colors.NavyLight
    bodyBox.PlaceholderText = "Decree Summary..."
    bodyBox.Text = ""
    bodyBox.TextWrapped = true
    bodyBox.TextColor3 = ThemeConfig.Colors.TextLight
    bodyBox.Font = ThemeConfig.Fonts.Body
    bodyBox.TextSize = 13
    bodyBox.ZIndex = 24
    bodyBox.Parent = scroll
    UIHelper.addCorner(bodyBox, 6)

    local issueBtn =
        UIHelper.createButton(scroll, "PROMULGATE KEPPRES", ThemeConfig.Colors.Gold, UDim2.new(0, 200, 0, 36))
    issueBtn.TextColor3 = ThemeConfig.Colors.Navy
    issueBtn.ZIndex = 24
    issueBtn.MouseButton1Click:Connect(function()
        local res = Remotes.getFunction("PresidentIssueDecree"):InvokeServer(titleBox.Text, bodyBox.Text)
        onToast("Decree", if res then res.message else "Failed")
    end)

    -- Section 3: Appointments (Online Players)
    local appLbl = UIHelper.createLabel(
        scroll,
        "3. APPOINT CABINET / PASPAMPRES COMMANDER",
        UDim2.new(1, 0, 0, 22),
        14,
        true
    )
    appLbl.TextColor3 = ThemeConfig.Colors.Gold
    appLbl.ZIndex = 24

    local targetNameBox = Instance.new("TextBox")
    targetNameBox.Size = UDim2.new(1, -10, 0, 34)
    targetNameBox.BackgroundColor3 = ThemeConfig.Colors.NavyLight
    targetNameBox.PlaceholderText = "Type exact player username..."
    targetNameBox.Text = ""
    targetNameBox.TextColor3 = ThemeConfig.Colors.TextLight
    targetNameBox.Font = ThemeConfig.Fonts.Body
    targetNameBox.TextSize = 13
    targetNameBox.ZIndex = 24
    targetNameBox.Parent = scroll
    UIHelper.addCorner(targetNameBox, 6)

    local appRow = Instance.new("Frame")
    appRow.Size = UDim2.new(1, 0, 0, 82)
    appRow.BackgroundTransparency = 1
    appRow.ZIndex = 24
    appRow.Parent = scroll

    local appLayout = Instance.new("UIGridLayout")
    appLayout.CellSize = UDim2.new(0, 168, 0, 34)
    appLayout.CellPadding = UDim2.fromOffset(6, 6)
    appLayout.Parent = appRow

    for _, rId in ipairs({
        "CabinetMinister",
        "CoordinatingMinister",
        "StateSecretary",
        "CabinetSecretary",
        "PresidentialStaff",
        "PaspampresCommander",
    }) do
        local b = UIHelper.createButton(appRow, rId, ThemeConfig.Colors.NavyLight, UDim2.new(0, 168, 0, 34))
        b.ZIndex = 25
        b.MouseButton1Click:Connect(function()
            local target = Players:FindFirstChild(targetNameBox.Text)
            if target and target:IsA("Player") then
                local res = Remotes.getFunction("PresidentAppointRole"):InvokeServer(target.UserId, rId)
                onToast("Appointment", if res then res.message else "Failed")
            else
                onToast("Appointment", "Player not found online.")
            end
        end)
    end

    local fireBtn =
        UIHelper.createButton(appRow, "DISMISS OFFICIAL", ThemeConfig.Colors.Merah, UDim2.new(0, 168, 0, 34))
    fireBtn.ZIndex = 25
    fireBtn.MouseButton1Click:Connect(function()
        local target = Players:FindFirstChild(targetNameBox.Text)
        if target and target:IsA("Player") then
            local res = Remotes.getFunction("PresidentFireMinister"):InvokeServer(target.UserId)
            onToast("Reshuffle", if res then res.message else "Failed")
        else
            onToast("Reshuffle", "Player not found online.")
        end
    end)

    -- Section 6: Grant National Awards
    local awdLbl = UIHelper.createLabel(
        scroll,
        "4B. GRANT NATIONAL AWARDS (USES USERNAME ABOVE)",
        UDim2.new(1, 0, 0, 22),
        14,
        true
    )
    awdLbl.TextColor3 = ThemeConfig.Colors.Gold
    awdLbl.ZIndex = 24

    local awdRow = Instance.new("Frame")
    awdRow.Size = UDim2.new(1, 0, 0, 40)
    awdRow.BackgroundTransparency = 1
    awdRow.ZIndex = 24
    awdRow.Parent = scroll

    local awdLayout = Instance.new("UIListLayout")
    awdLayout.FillDirection = Enum.FillDirection.Horizontal
    awdLayout.Padding = UDim.new(0, 8)
    awdLayout.Parent = awdRow

    for _, awd in ipairs({
        { key = "BintangRI", label = "Bintang RI" },
        { key = "BintangMahaputera", label = "Bintang Mahaputera" },
        { key = "BintangJasa", label = "Bintang Jasa" },
    }) do
        local b = UIHelper.createButton(awdRow, awd.label, ThemeConfig.Colors.Gold, UDim2.new(0, 170, 0, 34))
        b.TextColor3 = ThemeConfig.Colors.Navy
        b.ZIndex = 25
        b.MouseButton1Click:Connect(function()
            local target = Players:FindFirstChild(targetNameBox.Text)
            if target and target:IsA("Player") then
                local res = Remotes.getFunction("PresidentGrantAward")
                    :InvokeServer(target.UserId, awd.key, "Distinguished Service to Indonesia")
                onToast("State Award", if res then res.message else "Failed")
            else
                onToast("State Award", "Player not found online.")
            end
        end)
    end

    -- Section 4: Start National Events
    local evLbl = UIHelper.createLabel(scroll, "4. NATIONAL & STATE EVENTS", UDim2.new(1, 0, 0, 22), 14, true)
    evLbl.TextColor3 = ThemeConfig.Colors.Gold
    evLbl.ZIndex = 24

    local evRow = Instance.new("Frame")
    evRow.Size = UDim2.new(1, 0, 0, 90)
    evRow.BackgroundTransparency = 1
    evRow.ZIndex = 24
    evRow.Parent = scroll

    local evGrid = Instance.new("UIGridLayout")
    evGrid.CellSize = UDim2.new(0, 168, 0, 34)
    evGrid.CellPadding = UDim2.fromOffset(6, 6)
    evGrid.Parent = evRow

    for _, evId in ipairs(RoleplayEventsConfig.ORDERED_IDS) do
        local ev = RoleplayEventsConfig.EVENTS[evId]
        local b = UIHelper.createButton(evRow, ev.name, ThemeConfig.Colors.Merah, UDim2.new(0, 168, 0, 34))
        b.ZIndex = 25
        b.MouseButton1Click:Connect(function()
            local res = Remotes.getFunction("PresidentStartEvent"):InvokeServer(evId)
            onToast("State Event", if res then res.message else "Failed")
        end)
    end

    -- Section 5: Pending Cabinet Proposals
    local propLbl =
        UIHelper.createLabel(scroll, "5. PENDING CABINET PROPOSALS", UDim2.new(1, 0, 0, 22), 14, true)
    propLbl.TextColor3 = ThemeConfig.Colors.Gold
    propLbl.ZIndex = 24

    local propHolder = Instance.new("Frame")
    propHolder.Size = UDim2.new(1, 0, 0, 180)
    propHolder.BackgroundTransparency = 1
    propHolder.ZIndex = 24
    propHolder.Parent = scroll

    local propLayout = Instance.new("UIListLayout")
    propLayout.Padding = UDim.new(0, 6)
    propLayout.Parent = propHolder

    local function renderProposals(proposals: any)
        for _, child in ipairs(propHolder:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end
        for _, prop in ipairs(proposals or {}) do
            if prop.status == "Pending" then
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, -10, 0, 42)
                row.BackgroundColor3 = ThemeConfig.Colors.NavyLight
                row.ZIndex = 25
                row.Parent = propHolder
                UIHelper.addCorner(row, 6)

                local lbl = UIHelper.createLabel(
                    row,
                    string.format("%s (%s)", prop.title, prop.authorName),
                    UDim2.new(0.62, 0, 1, 0),
                    12,
                    true
                )
                lbl.Position = UDim2.new(0, 8, 0, 0)
                lbl.ZIndex = 26

                local appBtn =
                    UIHelper.createButton(row, "APPROVE", ThemeConfig.Colors.Emerald, UDim2.new(0, 90, 0, 30))
                appBtn.AnchorPoint = Vector2.new(1, 0.5)
                appBtn.Position = UDim2.new(1, -102, 0.5, 0)
                appBtn.ZIndex = 26
                appBtn.MouseButton1Click:Connect(function()
                    local res = Remotes.getFunction("PresidentReviewProposal"):InvokeServer(prop.id, true)
                    onToast("Proposal", if res then res.message else "Done")
                end)

                local rejBtn =
                    UIHelper.createButton(row, "REJECT", ThemeConfig.Colors.Merah, UDim2.new(0, 88, 0, 30))
                rejBtn.AnchorPoint = Vector2.new(1, 0.5)
                rejBtn.Position = UDim2.new(1, -8, 0.5, 0)
                rejBtn.ZIndex = 26
                rejBtn.MouseButton1Click:Connect(function()
                    local res = Remotes.getFunction("PresidentReviewProposal"):InvokeServer(prop.id, false)
                    onToast("Proposal", if res then res.message else "Done")
                end)
            end
        end
    end

    renderProposals(if initialState.cabinet then initialState.cabinet.proposals else {})
    Remotes.getEvent("CabinetStateUpdated").OnClientEvent:Connect(function(cab)
        if cab then
            renderProposals(cab.proposals)
        end
    end)
end

return Controller
