--!strict
--[[
    run_tests.luau
    Lune-executable unit & integrity test suite validating all 34 roles,
    all rank tracks (Paspampres 11, Police 14, TNI 22, Civilian 8),
    all 8 Gamepasses, all 7 Vehicles, all 10 Roleplay Events, and utilities.
]]

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local function assertTrue(cond: boolean, msg: string)
    if not cond then
        error("[TEST FAIL] " .. msg, 2)
    end
end

-- Helper to load pure Shared Luau modules in Lune by providing Roblox globals
local function loadSharedModule(relPath: string): any
    local src = fs.readFile("src/ReplicatedStorage/Shared/" .. relPath)
    local env = {
        script = {
            Parent = {
                Parent = {
                    Types = {},
                },
            },
        },
        Color3 = roblox.Color3,
        Vector3 = roblox.Vector3,
        Vector2 = roblox.Vector2,
        CFrame = roblox.CFrame,
        math = math,
        string = string,
        table = table,
        os = os,
        ipairs = ipairs,
        pairs = pairs,
        tostring = tostring,
        tonumber = tonumber,
        typeof = typeof,
        pcall = pcall,
        require = function()
            return {}
        end,
    }
    local chunk, err = loadstring(src, relPath)
    assertTrue(chunk ~= nil, "Syntax/compile error in " .. relPath .. ": " .. tostring(err))
    setfenv(chunk :: any, env)
    return (chunk :: any)()
end

local RolesConfig = loadSharedModule("Config/RolesConfig.luau")
local RanksConfig = loadSharedModule("Config/RanksConfig.luau")
local GamepassesConfig = loadSharedModule("Config/GamepassesConfig.luau")
local VehiclesConfig = loadSharedModule("Config/VehiclesConfig.luau")
local RoleplayEventsConfig = loadSharedModule("Config/RoleplayEventsConfig.luau")
local EconomyConfig = loadSharedModule("Config/EconomyConfig.luau")
local MathUtil = loadSharedModule("Utils/MathUtil.luau")
local ValidationUtil = loadSharedModule("Utils/ValidationUtil.luau")

-- 1. Roles Hierarchy (34 roles)
assertTrue(#RolesConfig.ORDERED_IDS == 34, "Expected 34 roles, got " .. tostring(#RolesConfig.ORDERED_IDS))
assertTrue(RolesConfig.ROLES.President.maxSlots == 1, "President must be 1 slot")
assertTrue(RolesConfig.ROLES.VicePresident.maxSlots == 1, "VicePresident must be 1 slot")
assertTrue(RolesConfig.ROLES.PaspampresCommander.maxSlots == 1, "PaspampresCommander must be 1 slot")
assertTrue(RolesConfig.ROLES.Kapolri.maxSlots == 1, "Kapolri must be 1 slot")
assertTrue(RolesConfig.ROLES.PanglimaTNI.maxSlots == 1, "PanglimaTNI must be 1 slot")
assertTrue(
    RolesConfig.ROLES.President.baseSalary > RolesConfig.ROLES.VicePresident.baseSalary
        and RolesConfig.ROLES.VicePresident.baseSalary > RolesConfig.ROLES.CabinetMinister.baseSalary
        and RolesConfig.ROLES.CabinetMinister.baseSalary > RolesConfig.ROLES.Citizen.baseSalary,
    "Salary hierarchy must descend President > VP > Minister > Citizen"
)

-- 2. Rank Progressions
assertTrue(#RanksConfig.TRACKS.Paspampres == 11, "Paspampres must have 11 ranks")
assertTrue(#RanksConfig.TRACKS.Police == 14, "Police must have 14 ranks (Bripda..Jenderal)")
assertTrue(#RanksConfig.TRACKS.TNI == 22, "TNI must have 22 ranks")
assertTrue(#RanksConfig.TRACKS.Civilian == 8, "Civilian must have 8 tiers")

for trackName, list in pairs(RanksConfig.TRACKS) do
    local prevXp = -1
    for i, r in ipairs(list) do
        assertTrue(r.index == i, trackName .. " index mismatch")
        assertTrue(r.xpRequired > prevXp, trackName .. " XP must strictly increase")
        prevXp = r.xpRequired
    end
end

-- 3. Gamepasses (8 passes with exact prices)
assertTrue(#GamepassesConfig.ORDERED_KEYS == 8, "Expected 8 Gamepasses")
assertTrue(GamepassesConfig.PASSES.VIP_PASS.robuxPrice == 799, "VIP_PASS price mismatch")
assertTrue(GamepassesConfig.PASSES.FAST_XP_PASS.robuxPrice == 499, "FAST_XP_PASS price mismatch")
assertTrue(
    GamepassesConfig.PASSES.ELITE_PASPAMPRES_PASS.robuxPrice == 999,
    "ELITE_PASPAMPRES_PASS price mismatch"
)
assertTrue(
    GamepassesConfig.PASSES.CABINET_ACCESS_PASS.robuxPrice == 799,
    "CABINET_ACCESS_PASS price mismatch"
)
assertTrue(
    GamepassesConfig.PASSES.PRESIDENTIAL_CANDIDATE_PASS.robuxPrice == 1499,
    "PRESIDENTIAL_CANDIDATE_PASS price mismatch"
)
assertTrue(GamepassesConfig.PASSES.SKIP_TRAINING_PASS.robuxPrice == 699, "SKIP_TRAINING_PASS price mismatch")
assertTrue(GamepassesConfig.PASSES.MOTORCADE_PACK.robuxPrice == 899, "MOTORCADE_PACK price mismatch")
assertTrue(
    GamepassesConfig.PASSES.PREMIUM_GOVERNMENT_PASS.robuxPrice == 1999,
    "PREMIUM_GOVERNMENT_PASS price mismatch"
)

-- 4. Vehicles (7 classes) & Events (10 events)
assertTrue(#VehiclesConfig.ORDERED_IDS == 7, "Expected 7 vehicle classes")
assertTrue(#RoleplayEventsConfig.ORDERED_IDS == 10, "Expected 10 roleplay events")
assertTrue(#EconomyConfig.DAILY_REWARDS == 7, "Expected 7 daily reward days")

-- 5. Utilities
assertTrue(MathUtil.formatRupiah(15000000) == "Rp 15.000.000", "Rupiah formatting mismatch")
assertTrue(ValidationUtil.isNonEmptyString("  Merdeka  ", 20) == true, "ValidationUtil failed")
assertTrue(ValidationUtil.isNonEmptyString("   ", 20) == false, "ValidationUtil blank check failed")

print(
    "[TEST PASS] All 34 roles, 55 ranks across 4 tracks, 8 gamepasses, 7 vehicles, 10 events, and utilities verified!"
)
