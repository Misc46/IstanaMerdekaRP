--!strict
--[[
    GeometryHelper.luau
    Rich architectural toolkit for @lune/roblox:
    - Tiered colonial pillars, framed glass window walls, exact door walls
    - Wrought-iron palace fencing with gold spear finials
    - Tropical palms, banyan trees, manicured hedges, streetlamps, traffic lights
    - SecurityDoors, MetalDetectors, CCTVCameras, Checkpoints, Interactive Terminals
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
        p.CFrame = roblox.CFrame.new(props.Position)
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

function GeometryHelper.makeWedge(props: {
    Name: string?,
    Size: any,
    CFrame: any?,
    Position: any?,
    Color: any?,
    Material: any?,
    Anchored: boolean?,
    CanCollide: boolean?,
    Parent: any?,
}): any
    local w = roblox.Instance.new("WedgePart")
    w.Name = props.Name or "Wedge"
    w.Size = props.Size
    if props.CFrame then
        w.CFrame = props.CFrame
    elseif props.Position then
        w.CFrame = roblox.CFrame.new(props.Position)
    end
    w.Color = props.Color or roblox.Color3.fromRGB(245, 243, 238)
    w.Material = props.Material or roblox.Enum.Material.SmoothPlastic
    w.Anchored = if props.Anchored ~= nil then props.Anchored else true
    w.CanCollide = if props.CanCollide ~= nil then props.CanCollide else true
    if props.Parent then
        w.Parent = props.Parent
    end
    return w
end

function GeometryHelper.makeModel(name: string, parent: any): any
    local m = roblox.Instance.new("Model")
    m.Name = name
    m.Parent = parent
    return m
end

function GeometryHelper.addSign(part: any, text: string, bgColor: any?, textColor: any?, face: any?)
    local faces = if face then { face } else { roblox.Enum.NormalId.Front, roblox.Enum.NormalId.Back }
    for _, normal in ipairs(faces) do
        local sg = roblox.Instance.new("SurfaceGui")
        sg.Face = normal
        sg.LightInfluence = 0.25
        sg.SizingMode = roblox.Enum.SurfaceGuiSizingMode.PixelsPerStud
        sg.PixelsPerStud = 40
        sg.Parent = part

        local lbl = roblox.Instance.new("TextLabel")
        lbl.Size = roblox.UDim2.fromScale(1, 1)
        lbl.BorderSizePixel = 0
        lbl.BackgroundColor3 = bgColor or roblox.Color3.fromRGB(15, 27, 45)
        lbl.TextColor3 = textColor or roblox.Color3.fromRGB(201, 162, 39)
        lbl.Text = text
        lbl.TextScaled = true
        lbl.Parent = sg
    end
end

function GeometryHelper.buildPillar(parent: any, pos: any, height: number, radius: number?)
    local r = radius or 1.4
    local stone = roblox.Color3.fromRGB(236, 234, 228)
    local shaftColor = roblox.Color3.fromRGB(250, 249, 246)
    local gold = roblox.Color3.fromRGB(201, 162, 39)

    GeometryHelper.makePart({
        Name = "PillarPlinth",
        Size = roblox.Vector3.new(r * 2.9, 1.4, r * 2.9),
        Position = pos + roblox.Vector3.new(0, 0.7, 0),
        Color = stone,
        Material = roblox.Enum.Material.Marble,
        Parent = parent,
    })
    GeometryHelper.makePart({
        Name = "PillarTorus",
        Size = roblox.Vector3.new(r * 2.4, 0.7, r * 2.4),
        Position = pos + roblox.Vector3.new(0, 1.75, 0),
        Color = stone,
        Material = roblox.Enum.Material.Marble,
        Parent = parent,
    })
    GeometryHelper.makePart({
        Name = "PillarShaft",
        Size = roblox.Vector3.new(height - 4.2, r * 1.9, r * 1.9),
        CFrame = roblox.CFrame.new(pos + roblox.Vector3.new(0, height / 2, 0))
            * roblox.CFrame.Angles(0, 0, math.rad(90)),
        Shape = roblox.Enum.PartType.Cylinder,
        Color = shaftColor,
        Material = roblox.Enum.Material.Marble,
        Parent = parent,
    })
    GeometryHelper.makePart({
        Name = "PillarGoldRing",
        Size = roblox.Vector3.new(r * 2.3, 0.5, r * 2.3),
        Position = pos + roblox.Vector3.new(0, height - 1.85, 0),
        Color = gold,
        Material = roblox.Enum.Material.Metal,
        Parent = parent,
    })
    GeometryHelper.makePart({
        Name = "PillarCapital",
        Size = roblox.Vector3.new(r * 3.0, 1.6, r * 3.0),
        Position = pos + roblox.Vector3.new(0, height - 0.8, 0),
        Color = stone,
        Material = roblox.Enum.Material.Marble,
        Parent = parent,
    })
end

function GeometryHelper.buildDoorWall(
    parent: any,
    name: string,
    centerPos: any,
    totalWidth: number,
    height: number,
    thickness: number,
    wallColor: any,
    doorWidth: number,
    doorHeight: number,
    alongZ: boolean
)
    local sideW = math.max(1, (totalWidth - doorWidth) / 2)
    local offset = doorWidth / 2 + sideW / 2
    local rot = if alongZ then math.rad(90) else 0
    local cf = roblox.CFrame.new(centerPos) * roblox.CFrame.Angles(0, rot, 0)

    GeometryHelper.makePart({
        Name = name .. "_Left",
        Size = roblox.Vector3.new(sideW, height, thickness),
        CFrame = cf * roblox.CFrame.new(-offset, height / 2, 0),
        Color = wallColor,
        Material = roblox.Enum.Material.Concrete,
        Parent = parent,
    })
    GeometryHelper.makePart({
        Name = name .. "_Right",
        Size = roblox.Vector3.new(sideW, height, thickness),
        CFrame = cf * roblox.CFrame.new(offset, height / 2, 0),
        Color = wallColor,
        Material = roblox.Enum.Material.Concrete,
        Parent = parent,
    })
    local lintelH = height - doorHeight
    if lintelH > 0.5 then
        GeometryHelper.makePart({
            Name = name .. "_Header",
            Size = roblox.Vector3.new(doorWidth, lintelH, thickness),
            CFrame = cf * roblox.CFrame.new(0, doorHeight + lintelH / 2, 0),
            Color = wallColor,
            Material = roblox.Enum.Material.Concrete,
            Parent = parent,
        })
    end
end

function GeometryHelper.buildWindowWall(
    parent: any,
    name: string,
    baseCenterPos: any,
    totalWidth: number,
    height: number,
    thickness: number,
    wallColor: any,
    alongZ: boolean,
    windowCount: number
)
    local rot = if alongZ then math.rad(90) else 0
    local cf = roblox.CFrame.new(baseCenterPos) * roblox.CFrame.Angles(0, rot, 0)
    local trimColor = roblox.Color3.fromRGB(246, 244, 238)
    local sillColor = roblox.Color3.fromRGB(224, 220, 212)
    local glassColor = roblox.Color3.fromRGB(38, 60, 84)
    local sashColor = roblox.Color3.fromRGB(244, 242, 236)

    local sillH = math.min(4.8, height * 0.22)
    local winH = height * 0.50
    local headH = height - sillH - winH

    GeometryHelper.makePart({
        Name = name .. "_Lower",
        Size = roblox.Vector3.new(totalWidth, sillH, thickness),
        CFrame = cf * roblox.CFrame.new(0, sillH / 2, 0),
        Color = wallColor,
        Material = roblox.Enum.Material.Concrete,
        Parent = parent,
    })
    GeometryHelper.makePart({
        Name = name .. "_Upper",
        Size = roblox.Vector3.new(totalWidth, headH, thickness),
        CFrame = cf * roblox.CFrame.new(0, sillH + winH + headH / 2, 0),
        Color = wallColor,
        Material = roblox.Enum.Material.Concrete,
        Parent = parent,
    })
    GeometryHelper.makePart({
        Name = name .. "_PlinthCourse",
        Size = roblox.Vector3.new(totalWidth + 0.3, 1.5, thickness + 0.36),
        CFrame = cf * roblox.CFrame.new(0, 0.75, 0),
        Color = sillColor,
        Material = roblox.Enum.Material.Marble,
        Parent = parent,
    })
    GeometryHelper.makePart({
        Name = name .. "_FriezeTrim",
        Size = roblox.Vector3.new(totalWidth + 0.4, 1.1, thickness + 0.45),
        CFrame = cf * roblox.CFrame.new(0, height - 0.55, 0),
        Color = trimColor,
        Material = roblox.Enum.Material.Marble,
        Parent = parent,
    })

    local segW = totalWidth / windowCount
    local pierW = math.max(2.4, segW * 0.38)
    local glassW = segW - pierW

    for i = 0, windowCount do
        local px = -totalWidth / 2 + i * segW
        local wUse = if i == 0 or i == windowCount then pierW * 0.6 else pierW
        local xShift = if i == 0 then px + wUse / 2 elseif i == windowCount then px - wUse / 2 else px
        GeometryHelper.makePart({
            Name = name .. "_Pier_" .. tostring(i),
            Size = roblox.Vector3.new(wUse, winH, thickness),
            CFrame = cf * roblox.CFrame.new(xShift, sillH + winH / 2, 0),
            Color = wallColor,
            Material = roblox.Enum.Material.Concrete,
            Parent = parent,
        })
    end

    for i = 1, windowCount do
        local cx = -totalWidth / 2 + (i - 0.5) * segW
        local midY = sillH + winH / 2
        GeometryHelper.makePart({
            Name = name .. "_Glass_" .. tostring(i),
            Size = roblox.Vector3.new(glassW, winH, 0.25),
            CFrame = cf * roblox.CFrame.new(cx, midY, 0),
            Color = glassColor,
            Material = roblox.Enum.Material.Glass,
            Transparency = 0.26,
            Parent = parent,
        })
        -- Outer architectural window casing (Jambs, Lintel Header, Projecting Sill)
        for _, side in ipairs({ -1, 1 }) do
            GeometryHelper.makePart({
                Name = name .. "_Jamb_" .. tostring(i),
                Size = roblox.Vector3.new(0.45, winH, thickness + 0.4),
                CFrame = cf * roblox.CFrame.new(cx + side * (glassW / 2 - 0.15), midY, 0),
                Color = sashColor,
                Material = roblox.Enum.Material.SmoothPlastic,
                CanCollide = false,
                Parent = parent,
            })
        end
        GeometryHelper.makePart({
            Name = name .. "_Sill_" .. tostring(i),
            Size = roblox.Vector3.new(glassW + 1.1, 0.55, thickness + 0.9),
            CFrame = cf * roblox.CFrame.new(cx, sillH + 0.28, 0),
            Color = sillColor,
            Material = roblox.Enum.Material.Marble,
            Parent = parent,
        })
        GeometryHelper.makePart({
            Name = name .. "_Lintel_" .. tostring(i),
            Size = roblox.Vector3.new(glassW + 1.2, 0.7, thickness + 0.75),
            CFrame = cf * roblox.CFrame.new(cx, sillH + winH - 0.25, 0),
            Color = trimColor,
            Material = roblox.Enum.Material.Marble,
            Parent = parent,
        })
        -- Multi-pane cross muntin bars (1 vertical center + 2 horizontal transoms)
        GeometryHelper.makePart({
            Name = name .. "_MullionV_" .. tostring(i),
            Size = roblox.Vector3.new(0.28, winH - 0.4, 0.48),
            CFrame = cf * roblox.CFrame.new(cx, midY, 0),
            Color = sashColor,
            Material = roblox.Enum.Material.SmoothPlastic,
            CanCollide = false,
            Parent = parent,
        })
        for _, hy in ipairs({ -winH * 0.17, winH * 0.17 }) do
            GeometryHelper.makePart({
                Name = name .. "_TransomH_" .. tostring(i),
                Size = roblox.Vector3.new(glassW - 0.2, 0.26, 0.48),
                CFrame = cf * roblox.CFrame.new(cx, midY + hy, 0),
                Color = sashColor,
                Material = roblox.Enum.Material.SmoothPlastic,
                CanCollide = false,
                Parent = parent,
            })
        end
    end
end

function GeometryHelper.buildArchPortal(
    parent: any,
    name: string,
    baseCenterPos: any,
    width: number,
    height: number,
    depth: number,
    wallColor: any,
    alongZ: boolean
)
    local rot = if alongZ then math.rad(90) else 0
    local cf = roblox.CFrame.new(baseCenterPos) * roblox.CFrame.Angles(0, rot, 0)
    local pierW = width * 0.24
    local openW = width - pierW * 2
    local springY = height * 0.56
    local topWallH = math.max(3, height * 0.2)

    for _, side in ipairs({ -1, 1 }) do
        GeometryHelper.makePart({
            Name = name .. "_Pier",
            Size = roblox.Vector3.new(pierW, springY + topWallH, depth),
            CFrame = cf * roblox.CFrame.new(side * (width / 2 - pierW / 2), (springY + topWallH) / 2, 0),
            Color = wallColor,
            Material = roblox.Enum.Material.Concrete,
            Parent = parent,
        })
        GeometryHelper.makePart({
            Name = name .. "_PierCap",
            Size = roblox.Vector3.new(pierW + 0.6, 0.9, depth + 0.6),
            CFrame = cf * roblox.CFrame.new(side * (width / 2 - pierW / 2), springY, 0),
            Color = roblox.Color3.fromRGB(228, 224, 216),
            Material = roblox.Enum.Material.Marble,
            Parent = parent,
        })
    end

    GeometryHelper.makePart({
        Name = name .. "_Entablature",
        Size = roblox.Vector3.new(width + 0.6, topWallH, depth + 0.4),
        CFrame = cf * roblox.CFrame.new(0, height - topWallH / 2, 0),
        Color = wallColor,
        Material = roblox.Enum.Material.Concrete,
        Parent = parent,
    })

    local rad = openW / 2
    local archSteps = 6
    for s = 1, archSteps do
        local a0 = math.pi * (s - 1) / archSteps
        local a1 = math.pi * s / archSteps
        local amid = (a0 + a1) / 2
        local segLen = math.pi * rad / archSteps + 0.4
        local ax = -math.cos(amid) * rad
        local ay = springY + math.sin(amid) * (rad * 0.72)
        local tilt = math.atan2(math.sin(a1) - math.sin(a0), -(math.cos(a1) - math.cos(a0)))
        GeometryHelper.makePart({
            Name = name .. "_ArchVoussoir_" .. tostring(s),
            Size = roblox.Vector3.new(segLen, 1.4, depth + 0.25),
            CFrame = cf * roblox.CFrame.new(ax, ay, 0) * roblox.CFrame.Angles(0, 0, tilt),
            Color = roblox.Color3.fromRGB(234, 230, 222),
            Material = roblox.Enum.Material.Marble,
            Parent = parent,
        })
    end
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
        Size = roblox.Vector3.new(0.8, 11, 1.8),
        CFrame = cf * roblox.CFrame.new(-4.4, 5.5, 0),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "FrameRight",
        Size = roblox.Vector3.new(0.8, 11, 1.8),
        CFrame = cf * roblox.CFrame.new(4.4, 5.5, 0),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "FrameTop",
        Size = roblox.Vector3.new(9.6, 0.8, 1.8),
        CFrame = cf * roblox.CFrame.new(0, 10.9, 0),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    local leaf = GeometryHelper.makePart({
        Name = "DoorLeaf",
        Size = roblox.Vector3.new(8, 10.5, 0.7),
        CFrame = cf * roblox.CFrame.new(0, 5.25, 0),
        Color = roblox.Color3.fromRGB(78, 44, 24),
        Material = roblox.Enum.Material.Wood,
        Parent = m,
    })

    local prompt = roblox.Instance.new("ProximityPrompt")
    prompt.ActionText = string.format("Open Door (L%d)", clearance)
    prompt.ObjectText = name
    prompt.MaxActivationDistance = 10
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
    local booth = GeometryHelper.makePart({
        Name = "GuardBooth",
        Size = roblox.Vector3.new(8, 9.5, 8),
        CFrame = cf * roblox.CFrame.new(-10.5, 4.75, 0),
        Color = roblox.Color3.fromRGB(245, 243, 238),
        Material = roblox.Enum.Material.Concrete,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "BoothRoof",
        Size = roblox.Vector3.new(10.5, 1.2, 10.5),
        CFrame = cf * roblox.CFrame.new(-10.5, 10.1, 0),
        Color = roblox.Color3.fromRGB(110, 44, 34),
        Material = roblox.Enum.Material.Slate,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "BoothGlass",
        Size = roblox.Vector3.new(8.2, 3.2, 6.2),
        CFrame = cf * roblox.CFrame.new(-10.5, 6.2, 0),
        Color = roblox.Color3.fromRGB(115, 160, 195),
        Material = roblox.Enum.Material.Glass,
        Transparency = 0.4,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "BarrierPedestal",
        Size = roblox.Vector3.new(1.8, 4.2, 1.8),
        CFrame = cf * roblox.CFrame.new(-5.5, 2.1, 0),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    local boothPrompt = roblox.Instance.new("ProximityPrompt")
    boothPrompt.ActionText = "Toggle Checkpoint Gate"
    boothPrompt.ObjectText = name
    boothPrompt.MaxActivationDistance = 12
    boothPrompt.Parent = booth

    local boom = GeometryHelper.makePart({
        Name = "BoomArm",
        Size = roblox.Vector3.new(14, 0.6, 0.6),
        CFrame = cf * roblox.CFrame.new(1.5, 3.6, 0),
        Color = roblox.Color3.fromRGB(185, 28, 28),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    boom:SetAttribute("ClosedCFrame", boom.CFrame)
end

function GeometryHelper.buildFenceSegment(parent: any, pos: any, length: number, alongZ: boolean?)
    local fModel = GeometryHelper.makeModel("PalaceFence", parent)
    local rot = if alongZ then math.rad(90) else 0
    local cf = roblox.CFrame.new(pos) * roblox.CFrame.Angles(0, rot, 0)
    local stone = roblox.Color3.fromRGB(238, 236, 230)
    local iron = roblox.Color3.fromRGB(22, 24, 28)
    local gold = roblox.Color3.fromRGB(201, 162, 39)

    GeometryHelper.makePart({
        Name = "StonePlinth",
        Size = roblox.Vector3.new(length, 2.2, 1.8),
        CFrame = cf * roblox.CFrame.new(0, 1.1, 0),
        Color = stone,
        Material = roblox.Enum.Material.Concrete,
        Parent = fModel,
    })
    GeometryHelper.makePart({
        Name = "RailTop",
        Size = roblox.Vector3.new(length, 0.45, 0.45),
        CFrame = cf * roblox.CFrame.new(0, 9.2, 0),
        Color = iron,
        Material = roblox.Enum.Material.Metal,
        Parent = fModel,
    })
    GeometryHelper.makePart({
        Name = "RailMid",
        Size = roblox.Vector3.new(length, 0.35, 0.35),
        CFrame = cf * roblox.CFrame.new(0, 5.2, 0),
        Color = iron,
        Material = roblox.Enum.Material.Metal,
        Parent = fModel,
    })

    local numPiers = math.max(1, math.floor(length / 18))
    for i = 0, numPiers do
        local xOff = -length / 2 + i * (length / numPiers)
        GeometryHelper.makePart({
            Name = "StonePier",
            Size = roblox.Vector3.new(2.2, 10.6, 2.2),
            CFrame = cf * roblox.CFrame.new(xOff, 5.3, 0),
            Color = stone,
            Material = roblox.Enum.Material.Marble,
            Parent = fModel,
        })
        GeometryHelper.makePart({
            Name = "PierFinial",
            Size = roblox.Vector3.new(1.2, 1.0, 1.2),
            CFrame = cf * roblox.CFrame.new(xOff, 11.1, 0),
            Color = gold,
            Material = roblox.Enum.Material.Metal,
            Parent = fModel,
        })
    end

    local spacing = 3.2
    local xCur = -length / 2 + spacing
    while xCur < length / 2 - 1.5 do
        GeometryHelper.makePart({
            Name = "Picket",
            Size = roblox.Vector3.new(0.35, 7.6, 0.35),
            CFrame = cf * roblox.CFrame.new(xCur, 6.0, 0),
            Color = iron,
            Material = roblox.Enum.Material.Metal,
            CanCollide = false,
            Parent = fModel,
        })
        xCur += spacing
    end
end

function GeometryHelper.buildTree(parent: any, pos: any, variant: string?)
    local kind = variant or "Banyan"
    local m = GeometryHelper.makeModel("Tree_" .. kind, parent)

    if kind == "Palm" then
        for s = 0, 3 do
            local drift = (s - 1.5) * 0.25
            GeometryHelper.makePart({
                Name = "PalmTrunk_" .. tostring(s),
                Size = roblox.Vector3.new(6.4, 1.5 - s * 0.14, 1.5 - s * 0.14),
                CFrame = roblox.CFrame.new(pos + roblox.Vector3.new(drift, 3.1 + s * 6.0, 0))
                    * roblox.CFrame.Angles(0, 0, math.rad(90 + (s - 1.5) * 2.5)),
                Shape = roblox.Enum.PartType.Cylinder,
                Color = roblox.Color3.fromRGB(108, 82, 58),
                Material = roblox.Enum.Material.Wood,
                Parent = m,
            })
        end
        for a = 0, 9 do
            local ang = math.rad(a * 36 + 12)
            local pitch = if a % 2 == 0 then -14 else -28
            local frondBase = GeometryHelper.makePart({
                Name = "PalmFrond_" .. tostring(a),
                Size = roblox.Vector3.new(1.8, 0.35, 6.8),
                CFrame = roblox.CFrame.new(pos + roblox.Vector3.new(0.2, 24.4, 0))
                    * roblox.CFrame.Angles(0, ang, 0)
                    * roblox.CFrame.new(0, 0, 3.2)
                    * roblox.CFrame.Angles(math.rad(pitch), 0, 0),
                Color = roblox.Color3.fromRGB(48, 108, 42),
                Material = roblox.Enum.Material.LeafyGrass,
                CanCollide = false,
                Parent = m,
            })
            frondBase:AddTag("CanopySway")
            local tip = GeometryHelper.makePart({
                Name = "PalmTip_" .. tostring(a),
                Size = roblox.Vector3.new(1.3, 0.28, 5.2),
                CFrame = roblox.CFrame.new(pos + roblox.Vector3.new(0.2, 23.4, 0))
                    * roblox.CFrame.Angles(0, ang, 0)
                    * roblox.CFrame.new(0, 0, 8.2)
                    * roblox.CFrame.Angles(math.rad(pitch - 20), 0, 0),
                Color = roblox.Color3.fromRGB(60, 122, 50),
                Material = roblox.Enum.Material.LeafyGrass,
                CanCollide = false,
                Parent = m,
            })
            tip:AddTag("CanopySway")
        end
    elseif kind == "Hedge" then
        GeometryHelper.makePart({
            Name = "HedgeCurb",
            Size = roblox.Vector3.new(10.8, 0.6, 4.2),
            Position = pos + roblox.Vector3.new(0, 0.3, 0),
            Color = roblox.Color3.fromRGB(230, 226, 218),
            Material = roblox.Enum.Material.Pavement,
            Parent = m,
        })
        GeometryHelper.makePart({
            Name = "HedgeBlock",
            Size = roblox.Vector3.new(10.0, 2.8, 3.4),
            Position = pos + roblox.Vector3.new(0, 1.9, 0),
            Color = roblox.Color3.fromRGB(46, 98, 42),
            Material = roblox.Enum.Material.LeafyGrass,
            Parent = m,
        })
    else
        GeometryHelper.makePart({
            Name = "Trunk",
            Size = roblox.Vector3.new(14.5, 2.6, 2.6),
            CFrame = roblox.CFrame.new(pos + roblox.Vector3.new(0, 7.2, 0))
                * roblox.CFrame.Angles(0, 0, math.rad(90)),
            Shape = roblox.Enum.PartType.Cylinder,
            Color = roblox.Color3.fromRGB(88, 60, 40),
            Material = roblox.Enum.Material.Wood,
            Parent = m,
        })
        for _, branch in ipairs({
            { rx = 25, rz = 72, ox = 1.6, oz = 0 },
            { rx = -22, rz = 108, ox = -1.6, oz = 1.1 },
            { rx = 18, rz = 95, ox = 0, oz = -1.5 },
        }) do
            GeometryHelper.makePart({
                Name = "Branch",
                Size = roblox.Vector3.new(8.5, 1.1, 1.1),
                CFrame = roblox.CFrame.new(pos + roblox.Vector3.new(branch.ox, 12.2, branch.oz))
                    * roblox.CFrame.Angles(math.rad(branch.rx), 0, math.rad(branch.rz)),
                Shape = roblox.Enum.PartType.Cylinder,
                Color = roblox.Color3.fromRGB(88, 60, 40),
                Material = roblox.Enum.Material.Wood,
                Parent = m,
            })
        end
        local clusters = {
            { sz = { 16, 10, 15 }, off = { 0, 17.5, 0 }, col = { 46, 102, 42 } },
            { sz = { 11, 8, 11 }, off = { 5.5, 15.2, -3.5 }, col = { 58, 118, 50 } },
            { sz = { 11, 8, 11 }, off = { -5.5, 15.6, 3.2 }, col = { 40, 92, 36 } },
            { sz = { 10, 7.5, 10 }, off = { 2.5, 15.0, 5.2 }, col = { 52, 112, 46 } },
            { sz = { 10, 7.5, 10 }, off = { -3.5, 16.0, -5.0 }, col = { 44, 98, 40 } },
            { sz = { 9, 6.5, 9 }, off = { 0, 20.5, 0.5 }, col = { 64, 126, 54 } },
        }
        for idx, cl in ipairs(clusters) do
            local leaf = GeometryHelper.makePart({
                Name = "Canopy_" .. tostring(idx),
                Size = roblox.Vector3.new(cl.sz[1], cl.sz[2], cl.sz[3]),
                Position = pos + roblox.Vector3.new(cl.off[1], cl.off[2], cl.off[3]),
                Shape = roblox.Enum.PartType.Ball,
                Color = roblox.Color3.fromRGB(cl.col[1], cl.col[2], cl.col[3]),
                Material = roblox.Enum.Material.LeafyGrass,
                CanCollide = false,
                Parent = m,
            })
            leaf:AddTag("CanopySway")
        end
    end
    return m
end

function GeometryHelper.buildIndonesianFlag(
    parent: any,
    name: string,
    pos: any,
    poleHeight: number,
    isCeremonial: boolean?
)
    local m = GeometryHelper.makeModel(name, parent)
    if isCeremonial then
        m:AddTag("CeremonialFlag")
        m:SetAttribute("TopY", pos.Y + poleHeight - 4)
        m:SetAttribute("LowY", pos.Y + 14)
    end
    GeometryHelper.makePart({
        Name = "Flagpole",
        Size = roblox.Vector3.new(poleHeight, 0.9, 0.9),
        CFrame = roblox.CFrame.new(pos + roblox.Vector3.new(0, poleHeight / 2, 0))
            * roblox.CFrame.Angles(0, 0, math.rad(90)),
        Shape = roblox.Enum.PartType.Cylinder,
        Color = roblox.Color3.fromRGB(226, 232, 240),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "PoleFinial",
        Size = roblox.Vector3.new(1.2, 1.2, 1.2),
        Position = pos + roblox.Vector3.new(0, poleHeight + 0.5, 0),
        Shape = roblox.Enum.PartType.Ball,
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    local clothY = pos.Y + poleHeight - 3.5
    GeometryHelper.makePart({
        Name = "FlagCloth",
        Size = roblox.Vector3.new(12, 2.8, 0.28),
        Position = roblox.Vector3.new(pos.X + 6.4, clothY, pos.Z),
        Color = roblox.Color3.fromRGB(220, 24, 28),
        Material = roblox.Enum.Material.SmoothPlastic,
        CanCollide = false,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "FlagClothWhite",
        Size = roblox.Vector3.new(12, 2.8, 0.28),
        Position = roblox.Vector3.new(pos.X + 6.4, clothY - 2.8, pos.Z),
        Color = roblox.Color3.fromRGB(255, 255, 255),
        Material = roblox.Enum.Material.SmoothPlastic,
        CanCollide = false,
        Parent = m,
    })
    return m
end

function GeometryHelper.buildStreetLamp(parent: any, pos: any, rotY: number?)
    local m = GeometryHelper.makeModel("StreetLamp", parent)
    local cf = roblox.CFrame.new(pos) * roblox.CFrame.Angles(0, math.rad(rotY or 0), 0)
    local metal = roblox.Color3.fromRGB(22, 26, 34)
    local gold = roblox.Color3.fromRGB(201, 162, 39)
    GeometryHelper.makePart({
        Name = "LampPlinth",
        Size = roblox.Vector3.new(1.8, 2.2, 1.8),
        CFrame = cf * roblox.CFrame.new(0, 1.1, 0),
        Color = metal,
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "Pole",
        Size = roblox.Vector3.new(0.75, 16.5, 0.75),
        CFrame = cf * roblox.CFrame.new(0, 9.25, 0),
        Color = metal,
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "CrownCollar",
        Size = roblox.Vector3.new(1.2, 0.5, 1.2),
        CFrame = cf * roblox.CFrame.new(0, 16.5, 0),
        Color = gold,
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "Arm",
        Size = roblox.Vector3.new(0.45, 0.45, 4.6),
        CFrame = cf * roblox.CFrame.new(0, 17.3, 2.0),
        Color = metal,
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    local bulb = GeometryHelper.makePart({
        Name = "Bulb",
        Size = roblox.Vector3.new(1.3, 1.4, 1.3),
        CFrame = cf * roblox.CFrame.new(0, 16.5, 3.9),
        Shape = roblox.Enum.PartType.Ball,
        Color = roblox.Color3.fromRGB(255, 240, 190),
        Material = roblox.Enum.Material.Neon,
        CanCollide = false,
        Parent = m,
    })
    local pl = roblox.Instance.new("PointLight")
    pl.Brightness = 0.75
    pl.Range = 36
    pl.Color = roblox.Color3.fromRGB(255, 234, 176)
    pl.Parent = bulb
end

function GeometryHelper.buildTrafficLight(parent: any, name: string, pos: any, rotY: number)
    local m = GeometryHelper.makeModel(name, parent)
    local cf = roblox.CFrame.new(pos) * roblox.CFrame.Angles(0, math.rad(rotY), 0)
    local poleColor = roblox.Color3.fromRGB(34, 38, 46)
    GeometryHelper.makePart({
        Name = "TrafficBase",
        Size = roblox.Vector3.new(1.8, 1.4, 1.8),
        CFrame = cf * roblox.CFrame.new(0, 0.7, 0),
        Color = poleColor,
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "TrafficPole",
        Size = roblox.Vector3.new(0.95, 18.5, 0.95),
        CFrame = cf * roblox.CFrame.new(0, 9.5, 0),
        Color = poleColor,
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "TrafficMastArm",
        Size = roblox.Vector3.new(0.65, 0.65, 16.5),
        CFrame = cf * roblox.CFrame.new(0, 17.8, 7.8),
        Color = poleColor,
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    for _, headZ in ipairs({ 7.5, 13.5 }) do
        GeometryHelper.makePart({
            Name = "SignalHousing",
            Size = roblox.Vector3.new(1.5, 3.8, 1.3),
            CFrame = cf * roblox.CFrame.new(0, 16.0, headZ),
            Color = roblox.Color3.fromRGB(18, 20, 24),
            Material = roblox.Enum.Material.SmoothPlastic,
            Parent = m,
        })
        local lensColor = if headZ > 10
            then roblox.Color3.fromRGB(34, 197, 94)
            else roblox.Color3.fromRGB(239, 68, 68)
        GeometryHelper.makePart({
            Name = "SignalLens",
            Size = roblox.Vector3.new(1.62, 0.85, 0.85),
            CFrame = cf * roblox.CFrame.new(0, if headZ > 10 then 14.9 else 17.0, headZ),
            Color = lensColor,
            Material = roblox.Enum.Material.Neon,
            CanCollide = false,
            Parent = m,
        })
    end
end

function GeometryHelper.buildWallSconce(parent: any, name: string, pos: any, rotY: number)
    local m = GeometryHelper.makeModel(name, parent)
    local cf = roblox.CFrame.new(pos) * roblox.CFrame.Angles(0, math.rad(rotY), 0)
    GeometryHelper.makePart({
        Name = "SconcePlate",
        Size = roblox.Vector3.new(0.9, 1.8, 0.35),
        CFrame = cf,
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        CanCollide = false,
        Parent = m,
    })
    local flame = GeometryHelper.makePart({
        Name = "SconceGlow",
        Size = roblox.Vector3.new(0.5, 0.8, 0.5),
        CFrame = cf * roblox.CFrame.new(0, 0.7, 0.5),
        Color = roblox.Color3.fromRGB(255, 224, 138),
        Material = roblox.Enum.Material.Neon,
        CanCollide = false,
        Parent = m,
    })
    local pl = roblox.Instance.new("PointLight")
    pl.Brightness = 0.65
    pl.Range = 22
    pl.Color = roblox.Color3.fromRGB(255, 226, 168)
    pl.Parent = flame
end

function GeometryHelper.buildInteriorWainscot(
    parent: any,
    name: string,
    pos: any,
    length: number,
    alongZ: boolean,
    panelColor: any?
)
    local rot = if alongZ then math.rad(90) else 0
    local cf = roblox.CFrame.new(pos) * roblox.CFrame.Angles(0, rot, 0)
    local col = panelColor or roblox.Color3.fromRGB(244, 242, 236)
    GeometryHelper.makePart({
        Name = name .. "_Dado",
        Size = roblox.Vector3.new(length, 4.4, 0.25),
        CFrame = cf * roblox.CFrame.new(0, 2.2, 0),
        Color = col,
        Material = roblox.Enum.Material.Wood,
        CanCollide = false,
        Parent = parent,
    })
    GeometryHelper.makePart({
        Name = name .. "_Rail",
        Size = roblox.Vector3.new(length + 0.1, 0.35, 0.4),
        CFrame = cf * roblox.CFrame.new(0, 4.45, 0),
        Color = roblox.Color3.fromRGB(228, 224, 214),
        Material = roblox.Enum.Material.Marble,
        CanCollide = false,
        Parent = parent,
    })
end

function GeometryHelper.buildCurtainPair(
    parent: any,
    name: string,
    pos: any,
    height: number,
    spanWidth: number,
    alongZ: boolean,
    drapeColor: any
)
    local rot = if alongZ then math.rad(90) else 0
    local cf = roblox.CFrame.new(pos) * roblox.CFrame.Angles(0, rot, 0)
    GeometryHelper.makePart({
        Name = name .. "_Rod",
        Size = roblox.Vector3.new(spanWidth + 2.2, 0.35, 0.35),
        CFrame = cf * roblox.CFrame.new(0, height - 0.5, 0.3),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        CanCollide = false,
        Parent = parent,
    })
    for _, side in ipairs({ -1, 1 }) do
        GeometryHelper.makePart({
            Name = name .. "_Drape",
            Size = roblox.Vector3.new(1.8, height - 0.6, 0.7),
            CFrame = cf * roblox.CFrame.new(side * (spanWidth / 2 - 0.6), (height - 0.6) / 2, 0.3),
            Color = drapeColor,
            Material = roblox.Enum.Material.Fabric,
            CanCollide = false,
            Parent = parent,
        })
    end
end

function GeometryHelper.buildExecutiveDesk(parent: any, name: string, pos: any, rotY: number)
    local m = GeometryHelper.makeModel(name, parent)
    local cf = roblox.CFrame.new(pos) * roblox.CFrame.Angles(0, math.rad(rotY), 0)
    local mahogany = roblox.Color3.fromRGB(92, 46, 24)
    local gold = roblox.Color3.fromRGB(201, 162, 39)

    GeometryHelper.makePart({
        Name = "DeskBody",
        Size = roblox.Vector3.new(11, 3.1, 5.2),
        CFrame = cf * roblox.CFrame.new(0, 1.55, 0),
        Color = mahogany,
        Material = roblox.Enum.Material.Wood,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "DeskTopTrim",
        Size = roblox.Vector3.new(11.6, 0.35, 5.8),
        CFrame = cf * roblox.CFrame.new(0, 3.25, 0),
        Color = mahogany,
        Material = roblox.Enum.Material.Wood,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "LeatherInlay",
        Size = roblox.Vector3.new(6.8, 0.08, 3.2),
        CFrame = cf * roblox.CFrame.new(0, 3.45, 0.4),
        Color = roblox.Color3.fromRGB(24, 42, 78),
        Material = roblox.Enum.Material.Leather,
        CanCollide = false,
        Parent = m,
    })
    local monitor = GeometryHelper.makePart({
        Name = "MonitorScreen",
        Size = roblox.Vector3.new(3.4, 1.9, 0.2),
        CFrame = cf * roblox.CFrame.new(-1.8, 4.6, -1.0) * roblox.CFrame.Angles(0, math.rad(14), 0),
        Color = roblox.Color3.fromRGB(16, 24, 38),
        Material = roblox.Enum.Material.Glass,
        Parent = m,
    })
    GeometryHelper.addSign(
        monitor,
        "RI-1 EXECUTIVE\nSIAGA IV • NORMAL",
        roblox.Color3.fromRGB(12, 18, 30),
        roblox.Color3.fromRGB(74, 222, 128)
    )
    GeometryHelper.makePart({
        Name = "DeskLampShade",
        Size = roblox.Vector3.new(1.4, 0.8, 1.4),
        CFrame = cf * roblox.CFrame.new(4.1, 4.6, -1.2),
        Color = gold,
        Material = roblox.Enum.Material.Metal,
        CanCollide = false,
        Parent = m,
    })
end

function GeometryHelper.makeSpawn(parent: any, tag: string, pos: any, teamColor: any?)
    local sp = roblox.Instance.new("SpawnLocation")
    sp.Name = tag
    sp.Size = roblox.Vector3.new(8, 1, 8)
    sp.CFrame = roblox.CFrame.new(pos)
    sp.Anchored = true
    sp.CanCollide = false
    sp.Transparency = 1
    sp.Duration = 0
    if teamColor then
        sp.TeamColor = roblox.BrickColor.new("Medium stone grey")
    end
    sp:AddTag(tag)
    sp.Parent = parent
    return sp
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
        Size = roblox.Vector3.new(3.5, 0.5, 3.5),
        Position = pos,
        Color = roblox.Color3.fromRGB(255, 248, 225),
        Material = roblox.Enum.Material.Neon,
        CanCollide = false,
        Parent = parent,
    })
    local pl = roblox.Instance.new("PointLight")
    pl.Brightness = brightness or 1.4
    pl.Range = range or 60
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

return GeometryHelper
