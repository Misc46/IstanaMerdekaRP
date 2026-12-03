--!strict
--[[
    verify_place.luau
    Automated binary verification of dist/IstanaMerdekaRP.rbxl.
]]

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local bytes = fs.readFile("dist/IstanaMerdekaRP.rbxl")
local game = roblox.deserializePlace(bytes)

local function assertTrue(cond: boolean, msg: string)
    if not cond then
        error("[VERIFY FAIL] " .. msg, 2)
    end
end

local sss = game:GetService("ServerScriptService")
assertTrue(sss:FindFirstChild("Bootstrap") ~= nil, "Missing ServerScriptService.Bootstrap")

local rs = game:GetService("ReplicatedStorage")
local shared = rs:FindFirstChild("Shared")
assertTrue(shared ~= nil, "Missing ReplicatedStorage.Shared")

local rf = game:GetService("ReplicatedFirst")
assertTrue(rf:FindFirstChild("LoadingScreen") ~= nil, "Missing ReplicatedFirst.LoadingScreen")

local sp = game:GetService("StarterPlayer")
local sps = sp:FindFirstChild("StarterPlayerScripts")
assertTrue(sps ~= nil and sps:FindFirstChild("ClientBootstrap") ~= nil, "Missing ClientBootstrap")

local teams = game:GetService("Teams")
assertTrue(#teams:GetChildren() == 7, "Expected 7 Department Teams, got " .. tostring(#teams:GetChildren()))

local vehicles = game:GetService("ServerStorage"):FindFirstChild("Vehicles")
assertTrue(vehicles ~= nil, "Missing ServerStorage.Vehicles")
local expectedVehicles = {
    "PresidentialMercedesSClass",
    "PresidentialLimousine",
    "ToyotaAlphardVVIP",
    "PaspampresSUV",
    "PoliceEscortCar",
    "MilitaryVehicle",
    "MotorcycleEscortUnit",
}
for _, vName in ipairs(expectedVehicles) do
    local vm = vehicles:FindFirstChild(vName)
    assertTrue(vm ~= nil, "Missing vehicle: " .. vName)
    assertTrue(vm:FindFirstChildWhichIsA("VehicleSeat", true) ~= nil, "Missing VehicleSeat in " .. vName)
end

local map = game:GetService("Workspace"):FindFirstChild("Map")
assertTrue(map ~= nil, "Missing Workspace.Map")
for _, modelName in ipairs({
    "IstanaMerdekaComplex",
    "IstanaNegaraComplex",
    "CentralJakarta_RoadsAndMonas",
    "CentralJakarta_Districts",
}) do
    assertTrue(map:FindFirstChild(modelName) ~= nil, "Missing map model: " .. modelName)
end

-- Count tagged security assemblies & interactive furnishings
local doorCount, detectorCount, cctvCount, cpCount = 0, 0, 0, 0
local terminalCount, sweepCount, seatCount, lightCount, partCount, originParts = 0, 0, 0, 0, 0, 0
local yPlanes = {}
for _, desc in ipairs(map:GetDescendants()) do
    if desc:HasTag("SecurityDoor") then
        doorCount += 1
    elseif desc:HasTag("MetalDetector") then
        detectorCount += 1
    elseif desc:HasTag("CCTVCamera") then
        cctvCount += 1
    elseif desc:HasTag("SecurityCheckpoint") then
        cpCount += 1
    elseif desc:HasTag("WorldTerminal") then
        terminalCount += 1
    elseif desc:HasTag("BuildingSweepBeacon") then
        sweepCount += 1
    end
    if desc:IsA("BasePart") then
        partCount += 1
        local cfPos = desc.CFrame.Position
        if math.abs(cfPos.X) < 0.01 and math.abs(cfPos.Y) < 0.01 and math.abs(cfPos.Z) < 0.01 then
            originParts += 1
        end
        if desc.Size.X >= 8 and desc.Size.Z >= 8 and desc.Transparency < 1 then
            local topY = math.floor((cfPos.Y + desc.Size.Y / 2) * 100 + 0.5) / 100
            yPlanes[topY] = yPlanes[topY] or {}
            table.insert(yPlanes[topY], desc)
        end
    end
    if desc:IsA("Seat") then
        seatCount += 1
    elseif desc:IsA("PointLight") then
        lightCount += 1
    end
end

local zFightingCount = 0
local function worldExtentsXZ(part: any): (number, number)
    local cf = part.CFrame
    local sx, sy, sz = part.Size.X, part.Size.Y, part.Size.Z
    local ex = math.abs(cf.RightVector.X) * sx + math.abs(cf.UpVector.X) * sy + math.abs(cf.LookVector.X) * sz
    local ez = math.abs(cf.RightVector.Z) * sx + math.abs(cf.UpVector.Z) * sy + math.abs(cf.LookVector.Z) * sz
    return ex, ez
end

for y, list in pairs(yPlanes) do
    if #list > 1 then
        for i = 1, #list do
            for j = i + 1, #list do
                local a, b = list[i], list[j]
                local ap, bp = a.CFrame.Position, b.CFrame.Position
                local ax, az = worldExtentsXZ(a)
                local bx, bz = worldExtentsXZ(b)
                local ax1, ax2 = ap.X - ax / 2, ap.X + ax / 2
                local az1, az2 = ap.Z - az / 2, ap.Z + az / 2
                local bx1, bx2 = bp.X - bx / 2, bp.X + bx / 2
                local bz1, bz2 = bp.Z - bz / 2, bp.Z + bz / 2
                if ax1 < bx2 - 0.1 and ax2 > bx1 + 0.1 and az1 < bz2 - 0.1 and az2 > bz1 + 0.1 then
                    zFightingCount += 1
                    print(string.format("[Z-FIGHT WARNING] Y=%.2f: %s vs %s", y, a.Name, b.Name))
                end
            end
        end
    end
end

assertTrue(originParts == 0, "Found parts stuck at (0,0,0): " .. tostring(originParts))
assertTrue(zFightingCount == 0, "Found coplanar horizontal Z-fighting overlaps: " .. tostring(zFightingCount))
assertTrue(partCount >= 1200, "Expected rich world (>= 1200 BaseParts), got " .. tostring(partCount))
assertTrue(doorCount >= 20, "Expected >= 20 SecurityDoors, got " .. tostring(doorCount))
assertTrue(detectorCount >= 8, "Expected >= 8 MetalDetectors, got " .. tostring(detectorCount))
assertTrue(cctvCount >= 10, "Expected >= 10 CCTVCameras, got " .. tostring(cctvCount))
assertTrue(cpCount >= 4, "Expected >= 4 SecurityCheckpoints, got " .. tostring(cpCount))
assertTrue(terminalCount >= 6, "Expected >= 6 WorldTerminals, got " .. tostring(terminalCount))
assertTrue(sweepCount == 6, "Expected 6 BuildingSweepBeacons, got " .. tostring(sweepCount))
assertTrue(seatCount >= 20, "Expected >= 20 Seats, got " .. tostring(seatCount))
assertTrue(lightCount >= 10, "Expected >= 10 PointLights, got " .. tostring(lightCount))

print(
    string.format(
        "[VERIFY PASS] dist/IstanaMerdekaRP.rbxl verified! Parts=%d Doors=%d Detectors=%d CCTV=%d Checkpoints=%d Terminals=%d Sweeps=%d Seats=%d Lights=%d Vehicles=%d Teams=%d",
        partCount,
        doorCount,
        detectorCount,
        cctvCount,
        cpCount,
        terminalCount,
        sweepCount,
        seatCount,
        lightCount,
        #expectedVehicles,
        #teams:GetChildren()
    )
)
