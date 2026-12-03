--!strict
--[[
    SecurityWorldService.luau
    Binds CollectionService-tagged SecurityDoors, MetalDetectors, CCTVCameras,
    CheckpointBarriers, and CeremonialFlag poles in Workspace.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Network.Remotes)

local Service = {}
Service._deps = {} :: any
Service._doorBusy = {} :: { [Instance]: boolean }
Service._detectorCooldown = {} :: { [number]: number }
Service._checkpointStates = {} :: { [string]: boolean }
Service._pressCooldown = {} :: { [number]: number }

local function bindDoor(doorModel: Instance)
    local leaf = doorModel:FindFirstChild("DoorLeaf")
    local prompt = doorModel:FindFirstChildWhichIsA("ProximityPrompt", true)
    if not leaf or not leaf:IsA("BasePart") or not prompt then
        return
    end

    local closedCFrame = leaf.CFrame
    local clearanceReq = (doorModel:GetAttribute("Clearance") :: number?) or 0
    local isOpen = false

    prompt.Triggered:Connect(function(player)
        if Service._doorBusy[doorModel] then
            return
        end
        local playerClearance = Service._deps.JobRoleService.getClearanceLevel(player)
        if playerClearance < clearanceReq then
            Remotes.getEvent("NotifyPlayer"):FireClient(player, {
                title = "Access Denied",
                message = string.format("Security Clearance Level %d required.", clearanceReq),
                kind = "Warning",
            })
            return
        end

        Service._doorBusy[doorModel] = true
        isOpen = not isOpen
        local targetCFrame = if isOpen
            then closedCFrame * CFrame.new(leaf.Size.X * 0.9, 0, 0)
            else closedCFrame

        local tween = TweenService:Create(
            leaf,
            TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { CFrame = targetCFrame }
        )
        tween:Play()
        tween.Completed:Wait()
        Service._doorBusy[doorModel] = nil

        if isOpen then
            task.delay(5, function()
                if isOpen and not Service._doorBusy[doorModel] then
                    Service._doorBusy[doorModel] = true
                    isOpen = false
                    local closeTween = TweenService:Create(
                        leaf,
                        TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                        { CFrame = closedCFrame }
                    )
                    closeTween:Play()
                    closeTween.Completed:Wait()
                    Service._doorBusy[doorModel] = nil
                end
            end)
        end
    end)
end

local function bindMetalDetector(detectorModel: Instance)
    local zone = detectorModel:FindFirstChild("ScanZone")
    local led = detectorModel:FindFirstChild("StatusLED")
    if not zone or not zone:IsA("BasePart") then
        return
    end

    zone.Touched:Connect(function(hit)
        local char = hit.Parent
        local player = if char then Players:GetPlayerFromCharacter(char) else nil
        if not player then
            return
        end

        local now = os.clock()
        if
            Service._detectorCooldown[player.UserId]
            and now - Service._detectorCooldown[player.UserId] < 3
        then
            return
        end
        Service._detectorCooldown[player.UserId] = now

        local hasWeapon = false
        local backpack = player:FindFirstChildOfClass("Backpack")
        if backpack then
            for _, item in ipairs(backpack:GetChildren()) do
                if item:GetAttribute("IsWeapon") == true then
                    hasWeapon = true
                    break
                end
            end
        end
        if char then
            for _, item in ipairs(char:GetChildren()) do
                if item:GetAttribute("IsWeapon") == true then
                    hasWeapon = true
                    break
                end
            end
        end

        local clearance = Service._deps.JobRoleService.getClearanceLevel(player)
        local alarm = hasWeapon and clearance < 4

        if led and led:IsA("BasePart") then
            led.Color = if alarm then Color3.fromRGB(220, 38, 38) else Color3.fromRGB(22, 163, 74)
            task.delay(2, function()
                if led and led.Parent then
                    led.Color = Color3.fromRGB(56, 189, 248)
                end
            end)
        end

        Remotes.getEvent("MetalDetectorTriggered"):FireClient(player, { alarm = alarm })
        if alarm then
            for _, other in ipairs(Players:GetPlayers()) do
                local dept = other:GetAttribute("Department")
                if dept == "Security" or dept == "Police" then
                    Remotes.getEvent("NotifyPlayer"):FireClient(other, {
                        title = "METAL DETECTOR ALERT",
                        message = string.format(
                            "%s triggered weapon alarm at %s!",
                            player.Name,
                            detectorModel.Name
                        ),
                        kind = "Warning",
                    })
                end
            end
        end
    end)
end

function Service.init(deps: { JobRoleService: any, RankXPService: any?, PaspampresService: any? })
    Service._deps = deps

    for _, door in ipairs(CollectionService:GetTagged("SecurityDoor")) do
        bindDoor(door)
    end
    CollectionService:GetInstanceAddedSignal("SecurityDoor"):Connect(bindDoor)

    for _, detector in ipairs(CollectionService:GetTagged("MetalDetector")) do
        bindMetalDetector(detector)
    end
    CollectionService:GetInstanceAddedSignal("MetalDetector"):Connect(bindMetalDetector)

    for _, cp in ipairs(CollectionService:GetTagged("SecurityCheckpoint")) do
        Service._checkpointStates[cp.Name] = false
        local prompt = cp:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then
            prompt.Triggered:Connect(function(player)
                if not deps.JobRoleService.hasPermission(player, "CheckpointControl") then
                    Remotes.getEvent("NotifyPlayer"):FireClient(player, {
                        title = "Checkpoint Restricted",
                        message = "Only Paspampres, Polri, or TNI can operate checkpoint gates.",
                        kind = "Warning",
                    })
                    return
                end
                local nextState = not (Service._checkpointStates[cp.Name] == true)
                Service.setCheckpointGate(cp.Name, nextState)
                Remotes.getEvent("NotifyPlayer"):FireClient(player, {
                    title = cp.Name,
                    message = if nextState then "Checkpoint gate OPENED." else "Checkpoint gate CLOSED.",
                    kind = "Info",
                })
            end)
        end
    end

    for _, term in ipairs(CollectionService:GetTagged("WorldTerminal")) do
        local prompt = term:FindFirstChildWhichIsA("ProximityPrompt", true)
        local panelName = term:GetAttribute("PanelName") :: string?
        if prompt and panelName then
            prompt.Triggered:Connect(function(player)
                if panelName == "PressBriefing" then
                    local now = os.clock()
                    if
                        Service._pressCooldown[player.UserId]
                        and now - Service._pressCooldown[player.UserId] < 15
                    then
                        Remotes.getEvent("NotifyPlayer"):FireClient(player, {
                            title = "Podium Cooldown",
                            message = "Please wait 15 seconds before another briefing.",
                            kind = "Info",
                        })
                        return
                    end
                    Service._pressCooldown[player.UserId] = now
                    local role = deps.JobRoleService.getRoleDefinition(player)
                    if
                        role.department == "Media"
                        or role.department == "HighGovernment"
                        or role.department == "Political"
                    then
                        if deps.RankXPService then
                            deps.RankXPService.awardXP(player, 45, "Press / Public Briefing")
                        end
                        Remotes.getEvent("BroadcastAnnouncement"):FireAllClients({
                            title = "ISTANA PRESS BRIEFING",
                            message = string.format(
                                "%s (%s) is addressing the press at %s.",
                                player.Name,
                                role.name,
                                term.Name
                            ),
                        })
                    else
                        Remotes.getEvent("OpenPanel"):FireClient(player, "Elections")
                    end
                else
                    Remotes.getEvent("OpenPanel"):FireClient(player, panelName)
                end
            end)
        end
    end

    for _, sweepNode in ipairs(CollectionService:GetTagged("BuildingSweepBeacon")) do
        local prompt = sweepNode:FindFirstChildWhichIsA("ProximityPrompt", true)
        local zoneId = sweepNode:GetAttribute("ZoneId") :: string?
        if prompt and zoneId then
            prompt.Triggered:Connect(function(player)
                if deps.PaspampresService then
                    local res = deps.PaspampresService.completeSweepPoint(player, zoneId)
                    Remotes.getEvent("NotifyPlayer"):FireClient(player, {
                        title = "Palace Building Sweep",
                        message = res.message,
                        kind = if res.success then "Success" else "Warning",
                    })
                end
            end)
        end
    end

    Remotes.getFunction("GetCCTVCameras").OnServerInvoke = function(player)
        if not deps.JobRoleService.hasPermission(player, "AccessCCTV") then
            return {
                success = false,
                message = "CCTV access requires Security, Polri, TNI, or Presidential clearance.",
                cameras = {},
            }
        end

        local list = {}
        for _, cam in ipairs(CollectionService:GetTagged("CCTVCamera")) do
            local viewPart = cam:FindFirstChild("CameraView")
            if viewPart and viewPart:IsA("BasePart") then
                table.insert(list, {
                    id = cam.Name,
                    label = (cam:GetAttribute("Label") :: string?) or cam.Name,
                    cframe = viewPart.CFrame,
                })
            end
        end
        return { success = true, cameras = list }
    end
end

function Service.setCheckpointGate(gateName: string, openState: boolean): boolean
    for _, cp in ipairs(CollectionService:GetTagged("SecurityCheckpoint")) do
        if cp.Name == gateName then
            local boom = cp:FindFirstChild("BoomArm")
            if boom and boom:IsA("BasePart") then
                local baseCF = boom:GetAttribute("ClosedCFrame")
                if not baseCF then
                    boom:SetAttribute("ClosedCFrame", boom.CFrame)
                    baseCF = boom.CFrame
                end
                local target = if openState
                    then (baseCF :: CFrame) * CFrame.Angles(0, 0, math.rad(78))
                    else baseCF :: CFrame
                TweenService:Create(
                    boom,
                    TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    { CFrame = target }
                ):Play()
                Service._checkpointStates[gateName] = openState
                Remotes.getEvent("CheckpointStateChanged"):FireAllClients({
                    gateName = gateName,
                    isOpen = openState,
                })
                return true
            end
        end
    end
    return false
end

function Service.setCeremonialFlagRaised(raised: boolean)
    for _, pole in ipairs(CollectionService:GetTagged("CeremonialFlag")) do
        local topY = (pole:GetAttribute("TopY") :: number?) or 46
        local lowY = (pole:GetAttribute("LowY") :: number?) or 16
        local flag = pole:FindFirstChild("FlagCloth")
        local flagWhite = pole:FindFirstChild("FlagClothWhite")
        if flag and flag:IsA("BasePart") then
            local pos = flag.Position
            local targetY = if raised then topY else lowY
            TweenService:Create(
                flag,
                TweenInfo.new(4.0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                { Position = Vector3.new(pos.X, targetY, pos.Z) }
            ):Play()
            if flagWhite and flagWhite:IsA("BasePart") then
                TweenService:Create(
                    flagWhite,
                    TweenInfo.new(4.0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    { Position = Vector3.new(pos.X, targetY - 2.8, pos.Z) }
                ):Play()
            end
        end
    end
end

return Service
