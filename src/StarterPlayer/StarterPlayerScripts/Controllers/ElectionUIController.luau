--!strict
--[[
    ElectionUIController.luau
    Presidential Election portal: Candidate registration, Campaign speeches, and Ballot Voting.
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
    local modal, content = UIHelper.createModal(screenGui, "PEMILU PRESIDEN REPUBLIK INDONESIA", 680, 440)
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

    local phaseLbl = UIHelper.createLabel(scroll, "PHASE: TERM_ACTIVE", UDim2.new(1, 0, 0, 26), 15, true)
    phaseLbl.TextColor3 = ThemeConfig.Colors.Gold
    phaseLbl.ZIndex = 24

    local sloganBox = Instance.new("TextBox")
    sloganBox.Size = UDim2.new(1, -10, 0, 34)
    sloganBox.BackgroundColor3 = ThemeConfig.Colors.NavyLight
    sloganBox.PlaceholderText = "Campaign Slogan / Speech..."
    sloganBox.Text = ""
    sloganBox.TextColor3 = ThemeConfig.Colors.TextLight
    sloganBox.Font = ThemeConfig.Fonts.Body
    sloganBox.TextSize = 13
    sloganBox.ZIndex = 24
    sloganBox.Parent = scroll
    UIHelper.addCorner(sloganBox, 6)

    local btnRow = Instance.new("Frame")
    btnRow.Size = UDim2.new(1, 0, 0, 40)
    btnRow.BackgroundTransparency = 1
    btnRow.ZIndex = 24
    btnRow.Parent = scroll

    local bLayout = Instance.new("UIListLayout")
    bLayout.FillDirection = Enum.FillDirection.Horizontal
    bLayout.Padding = UDim.new(0, 8)
    bLayout.Parent = btnRow

    local regBtn =
        UIHelper.createButton(btnRow, "REGISTER CANDIDATE", ThemeConfig.Colors.Gold, UDim2.new(0, 185, 0, 36))
    regBtn.TextColor3 = ThemeConfig.Colors.Navy
    regBtn.ZIndex = 25
    regBtn.MouseButton1Click:Connect(function()
        local res =
            Remotes.getFunction("ElectionRegisterCandidate")
                :InvokeServer("Koalisi Nusantara", sloganBox.Text, "Economic Growth & Strong Institutions")
        onToast("Election", if res then res.message else "Failed")
    end)

    local speechBtn =
        UIHelper.createButton(btnRow, "DELIVER SPEECH", ThemeConfig.Colors.Emerald, UDim2.new(0, 165, 0, 36))
    speechBtn.ZIndex = 25
    speechBtn.MouseButton1Click:Connect(function()
        local res = Remotes.getFunction("ElectionGiveSpeech"):InvokeServer(sloganBox.Text)
        onToast("Campaign", if res then res.message else "Failed")
    end)

    local candHolder = Instance.new("Frame")
    candHolder.Size = UDim2.new(1, 0, 0, 200)
    candHolder.BackgroundTransparency = 1
    candHolder.ZIndex = 24
    candHolder.Parent = scroll

    local cLayout = Instance.new("UIListLayout")
    cLayout.Padding = UDim.new(0, 6)
    cLayout.Parent = candHolder

    local function renderState(state: any)
        if not state then
            return
        end
        phaseLbl.Text = string.format(
            "CYCLE #%d  •  CURRENT PHASE: %s",
            state.cycleNumber or 1,
            state.phase or "TERM_ACTIVE"
        )
        for _, ch in ipairs(candHolder:GetChildren()) do
            if ch:IsA("Frame") then
                ch:Destroy()
            end
        end
        for _, c in ipairs(state.candidates or {}) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -10, 0, 44)
            row.BackgroundColor3 = ThemeConfig.Colors.NavyLight
            row.ZIndex = 25
            row.Parent = candHolder
            UIHelper.addCorner(row, 6)

            local info = UIHelper.createLabel(
                row,
                string.format('%s (%s) — "%s" | Votes: %d', c.name, c.partyName, c.slogan, c.votes),
                UDim2.new(0.74, 0, 1, 0),
                12,
                false
            )
            info.Position = UDim2.new(0, 8, 0, 0)
            info.ZIndex = 26

            local voteBtn =
                UIHelper.createButton(row, "VOTE", ThemeConfig.Colors.Merah, UDim2.new(0, 90, 0, 30))
            voteBtn.AnchorPoint = Vector2.new(1, 0.5)
            voteBtn.Position = UDim2.new(1, -8, 0.5, 0)
            voteBtn.ZIndex = 26
            voteBtn.MouseButton1Click:Connect(function()
                local res = Remotes.getFunction("ElectionCastVote"):InvokeServer(c.userId)
                onToast("Ballot Box", if res then res.message else "Failed")
            end)
        end
    end

    renderState(initialState.election)
    Remotes.getEvent("ElectionStateUpdated").OnClientEvent:Connect(renderState)
end

return Controller
