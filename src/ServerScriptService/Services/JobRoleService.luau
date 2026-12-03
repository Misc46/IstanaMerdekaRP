--!strict
--[[
    JobRoleService.luau
    Manages role slots (President=1, VP=1, etc.), eligibility checks, Teams sync,
    leaderstats, department spawning, and authorized tool loadouts.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local RolesConfig = require(Shared.Config.RolesConfig)
local Remotes = require(Shared.Network.Remotes)

local Service = {}
Service._deps = {} :: any
Service._playerRoles = {} :: { [number]: string }
Service._weaponAuthActive = false

local WEAPON_TOOLS = {
    ServiceSidearm = true,
    ServiceCarbine = true,
    MarksmanRifle = true,
}

function Service.init(deps: {
    DataStoreService: any,
    GamepassService: any,
    RankXPService: any,
    EconomyService: any,
    UniformService: any,
    AntiExploitService: any,
})
    Service._deps = deps

    Remotes.getFunction("SelectRole").OnServerInvoke = function(player, roleId)
        if not deps.AntiExploitService.checkRateLimit(player, "SelectRole", 4, 1) then
            return { success = false, message = "Slow down before switching roles." }
        end
        if typeof(roleId) ~= "string" then
            return { success = false, message = "Invalid role ID." }
        end
        return Service.assignRole(player, roleId, false)
    end
end

function Service.getSlotCounts(): { [string]: number }
    local counts: { [string]: number } = {}
    for _, roleId in pairs(Service._playerRoles) do
        counts[roleId] = (counts[roleId] or 0) + 1
    end
    return counts
end

function Service.getRole(player: Player): string
    return Service._playerRoles[player.UserId] or "Citizen"
end

function Service.getRoleDefinition(player: Player)
    return RolesConfig.getRole(Service.getRole(player)) or RolesConfig.ROLES.Citizen
end

function Service.getClearanceLevel(player: Player): number
    local roleDef = Service.getRoleDefinition(player)
    return roleDef.clearanceLevel
end

function Service.hasPermission(player: Player, perm: string): boolean
    local roleDef = Service.getRoleDefinition(player)
    for _, p in ipairs(roleDef.permissions) do
        if p == perm then
            return true
        end
    end
    return false
end

function Service.setWeaponAuthorization(enabled: boolean)
    Service._weaponAuthActive = enabled
    for _, player in ipairs(Players:GetPlayers()) do
        Service.equipRoleTools(player)
    end
end

function Service.isWeaponAuthorized(): boolean
    return Service._weaponAuthActive
end

function Service.canJoinRole(player: Player, roleId: string, forceBypass: boolean): (boolean, string)
    local role = RolesConfig.getRole(roleId)
    if not role then
        return false, "Role does not exist."
    end

    local counts = Service.getSlotCounts()
    local currentCount = counts[roleId] or 0
    if
        Service._playerRoles[player.UserId] ~= roleId
        and role.maxSlots > 0
        and currentCount >= role.maxSlots
    then
        return false, string.format("%s is full (%d/%d).", role.name, currentCount, role.maxSlots)
    end

    if forceBypass then
        return true, "Authorized"
    end

    if role.requiredGamepass and not Service._deps.GamepassService.hasPass(player, role.requiredGamepass) then
        return false, "Requires Gamepass: " .. role.requiredGamepass
    end

    local profile = Service._deps.DataStoreService.getProfile(player)
    if profile then
        local trackRank = (profile.trackRanks :: any)[role.rankTrack] or 1
        local bypass = Service._deps.GamepassService.canBypassDepartmentLock(player, role.department)
        if not bypass and trackRank < role.minRankIndex then
            return false, string.format("Requires %s Rank %d.", role.rankTrack, role.minRankIndex)
        end
    end

    return true, "OK"
end

function Service.createLeaderstats(player: Player)
    if player:FindFirstChild("leaderstats") then
        return
    end
    local ls = Instance.new("Folder")
    ls.Name = "leaderstats"
    ls.Parent = player

    local roleVal = Instance.new("StringValue")
    roleVal.Name = "Role"
    roleVal.Value = "Citizen"
    roleVal.Parent = ls

    local rankVal = Instance.new("StringValue")
    rankVal.Name = "Rank"
    rankVal.Value = "Warga Negara"
    rankVal.Parent = ls

    local rupiahVal = Instance.new("IntValue")
    rupiahVal.Name = "Rupiah"
    rupiahVal.Value = 0
    rupiahVal.Parent = ls

    local xpVal = Instance.new("IntValue")
    xpVal.Name = "XP"
    xpVal.Value = 0
    xpVal.Parent = ls
end

function Service.equipRoleTools(player: Player)
    local role = Service.getRoleDefinition(player)
    local backpack = player:FindFirstChildOfClass("Backpack")
    if not backpack then
        return
    end

    -- Clear old tools
    for _, item in ipairs(backpack:GetChildren()) do
        if item:IsA("Tool") then
            item:Destroy()
        end
    end
    if player.Character then
        for _, item in ipairs(player.Character:GetChildren()) do
            if item:IsA("Tool") then
                item:Destroy()
            end
        end
    end

    for _, toolName in ipairs(role.tools) do
        local isWeapon = WEAPON_TOOLS[toolName] == true
        if not isWeapon or Service._weaponAuthActive or role.department == "Security" then
            local tool = Instance.new("Tool")
            tool.Name = toolName
            tool.RequiresHandle = false
            tool.CanBeDropped = false
            tool:SetAttribute("RoleTool", true)
            tool:SetAttribute("IsWeapon", isWeapon)
            tool.Parent = backpack
        end
    end
end

function Service.spawnAtDepartment(player: Player)
    local role = Service.getRoleDefinition(player)
    local spawns = CollectionService:GetTagged(role.spawnTag)
    local targetCFrame = CFrame.new(0, 6, 220) -- Monas default

    if #spawns > 0 and spawns[1]:IsA("BasePart") then
        local part = spawns[1] :: BasePart
        targetCFrame = part.CFrame + Vector3.new(0, 4, 0)
    end

    Service._deps.AntiExploitService.markLegitimateTeleport(player, 4.0)
    if player.Character and player.Character.PrimaryPart then
        player.Character:PivotTo(targetCFrame)
    end
end

function Service.assignRole(
    player: Player,
    roleId: string,
    forceBypass: boolean
): { success: boolean, message: string, roleId: string? }
    local ok, reason = Service.canJoinRole(player, roleId, forceBypass)
    if not ok then
        return { success = false, message = reason }
    end

    local role = RolesConfig.getRole(roleId) :: any
    Service._playerRoles[player.UserId] = roleId

    local profile = Service._deps.DataStoreService.getProfile(player)
    if profile then
        profile.lastRoleId = roleId
    end

    local deptMeta = (GameConfig.DEPARTMENT_META :: any)[role.department]
    if deptMeta then
        local teamObj = Teams:FindFirstChild(deptMeta.displayName)
        if teamObj and teamObj:IsA("Team") then
            player.Team = teamObj
        end
    end

    player:SetAttribute("RoleId", roleId)
    player:SetAttribute("Department", role.department)
    player:SetAttribute("Clearance", role.clearanceLevel)

    local ls = player:FindFirstChild("leaderstats")
    if ls then
        local roleVal = ls:FindFirstChild("Role")
        if roleVal and roleVal:IsA("StringValue") then
            roleVal.Value = role.name
        end
        local rankVal = ls:FindFirstChild("Rank")
        if rankVal and rankVal:IsA("StringValue") then
            rankVal.Value = Service._deps.RankXPService.getCurrentRankName(player)
        end
    end

    Service._deps.EconomyService.syncLeaderstats(player)
    Service.equipRoleTools(player)
    Service._deps.UniformService.applyDefaultOrSaved(player)
    Service.spawnAtDepartment(player)

    Remotes.getEvent("SlotCountsUpdated"):FireAllClients(Service.getSlotCounts())
    Remotes.getEvent("NotifyPlayer"):FireClient(player, {
        title = "Role Assigned",
        message = string.format("You are now serving as %s.", role.indonesianTitle),
        kind = "Success",
    })

    return { success = true, message = "Assigned " .. role.name, roleId = roleId }
end

function Service.unloadPlayer(player: Player)
    Service._playerRoles[player.UserId] = nil
    Remotes.getEvent("SlotCountsUpdated"):FireAllClients(Service.getSlotCounts())
end

return Service
