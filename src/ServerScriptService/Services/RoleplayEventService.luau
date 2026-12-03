--!strict
--[[
    RoleplayEventService.luau
    Runs all 10 official Indonesian roleplay events with venue attendance,
    flag-hoist choreography, and XP + Rupiah rewards.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RoleplayEventsConfig = require(Shared.Config.RoleplayEventsConfig)
local Remotes = require(Shared.Network.Remotes)

local Service = {}
Service._deps = {} :: any
Service._activeEvent = nil :: {
    id: string,
    name: string,
    indonesianName: string,
    venueName: string,
    endsAt: number,
    startedBy: string,
}?

function Service.init(deps: {
    DataStoreService: any,
    JobRoleService: any,
    RankXPService: any,
    EconomyService: any,
    SecurityWorldService: any,
})
    Service._deps = deps
end

function Service.getActiveEvent()
    return Service._activeEvent
end

function Service.startEvent(player: Player, eventId: string): { success: boolean, message: string }
    if Service._activeEvent then
        return {
            success = false,
            message = "Another event is currently active: " .. Service._activeEvent.name,
        }
    end

    local def = RoleplayEventsConfig.EVENTS[eventId]
    if not def then
        return { success = false, message = "Event does not exist." }
    end

    local roleId = Service._deps.JobRoleService.getRole(player)
    local allowed = false
    for _, r in ipairs(def.initiatorRoles) do
        if r == roleId then
            allowed = true
            break
        end
    end
    if not allowed then
        return { success = false, message = "Your role cannot initiate " .. def.name }
    end

    local endsAt = os.time() + def.durationSeconds
    Service._activeEvent = {
        id = def.id,
        name = def.name,
        indonesianName = def.indonesianName,
        venueName = def.venueName,
        endsAt = endsAt,
        startedBy = player.Name,
    }

    if def.raisesFlag then
        Service._deps.SecurityWorldService.setCeremonialFlagRaised(true)
    end

    Remotes.getEvent("RoleplayEventUpdated"):FireAllClients(Service._activeEvent)
    Remotes.getEvent("BroadcastAnnouncement"):FireAllClients({
        title = def.indonesianName,
        message = string.format("%s started by %s at %s!", def.name, player.Name, def.venueName),
    })

    task.delay(def.durationSeconds, function()
        Service.completeActiveEvent()
    end)

    return { success = true, message = "Started " .. def.name }
end

function Service.completeActiveEvent()
    local active = Service._activeEvent
    if not active then
        return
    end
    local def = RoleplayEventsConfig.EVENTS[active.id]
    Service._activeEvent = nil
    Remotes.getEvent("RoleplayEventUpdated"):FireAllClients(nil)

    if def and def.raisesFlag then
        Service._deps.SecurityWorldService.setCeremonialFlagRaised(false)
    end

    if def then
        for _, player in ipairs(Players:GetPlayers()) do
            local char = player.Character
            local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
            if
                root
                and root:IsA("BasePart")
                and (root.Position - def.venuePosition).Magnitude <= def.venueRadius
            then
                local profile = Service._deps.DataStoreService.getProfile(player)
                if profile then
                    profile.eventsAttended += 1
                end
                Service._deps.RankXPService.awardXP(player, def.xpReward, def.name)
                Service._deps.EconomyService.addRupiah(player, def.cashReward, def.name)
            end
        end
    end
end

return Service
