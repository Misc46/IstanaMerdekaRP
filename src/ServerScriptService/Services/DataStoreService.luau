--!strict
--[[
    DataStoreService.luau
    Versioned player profile persistence with retry backoff, Studio offline fallback,
    autosave loop, and OrderedDataStore leaderboard support.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared.Config.EconomyConfig)
local GameConfig = require(Shared.Config.GameConfig)
local Types = require(Shared.Types)

local Service = {}
Service._profiles = {} :: { [number]: Types.PlayerProfile }
Service._memoryStore = {} :: { [string]: any }
Service._profileStore = nil :: any
Service._xpOrdered = nil :: any
Service._cashOrdered = nil :: any
Service._useMemoryFallback = false

local function createDefaultProfile(userId: number): Types.PlayerProfile
    return {
        schemaVersion = GameConfig.SCHEMA_VERSION,
        userId = userId,
        rupiah = EconomyConfig.STARTING_RUPIAH,
        xp = 0,
        totalXpEarned = 0,
        trackRanks = {
            Paspampres = 1,
            Police = 1,
            TNI = 1,
            Civilian = 1,
        },
        lastRoleId = "Citizen",
        selectedUniforms = {},
        dailyStreak = 0,
        lastDailyClaimUtcDay = 0,
        awards = {},
        electionsWon = 0,
        cabinetProposalsApproved = 0,
        sweepsCompleted = 0,
        eventsAttended = 0,
        settings = {
            soundVolume = 0.8,
            hudScale = 1.0,
            language = "ID",
        },
        lastSaveTime = os.time(),
    }
end

local function migrateProfile(raw: any, userId: number): Types.PlayerProfile
    local base = createDefaultProfile(userId)
    if typeof(raw) ~= "table" then
        return base
    end

    base.rupiah = if typeof(raw.rupiah) == "number" then raw.rupiah else base.rupiah
    base.xp = if typeof(raw.xp) == "number" then raw.xp else base.xp
    base.totalXpEarned = if typeof(raw.totalXpEarned) == "number" then raw.totalXpEarned else base.xp
    base.lastRoleId = if typeof(raw.lastRoleId) == "string" then raw.lastRoleId else base.lastRoleId
    base.dailyStreak = if typeof(raw.dailyStreak) == "number" then raw.dailyStreak else 0
    base.lastDailyClaimUtcDay = if typeof(raw.lastDailyClaimUtcDay) == "number"
        then raw.lastDailyClaimUtcDay
        else 0
    base.electionsWon = if typeof(raw.electionsWon) == "number" then raw.electionsWon else 0
    base.cabinetProposalsApproved = if typeof(raw.cabinetProposalsApproved) == "number"
        then raw.cabinetProposalsApproved
        else 0
    base.sweepsCompleted = if typeof(raw.sweepsCompleted) == "number" then raw.sweepsCompleted else 0
    base.eventsAttended = if typeof(raw.eventsAttended) == "number" then raw.eventsAttended else 0

    if typeof(raw.trackRanks) == "table" then
        for track, val in pairs(raw.trackRanks) do
            if typeof(val) == "number" then
                (base.trackRanks :: any)[track] = math.max(1, math.floor(val))
            end
        end
    end
    if typeof(raw.selectedUniforms) == "table" then
        base.selectedUniforms = raw.selectedUniforms
    end
    if typeof(raw.awards) == "table" then
        base.awards = raw.awards
    end
    if typeof(raw.settings) == "table" then
        base.settings.soundVolume = if typeof(raw.settings.soundVolume) == "number"
            then raw.settings.soundVolume
            else 0.8
        base.settings.hudScale = if typeof(raw.settings.hudScale) == "number"
            then raw.settings.hudScale
            else 1.0
        base.settings.language = if typeof(raw.settings.language) == "string"
            then raw.settings.language
            else "ID"
    end

    base.schemaVersion = GameConfig.SCHEMA_VERSION
    return base
end

function Service.init()
    local ok, err = pcall(function()
        Service._profileStore = DataStoreService:GetDataStore(GameConfig.DATASTORE_NAME)
        Service._xpOrdered = DataStoreService:GetOrderedDataStore(GameConfig.LEADERBOARD_XP_STORE)
        Service._cashOrdered = DataStoreService:GetOrderedDataStore(GameConfig.LEADERBOARD_CASH_STORE)
    end)

    if not ok then
        Service._useMemoryFallback = true
        warn("[DataStoreService] Using in-memory fallback (Studio API disabled):", err)
    end

    task.spawn(function()
        while true do
            task.wait(GameConfig.AUTOSAVE_INTERVAL_SECONDS)
            for _, player in ipairs(Players:GetPlayers()) do
                Service.saveProfile(player)
            end
        end
    end)
end

function Service.loadProfile(player: Player): Types.PlayerProfile
    local key = "Player_" .. tostring(player.UserId)
    local rawData: any = nil

    if Service._useMemoryFallback or RunService:IsStudio() and not Service._profileStore then
        rawData = Service._memoryStore[key]
    else
        for attempt = 1, 3 do
            local ok, result = pcall(function()
                return Service._profileStore:GetAsync(key)
            end)
            if ok then
                rawData = result
                break
            else
                if attempt == 3 then
                    Service._useMemoryFallback = true
                    warn("[DataStoreService] Falling back to memory after retries:", result)
                else
                    task.wait(attempt * 0.5)
                end
            end
        end
    end

    local profile = migrateProfile(rawData, player.UserId)
    Service._profiles[player.UserId] = profile
    return profile
end

function Service.getProfile(player: Player): Types.PlayerProfile?
    return Service._profiles[player.UserId]
end

function Service.saveProfile(player: Player): boolean
    local profile = Service._profiles[player.UserId]
    if not profile then
        return false
    end

    profile.lastSaveTime = os.time()
    local key = "Player_" .. tostring(player.UserId)
    Service._memoryStore[key] = profile

    if Service._useMemoryFallback or not Service._profileStore then
        return true
    end

    for attempt = 1, 3 do
        local ok, err = pcall(function()
            Service._profileStore:SetAsync(key, profile)
            if Service._xpOrdered then
                Service._xpOrdered:SetAsync(tostring(player.UserId), math.floor(profile.totalXpEarned))
            end
            if Service._cashOrdered then
                Service._cashOrdered:SetAsync(tostring(player.UserId), math.floor(profile.rupiah))
            end
        end)
        if ok then
            return true
        end
        if attempt == 3 then
            warn("[DataStoreService] Save failed for", player.Name, err)
            return false
        end
        task.wait(attempt * 0.5)
    end
    return false
end

function Service.unloadProfile(player: Player)
    Service.saveProfile(player)
    Service._profiles[player.UserId] = nil
end

function Service.getLeaderboards(): {
    topXP: { { name: string, value: number } },
    topCash: { { name: string, value: number } },
}
    local topXP = {}
    local topCash = {}

    if not Service._useMemoryFallback and Service._xpOrdered and Service._cashOrdered then
        local ok1, pages1 = pcall(function()
            return Service._xpOrdered:GetSortedAsync(false, 10)
        end)
        if ok1 and pages1 then
            for _, entry in ipairs(pages1:GetCurrentPage()) do
                local uid = tonumber(entry.key) or 0
                local name = "Player " .. tostring(uid)
                pcall(function()
                    name = Players:GetNameFromUserIdAsync(uid)
                end)
                table.insert(topXP, { name = name, value = entry.value })
            end
        end

        local ok2, pages2 = pcall(function()
            return Service._cashOrdered:GetSortedAsync(false, 10)
        end)
        if ok2 and pages2 then
            for _, entry in ipairs(pages2:GetCurrentPage()) do
                local uid = tonumber(entry.key) or 0
                local name = "Player " .. tostring(uid)
                pcall(function()
                    name = Players:GetNameFromUserIdAsync(uid)
                end)
                table.insert(topCash, { name = name, value = entry.value })
            end
        end
    else
        -- Build live server leaderboard in Studio fallback
        for _, player in ipairs(Players:GetPlayers()) do
            local p = Service._profiles[player.UserId]
            if p then
                table.insert(topXP, { name = player.Name, value = math.floor(p.totalXpEarned) })
                table.insert(topCash, { name = player.Name, value = math.floor(p.rupiah) })
            end
        end
        table.sort(topXP, function(a, b)
            return a.value > b.value
        end)
        table.sort(topCash, function(a, b)
            return a.value > b.value
        end)
    end

    return {
        topXP = topXP,
        topCash = topCash,
    }
end

return Service
