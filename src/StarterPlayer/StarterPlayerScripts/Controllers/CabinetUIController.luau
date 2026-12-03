--!strict
--[[
    CabinetUIController.luau
    Ministry tasks, NationMetrics KPI display, and Proposal Submission form.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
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
    local modal, content = UIHelper.createModal(screenGui, "CABINET & MINISTRY PORTAL", 700, 460)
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

    local kpiLabel = UIHelper.createLabel(scroll, "NATION METRICS", UDim2.new(1, 0, 0, 44), 13, true)
    kpiLabel.TextColor3 = ThemeConfig.Colors.Gold
    kpiLabel.ZIndex = 24

    local function updateMetrics(cab: any)
        if cab and cab.metrics then
            local m = cab.metrics
            kpiLabel.Text = string.format(
                "Economy: %d%%   |   Infrastructure: %d%%   |   Security: %d%%\nEducation: %d%%   |   Health: %d%%",
                m.economy,
                m.infrastructure,
                m.security,
                m.education,
                m.health
            )
        end
    end
    updateMetrics(initialState.cabinet)
    Remotes.getEvent("CabinetStateUpdated").OnClientEvent:Connect(updateMetrics)

    local taskLbl = UIHelper.createLabel(scroll, "MINISTRY TASKS", UDim2.new(1, 0, 0, 22), 14, true)
    taskLbl.ZIndex = 24

    local tasks = if initialState.cabinet and initialState.cabinet.tasks
        then initialState.cabinet.tasks
        else {}
    for _, t in ipairs(tasks) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -10, 0, 40)
        row.BackgroundColor3 = ThemeConfig.Colors.NavyLight
        row.ZIndex = 24
        row.Parent = scroll
        UIHelper.addCorner(row, 6)

        local tl = UIHelper.createLabel(
            row,
            string.format("[%s] %s", t.category, t.title),
            UDim2.new(0.7, 0, 1, 0),
            12,
            false
        )
        tl.Position = UDim2.new(0, 10, 0, 0)
        tl.ZIndex = 25

        local doBtn =
            UIHelper.createButton(row, "EXECUTE", ThemeConfig.Colors.Emerald, UDim2.new(0, 100, 0, 28))
        doBtn.AnchorPoint = Vector2.new(1, 0.5)
        doBtn.Position = UDim2.new(1, -8, 0.5, 0)
        doBtn.ZIndex = 25
        doBtn.MouseButton1Click:Connect(function()
            local res = Remotes.getFunction("CabinetCompleteTask"):InvokeServer(t.id)
            onToast("Cabinet Task", if res then res.message else "Done")
        end)
    end

    local propHdr =
        UIHelper.createLabel(scroll, "SUBMIT PROPOSAL TO PRESIDENT", UDim2.new(1, 0, 0, 22), 14, true)
    propHdr.TextColor3 = ThemeConfig.Colors.Gold
    propHdr.ZIndex = 24

    local titleBox = Instance.new("TextBox")
    titleBox.Size = UDim2.new(1, -10, 0, 34)
    titleBox.BackgroundColor3 = ThemeConfig.Colors.NavyLight
    titleBox.PlaceholderText = "Proposal Title (e.g. Trans-Jakarta Electric Fleet)"
    titleBox.Text = ""
    titleBox.TextColor3 = ThemeConfig.Colors.TextLight
    titleBox.Font = ThemeConfig.Fonts.Body
    titleBox.TextSize = 13
    titleBox.ZIndex = 24
    titleBox.Parent = scroll
    UIHelper.addCorner(titleBox, 6)

    local sumBox = Instance.new("TextBox")
    sumBox.Size = UDim2.new(1, -10, 0, 52)
    sumBox.BackgroundColor3 = ThemeConfig.Colors.NavyLight
    sumBox.PlaceholderText = "Policy summary & national impact..."
    sumBox.Text = ""
    sumBox.TextWrapped = true
    sumBox.TextColor3 = ThemeConfig.Colors.TextLight
    sumBox.Font = ThemeConfig.Fonts.Body
    sumBox.TextSize = 13
    sumBox.ZIndex = 24
    sumBox.Parent = scroll
    UIHelper.addCorner(sumBox, 6)

    local selectedCategory = "Economy"
    local selectedBudget = 750000000

    local catRow = Instance.new("Frame")
    catRow.Size = UDim2.new(1, 0, 0, 36)
    catRow.BackgroundTransparency = 1
    catRow.ZIndex = 24
    catRow.Parent = scroll

    local catLayout = Instance.new("UIListLayout")
    catLayout.FillDirection = Enum.FillDirection.Horizontal
    catLayout.Padding = UDim.new(0, 6)
    catLayout.Parent = catRow

    local catButtons: { [string]: TextButton } = {}
    for _, cat in ipairs({ "Economy", "Infrastructure", "Security", "Education", "Health" }) do
        local cb = UIHelper.createButton(
            catRow,
            cat,
            if cat == selectedCategory then ThemeConfig.Colors.Gold else ThemeConfig.Colors.NavyLight,
            UDim2.new(0, 118, 0, 30)
        )
        if cat == selectedCategory then
            cb.TextColor3 = ThemeConfig.Colors.Navy
        end
        cb.ZIndex = 25
        catButtons[cat] = cb
        cb.MouseButton1Click:Connect(function()
            selectedCategory = cat
            for k, btn in pairs(catButtons) do
                btn.BackgroundColor3 = if k == selectedCategory
                    then ThemeConfig.Colors.Gold
                    else ThemeConfig.Colors.NavyLight
                btn.TextColor3 = if k == selectedCategory
                    then ThemeConfig.Colors.Navy
                    else ThemeConfig.Colors.TextLight
            end
        end)
    end

    local budRow = Instance.new("Frame")
    budRow.Size = UDim2.new(1, 0, 0, 36)
    budRow.BackgroundTransparency = 1
    budRow.ZIndex = 24
    budRow.Parent = scroll

    local budLayout = Instance.new("UIListLayout")
    budLayout.FillDirection = Enum.FillDirection.Horizontal
    budLayout.Padding = UDim.new(0, 6)
    budLayout.Parent = budRow

    for _, opt in ipairs({
        { label = "Budget: Rp 250M", val = 250000000 },
        { label = "Budget: Rp 750M", val = 750000000 },
        { label = "Budget: Rp 1.5B", val = 1500000000 },
    }) do
        local bb =
            UIHelper.createButton(budRow, opt.label, ThemeConfig.Colors.NavyLight, UDim2.new(0, 150, 0, 30))
        bb.ZIndex = 25
        bb.MouseButton1Click:Connect(function()
            selectedBudget = opt.val
            onToast("Proposal Budget", "Selected " .. opt.label)
        end)
    end

    local subBtn =
        UIHelper.createButton(scroll, "SUBMIT TO RI-1", ThemeConfig.Colors.Gold, UDim2.new(0, 180, 0, 36))
    subBtn.TextColor3 = ThemeConfig.Colors.Navy
    subBtn.ZIndex = 24
    subBtn.MouseButton1Click:Connect(function()
        local res = Remotes.getFunction("CabinetSubmitProposal"):InvokeServer(
            "Kementerian " .. selectedCategory,
            selectedCategory,
            titleBox.Text,
            sumBox.Text,
            selectedBudget
        )
        onToast("Cabinet Proposal", if res then res.message else "Failed")
    end)
end

return Controller
