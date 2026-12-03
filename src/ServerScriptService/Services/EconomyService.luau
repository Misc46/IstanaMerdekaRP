--!strict
--[[
    EconomyService.luau
    Handles Rupiah salaries, Daily Reward streaks (Day 1-7), promotion bonuses,
    and roleplay payouts.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared.Config.EconomyConfig)
local GameConfig = require(Shared.Config.GameConfig)
local RanksConfig = require(Shared.Config.RanksConfig)
local RolesConfig = require(Shared.Config.RolesConfig)
local Remotes = require(Shared.Network.Remotes)
local MathUtil = require(Shared.Utils.MathUtil)

local Service = {}
Service._deps = {} :: any

function Service.init(deps: { DataStoreService: any, GamepassService: any, AntiExploitService: any })
    Service._deps = deps

    Remotes.getFunction("ClaimDailyReward").OnServerInvoke = function(player)
        if not deps.AntiExploitService.checkRateLimit(player, "ClaimDailyReward", 3, 1) then
            return { success = false, message = "Too many requests." }
        end
        return Service.claimDailyReward(player)
    end

    task.spawn(function()
        while true do
            task.wait(GameConfig.SALARY_TICK_SECONDS)
            for _, player in ipairs(Players:GetPlayers()) do
                Service.paySalaryTick(player)
            end
        end
    end)
end

function Service.syncLeaderstats(player: Player)
    local profile = Service._deps.DataStoreService.getProfile(player)
    if not profile then
        return
    end
    local ls = player:FindFirstChild("leaderstats")
    if ls then
        local rupiahVal = ls:FindFirstChild("Rupiah")
        if rupiahVal and rupiahVal:IsA("IntValue") then
            rupiahVal.Value = math.floor(profile.rupiah)
        end
    end
    Remotes.getEvent("ProfileSynced"):FireClient(player, profile)
end

function Service.addRupiah(player: Player, amount: number, reason: string?)
    local profile = Service._deps.DataStoreService.getProfile(player)
    if not profile or amount == 0 then
        return
    end
    profile.rupiah = math.max(0, math.floor(profile.rupiah + amount))
    Service.syncLeaderstats(player)
    if reason and amount > 0 then
        Remotes.getEvent("NotifyPlayer"):FireClient(player, {
            title = "State Treasury",
            message = string.format("+%s (%s)", MathUtil.formatRupiah(amount), reason),
            kind = "Cash",
        })
    end
end

function Service.calculateCurrentSalary(player: Player): number
    local profile = Service._deps.DataStoreService.getProfile(player)
    if not profile then
        return 0
    end
    local role = RolesConfig.getRole(profile.lastRoleId) or RolesConfig.ROLES.Citizen
    local trackIndex = (profile.trackRanks :: any)[role.rankTrack] or 1
    local rankDef = RanksConfig.getRank(role.rankTrack, trackIndex)
    local passMult = Service._deps.GamepassService.getSalaryMultiplier(player)
    return math.floor(role.baseSalary * rankDef.salaryMultiplier * passMult)
end

function Service.paySalaryTick(player: Player)
    local salary = Service.calculateCurrentSalary(player)
    if salary > 0 then
        Service.addRupiah(player, salary, "Government Payday")
    end
end

function Service.claimDailyReward(player: Player): {
    success: boolean,
    message: string,
    cash: number?,
    xp: number?,
    streak: number?,
}
    local profile = Service._deps.DataStoreService.getProfile(player)
    if not profile then
        return { success = false, message = "Profile not loaded." }
    end

    local today = MathUtil.getUtcDayNumber()
    if profile.lastDailyClaimUtcDay >= today then
        return { success = false, message = "Daily reward already claimed today." }
    end

    if profile.lastDailyClaimUtcDay == today - 1 then
        profile.dailyStreak = math.min(7, profile.dailyStreak + 1)
    else
        profile.dailyStreak = 1
    end
    profile.lastDailyClaimUtcDay = today

    local reward = EconomyConfig.DAILY_REWARDS[profile.dailyStreak] or EconomyConfig.DAILY_REWARDS[1]
    Service.addRupiah(player, reward.cash, "Daily Reward Day " .. tostring(profile.dailyStreak))
    if Service._deps.RankXPService then
        Service._deps.RankXPService.awardXP(player, reward.xp, "Daily Login Bonus")
    end

    return {
        success = true,
        message = string.format("Claimed Day %d Daily Reward!", profile.dailyStreak),
        cash = reward.cash,
        xp = reward.xp,
        streak = profile.dailyStreak,
    }
end

return Service
