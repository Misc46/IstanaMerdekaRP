--!strict
--[[
    CabinetService.luau
    Manages Ministry tasks (Economy, Infrastructure, Security, Education, Health),
    Cabinet proposals submitted by Ministers, and NationMetrics updates.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared.Config.EconomyConfig)
local Remotes = require(Shared.Network.Remotes)
local Types = require(Shared.Types)
local ValidationUtil = require(Shared.Utils.ValidationUtil)

local Service = {}
Service._deps = {} :: any
Service._proposals = {} :: { Types.CabinetProposal }
Service._proposalCounter = 0
Service._metrics = {
    economy = 74,
    infrastructure = 71,
    security = 82,
    education = 76,
    health = 78,
    treasury = 125000000000,
} :: Types.NationMetrics

Service._tasks = {
    {
        id = "task_econ",
        category = "Economy",
        title = "Stabilize National Commodity Prices",
        xp = 60,
        cash = 600000,
    },
    {
        id = "task_infra",
        category = "Infrastructure",
        title = "Review Jabodetabek Transit Corridor",
        xp = 60,
        cash = 600000,
    },
    {
        id = "task_sec",
        category = "Security",
        title = "Audit National Cyber & Palace Security",
        xp = 65,
        cash = 650000,
    },
    {
        id = "task_edu",
        category = "Education",
        title = "Expand Nusantara Digital Scholarship",
        xp = 60,
        cash = 600000,
    },
    {
        id = "task_hlth",
        category = "Health",
        title = "National Hospital Readiness Briefing",
        xp = 60,
        cash = 600000,
    },
}

local function broadcastCabinet()
    Remotes.getEvent("CabinetStateUpdated"):FireAllClients({
        metrics = Service._metrics,
        proposals = Service._proposals,
        tasks = Service._tasks,
    })
end

function Service.init(deps: {
    DataStoreService: any,
    JobRoleService: any,
    RankXPService: any,
    EconomyService: any,
    AntiExploitService: any,
})
    Service._deps = deps

    Remotes.getFunction("CabinetSubmitProposal").OnServerInvoke = function(
        player,
        ministry,
        category,
        title,
        summary,
        budgetCost
    )
        if not deps.AntiExploitService.checkRateLimit(player, "CabinetSubmit", 3, 0.5) then
            return { success = false, message = "Rate limited." }
        end
        if not deps.JobRoleService.hasPermission(player, "SubmitProposal") then
            return { success = false, message = "Only Cabinet officials can submit proposals." }
        end
        if
            not ValidationUtil.isNonEmptyString(title, 70)
            or not ValidationUtil.isNonEmptyString(summary, 250)
        then
            return { success = false, message = "Proposal title and summary are required." }
        end
        local cost = if typeof(budgetCost) == "number"
            then math.clamp(math.floor(budgetCost), 100000000, 5000000000)
            else 500000000

        local cleanTitle = ValidationUtil.sanitizeText(title, 70)
        local cleanSummary = ValidationUtil.sanitizeText(summary, 250)
        pcall(function()
            cleanTitle = TextService:FilterStringAsync(cleanTitle, player.UserId)
                :GetNonChatStringForBroadcastAsync()
            cleanSummary = TextService:FilterStringAsync(cleanSummary, player.UserId)
                :GetNonChatStringForBroadcastAsync()
        end)

        Service._proposalCounter += 1
        local catStr = if typeof(category) == "string" then category else "Economy"
        local proposal: Types.CabinetProposal = {
            id = "PROP_" .. tostring(Service._proposalCounter),
            authorUserId = player.UserId,
            authorName = player.Name,
            ministry = if typeof(ministry) == "string" then ministry else "Ministry of Finance",
            category = catStr,
            title = cleanTitle,
            summary = cleanSummary,
            budgetCost = cost,
            metricDelta = {
                economy = if catStr == "Economy" then 4 else 1,
                infrastructure = if catStr == "Infrastructure" then 4 else 0,
                security = if catStr == "Security" then 4 else 0,
                education = if catStr == "Education" then 4 else 0,
                health = if catStr == "Health" then 4 else 0,
            },
            status = "Pending",
            createdAt = os.time(),
            reviewedBy = nil,
        }

        table.insert(Service._proposals, 1, proposal)
        if #Service._proposals > 25 then
            table.remove(Service._proposals)
        end

        deps.RankXPService.awardXP(player, EconomyConfig.XP_REWARDS.PROPOSAL_SUBMITTED, "Cabinet Proposal")
        broadcastCabinet()
        return { success = true, message = "Proposal submitted to the President.", proposal = proposal }
    end

    Remotes.getFunction("CabinetCompleteTask").OnServerInvoke = function(player, taskId)
        if not deps.AntiExploitService.checkRateLimit(player, "CabinetTask", 4, 0.5) then
            return { success = false, message = "Please wait before completing another task." }
        end
        local role = deps.JobRoleService.getRoleDefinition(player)
        if role.department ~= "HighGovernment" and role.department ~= "Political" then
            return {
                success = false,
                message = "Only Government & Political officials can complete ministry tasks.",
            }
        end
        for _, t in ipairs(Service._tasks) do
            if t.id == taskId then
                deps.RankXPService.awardXP(player, t.xp, t.title)
                deps.EconomyService.addRupiah(player, t.cash, "Ministry Task")
                return { success = true, message = "Completed: " .. t.title }
            end
        end
        return { success = false, message = "Unknown task." }
    end
end

function Service.reviewProposal(
    president: Player,
    proposalId: string,
    approved: boolean
): { success: boolean, message: string }
    for _, prop in ipairs(Service._proposals) do
        if prop.id == proposalId and prop.status == "Pending" then
            prop.status = if approved then "Approved" else "Rejected"
            prop.reviewedBy = president.Name

            if approved then
                Service._metrics.economy =
                    math.clamp(Service._metrics.economy + prop.metricDelta.economy, 0, 100)
                Service._metrics.infrastructure =
                    math.clamp(Service._metrics.infrastructure + prop.metricDelta.infrastructure, 0, 100)
                Service._metrics.security =
                    math.clamp(Service._metrics.security + prop.metricDelta.security, 0, 100)
                Service._metrics.education =
                    math.clamp(Service._metrics.education + prop.metricDelta.education, 0, 100)
                Service._metrics.health =
                    math.clamp(Service._metrics.health + prop.metricDelta.health, 0, 100)
                Service._metrics.treasury = math.max(0, Service._metrics.treasury - prop.budgetCost)

                local author = Players:GetPlayerByUserId(prop.authorUserId)
                if author then
                    local profile = Service._deps.DataStoreService.getProfile(author)
                    if profile then
                        profile.cabinetProposalsApproved += 1
                    end
                    Service._deps.RankXPService.awardXP(
                        author,
                        EconomyConfig.XP_REWARDS.PROPOSAL_APPROVED,
                        "Proposal Approved"
                    )
                    Service._deps.EconomyService.addRupiah(
                        author,
                        EconomyConfig.ROLEPLAY_BONUSES.PROPOSAL_APPROVED_CASH,
                        "Proposal Approved"
                    )
                end
            end

            broadcastCabinet()
            return { success = true, message = "Proposal " .. prop.status }
        end
    end
    return { success = false, message = "Pending proposal not found." }
end

function Service.getState()
    return {
        metrics = Service._metrics,
        proposals = Service._proposals,
        tasks = Service._tasks,
    }
end

return Service
