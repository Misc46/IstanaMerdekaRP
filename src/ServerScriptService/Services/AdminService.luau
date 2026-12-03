--!strict
--[[
    AdminService.luau
    Permission-tiered admin commands via chat (/setrole, /setrank, /addxp, /addmoney,
    /setdefcon, /startevent, /startelection, /announce, /unlockstudio) and RemoteFunction.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local GamepassesConfig = require(Shared.Config.GamepassesConfig)
local Remotes = require(Shared.Network.Remotes)

local Service = {}
Service._deps = {} :: any

function Service.isAdmin(player: Player): boolean
    if RunService:IsStudio() and GameConfig.STUDIO_TEST_MODE then
        return true
    end
    return GameConfig.ADMIN_USER_IDS[player.UserId] == true
end

local function findPlayerByPrefix(prefix: string): Player?
    local lower = string.lower(prefix)
    if lower == "me" then
        return nil
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if string.sub(string.lower(p.Name), 1, #lower) == lower then
            return p
        end
    end
    return nil
end

function Service.executeCommand(player: Player, raw: string): { success: boolean, message: string }
    if not Service.isAdmin(player) then
        return { success = false, message = "Unauthorized." }
    end

    local args = string.split(raw, " ")
    local cmd = string.lower(args[1] or "")

    if cmd == "/setrole" and args[2] and args[3] then
        local target = if string.lower(args[2]) == "me" then player else findPlayerByPrefix(args[2])
        if not target then
            return { success = false, message = "Target not found." }
        end
        return Service._deps.JobRoleService.assignRole(target, args[3], true)
    elseif cmd == "/setrank" and args[2] and args[3] and args[4] then
        local target = if string.lower(args[2]) == "me" then player else findPlayerByPrefix(args[2])
        local idx = tonumber(args[4])
        if not target or not idx then
            return { success = false, message = "Usage: /setrank <player|me> <Track> <Index>" }
        end
        Service._deps.RankXPService.setRankIndex(target, args[3], idx)
        return { success = true, message = "Updated rank." }
    elseif cmd == "/addxp" and args[2] and args[3] then
        local target = if string.lower(args[2]) == "me" then player else findPlayerByPrefix(args[2])
        local amt = tonumber(args[3])
        if not target or not amt then
            return { success = false, message = "Usage: /addxp <player|me> <amount>" }
        end
        Service._deps.RankXPService.awardXP(target, amt, "Admin Grant")
        return { success = true, message = "Granted XP." }
    elseif cmd == "/addmoney" and args[2] and args[3] then
        local target = if string.lower(args[2]) == "me" then player else findPlayerByPrefix(args[2])
        local amt = tonumber(args[3])
        if not target or not amt then
            return { success = false, message = "Usage: /addmoney <player|me> <amount>" }
        end
        Service._deps.EconomyService.addRupiah(target, amt, "Admin Grant")
        return { success = true, message = "Granted Rupiah." }
    elseif cmd == "/setdefcon" and args[2] then
        local lvl = string.upper(args[2])
        if not (GameConfig.SECURITY_LEVELS :: any)[lvl] then
            return { success = false, message = "Valid levels: SIAGA_4..SIAGA_1" }
        end
        return Service._deps.PresidentService.setSecurityLevel(lvl :: any, player.Name)
    elseif cmd == "/startevent" and args[2] then
        return Service._deps.RoleplayEventService.startEvent(player, args[2])
    elseif cmd == "/startelection" then
        Service._deps.ElectionService.advancePhase()
        return { success = true, message = "Advanced election phase." }
    elseif cmd == "/announce" then
        local msg = table.concat(args, " ", 2)
        Remotes.getEvent("BroadcastAnnouncement"):FireAllClients({
            title = "ADMIN ANNOUNCEMENT",
            message = msg,
        })
        return { success = true, message = "Broadcast sent." }
    elseif cmd == "/unlockstudio" and RunService:IsStudio() then
        for _, key in ipairs(GamepassesConfig.ORDERED_KEYS) do
            Service._deps.GamepassService.grantStudioTestPass(player, key, true)
        end
        return { success = true, message = "All 8 Gamepasses enabled in Studio test mode." }
    end

    return { success = false, message = "Unknown command." }
end

function Service.init(deps: any)
    Service._deps = deps

    Remotes.getFunction("AdminExecuteCommand").OnServerInvoke = function(player, raw)
        if typeof(raw) ~= "string" then
            return { success = false, message = "Invalid command." }
        end
        return Service.executeCommand(player, raw)
    end

    Players.PlayerAdded:Connect(function(player)
        player.Chatted:Connect(function(msg)
            if string.sub(msg, 1, 1) == "/" then
                Service.executeCommand(player, msg)
            end
        end)
    end)
end

return Service
