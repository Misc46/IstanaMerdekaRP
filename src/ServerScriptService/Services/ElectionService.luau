--!strict
--[[
    ElectionService.luau
    Automated Indonesian Presidential Election cycle:
    TERM_ACTIVE -> REGISTRATION -> CAMPAIGN -> DEBATE -> VOTING -> INAUGURATION.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared.Config.EconomyConfig)
local GameConfig = require(Shared.Config.GameConfig)
local Remotes = require(Shared.Network.Remotes)
local Types = require(Shared.Types)
local ValidationUtil = require(Shared.Utils.ValidationUtil)

local Service = {}
Service._deps = {} :: any
Service._voters = {} :: { [number]: number }
Service._state = {
    cycleNumber = 1,
    phase = "TERM_ACTIVE",
    phaseEndsAt = os.time() + GameConfig.ELECTION_PHASE_DURATIONS.TERM_ACTIVE,
    candidates = {},
    currentPresidentName = nil,
    currentVicePresidentName = nil,
} :: Types.ElectionState

local PHASE_ORDER: { Types.ElectionPhase } = {
    "TERM_ACTIVE",
    "REGISTRATION",
    "CAMPAIGN",
    "DEBATE",
    "VOTING",
    "INAUGURATION",
}

local function broadcastState()
    Remotes.getEvent("ElectionStateUpdated"):FireAllClients(Service._state)
end

local function filterText(text: string, uid: number): string
    local ok, res = pcall(function()
        return TextService:FilterStringAsync(text, uid):GetNonChatStringForBroadcastAsync()
    end)
    return if ok and typeof(res) == "string" then res else text
end

function Service.init(deps: {
    DataStoreService: any,
    GamepassService: any,
    JobRoleService: any,
    RankXPService: any,
    AntiExploitService: any,
})
    Service._deps = deps

    Remotes.getFunction("ElectionRegisterCandidate").OnServerInvoke = function(
        player,
        partyName,
        slogan,
        platform
    )
        if Service._state.phase ~= "REGISTRATION" then
            return {
                success = false,
                message = "Candidate registration is only open during REGISTRATION phase.",
            }
        end

        local hasPass = deps.GamepassService.hasPass(player, "PRESIDENTIAL_CANDIDATE_PASS")
        local profile = deps.DataStoreService.getProfile(player)
        local highRank = if profile then profile.trackRanks.Civilian >= 5 else false
        if not hasPass and not highRank then
            return {
                success = false,
                message = "Requires Presidential Candidate Pass or Civilian Rank 5 (Pejabat Pratama).",
            }
        end

        for _, c in ipairs(Service._state.candidates) do
            if c.userId == player.UserId then
                return { success = false, message = "You are already registered." }
            end
        end

        if not ValidationUtil.isNonEmptyString(slogan, 80) then
            return { success = false, message = "Please provide a valid campaign slogan." }
        end

        table.insert(Service._state.candidates, {
            userId = player.UserId,
            name = player.Name,
            partyName = filterText(
                ValidationUtil.sanitizeText(partyName or "Koalisi Indonesia", 40),
                player.UserId
            ),
            slogan = filterText(ValidationUtil.sanitizeText(slogan, 80), player.UserId),
            platform = filterText(
                ValidationUtil.sanitizeText(platform or "Progress & Unity", 160),
                player.UserId
            ),
            votes = 0,
            speechesGiven = 0,
        })
        broadcastState()
        return { success = true, message = "Registered as Presidential Candidate!" }
    end

    Remotes.getFunction("ElectionGiveSpeech").OnServerInvoke = function(player, message)
        if not deps.AntiExploitService.checkRateLimit(player, "ElectionSpeech", 2, 0.2) then
            return { success = false, message = "Please wait before giving another speech." }
        end
        if Service._state.phase ~= "CAMPAIGN" and Service._state.phase ~= "DEBATE" then
            return { success = false, message = "Speeches are active during CAMPAIGN or DEBATE phases." }
        end
        if not ValidationUtil.isNonEmptyString(message, 180) then
            return { success = false, message = "Speech text cannot be empty." }
        end

        local clean = filterText(ValidationUtil.sanitizeText(message, 180), player.UserId)
        for _, c in ipairs(Service._state.candidates) do
            if c.userId == player.UserId then
                c.speechesGiven += 1
            end
        end
        deps.RankXPService.awardXP(player, EconomyConfig.XP_REWARDS.ELECTION_SPEECH, "Campaign Speech")
        Remotes.getEvent("CampaignSpeechBroadcast"):FireAllClients({
            speaker = player.Name,
            speech = clean,
        })
        broadcastState()
        return { success = true, message = "Speech delivered!" }
    end

    Remotes.getFunction("ElectionCastVote").OnServerInvoke = function(player, candidateUserId)
        if Service._state.phase ~= "VOTING" then
            return { success = false, message = "Voting is only open during VOTING phase." }
        end
        if Service._voters[player.UserId] then
            return { success = false, message = "You have already cast your ballot in this election." }
        end
        if typeof(candidateUserId) ~= "number" then
            return { success = false, message = "Invalid candidate." }
        end

        for _, c in ipairs(Service._state.candidates) do
            if c.userId == candidateUserId then
                Service._voters[player.UserId] = candidateUserId
                c.votes += 1
                deps.RankXPService.awardXP(player, EconomyConfig.XP_REWARDS.ELECTION_VOTE, "Civic Vote")
                broadcastState()
                return { success = true, message = "Vote recorded for " .. c.name }
            end
        end
        return { success = false, message = "Candidate not found." }
    end

    task.spawn(function()
        while true do
            task.wait(2)
            if os.time() >= Service._state.phaseEndsAt then
                Service.advancePhase()
            end
        end
    end)
end

function Service.advancePhase()
    local currentIdx = 1
    for i, ph in ipairs(PHASE_ORDER) do
        if ph == Service._state.phase then
            currentIdx = i
            break
        end
    end

    local nextIdx = (currentIdx % #PHASE_ORDER) + 1
    local nextPhase = PHASE_ORDER[nextIdx]

    if nextPhase == "REGISTRATION" then
        Service._state.candidates = {}
        Service._voters = {}
    elseif nextPhase == "INAUGURATION" then
        table.sort(Service._state.candidates, function(a, b)
            return a.votes > b.votes
        end)
        local winner = Service._state.candidates[1]
        local runnerUp = Service._state.candidates[2]
        if winner then
            local presPlayer = Players:GetPlayerByUserId(winner.userId)
            if presPlayer then
                local profile = Service._deps.DataStoreService.getProfile(presPlayer)
                if profile then
                    profile.electionsWon += 1
                end
                Service._deps.JobRoleService.assignRole(presPlayer, "President", true)
                Service._state.currentPresidentName = presPlayer.Name
            end
        end
        if runnerUp then
            local vpPlayer = Players:GetPlayerByUserId(runnerUp.userId)
            if vpPlayer then
                Service._deps.JobRoleService.assignRole(vpPlayer, "VicePresident", true)
                Service._state.currentVicePresidentName = vpPlayer.Name
            end
        end
        Service._state.cycleNumber += 1
    end

    Service._state.phase = nextPhase
    local dur = (GameConfig.ELECTION_PHASE_DURATIONS :: any)[nextPhase] or 120
    Service._state.phaseEndsAt = os.time() + dur

    Remotes.getEvent("BroadcastAnnouncement"):FireAllClients({
        title = "PEMILU PRESIDEN RI",
        message = "Election Phase is now: " .. nextPhase,
    })
    broadcastState()
end

function Service.getState(): Types.ElectionState
    return Service._state
end

return Service
