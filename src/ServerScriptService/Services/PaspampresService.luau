--!strict
--[[
    PaspampresService.luau
    VIP Escort Formation, Threat Detection, Weapon Authorization,
    Building Sweeps across 6 palace zones, and Perimeter Checkpoint control.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared.Config.EconomyConfig)
local GameConfig = require(Shared.Config.GameConfig)
local MapLocationsConfig = require(Shared.Config.MapLocationsConfig)
local Remotes = require(Shared.Network.Remotes)

local Service = {}
Service._deps = {} :: any
Service._escortAgents = {} :: { [number]: number } -- userId -> slot 1..6
Service._sweepProgress = {} :: { [string]: boolean }

local ESCORT_OFFSETS = {
    Vector3.new(-5, 0, 4),
    Vector3.new(5, 0, 4),
    Vector3.new(-6, 0, -2),
    Vector3.new(6, 0, -2),
    Vector3.new(0, 0, -7),
    Vector3.new(0, 0, 7),
}

local function findVIPPlayer(): Player?
    for _, p in ipairs(Players:GetPlayers()) do
        if p:GetAttribute("RoleId") == "President" then
            return p
        end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p:GetAttribute("RoleId") == "VicePresident" then
            return p
        end
    end
    return nil
end

local function resetSweeps()
    for _, zone in ipairs(MapLocationsConfig.SWEEP_ZONES) do
        Service._sweepProgress[zone.id] = false
    end
end

function Service.init(deps: {
    DataStoreService: any,
    JobRoleService: any,
    RankXPService: any,
    EconomyService: any,
    SecurityWorldService: any,
    AntiExploitService: any,
})
    Service._deps = deps
    resetSweeps()

    Remotes.getFunction("PaspampresToggleEscort").OnServerInvoke = function(player)
        if not deps.JobRoleService.hasPermission(player, "VIPEscort") then
            return { success = false, message = "Only Paspampres can join VIP Escort Formation." }
        end

        if Service._escortAgents[player.UserId] then
            Service._escortAgents[player.UserId] = nil
            Remotes.getEvent("EscortFormationUpdated"):FireClient(player, { active = false })
            return { success = true, message = "Left VIP Escort Formation." }
        end

        local usedSlots: { [number]: boolean } = {}
        for _, slot in pairs(Service._escortAgents) do
            usedSlots[slot] = true
        end
        for slot = 1, GameConfig.MAX_ESCORT_SLOTS do
            if not usedSlots[slot] then
                Service._escortAgents[player.UserId] = slot
                return { success = true, message = "Assigned Escort Slot #" .. tostring(slot), slot = slot }
            end
        end
        return { success = false, message = "VIP Escort Formation is full (6/6)." }
    end

    Remotes.getFunction("PaspampresToggleWeaponAuth").OnServerInvoke = function(player, enabled)
        if not deps.JobRoleService.hasPermission(player, "AuthorizeWeapons") then
            return {
                success = false,
                message = "Only Commander, Kapolri, Panglima, or President can authorize weapons.",
            }
        end
        if typeof(enabled) ~= "boolean" then
            return { success = false, message = "Invalid authorization flag." }
        end
        deps.JobRoleService.setWeaponAuthorization(enabled)
        Remotes.getEvent("BroadcastAnnouncement"):FireAllClients({
            title = "WEAPON AUTHORIZATION",
            message = if enabled
                then "Tactical weapon authorization is now ACTIVE for security forces."
                else "Tactical weapon authorization has been stood down.",
        })
        return { success = true, message = "Weapon authorization updated." }
    end

    Remotes.getFunction("PaspampresCompleteSweepPoint").OnServerInvoke = function(player, zoneId)
        if typeof(zoneId) ~= "string" then
            return { success = false, message = "Invalid sweep zone." }
        end
        return Service.completeSweepPoint(player, zoneId)
    end

    Remotes.getFunction("PaspampresControlGate").OnServerInvoke = function(player, gateName, openState)
        if not deps.JobRoleService.hasPermission(player, "CheckpointControl") then
            return { success = false, message = "Checkpoint control requires security clearance." }
        end
        if typeof(gateName) ~= "string" or typeof(openState) ~= "boolean" then
            return { success = false, message = "Invalid gate command." }
        end
        local ok = deps.SecurityWorldService.setCheckpointGate(gateName, openState)
        return { success = ok, message = if ok then "Gate updated." else "Gate not found." }
    end

    -- Escort formation update + VIP protection XP loop
    task.spawn(function()
        local tickCount = 0
        while true do
            task.wait(1)
            tickCount += 1
            local vip = findVIPPlayer()
            local vipRoot = if vip and vip.Character
                then vip.Character:FindFirstChild("HumanoidRootPart")
                else nil

            for userId, slot in pairs(Service._escortAgents) do
                local agent = Players:GetPlayerByUserId(userId)
                if not agent then
                    Service._escortAgents[userId] = nil
                elseif vipRoot and vipRoot:IsA("BasePart") then
                    local offset = ESCORT_OFFSETS[slot] or Vector3.new(0, 0, 5)
                    local targetPos = (vipRoot.CFrame * CFrame.new(offset)).Position
                    Remotes.getEvent("EscortFormationUpdated"):FireClient(agent, {
                        active = true,
                        slot = slot,
                        targetPosition = targetPos,
                        vipName = vip and vip.Name or "RI-1",
                    })
                    if tickCount % 20 == 0 and agent.Character then
                        local agentRoot = agent.Character:FindFirstChild("HumanoidRootPart")
                        if
                            agentRoot
                            and agentRoot:IsA("BasePart")
                            and (agentRoot.Position - targetPos).Magnitude <= 14
                        then
                            deps.RankXPService.awardXP(
                                agent,
                                EconomyConfig.XP_REWARDS.VIP_PROTECTION_TICK,
                                "VIP Protection"
                            )
                            deps.EconomyService.addRupiah(
                                agent,
                                EconomyConfig.ROLEPLAY_BONUSES.VIP_ESCORT_TICK_CASH,
                                "VIP Escort Duty"
                            )
                        end
                    end
                end
            end
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        Service._escortAgents[player.UserId] = nil
    end)
end

function Service.completeSweepPoint(player: Player, zoneId: string): { success: boolean, message: string }
    local deps = Service._deps
    if not deps.JobRoleService.hasPermission(player, "BuildingSweep") then
        return { success = false, message = "Not authorized for building sweeps." }
    end
    if Service._sweepProgress[zoneId] == nil then
        return { success = false, message = "Invalid sweep zone." }
    end
    if Service._sweepProgress[zoneId] then
        return { success = false, message = "Zone already cleared." }
    end

    local char = player.Character
    local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
    if root and root:IsA("BasePart") then
        for _, z in ipairs(MapLocationsConfig.SWEEP_ZONES) do
            if z.id == zoneId and (root.Position - z.position).Magnitude <= 35 then
                Service._sweepProgress[zoneId] = true
                deps.RankXPService.awardXP(player, 25, "Swept " .. z.name)

                local allDone = true
                for _, cleared in pairs(Service._sweepProgress) do
                    if not cleared then
                        allDone = false
                        break
                    end
                end
                if allDone then
                    local profile = deps.DataStoreService.getProfile(player)
                    if profile then
                        profile.sweepsCompleted += 1
                    end
                    deps.RankXPService.awardXP(
                        player,
                        EconomyConfig.XP_REWARDS.BUILDING_SWEEP_COMPLETE,
                        "Full Palace Sweep"
                    )
                    deps.EconomyService.addRupiah(
                        player,
                        EconomyConfig.ROLEPLAY_BONUSES.BUILDING_SWEEP_CASH,
                        "Palace Sweep Clear"
                    )
                    resetSweeps()
                end
                Remotes.getEvent("BuildingSweepUpdated"):FireAllClients(Service._sweepProgress)
                return { success = true, message = "Cleared " .. z.name }
            end
        end
    end
    return { success = false, message = "Move closer to the sweep checkpoint." }
end

function Service.getSweepProgress(): { [string]: boolean }
    return Service._sweepProgress
end

return Service
