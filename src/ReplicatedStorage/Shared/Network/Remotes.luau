--!strict
--[[
    Remotes.luau
    Centralized RemoteEvent & RemoteFunction registry in ReplicatedStorage.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

local REMOTE_EVENTS = {
    -- Core State & Notifications
    "NotifyPlayer",
    "BroadcastAnnouncement",
    "SecurityAlertChanged",
    "ProfileSynced",
    "SlotCountsUpdated",
    "OpenPanel",
    -- Uniforms & Animations
    "PlayRoleplayAnimation",
    "AnimationBroadcast",
    -- President & Cabinet
    "PresidentialDecreeIssued",
    "CabinetStateUpdated",
    "NationalAwardGranted",
    -- Paspampres & Security World
    "EscortFormationUpdated",
    "BuildingSweepUpdated",
    "MetalDetectorTriggered",
    "CheckpointStateChanged",
    -- Vehicles & Motorcade
    "VehicleSirenChanged",
    "MotorcadeStateUpdated",
    "RoadClearingAlert",
    -- Roleplay Events & Elections
    "RoleplayEventUpdated",
    "ElectionStateUpdated",
    "CampaignSpeechBroadcast",
}

local REMOTE_FUNCTIONS = {
    -- Profile, Jobs, Economy, Passes
    "GetInitialState",
    "SelectRole",
    "ClaimDailyReward",
    "ApplyUniformVariant",
    "GetLeaderboards",
    "UpdateSettings",
    "CheckGamepassRefresh",
    "FastTravelLandmark",
    -- President
    "PresidentAppointRole",
    "PresidentFireMinister",
    "PresidentIssueDecree",
    "PresidentReviewProposal",
    "PresidentSetSecurityLevel",
    "PresidentGrantAward",
    "PresidentStartEvent",
    -- Cabinet
    "CabinetSubmitProposal",
    "CabinetCompleteTask",
    -- Paspampres & World Security
    "PaspampresToggleEscort",
    "PaspampresToggleWeaponAuth",
    "PaspampresCompleteSweepPoint",
    "PaspampresControlGate",
    "GetCCTVCameras",
    -- Vehicles & Motorcade
    "SpawnVehicle",
    "DespawnVehicle",
    "ToggleVehicleSiren",
    "MotorcadeAction",
    -- Elections
    "ElectionRegisterCandidate",
    "ElectionGiveSpeech",
    "ElectionCastVote",
    -- Admin
    "AdminExecuteCommand",
}

function Remotes.initServer(): Folder
    local folder = ReplicatedStorage:FindFirstChild("Remotes")
    if folder and folder:IsA("Folder") then
        return folder
    end

    local newFolder = Instance.new("Folder")
    newFolder.Name = "Remotes"
    newFolder.Parent = ReplicatedStorage

    for _, name in ipairs(REMOTE_EVENTS) do
        local ev = Instance.new("RemoteEvent")
        ev.Name = name
        ev.Parent = newFolder
    end

    for _, name in ipairs(REMOTE_FUNCTIONS) do
        local fn = Instance.new("RemoteFunction")
        fn.Name = name
        fn.Parent = newFolder
    end

    return newFolder
end

function Remotes.getFolder(): Folder
    return ReplicatedStorage:WaitForChild("Remotes") :: Folder
end

function Remotes.getEvent(name: string): RemoteEvent
    return Remotes.getFolder():WaitForChild(name) :: RemoteEvent
end

function Remotes.getFunction(name: string): RemoteFunction
    return Remotes.getFolder():WaitForChild(name) :: RemoteFunction
end

return Remotes
