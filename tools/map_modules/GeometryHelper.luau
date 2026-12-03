--!strict
--[[
    GeometryHelper.luau
    Reusable @lune/roblox constructors for realistic white colonial architecture,
    SecurityDoors, MetalDetectors, CCTVCameras, CheckpointBarriers, and interiors.
]]

local roblox = require("@lune/roblox")

local GeometryHelper = {}

function GeometryHelper.makePart(props: {
    Name: string?,
    Size: any,
    Position: any?,
    CFrame: any?,
    Color: any?,
    Material: any?,
    Anchored: boolean?,
    CanCollide: boolean?,
    Transparency: number?,
    Shape: any?,
    Parent: any?,
}): any
    local p = roblox.Instance.new("Part")
    p.Name = props.Name or "Part"
    p.Size = props.Size
    if props.CFrame then
        p.CFrame = props.CFrame
    elseif props.Position then
        p.Position = props.Position
    end
    p.Color = props.Color or roblox.Color3.fromRGB(245, 243, 238)
    p.Material = props.Material or roblox.Enum.Material.SmoothPlastic
    p.Anchored = if props.Anchored ~= nil then props.Anchored else true
    p.CanCollide = if props.CanCollide ~= nil then props.CanCollide else true
    p.Transparency = props.Transparency or 0
    if props.Shape then
        p.Shape = props.Shape
    end
    p.TopSurface = roblox.Enum.SurfaceType.Smooth
    p.BottomSurface = roblox.Enum.SurfaceType.Smooth
    if props.Parent then
        p.Parent = props.Parent
    end
    return p
end

function GeometryHelper.makeModel(name: string, parent: any): any
    local m = roblox.Instance.new("Model")
    m.Name = name
    m.Parent = parent
    return m
end

function GeometryHelper.addSign(part: any, text: string, bgColor: any?, textColor: any?)
    local sg = roblox.Instance.new("SurfaceGui")
    sg.Face = roblox.Enum.NormalId.Front
    sg.Parent = part

    local lbl = roblox.Instance.new("TextLabel")
    lbl.Size = roblox.UDim2.fromScale(1, 1)
    lbl.BackgroundColor3 = bgColor or roblox.Color3.fromRGB(15, 27, 45)
    lbl.TextColor3 = textColor or roblox.Color3.fromRGB(201, 162, 39)
    lbl.Text = text
    lbl.TextScaled = true
    lbl.Parent = sg
end

function GeometryHelper.buildPillar(parent: any, pos: any, height: number, radius: number?)
    local r = radius or 1.4
    local base = GeometryHelper.makePart({
        Name = "PillarBase",
        Size = roblox.Vector3.new(r * 2.6, 1.5, r * 2.6),
        Position = pos + roblox.Vector3.new(0, 0.75, 0),
        Color = roblox.Color3.fromRGB(238, 236, 230),
        Material = roblox.Enum.Material.Marble,
        Parent = parent,
    })
    local _ = base
    GeometryHelper.makePart({
        Name = "PillarShaft",
        Size = roblox.Vector3.new(height - 3, r * 2, r * 2),
        CFrame = roblox.CFrame.new(pos + roblox.Vector3.new(0, height / 2, 0))
            * roblox.CFrame.Angles(0, 0, math.rad(90)),
        Shape = roblox.Enum.PartType.Cylinder,
        Color = roblox.Color3.fromRGB(248, 247, 244),
        Material = roblox.Enum.Material.Marble,
        Parent = parent,
    })
    GeometryHelper.makePart({
        Name = "PillarCap",
        Size = roblox.Vector3.new(r * 2.8, 1.5, r * 2.8),
        Position = pos + roblox.Vector3.new(0, height - 0.75, 0),
        Color = roblox.Color3.fromRGB(238, 236, 230),
        Material = roblox.Enum.Material.Marble,
        Parent = parent,
    })
end

