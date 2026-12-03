--!strict
--[[
    build_world.luau
    Reads build/base.rbxl, configures tropical Jakarta Lighting, Teams,
    Central Jakarta buildings, interiors, and 7 drivable vehicles, and writes dist/IstanaMerdekaRP.rbxl.
]]

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local IstanaMerdekaBuilder = require("./map_modules/IstanaMerdekaBuilder")
local IstanaNegaraBuilder = require("./map_modules/IstanaNegaraBuilder")
local LandmarksBuilder = require("./map_modules/LandmarksBuilder")
local GovernmentDistrictBuilder = require("./map_modules/GovernmentDistrictBuilder")
local VehiclesBuilder = require("./map_modules/VehiclesBuilder")

local baseBytes = fs.readFile("build/base.rbxl")
local game = roblox.deserializePlace(baseBytes)

local workspace = game:GetService("Workspace")
local mapFolder = workspace:FindFirstChild("Map")
if not mapFolder then
    mapFolder = roblox.Instance.new("Folder")
    mapFolder.Name = "Map"
    mapFolder.Parent = workspace
end

local serverStorage = game:GetService("ServerStorage")
local vehiclesFolder = serverStorage:FindFirstChild("Vehicles")
if not vehiclesFolder then
    vehiclesFolder = roblox.Instance.new("Folder")
    vehiclesFolder.Name = "Vehicles"
    vehiclesFolder.Parent = serverStorage
end

-- Populate Teams for all 7 Departments
local teamsService = game:GetService("Teams")
local departmentTeams = {
    { name = "High Government", color = roblox.BrickColor.new("Deep orange") },
    { name = "Paspampres", color = roblox.BrickColor.new("Crimson") },
    { name = "Polri", color = roblox.BrickColor.new("Reddish brown") },
    { name = "TNI", color = roblox.BrickColor.new("Earth green") },
    { name = "Political & Regional", color = roblox.BrickColor.new("Bright blue") },
    { name = "Press & Media", color = roblox.BrickColor.new("Royal purple") },
    { name = "Public & Citizens", color = roblox.BrickColor.new("Medium stone grey") },
}
for _, td in ipairs(departmentTeams) do
    local t = roblox.Instance.new("Team")
    t.Name = td.name
    t.TeamColor = td.color
    t.AutoAssignable = (td.name == "Public & Citizens")
    t.Parent = teamsService
end

-- Configure Tropical Jakarta Daylight Lighting
local lighting = game:GetService("Lighting")
lighting.Brightness = 1.75
lighting.ClockTime = 9.5

local sky = roblox.Instance.new("Sky")
sky.SunAngularSize = 16
sky.MoonAngularSize = 11
sky.Parent = lighting

local atmo = roblox.Instance.new("Atmosphere")
atmo.Density = 0.22
atmo.Offset = 0.12
atmo.Color = roblox.Color3.fromRGB(220, 232, 248)
atmo.Glare = 0.15
atmo.Haze = 1.0
atmo.Parent = lighting

local bloom = roblox.Instance.new("BloomEffect")
bloom.Intensity = 0.08
bloom.Size = 14
bloom.Threshold = 1.65
bloom.Parent = lighting

local cc = roblox.Instance.new("ColorCorrectionEffect")
cc.Saturation = 0.06
cc.Contrast = 0.04
cc.Parent = lighting

local sunRays = roblox.Instance.new("SunRaysEffect")
sunRays.Intensity = 0.08
sunRays.Spread = 0.55
sunRays.Parent = lighting

-- Build Map & Vehicles
LandmarksBuilder.build(mapFolder)
IstanaMerdekaBuilder.build(mapFolder)
IstanaNegaraBuilder.build(mapFolder)
GovernmentDistrictBuilder.build(mapFolder)
VehiclesBuilder.buildAll(vehiclesFolder)

local outBytes = roblox.serializePlace(game)
fs.writeFile("dist/IstanaMerdekaRP.rbxl", outBytes)
print(string.format("[build_world] Built dist/IstanaMerdekaRP.rbxl (%d bytes)", #outBytes))
