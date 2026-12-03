--!strict
--[[
    UniformService.luau
    Applies multi-variant Indonesian uniforms, rank badges, VIP gold nametags,
    and ceremonial headgear/vests onto player characters.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RolesConfig = require(Shared.Config.RolesConfig)
local UniformsConfig = require(Shared.Config.UniformsConfig)
local Remotes = require(Shared.Network.Remotes)

local Service = {}
Service._deps = {} :: any

function Service.init(deps: { DataStoreService: any, GamepassService: any, AntiExploitService: any })
    Service._deps = deps

    Remotes.getFunction("ApplyUniformVariant").OnServerInvoke = function(player, uniformId)
        if not deps.AntiExploitService.checkRateLimit(player, "ApplyUniform", 5, 2) then
            return { success = false, message = "Too many requests." }
        end
        if typeof(uniformId) ~= "string" then
            return { success = false, message = "Invalid uniform ID." }
        end
        return Service.applyUniform(player, uniformId)
    end
end

local function clearOldBadges(character: Model)
    local head = character:FindFirstChild("Head")
    if head then
        local oldGui = head:FindFirstChild("IstanaNametag")
        if oldGui then
            oldGui:Destroy()
        end
    end
    local oldPeci = character:FindFirstChild("IstanaHeadgear")
    if oldPeci then
        oldPeci:Destroy()
    end
    local oldVest = character:FindFirstChild("IstanaVest")
    if oldVest then
        oldVest:Destroy()
    end
end

function Service.applyDefaultOrSaved(player: Player)
    local profile = Service._deps.DataStoreService.getProfile(player)
    local roleId = player:GetAttribute("RoleId") or (if profile then profile.lastRoleId else "Citizen")
    local role = RolesConfig.getRole(roleId) or RolesConfig.ROLES.Citizen

    local savedId = if profile and profile.selectedUniforms then profile.selectedUniforms[roleId] else nil
    local targetId = savedId or role.defaultUniformId
    Service.applyUniform(player, targetId)
end

function Service.applyUniform(player: Player, uniformId: string): { success: boolean, message: string }
    local variant = UniformsConfig.VARIANTS[uniformId]
    if not variant then
        return { success = false, message = "Uniform not found." }
    end

    if
        variant.requiredGamepass
        and not Service._deps.GamepassService.hasPass(player, variant.requiredGamepass)
    then
        return { success = false, message = "Requires Gamepass: " .. variant.requiredGamepass }
    end

    local profile = Service._deps.DataStoreService.getProfile(player)
    if profile then
        local roleId = (player:GetAttribute("RoleId") :: string?) or profile.lastRoleId
        profile.selectedUniforms[roleId] = uniformId
    end

    local character = player.Character
    if not character then
        return { success = true, message = "Saved uniform for next spawn." }
    end

    clearOldBadges(character)

    local bodyColors = character:FindFirstChildOfClass("BodyColors")
    if not bodyColors then
        bodyColors = Instance.new("BodyColors")
        bodyColors.Parent = character
    end
    bodyColors.TorsoColor3 = variant.shirtColor
    bodyColors.LeftArmColor3 = variant.shirtColor
    bodyColors.RightArmColor3 = variant.shirtColor
    bodyColors.LeftLegColor3 = variant.pantsColor
    bodyColors.RightLegColor3 = variant.pantsColor

    local head = character:FindFirstChild("Head")
    if head and head:IsA("BasePart") then
        local isVIP = Service._deps.GamepassService.hasPass(player, "VIP_PASS")
        local roleId = (player:GetAttribute("RoleId") :: string?) or "Citizen"
        local roleDef = RolesConfig.getRole(roleId) or RolesConfig.ROLES.Citizen

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "IstanaNametag"
        billboard.Adornee = head
        billboard.Size = UDim2.fromOffset(220, 56)
        billboard.StudsOffset = Vector3.new(0, 2.7, 0)
        billboard.AlwaysOnTop = false
        billboard.MaxDistance = 45
        billboard.Parent = head

        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 0.52)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.GothamBold
        label.Text = (if isVIP then "[VIP] " else "") .. player.DisplayName
        label.TextColor3 = if isVIP then Color3.fromRGB(234, 179, 8) else Color3.fromRGB(248, 247, 244)
        label.TextStrokeTransparency = 0.4
        label.TextScaled = true
        label.Parent = billboard

        local sub = Instance.new("TextLabel")
        sub.Position = UDim2.fromScale(0, 0.52)
        sub.Size = UDim2.fromScale(1, 0.44)
        sub.BackgroundTransparency = 1
        sub.Font = Enum.Font.GothamMedium
        sub.Text = string.format("[%s] %s", variant.badgeLabel, roleDef.name)
        sub.TextColor3 = variant.accentColor
        sub.TextStrokeTransparency = 0.4
        sub.TextScaled = true
        sub.Parent = billboard

        if variant.hasPeci or variant.hasBeret then
            local hat = Instance.new("Part")
            hat.Name = "IstanaHeadgear"
            hat.Size = Vector3.new(1.35, 0.45, 1.45)
            hat.Color = if variant.hasPeci
                then Color3.fromRGB(18, 18, 22)
                else (variant.beretColor or Color3.fromRGB(30, 58, 138))
            hat.Material = Enum.Material.Fabric
            hat.CanCollide = false
            hat.Massless = true
            hat.CFrame = head.CFrame * CFrame.new(0, 0.62, 0)
            hat.Parent = character

            local weld = Instance.new("WeldConstraint")
            weld.Part0 = head
            weld.Part1 = hat
            weld.Parent = hat
        end
    end

    local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
    if torso and torso:IsA("BasePart") and variant.hasVest then
        local vest = Instance.new("Part")
        vest.Name = "IstanaVest"
        vest.Size = torso.Size + Vector3.new(0.18, 0.06, 0.18)
        vest.Color = variant.vestColor or variant.accentColor
        vest.Material = Enum.Material.Fabric
        vest.CanCollide = false
        vest.Massless = true
        vest.CFrame = torso.CFrame
        vest.Parent = character

        local weld = Instance.new("WeldConstraint")
        weld.Part0 = torso
        weld.Part1 = vest
        weld.Parent = vest
    end

    return { success = true, message = "Equipped " .. variant.name }
end

return Service
