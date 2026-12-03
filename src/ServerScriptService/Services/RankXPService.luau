--!strict
--[[
    RankXPService.luau
    Manages XP awards (with FAST_XP_PASS 2x multiplier), automatic rank-ups
    across Paspampres/Police/TNI/Civilian tracks, and SKIP_TRAINING_PASS perks.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RanksConfig = require(Shared.Config.RanksConfig)
local RolesConfig = require(Shared.Config.RolesConfig)
local Remotes = require(Shared.Network.Remotes)

local Service = {}
Service._deps = {} :: any

function Service.init(deps: { DataStoreService: any, GamepassService: any, EconomyService: any })
    Service._deps = deps
end

function Service.applySkipTrainingIfOwned(player: Player)
    local profile = Service._deps.DataStoreService.getProfile(player)
    if not profile then
        return
    end
    if not Service._deps.GamepassService.hasPass(player, "SKIP_TRAINING_PASS") then
        return
    end

    local changed = false
    local ranksTbl = profile.trackRanks :: any
    for _, trackName in ipairs({ "Paspampres", "Police", "TNI", "Civilian" }) do
        local current = ranksTbl[trackName] or 1
        if current < 3 then
            ranksTbl[trackName] = 3
            changed = true
        end
    end
    if changed then
        Service._deps.EconomyService.syncLeaderstats(player)
    end
end

function Service.getCurrentRankName(player: Player): string
    local profile = Service._deps.DataStoreService.getProfile(player)
    if not profile then
        return "Warga Negara"
    end
    local role = RolesConfig.getRole(profile.lastRoleId) or RolesConfig.ROLES.Citizen
    local idx = (profile.trackRanks :: any)[role.rankTrack] or 1
    local rankDef = RanksConfig.getRank(role.rankTrack, idx)

    if rankDef.branchVariants then
        if role.id == "TNIAL" and rankDef.branchVariants.AL then
            return rankDef.branchVariants.AL
        elseif role.id == "TNIAU" and rankDef.branchVariants.AU then
            return rankDef.branchVariants.AU
        elseif rankDef.branchVariants.AD then
            return rankDef.branchVariants.AD
        end
    end
    return rankDef.name
end

function Service.awardXP(player: Player, baseAmount: number, source: string?): number
    local profile = Service._deps.DataStoreService.getProfile(player)
    if not profile or baseAmount <= 0 then
        return 0
    end

    local mult = Service._deps.GamepassService.getXPMultiplier(player)
    local gained = math.floor(baseAmount * mult)
    profile.xp += gained
    profile.totalXpEarned += gained

    local role = RolesConfig.getRole(profile.lastRoleId) or RolesConfig.ROLES.Citizen
    local track = role.rankTrack
    local currentIdx = (profile.trackRanks :: any)[track] or 1
    local targetIdx = RanksConfig.getRankIndexForXP(track, profile.xp)

    if targetIdx > currentIdx then
        for i = currentIdx + 1, targetIdx do
            local rankDef = RanksConfig.getRank(track, i)
            if rankDef.promotionBonus > 0 then
                Service._deps.EconomyService.addRupiah(
                    player,
                    rankDef.promotionBonus,
                    "Promotion to " .. rankDef.name
                )
            end
        end
        local ranksTbl = profile.trackRanks :: any
        ranksTbl[track] = targetIdx
        local newRank = RanksConfig.getRank(track, targetIdx)
        Remotes.getEvent("NotifyPlayer"):FireClient(player, {
            title = "NAIK PANGKAT / PROMOTION!",
            message = string.format("You are now %s (%s)!", newRank.name, track),
            kind = "Success",
        })
    elseif source then
        Remotes.getEvent("NotifyPlayer"):FireClient(player, {
            title = "XP Earned",
            message = string.format("+%d XP (%s)", gained, source),
            kind = "Info",
        })
    end

    local ls = player:FindFirstChild("leaderstats")
    if ls then
        local xpVal = ls:FindFirstChild("XP")
        if xpVal and xpVal:IsA("IntValue") then
            xpVal.Value = math.floor(profile.xp)
        end
        local rankVal = ls:FindFirstChild("Rank")
        if rankVal and rankVal:IsA("StringValue") then
            rankVal.Value = Service.getCurrentRankName(player)
        end
    end

    Service._deps.EconomyService.syncLeaderstats(player)
    return gained
end

function Service.setRankIndex(player: Player, track: string, index: number)
    local profile = Service._deps.DataStoreService.getProfile(player)
    if not profile then
        return
    end
    local trackList = RanksConfig.getTrack(track :: any)
    if not trackList then
        return
    end
    local clamped = math.clamp(index, 1, #trackList)
    local ranksTbl = profile.trackRanks :: any
    ranksTbl[track] = clamped
    Service._deps.EconomyService.syncLeaderstats(player)
end

return Service
