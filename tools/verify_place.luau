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
local terminalCount, sweepCount, seatCount, lightCount, partCount = 0, 0, 0, 0, 0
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
    end
    if desc:IsA("Seat") then
        seatCount += 1
    elseif desc:IsA("PointLight") then
        lightCount += 1
    end
end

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
