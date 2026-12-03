--!strict
--[[
    build_world.luau
    Reads build/base.rbxl, installs ForgeGUI PBR MaterialVariants, sets Jakarta Skybox &
    Future atmospheric Lighting, creates Teams, builds detailed Central Jakarta architecture
    & interiors + 7 drivable vehicles, and writes dist/IstanaMerdekaRP.rbxl.
]]

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local PBRKit = require("./map_modules/PBRKit")
local IstanaMerdekaBuilder = require("./map_modules/IstanaMerdekaBuilder")
local IstanaNegaraBuilder = require("./map_modules/IstanaNegaraBuilder")
local LandmarksBuilder = require("./map_modules/LandmarksBuilder")
local GovernmentDistrictBuilder = require("./map_modules/GovernmentDistrictBuilder")
local VehiclesBuilder = require("./map_modules/VehiclesBuilder")

local baseBytes = fs.readFile("build/base.rbxl")
local game = roblox.deserializePlace(baseBytes)

-- 1. Apply ForgeGUI PBR MaterialVariants into MaterialService
PBRKit.apply(game)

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

-- 2. Populate Teams for all 7 Departments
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

-- 3. Configure Tropical Jakarta Capital Lighting, Skybox & Depth Atmosphere
local lighting = game:GetService("Lighting")
lighting.Brightness = 2.0
lighting.ClockTime = 14.4
lighting.GeographicLatitude = 18.0
lighting.EnvironmentDiffuseScale = 0.85
lighting.EnvironmentSpecularScale = 1.0
lighting.Ambient = roblox.Color3.fromRGB(110, 122, 138)
lighting.OutdoorAmbient = roblox.Color3.fromRGB(128, 140, 152)

local sky = roblox.Instance.new("Sky")
sky.Name = "JakartaSky"
sky.SkyboxFt = "rbxassetid://82012853184321"
sky.SkyboxBk = "rbxassetid://109608608732603"
sky.SkyboxLf = "rbxassetid://108148686390874"
sky.SkyboxRt = "rbxassetid://135267815856936"
sky.SkyboxUp = "rbxassetid://73224498513964"
sky.SkyboxDn = "rbxassetid://79563787999759"
sky.SunAngularSize = 14
sky.MoonAngularSize = 10
sky.Parent = lighting

local atmo = roblox.Instance.new("Atmosphere")
atmo.Name = "JakartaAtmosphere"
atmo.Density = 0.28
atmo.Offset = 0.08
atmo.Color = roblox.Color3.fromRGB(214, 226, 240)
atmo.Decay = roblox.Color3.fromRGB(190, 206, 226)
atmo.Glare = 0.24
atmo.Haze = 2.2
atmo.Parent = lighting

local bloom = roblox.Instance.new("BloomEffect")
bloom.Name = "JakartaBloom"
bloom.Intensity = 0.12
bloom.Size = 16
bloom.Threshold = 1.38
bloom.Parent = lighting

local cc = roblox.Instance.new("ColorCorrectionEffect")
cc.Name = "JakartaColor"
cc.Saturation = 0.06
cc.Contrast = 0.05
cc.TintColor = roblox.Color3.fromRGB(252, 250, 246)
cc.Parent = lighting

local sunRays = roblox.Instance.new("SunRaysEffect")
sunRays.Name = "JakartaSunRays"
sunRays.Intensity = 0.06
sunRays.Spread = 0.55
sunRays.Parent = lighting

local dof = roblox.Instance.new("DepthOfFieldEffect")
dof.Name = "JakartaDepth"
dof.Enabled = true
dof.FarIntensity = 0.14
dof.FocusDistance = 55
dof.InFocusRadius = 115
dof.NearIntensity = 0
dof.Parent = lighting

-- 4. Build Map & Vehicles
LandmarksBuilder.build(mapFolder)
IstanaMerdekaBuilder.build(mapFolder)
IstanaNegaraBuilder.build(mapFolder)
GovernmentDistrictBuilder.build(mapFolder)
VehiclesBuilder.buildAll(vehiclesFolder)

local outBytes = roblox.serializePlace(game)
fs.writeFile("dist/IstanaMerdekaRP.rbxl", outBytes)
print(string.format("[build_world] Built dist/IstanaMerdekaRP.rbxl (%d bytes)", #outBytes))
