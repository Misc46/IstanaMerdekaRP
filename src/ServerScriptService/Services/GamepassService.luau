--!strict
--[[
    GamepassService.luau
    Caches and verifies all 8 Roblox Gamepasses, handles live purchases,
    and exposes gameplay perk multipliers.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GamepassesConfig = require(Shared.Config.GamepassesConfig)
local Remotes = require(Shared.Network.Remotes)

local Service = {}
Service._owned = {} :: { [number]: { [string]: boolean } }
Service._studioOverrides = {} :: { [number]: { [string]: boolean } }

function Service.init()
    MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, wasPurchased)
        if not wasPurchased then
            return
        end
        for key, def in pairs(GamepassesConfig.PASSES) do
            if def.passId == passId and def.passId > 0 then
                if not Service._owned[player.UserId] then
                    Service._owned[player.UserId] = {}
                end
                Service._owned[player.UserId][key] = true
                Remotes.getEvent("NotifyPlayer"):FireClient(player, {
                    title = "Gamepass Activated",
                    message = def.name .. " is now active on your account!",
                    kind = "Success",
                })
            end
        end
    end)

    Remotes.getFunction("CheckGamepassRefresh").OnServerInvoke = function(player)
        Service.loadPlayerPasses(player)
        return Service.getOwnedMap(player)
    end
end

function Service.loadPlayerPasses(player: Player): { [string]: boolean }
    local map: { [string]: boolean } = {}
    for key, def in pairs(GamepassesConfig.PASSES) do
        local owned = false
        if def.passId > 0 then
            local ok, res = pcall(function()
                return MarketplaceService:UserOwnsGamePassAsync(player.UserId, def.passId)
            end)
            if ok and res == true then
                owned = true
            end
        end
        if RunService:IsStudio() and Service._studioOverrides[player.UserId] then
            if Service._studioOverrides[player.UserId][key] ~= nil then
                owned = Service._studioOverrides[player.UserId][key]
            end
        end
        map[key] = owned
    end
    Service._owned[player.UserId] = map
    return map
end

function Service.unloadPlayer(player: Player)
    Service._owned[player.UserId] = nil
end

function Service.hasPass(player: Player, passKey: string): boolean
    local map = Service._owned[player.UserId]
    if not map then
        return false
    end
    return map[passKey] == true
end

function Service.getOwnedMap(player: Player): { [string]: boolean }
    return Service._owned[player.UserId] or {}
end

function Service.grantStudioTestPass(player: Player, passKey: string, enabled: boolean)
    if not Service._studioOverrides[player.UserId] then
        Service._studioOverrides[player.UserId] = {}
    end
    Service._studioOverrides[player.UserId][passKey] = enabled
    if not Service._owned[player.UserId] then
        Service._owned[player.UserId] = {}
    end
    Service._owned[player.UserId][passKey] = enabled
end

function Service.getXPMultiplier(player: Player): number
    if Service.hasPass(player, "FAST_XP_PASS") then
        return 2.0
    end
    return 1.0
end

function Service.getSalaryMultiplier(player: Player): number
    local mult = 1.0
    if Service.hasPass(player, "VIP_PASS") then
        mult += 0.35
    end
    if Service.hasPass(player, "PREMIUM_GOVERNMENT_PASS") then
        mult += 0.50
    end
    return mult
end

function Service.canBypassDepartmentLock(player: Player, department: string): boolean
    if Service.hasPass(player, "PREMIUM_GOVERNMENT_PASS") then
        return true
    end
    if department == "HighGovernment" and Service.hasPass(player, "CABINET_ACCESS_PASS") then
        return true
    end
    return false
end

return Service
