--!strict
--[[
    PresidentService.luau
    Presidential powers: Appoint/Fire Ministers & Staff, Assign Paspampres Commander,
    Issue Presidential Decrees (Keppres), Approve/Reject Budgets, Set Siaga Security Levels,
    Grant National Awards, and Start State Events.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared.Config.EconomyConfig)
local GameConfig = require(Shared.Config.GameConfig)
local Remotes = require(Shared.Network.Remotes)
local Types = require(Shared.Types)
local ValidationUtil = require(Shared.Utils.ValidationUtil)

local Service = {}
Service._deps = {} :: any
Service._securityLevel = "SIAGA_4" :: Types.SecurityLevel
Service._decrees = {} :: { Types.PresidentialDecree }
Service._decreeCounter = 0

local APPOINTABLE_ROLES = {
    CoordinatingMinister = true,
    CabinetMinister = true,
    StateSecretary = true,
    CabinetSecretary = true,
    PresidentialStaff = true,
    PaspampresCommander = true,
}

local AWARD_CATALOG = {
    BintangRI = { name = "Bintang Republik Indonesia Adipurna", xp = 300, cash = 5000000 },
    BintangMahaputera = { name = "Bintang Mahaputera Adipradana", xp = 220, cash = 3500000 },
    BintangJasa = { name = "Bintang Jasa Utama", xp = 150, cash = 2000000 },
}

local function filterTextSafe(text: string, userId: number): string
    local ok, result = pcall(function()
        local filterResult = TextService:FilterStringAsync(text, userId)
        return filterResult:GetNonChatStringForBroadcastAsync()
    end)
    if ok and typeof(result) == "string" then
        return result
    end
    return text
end

local function isPresidentOrDelegate(player: Player): boolean
    local roleId = Service._deps.JobRoleService.getRole(player)
    if roleId == "President" then
        return true
    end
    if roleId == "VicePresident" then
        local counts = Service._deps.JobRoleService.getSlotCounts()
        return (counts.President or 0) == 0
    end
    return false
end

function Service.init(deps: {
    DataStoreService: any,
    JobRoleService: any,
    RankXPService: any,
    EconomyService: any,
    CabinetService: any,
    RoleplayEventService: any,
    AntiExploitService: any,
})
    Service._deps = deps

    Remotes.getFunction("PresidentAppointRole").OnServerInvoke = function(player, targetUserId, roleId)
        if not deps.AntiExploitService.checkRateLimit(player, "PresAppoint", 5, 1) then
            return { success = false, message = "Rate limited." }
        end
        if not isPresidentOrDelegate(player) then
            return { success = false, message = "Only the President may make appointments." }
        end
        if typeof(targetUserId) ~= "number" or typeof(roleId) ~= "string" then
            return { success = false, message = "Invalid target or role." }
        end
        if not APPOINTABLE_ROLES[roleId] then
            return { success = false, message = "Role cannot be appointed by decree." }
        end
        local target = Players:GetPlayerByUserId(targetUserId)
        if not target then
            return { success = false, message = "Target player is not online." }
        end

        local res = deps.JobRoleService.assignRole(target, roleId, true)
        if res.success then
            Remotes.getEvent("BroadcastAnnouncement"):FireAllClients({
                title = "KEPUTUSAN PRESIDEN",
                message = string.format(
                    "%s has been appointed as %s by %s.",
                    target.Name,
                    roleId,
                    player.Name
                ),
            })
        end
        return res
    end

    Remotes.getFunction("PresidentFireMinister").OnServerInvoke = function(player, targetUserId)
        if not isPresidentOrDelegate(player) then
            return { success = false, message = "Only the President may dismiss cabinet officials." }
        end
        if typeof(targetUserId) ~= "number" then
            return { success = false, message = "Invalid user ID." }
        end
        local target = Players:GetPlayerByUserId(targetUserId)
        if not target then
            return { success = false, message = "Target player not found." }
        end
        local res = deps.JobRoleService.assignRole(target, "Citizen", true)
        if res.success then
            Remotes.getEvent("BroadcastAnnouncement"):FireAllClients({
                title = "RESHUFFLE KABINET",
                message = string.format("%s has been relieved of cabinet duties.", target.Name),
            })
        end
        return res
    end

    Remotes.getFunction("PresidentIssueDecree").OnServerInvoke = function(player, title, body)
        if not deps.AntiExploitService.checkRateLimit(player, "PresDecree", 3, 0.5) then
            return { success = false, message = "Please wait before issuing another decree." }
        end
        if not isPresidentOrDelegate(player) then
            return { success = false, message = "Only the President may issue Presidential Decrees." }
        end
        if
            not ValidationUtil.isNonEmptyString(title, 80) or not ValidationUtil.isNonEmptyString(body, 320)
        then
            return { success = false, message = "Decree title and body must be valid." }
        end

        Service._decreeCounter += 1
        local decree: Types.PresidentialDecree = {
            id = "KEPPRES_" .. tostring(Service._decreeCounter),
            number = string.format("KEPPRES NO. %d TAHUN 2026", Service._decreeCounter),
            title = filterTextSafe(ValidationUtil.sanitizeText(title, 80), player.UserId),
            body = filterTextSafe(ValidationUtil.sanitizeText(body, 320), player.UserId),
            issuedBy = player.Name,
            issuedAt = os.time(),
        }
        table.insert(Service._decrees, 1, decree)
        if #Service._decrees > 20 then
            table.remove(Service._decrees)
        end

        deps.RankXPService.awardXP(
            player,
            EconomyConfig.ROLEPLAY_BONUSES.DECREE_ISSUED_XP,
            "Presidential Decree"
        )
        Remotes.getEvent("PresidentialDecreeIssued"):FireAllClients(decree)
        return { success = true, message = "Decree promulgated.", decree = decree }
    end

    Remotes.getFunction("PresidentReviewProposal").OnServerInvoke = function(player, proposalId, approved)
        if not isPresidentOrDelegate(player) then
            return { success = false, message = "Only the President may approve or reject proposals." }
        end
        if typeof(proposalId) ~= "string" or typeof(approved) ~= "boolean" then
            return { success = false, message = "Invalid proposal review input." }
        end
        return deps.CabinetService.reviewProposal(player, proposalId, approved)
    end

    Remotes.getFunction("PresidentSetSecurityLevel").OnServerInvoke = function(player, levelId)
        if not isPresidentOrDelegate(player) then
            return { success = false, message = "Only the President may set National Security Level." }
        end
        if typeof(levelId) ~= "string" or not (GameConfig.SECURITY_LEVELS :: any)[levelId] then
            return { success = false, message = "Invalid Siaga level." }
        end
        return Service.setSecurityLevel(levelId :: Types.SecurityLevel, player.Name)
    end

    Remotes.getFunction("PresidentGrantAward").OnServerInvoke = function(
        player,
        targetUserId,
        awardKey,
        reason
    )
        if not isPresidentOrDelegate(player) then
            return { success = false, message = "Only the President may grant state awards." }
        end
        if typeof(targetUserId) ~= "number" or typeof(awardKey) ~= "string" then
            return { success = false, message = "Invalid award parameters." }
        end
        local awardDef = (AWARD_CATALOG :: any)[awardKey]
        if not awardDef then
            return { success = false, message = "Unknown state medal." }
        end
        local target = Players:GetPlayerByUserId(targetUserId)
        if not target then
            return { success = false, message = "Recipient is not online." }
        end

        local cleanReason =
            filterTextSafe(ValidationUtil.sanitizeText(reason or "Dedicated Service", 120), player.UserId)
        local award: Types.NationalAward = {
            id = "AWARD_" .. tostring(os.time()),
            name = awardDef.name,
            recipientUserId = target.UserId,
            recipientName = target.Name,
            grantedBy = player.Name,
            reason = cleanReason,
            xpBonus = awardDef.xp,
            cashBonus = awardDef.cash,
            grantedAt = os.time(),
        }

        local profile = deps.DataStoreService.getProfile(target)
        if profile then
            table.insert(profile.awards, award)
        end
        deps.RankXPService.awardXP(target, awardDef.xp, awardDef.name)
        deps.EconomyService.addRupiah(target, awardDef.cash, awardDef.name)
        Remotes.getEvent("NationalAwardGranted"):FireAllClients(award)

        return { success = true, message = "Granted " .. awardDef.name }
    end

    Remotes.getFunction("PresidentStartEvent").OnServerInvoke = function(player, eventId)
        if typeof(eventId) ~= "string" then
            return { success = false, message = "Invalid event ID." }
        end
        return deps.RoleplayEventService.startEvent(player, eventId)
    end
end

function Service.setSecurityLevel(
    levelId: Types.SecurityLevel,
    actorName: string
): { success: boolean, message: string }
    Service._securityLevel = levelId
    local meta = (GameConfig.SECURITY_LEVELS :: any)[levelId]
    Service._deps.JobRoleService.setWeaponAuthorization(meta.weaponsAuthorized)

    Remotes.getEvent("SecurityAlertChanged"):FireAllClients({
        level = levelId,
        label = meta.label,
        description = meta.description,
        actor = actorName,
    })

    return { success = true, message = "Security posture updated to " .. meta.label }
end

function Service.getSecurityLevel(): Types.SecurityLevel
    return Service._securityLevel
end

function Service.getDecrees(): { Types.PresidentialDecree }
    return Service._decrees
end

return Service
