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
    local trimColor = roblox.Color3.fromRGB(228, 225, 218)
    local glassColor = roblox.Color3.fromRGB(115, 160, 195)
    local frameColor = roblox.Color3.fromRGB(30, 41, 59)

    local sillH = math.min(4.2, height * 0.2)
    local winH = height * 0.52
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

    local segW = totalWidth / windowCount
    local pierW = math.max(2.0, segW * 0.34)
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
        GeometryHelper.makePart({
            Name = name .. "_Glass_" .. tostring(i),
            Size = roblox.Vector3.new(glassW, winH, 0.35),
            CFrame = cf * roblox.CFrame.new(cx, sillH + winH / 2, 0),
            Color = glassColor,
            Material = roblox.Enum.Material.Glass,
            Transparency = 0.42,
            Parent = parent,
        })
        GeometryHelper.makePart({
            Name = name .. "_Mullion_" .. tostring(i),
            Size = roblox.Vector3.new(0.4, winH, 0.55),
            CFrame = cf * roblox.CFrame.new(cx, sillH + winH / 2, 0),
            Color = frameColor,
            Material = roblox.Enum.Material.Metal,
            Parent = parent,
        })
        GeometryHelper.makePart({
            Name = name .. "_Sill_" .. tostring(i),
            Size = roblox.Vector3.new(glassW + 1.0, 0.5, thickness + 0.8),
            CFrame = cf * roblox.CFrame.new(cx, sillH + 0.25, 0),
            Color = trimColor,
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
        GeometryHelper.makePart({
            Name = "PalmTrunk",
            Size = roblox.Vector3.new(24, 1.6, 1.6),
            CFrame = roblox.CFrame.new(pos + roblox.Vector3.new(0, 12, 0))
                * roblox.CFrame.Angles(0, 0, math.rad(90)),
            Shape = roblox.Enum.PartType.Cylinder,
            Color = roblox.Color3.fromRGB(110, 82, 58),
            Material = roblox.Enum.Material.Wood,
            Parent = m,
        })
        for a = 0, 5 do
            local ang = math.rad(a * 60)
            GeometryHelper.makePart({
                Name = "PalmFrond_" .. tostring(a),
                Size = roblox.Vector3.new(2.4, 0.5, 9),
                CFrame = roblox.CFrame.new(pos + roblox.Vector3.new(0, 23.8, 0))
                    * roblox.CFrame.Angles(0, ang, 0)
                    * roblox.CFrame.new(0, 0, 4.2)
                    * roblox.CFrame.Angles(math.rad(-18), 0, 0),
                Color = roblox.Color3.fromRGB(46, 118, 42),
                Material = roblox.Enum.Material.Grass,
                CanCollide = false,
                Parent = m,
            })
        end
    elseif kind == "Hedge" then
        GeometryHelper.makePart({
            Name = "HedgeBlock",
            Size = roblox.Vector3.new(10, 3.2, 3.5),
            Position = pos + roblox.Vector3.new(0, 1.6, 0),
            Color = roblox.Color3.fromRGB(42, 102, 42),
            Material = roblox.Enum.Material.Grass,
            Parent = m,
        })
    else
        GeometryHelper.makePart({
            Name = "Trunk",
            Size = roblox.Vector3.new(14, 2.4, 2.4),
            CFrame = roblox.CFrame.new(pos + roblox.Vector3.new(0, 7, 0))
                * roblox.CFrame.Angles(0, 0, math.rad(90)),
            Shape = roblox.Enum.PartType.Cylinder,
            Color = roblox.Color3.fromRGB(92, 62, 40),
            Material = roblox.Enum.Material.Wood,
            Parent = m,
        })
        GeometryHelper.makePart({
            Name = "CanopyMain",
            Size = roblox.Vector3.new(14, 9, 14),
            Position = pos + roblox.Vector3.new(0, 15, 0),
            Shape = roblox.Enum.PartType.Ball,
            Color = roblox.Color3.fromRGB(48, 114, 44),
            Material = roblox.Enum.Material.Grass,
            CanCollide = false,
            Parent = m,
        })
        GeometryHelper.makePart({
            Name = "CanopySub1",
            Size = roblox.Vector3.new(10, 7, 10),
            Position = pos + roblox.Vector3.new(4, 13.5, -3),
            Shape = roblox.Enum.PartType.Ball,
            Color = roblox.Color3.fromRGB(58, 128, 52),
            Material = roblox.Enum.Material.Grass,
            CanCollide = false,
            Parent = m,
        })
        GeometryHelper.makePart({
            Name = "CanopySub2",
            Size = roblox.Vector3.new(10, 7, 10),
            Position = pos + roblox.Vector3.new(-4, 14, 3),
            Shape = roblox.Enum.PartType.Ball,
            Color = roblox.Color3.fromRGB(42, 102, 38),
            Material = roblox.Enum.Material.Grass,
            CanCollide = false,
            Parent = m,
        })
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
    local metal = roblox.Color3.fromRGB(24, 30, 42)
    GeometryHelper.makePart({
        Name = "Pole",
        Size = roblox.Vector3.new(0.8, 17, 0.8),
        CFrame = cf * roblox.CFrame.new(0, 8.5, 0),
        Color = metal,
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "Arm",
        Size = roblox.Vector3.new(0.5, 0.5, 4.5),
        CFrame = cf * roblox.CFrame.new(0, 16.8, 2.0),
        Color = metal,
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
    local bulb = GeometryHelper.makePart({
        Name = "Bulb",
        Size = roblox.Vector3.new(1.4, 0.6, 1.8),
        CFrame = cf * roblox.CFrame.new(0, 16.4, 3.8),
        Color = roblox.Color3.fromRGB(254, 240, 138),
        Material = roblox.Enum.Material.Neon,
        CanCollide = false,
        Parent = m,
    })
    local pl = roblox.Instance.new("PointLight")
    pl.Brightness = 0.8
    pl.Range = 36
    pl.Color = roblox.Color3.fromRGB(255, 236, 179)
    pl.Parent = bulb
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
