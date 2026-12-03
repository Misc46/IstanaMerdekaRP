--!strict
--[[
    VehicleMotorcadeService.luau
    Spawns all 7 Indonesian vehicle classes from ServerStorage.Vehicles,
    powers smooth VehicleSeat propulsion, sirens, and coordinates Motorcade formations & routes.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local MapLocationsConfig = require(Shared.Config.MapLocationsConfig)
local VehiclesConfig = require(Shared.Config.VehiclesConfig)
local Remotes = require(Shared.Network.Remotes)

local Service = {}
Service._deps = {} :: any
Service._activeVehicles = {} :: { [number]: Model }
Service._motorcade = {
    active = false,
    commanderName = "",
    routeId = "IstanaToMonas",
    sirenMode = "ESCORT",
    unitCount = 0,
}

local function getVehicleContainer(): Folder
    local folder = Workspace:FindFirstChild("ActiveVehicles")
    if folder and folder:IsA("Folder") then
        return folder
    end
    local f = Instance.new("Folder")
    f.Name = "ActiveVehicles"
    f.Parent = Workspace
    return f
end

local function attachDrivetrain(model: Model, def: any)
    local seat = model:FindFirstChildWhichIsA("VehicleSeat", true)
    if not seat or not seat:IsA("VehicleSeat") then
        return
    end

    local attachment = Instance.new("Attachment")
    attachment.Name = "DriveAttachment"
    attachment.Parent = seat

    local linVel = Instance.new("LinearVelocity")
    linVel.Attachment0 = attachment
    linVel.MaxForce = 95000
    linVel.RelativeTo = Enum.ActuatorRelativeTo.Attachment0
    linVel.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
    linVel.PrimaryTangentAxis = Vector3.new(1, 0, 0)
    linVel.SecondaryTangentAxis = Vector3.new(0, 0, 1)
    linVel.PlaneVelocity = Vector2.zero
    linVel.Parent = seat

    local angVel = Instance.new("AngularVelocity")
    angVel.Attachment0 = attachment
    angVel.MaxTorque = 85000
    angVel.RelativeTo = Enum.ActuatorRelativeTo.Attachment0
    angVel.AngularVelocity = Vector3.zero
    angVel.Parent = seat

    local currentSpeed = 0
    local conn: RBXScriptConnection
    conn = RunService.Heartbeat:Connect(function(dt)
        if not model.Parent or not seat.Parent then
            conn:Disconnect()
            return
        end

        local throttle = seat.ThrottleFloat
        local steer = seat.SteerFloat
        local targetSpeed = throttle * def.maxSpeed
        if throttle == 0 then
            currentSpeed = currentSpeed * math.max(0, 1 - dt * 3.5)
        else
            currentSpeed = math.clamp(
                currentSpeed + math.sign(targetSpeed - currentSpeed) * def.acceleration * dt,
                -def.maxSpeed * 0.45,
                def.maxSpeed
            )
        end

        linVel.PlaneVelocity = Vector2.new(0, -currentSpeed)
        local speedFactor = math.clamp(math.abs(currentSpeed) / 16, 0.25, 1)
        local turnDir = if currentSpeed >= -0.5 then -steer else steer
        angVel.AngularVelocity = Vector3.new(0, turnDir * def.turnRate * speedFactor, 0)
    end)
end

local function canPlayerSpawnVehicle(player: Player, def: any): (boolean, string)
    local role = Service._deps.JobRoleService.getRoleDefinition(player)
    if def.requiredGamepass and not Service._deps.GamepassService.hasPass(player, def.requiredGamepass) then
        return false, "Requires Gamepass: " .. def.requiredGamepass
    end
    if def.allowedRoles then
        local found = false
        for _, r in ipairs(def.allowedRoles) do
            if r == role.id then
                found = true
                break
            end
        end
        if not found then
            return false, "Restricted to Presidential / Driver / Commander roles."
        end
    else
        local deptOk = false
        for _, d in ipairs(def.allowedDepartments) do
            if d == role.department then
                deptOk = true
                break
            end
        end
        if not deptOk and not Service._deps.GamepassService.hasPass(player, "MOTORCADE_PACK") then
            return false, "Vehicle not authorized for your department."
        end
    end
    return true, "OK"
end

function Service.init(deps: {
    JobRoleService: any,
    GamepassService: any,
    AntiExploitService: any,
})
    Service._deps = deps

    Remotes.getFunction("SpawnVehicle").OnServerInvoke = function(player, vehicleId)
        if not deps.AntiExploitService.checkRateLimit(player, "SpawnVehicle", 3, 0.5) then
            return { success = false, message = "Please wait before spawning another vehicle." }
        end
        if typeof(vehicleId) ~= "string" then
            return { success = false, message = "Invalid vehicle ID." }
        end
        local def = VehiclesConfig.VEHICLES[vehicleId]
        if not def then
            return { success = false, message = "Vehicle not found." }
        end

        local ok, reason = canPlayerSpawnVehicle(player, def)
        if not ok then
            return { success = false, message = reason }
        end

        local vehiclesFolder = ServerStorage:FindFirstChild("Vehicles")
        local template = if vehiclesFolder then vehiclesFolder:FindFirstChild(vehicleId) else nil
        if not template or not template:IsA("Model") then
            return { success = false, message = "Vehicle template missing in ServerStorage.Vehicles." }
        end

        if Service._activeVehicles[player.UserId] then
            Service._activeVehicles[player.UserId]:Destroy()
            Service._activeVehicles[player.UserId] = nil
        end

        local clone = template:Clone()
        clone.Name = vehicleId .. "_" .. player.Name
        clone:SetAttribute("OwnerUserId", player.UserId)
        clone:SetAttribute("VehicleId", vehicleId)
        clone:SetAttribute("SirenMode", "OFF")

        local bays = CollectionService:GetTagged(def.spawnBayTag)
        local spawnCF = CFrame.new(135, 5, -30)
        if #bays > 0 and bays[1]:IsA("BasePart") then
            spawnCF = (bays[1] :: BasePart).CFrame + Vector3.new(0, 3.5, 0)
        end

        clone:PivotTo(spawnCF)
        clone.Parent = getVehicleContainer()
        attachDrivetrain(clone, def)
        Service._activeVehicles[player.UserId] = clone

        return { success = true, message = "Spawned " .. def.name }
    end

    Remotes.getFunction("DespawnVehicle").OnServerInvoke = function(player)
        if Service._activeVehicles[player.UserId] then
            Service._activeVehicles[player.UserId]:Destroy()
            Service._activeVehicles[player.UserId] = nil
            return { success = true, message = "Vehicle despawned." }
        end
        return { success = false, message = "No active vehicle." }
    end

    Remotes.getFunction("ToggleVehicleSiren").OnServerInvoke = function(player, mode)
        local vehicle = Service._activeVehicles[player.UserId]
        if not vehicle then
            return { success = false, message = "No active vehicle." }
        end
        local modeStr = if typeof(mode) == "string" then mode else "OFF"
        vehicle:SetAttribute("SirenMode", modeStr)
        Remotes.getEvent("VehicleSirenChanged"):FireAllClients({
            vehicle = vehicle,
            mode = modeStr,
        })
        return { success = true, message = "Siren: " .. modeStr }
    end

    Remotes.getFunction("MotorcadeAction").OnServerInvoke = function(player, action, routeId)
        if not deps.JobRoleService.hasPermission(player, "CommandMotorcade") then
            return {
                success = false,
                message = "Only President, Paspampres Commander, Kapolri, or Presidential Driver can command Motorcades.",
            }
        end

        if action == "Assemble" then
            local selectedRoute = MapLocationsConfig.MOTORCADE_ROUTES[1]
            if typeof(routeId) == "string" then
                for _, r in ipairs(MapLocationsConfig.MOTORCADE_ROUTES) do
                    if r.id == routeId then
                        selectedRoute = r
                        break
                    end
                end
            end

            local count = 0
            local anchorCF = CFrame.new(135, 5, 15)
            local orderedVehicles: { { model: Model, priority: number } } = {}
            for _, model in pairs(Service._activeVehicles) do
                local vid = model:GetAttribute("VehicleId") :: string?
                local vdef = if vid then VehiclesConfig.VEHICLES[vid] else nil
                local prio = if vdef then vdef.motorcadeSlotPriority else 4
                table.insert(orderedVehicles, { model = model, priority = prio })
            end
            table.sort(orderedVehicles, function(a, b)
                return a.priority < b.priority
            end)

            for idx, item in ipairs(orderedVehicles) do
                if idx > GameConfig.MAX_MOTORCADE_VEHICLES then
                    break
                end
                count += 1
                item.model:PivotTo(anchorCF * CFrame.new(0, 0, (idx - 1) * 20))
                item.model:SetAttribute("SirenMode", "ESCORT")
            end

            Service._motorcade = {
                active = true,
                commanderName = player.Name,
                routeId = selectedRoute.id,
                sirenMode = "ESCORT",
                unitCount = count,
            }
            Remotes.getEvent("MotorcadeStateUpdated"):FireAllClients(Service._motorcade)
            Remotes.getEvent("RoadClearingAlert"):FireAllClients({
                routeName = selectedRoute.name,
                waypoints = selectedRoute.waypoints,
                commander = player.Name,
            })
            return {
                success = true,
                message = string.format("Motorcade assembled (%d units) on %s.", count, selectedRoute.name),
            }
        elseif action == "Disband" then
            Service._motorcade.active = false
            Service._motorcade.unitCount = 0
            Remotes.getEvent("MotorcadeStateUpdated"):FireAllClients(Service._motorcade)
            return { success = true, message = "Motorcade disbanded." }
        end

        return { success = false, message = "Unknown motorcade action." }
    end

    Players.PlayerRemoving:Connect(function(player)
        if Service._activeVehicles[player.UserId] then
            Service._activeVehicles[player.UserId]:Destroy()
            Service._activeVehicles[player.UserId] = nil
        end
    end)
end

return Service
