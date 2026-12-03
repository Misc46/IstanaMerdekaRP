--!strict
--[[
    Bootstrap.server.luau
    Master server entrypoint initializing Remotes, all 15 services in dependency order,
    player join/leave lifecycle, animations, and BindToClose safe flush.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MapLocationsConfig = require(Shared.Config.MapLocationsConfig)
local Remotes = require(Shared.Network.Remotes)

Remotes.initServer()

local ServicesFolder = script.Parent:WaitForChild("Services")
local DataStoreService = require(ServicesFolder.DataStoreService)
local EnvironmentService = require(ServicesFolder.EnvironmentService)
local AntiExploitService = require(ServicesFolder.AntiExploitService)
local GamepassService = require(ServicesFolder.GamepassService)
local EconomyService = require(ServicesFolder.EconomyService)
local RankXPService = require(ServicesFolder.RankXPService)
local UniformService = require(ServicesFolder.UniformService)
local JobRoleService = require(ServicesFolder.JobRoleService)
local SecurityWorldService = require(ServicesFolder.SecurityWorldService)
local CabinetService = require(ServicesFolder.CabinetService)
local RoleplayEventService = require(ServicesFolder.RoleplayEventService)
local PresidentService = require(ServicesFolder.PresidentService)
local PaspampresService = require(ServicesFolder.PaspampresService)
local VehicleMotorcadeService = require(ServicesFolder.VehicleMotorcadeService)
local ElectionService = require(ServicesFolder.ElectionService)
local AdminService = require(ServicesFolder.AdminService)

local deps = {
    DataStoreService = DataStoreService,
    AntiExploitService = AntiExploitService,
    GamepassService = GamepassService,
    EconomyService = EconomyService,
    RankXPService = RankXPService,
    UniformService = UniformService,
    JobRoleService = JobRoleService,
    SecurityWorldService = SecurityWorldService,
    CabinetService = CabinetService,
    RoleplayEventService = RoleplayEventService,
    PresidentService = PresidentService,
    PaspampresService = PaspampresService,
    VehicleMotorcadeService = VehicleMotorcadeService,
    ElectionService = ElectionService,
}

EnvironmentService.init()
DataStoreService.init()
AntiExploitService.init()
GamepassService.init()
EconomyService.init(deps)
RankXPService.init(deps)
UniformService.init(deps)
JobRoleService.init(deps)
SecurityWorldService.init(deps)
CabinetService.init(deps)
RoleplayEventService.init(deps)
PresidentService.init(deps)
PaspampresService.init(deps)
VehicleMotorcadeService.init(deps)
ElectionService.init(deps)
AdminService.init(deps)

-- Initial State & Settings Remotes
Remotes.getFunction("GetInitialState").OnServerInvoke = function(player)
    return {
        profile = DataStoreService.getProfile(player),
        ownedPasses = GamepassService.getOwnedMap(player),
        slotCounts = JobRoleService.getSlotCounts(),
        securityLevel = PresidentService.getSecurityLevel(),
        cabinet = CabinetService.getState(),
        decrees = PresidentService.getDecrees(),
        election = ElectionService.getState(),
        activeEvent = RoleplayEventService.getActiveEvent(),
        sweepProgress = PaspampresService.getSweepProgress(),
        isAdmin = AdminService.isAdmin(player),
    }
end

local RESTRICTED_LANDMARK_CLEARANCE = {
    PresidentialOffice = 4,
    CabinetMeetingRoom = 3,
    StateBanquetHall = 3,
    PressRoom = 2,
    Helipad = 4,
    MotorcadeGarage = 3,
    IstanaNegara = 2,
    IstanaMerdeka = 1,
}

Remotes.getFunction("FastTravelLandmark").OnServerInvoke = function(player, landmarkId)
    if not AntiExploitService.checkRateLimit(player, "FastTravel", 3, 0.5) then
        return { success = false, message = "Please wait before fast traveling again." }
    end
    if typeof(landmarkId) ~= "string" then
        return { success = false, message = "Invalid destination." }
    end

    local reqClearance = RESTRICTED_LANDMARK_CLEARANCE[landmarkId] or 0
    if JobRoleService.getClearanceLevel(player) < reqClearance then
        return {
            success = false,
            message = string.format(
                "Security Clearance L%d required for direct interior travel.",
                reqClearance
            ),
        }
    end

    for _, lm in ipairs(MapLocationsConfig.LANDMARKS) do
        if lm.id == landmarkId then
            local char = player.Character
            if char and char.PrimaryPart then
                AntiExploitService.markLegitimateTeleport(player, 4.0)
                char:PivotTo(CFrame.new(lm.position + Vector3.new(0, 4, 0)))
                return { success = true, message = "Arrived at " .. lm.name }
            end
            return { success = false, message = "Character not spawned yet." }
        end
    end
    return { success = false, message = "Landmark not found." }
end

Remotes.getFunction("GetLeaderboards").OnServerInvoke = function(_player)
    return DataStoreService.getLeaderboards()
end

Remotes.getFunction("UpdateSettings").OnServerInvoke = function(player, settingsPatch)
    local profile = DataStoreService.getProfile(player)
    if not profile or typeof(settingsPatch) ~= "table" then
        return { success = false }
    end
    if typeof(settingsPatch.soundVolume) == "number" then
        profile.settings.soundVolume = math.clamp(settingsPatch.soundVolume, 0, 1)
    end
    if typeof(settingsPatch.hudScale) == "number" then
        profile.settings.hudScale = math.clamp(settingsPatch.hudScale, 0.75, 1.25)
    end
    if settingsPatch.language == "ID" or settingsPatch.language == "EN" then
        profile.settings.language = settingsPatch.language
    end
    return { success = true, settings = profile.settings }
end

Remotes.getEvent("PlayRoleplayAnimation").OnServerEvent:Connect(function(player, animId)
    if typeof(animId) ~= "string" then
        return
    end
    if not AntiExploitService.checkRateLimit(player, "Anim", 6, 3) then
        return
    end
    Remotes.getEvent("AnimationBroadcast"):FireAllClients(player.UserId, animId)
end)

Players.PlayerAdded:Connect(function(player)
    JobRoleService.createLeaderstats(player)
    DataStoreService.loadProfile(player)
    GamepassService.loadPlayerPasses(player)
    RankXPService.applySkipTrainingIfOwned(player)

    player.CharacterAdded:Connect(function()
        task.wait(0.2)
        JobRoleService.equipRoleTools(player)
        UniformService.applyDefaultOrSaved(player)
        JobRoleService.spawnAtDepartment(player)
    end)

    JobRoleService.assignRole(player, "Citizen", true)
end)

Players.PlayerRemoving:Connect(function(player)
    JobRoleService.unloadPlayer(player)
    GamepassService.unloadPlayer(player)
    DataStoreService.unloadProfile(player)
end)

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        DataStoreService.saveProfile(player)
    end
end)