function GeometryHelper.buildSecurityDoor(
    parent: any,
    name: string,
    pos: any,
    clearance: number,
    rotatedY: boolean?
)
    local m = GeometryHelper.makeModel(name, parent)
    m:AddTag("SecurityDoor")
    m:SetAttribute("Clearance", clearance)

    local angle = if rotatedY then math.rad(90) else 0
    local cf = roblox.CFrame.new(pos) * roblox.CFrame.Angles(0, angle, 0)

    GeometryHelper.makePart({
        Name = "FrameLeft",
        Size = roblox.Vector3.new(0.8, 11, 1.2),
        CFrame = cf * roblox.CFrame.new(-4.4, 5.5, 0),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "FrameRight",
        Size = roblox.Vector3.new(0.8, 11, 1.2),
        CFrame = cf * roblox.CFrame.new(4.4, 5.5, 0),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    local leaf = GeometryHelper.makePart({
        Name = "DoorLeaf",
        Size = roblox.Vector3.new(8, 10.5, 0.7),
        CFrame = cf * roblox.CFrame.new(0, 5.25, 0),
        Color = roblox.Color3.fromRGB(72, 46, 28),
        Material = roblox.Enum.Material.Wood,
        Parent = m,
    })

    local prompt = roblox.Instance.new("ProximityPrompt")
    prompt.ActionText = string.format("Open Door (L%d)", clearance)
    prompt.ObjectText = name
    prompt.MaxActivationDistance = 9
    prompt.Parent = leaf
end

function GeometryHelper.buildMetalDetector(parent: any, name: string, pos: any)
    local m = GeometryHelper.makeModel(name, parent)
    m:AddTag("MetalDetector")

    GeometryHelper.makePart({
        Name = "LeftPost",
        Size = roblox.Vector3.new(0.8, 9, 1.4),
        Position = pos + roblox.Vector3.new(-3, 4.5, 0),
        Color = roblox.Color3.fromRGB(30, 41, 59),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "RightPost",
        Size = roblox.Vector3.new(0.8, 9, 1.4),
        Position = pos + roblox.Vector3.new(3, 4.5, 0),
        Color = roblox.Color3.fromRGB(30, 41, 59),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "TopArch",
        Size = roblox.Vector3.new(6.8, 1.0, 1.4),
        Position = pos + roblox.Vector3.new(0, 9.5, 0),
        Color = roblox.Color3.fromRGB(30, 41, 59),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "StatusLED",
        Size = roblox.Vector3.new(1.4, 0.4, 1.5),
        Position = pos + roblox.Vector3.new(0, 9.5, 0),
        Color = roblox.Color3.fromRGB(56, 189, 248),
        Material = roblox.Enum.Material.Neon,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "ScanZone",
        Size = roblox.Vector3.new(5.2, 8.5, 1.8),
        Position = pos + roblox.Vector3.new(0, 4.25, 0),
        CanCollide = false,
        Transparency = 1,
        Parent = m,
    })
end

function GeometryHelper.buildCCTVCamera(parent: any, id: string, label: string, pos: any, lookAtPos: any)
    local m = GeometryHelper.makeModel(id, parent)
    m:AddTag("CCTVCamera")
    m:SetAttribute("Label", label)

    GeometryHelper.makePart({
        Name = "Mount",
        Size = roblox.Vector3.new(0.8, 0.8, 1.6),
        Position = pos,
        Color = roblox.Color3.fromRGB(24, 24, 27),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "CameraView",
        Size = roblox.Vector3.new(0.6, 0.6, 0.6),
        CFrame = roblox.CFrame.lookAt(pos + roblox.Vector3.new(0, -0.4, 0), lookAtPos),
        Transparency = 1,
        CanCollide = false,
        Parent = m,
    })
end

function GeometryHelper.buildCheckpoint(parent: any, name: string, pos: any, rotY: number?)
    local m = GeometryHelper.makeModel(name, parent)
    m:AddTag("SecurityCheckpoint")

    local cf = roblox.CFrame.new(pos) * roblox.CFrame.Angles(0, math.rad(rotY or 0), 0)
    GeometryHelper.makePart({
        Name = "GuardBooth",
        Size = roblox.Vector3.new(8, 10, 8),
        CFrame = cf * roblox.CFrame.new(-10, 5, 0),
        Color = roblox.Color3.fromRGB(245, 243, 238),
        Material = roblox.Enum.Material.Concrete,
        Parent = m,
    })
    local boothPrompt = roblox.Instance.new("ProximityPrompt")
    boothPrompt.ActionText = "Toggle Checkpoint Gate"
    boothPrompt.ObjectText = name
    boothPrompt.MaxActivationDistance = 12
    boothPrompt.Parent = m:FindFirstChild("GuardBooth")

    local boom = GeometryHelper.makePart({
        Name = "BoomArm",
        Size = roblox.Vector3.new(14, 0.6, 0.6),
        CFrame = cf * roblox.CFrame.new(1, 3.6, 0),
        Color = roblox.Color3.fromRGB(185, 28, 28),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    boom:SetAttribute("ClosedCFrame", boom.CFrame)
end

function GeometryHelper.buildSeat(parent: any, name: string, pos: any, size: any, color: any, rotY: number?)
    local seat = roblox.Instance.new("Seat")
    seat.Name = name
    seat.Size = size
    seat.CFrame = roblox.CFrame.new(pos) * roblox.CFrame.Angles(0, math.rad(rotY or 0), 0)
    seat.Color = color
    seat.Material = roblox.Enum.Material.Fabric
    seat.Anchored = true
    seat.TopSurface = roblox.Enum.SurfaceType.Smooth
    seat.Parent = parent
    return seat
end

function GeometryHelper.makeInteriorLight(parent: any, pos: any, range: number?, brightness: number?)
    local fixture = GeometryHelper.makePart({
        Name = "CeilingLight",
        Size = roblox.Vector3.new(3, 0.5, 3),
        Position = pos,
        Color = roblox.Color3.fromRGB(255, 248, 225),
        Material = roblox.Enum.Material.Neon,
        CanCollide = false,
        Parent = parent,
    })
    local pl = roblox.Instance.new("PointLight")
    pl.Brightness = brightness or 1.4
    pl.Range = range or 55
    pl.Color = roblox.Color3.fromRGB(255, 244, 218)
    pl.Parent = fixture
    return fixture
end

function GeometryHelper.buildInteractiveTerminal(
    parent: any,
    name: string,
    tag: string,
    pos: any,
    color: any,
    actionText: string,
    objectText: string,
    attrs: { [string]: any }?
)
    local m = GeometryHelper.makeModel(name, parent)
    m:AddTag(tag)
    if attrs then
        for k, v in pairs(attrs) do
            m:SetAttribute(k, v)
        end
    end

    GeometryHelper.makePart({
        Name = "Pedestal",
        Size = roblox.Vector3.new(2.2, 3.6, 2.2),
        Position = pos + roblox.Vector3.new(0, 1.8, 0),
        Color = roblox.Color3.fromRGB(30, 41, 59),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    local beacon = GeometryHelper.makePart({
        Name = "Beacon",
        Size = roblox.Vector3.new(1.8, 0.6, 1.8),
        Position = pos + roblox.Vector3.new(0, 3.9, 0),
        Color = color,
        Material = roblox.Enum.Material.Neon,
        Parent = m,
    })

    local prompt = roblox.Instance.new("ProximityPrompt")
    prompt.ActionText = actionText
    prompt.ObjectText = objectText
    prompt.MaxActivationDistance = 10
    prompt.Parent = beacon
    return m
end

function GeometryHelper.buildFenceSegment(parent: any, pos: any, length: number, alongZ: boolean?)
    local size = if alongZ then roblox.Vector3.new(1, 9, length) else roblox.Vector3.new(length, 9, 1)
    GeometryHelper.makePart({
        Name = "ColonialFence",
        Size = size,
        Position = pos + roblox.Vector3.new(0, 4.5, 0),
        Color = roblox.Color3.fromRGB(20, 22, 26),
        Material = roblox.Enum.Material.Metal,
        Parent = parent,
    })
end

function GeometryHelper.makeSpawn(parent: any, tag: string, pos: any, teamColor: any?)
    local sp = roblox.Instance.new("SpawnLocation")
    sp.Name = tag
    sp.Size = roblox.Vector3.new(8, 1, 8)
    sp.Position = pos
    sp.Anchored = true
    sp.CanCollide = true
    sp.Transparency = 1
    sp.Duration = 0
    if teamColor then
        sp.TeamColor = roblox.BrickColor.new("Medium stone grey")
    end
    sp:AddTag(tag)
    sp.Parent = parent
    return sp
end

return GeometryHelper
