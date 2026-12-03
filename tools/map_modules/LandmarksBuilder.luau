--!strict
--[[
    LandmarksBuilder.luau
    Builds Central Jakarta Roads with curbs/sidewalks/crosswalks/streetlamps/palms,
    landscaped Merdeka Square Park, iconic multi-tier Monas with flared Cawan, tapered
    obelisk, and glowing Golden Lidah Api flame, plus surrounding Jakarta skyline towers.
]]

local roblox = require("@lune/roblox")
local GeometryHelper = require("./GeometryHelper")

local LandmarksBuilder = {}

local function buildRoadWithCurbs(
    parent: any,
    name: string,
    pos: any,
    length: number,
    width: number,
    alongZ: boolean
)
    local roadColor = roblox.Color3.fromRGB(45, 48, 54)
    local curbColor = roblox.Color3.fromRGB(190, 190, 186)
    local rot = if alongZ then math.rad(90) else 0
    local cf = roblox.CFrame.new(pos) * roblox.CFrame.Angles(0, rot, 0)

    GeometryHelper.makePart({
        Name = name,
        Size = roblox.Vector3.new(length, 0.4, width),
        CFrame = cf * roblox.CFrame.new(0, 0.2, 0),
        Color = roadColor,
        Material = roblox.Enum.Material.Asphalt,
        Parent = parent,
    })
    for _, side in ipairs({ -1, 1 }) do
        GeometryHelper.makePart({
            Name = name .. "_Sidewalk",
            Size = roblox.Vector3.new(length, 0.65, 6),
            CFrame = cf * roblox.CFrame.new(0, 0.325, side * (width / 2 + 3)),
            Color = curbColor,
            Material = roblox.Enum.Material.Concrete,
            Parent = parent,
        })
    end
    local step = 28
    local xCur = -length / 2 + 16
    while xCur < length / 2 - 16 do
        GeometryHelper.makePart({
            Name = name .. "_Dash",
            Size = roblox.Vector3.new(12, 0.1, 1.0),
            CFrame = cf * roblox.CFrame.new(xCur, 0.45, 0),
            Color = roblox.Color3.fromRGB(248, 250, 252),
            CanCollide = false,
            Parent = parent,
        })
        xCur += step
    end
end

local function buildSkylineTower(
    parent: any,
    name: string,
    pos: any,
    w: number,
    h: number,
    d: number,
    color: any
)
    local m = GeometryHelper.makeModel(name, parent)
    GeometryHelper.makePart({
        Name = "Core",
        Size = roblox.Vector3.new(w, h, d),
        Position = pos + roblox.Vector3.new(0, h / 2, 0),
        Color = color,
        Material = roblox.Enum.Material.Concrete,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "GlassCurtain",
        Size = roblox.Vector3.new(w + 0.6, h * 0.86, d + 0.6),
        Position = pos + roblox.Vector3.new(0, h / 2, 0),
        Color = roblox.Color3.fromRGB(92, 138, 175),
        Material = roblox.Enum.Material.Glass,
        Transparency = 0.35,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "Crown",
        Size = roblox.Vector3.new(w * 0.72, 6, d * 0.72),
        Position = pos + roblox.Vector3.new(0, h + 3, 0),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
end

function LandmarksBuilder.build(mapFolder: any)
    local landmarks = GeometryHelper.makeModel("CentralJakarta_RoadsAndMonas", mapFolder)
    local marble = roblox.Color3.fromRGB(244, 242, 236)
    local stone = roblox.Color3.fromRGB(208, 204, 196)
    local gold = roblox.Color3.fromRGB(234, 179, 8)

    GeometryHelper.makePart({
        Name = "JakartaGround",
        Size = roblox.Vector3.new(1350, 2, 1250),
        Position = roblox.Vector3.new(0, -1, 60),
        Color = roblox.Color3.fromRGB(72, 114, 62),
        Material = roblox.Enum.Material.Grass,
        Parent = landmarks,
    })

    buildRoadWithCurbs(landmarks, "Jalan_MedanMerdekaUtara", roblox.Vector3.new(0, 0, 112), 514, 34, false)
    buildRoadWithCurbs(landmarks, "Jalan_Veteran", roblox.Vector3.new(0, 0, -210), 514, 30, false)
    buildRoadWithCurbs(landmarks, "Jalan_MedanMerdekaSelatan", roblox.Vector3.new(0, 0, 420), 514, 34, false)
    buildRoadWithCurbs(
        landmarks,
        "Jalan_MedanMerdekaBarat",
        roblox.Vector3.new(-240, 0.04, 100),
        820,
        34,
        true
    )
    buildRoadWithCurbs(
        landmarks,
        "Jalan_MedanMerdekaTimur",
        roblox.Vector3.new(240, 0.04, 100),
        820,
        34,
        true
    )

    buildRoadWithCurbs(landmarks, "Driveway_IstanaSouth", roblox.Vector3.new(0, -0.04, 92), 16, 22, true)
    buildRoadWithCurbs(landmarks, "Driveway_IstanaEast", roblox.Vector3.new(196, -0.04, 20), 50, 22, false)
    buildRoadWithCurbs(landmarks, "Driveway_Ministry", roblox.Vector3.new(-278, -0.04, -40), 42, 22, false)
    buildRoadWithCurbs(landmarks, "Driveway_DPR", roblox.Vector3.new(-278, -0.04, 360), 42, 26, false)
    buildRoadWithCurbs(landmarks, "Driveway_Polri", roblox.Vector3.new(278, -0.04, -60), 42, 24, false)
    buildRoadWithCurbs(landmarks, "Driveway_TNI", roblox.Vector3.new(278, -0.04, 120), 42, 24, false)
    buildRoadWithCurbs(landmarks, "Driveway_Press", roblox.Vector3.new(278, -0.04, 290), 42, 22, false)
    buildRoadWithCurbs(landmarks, "Driveway_Hotel", roblox.Vector3.new(-115, -0.04, -234), 24, 22, true)
    buildRoadWithCurbs(landmarks, "Driveway_KPU", roblox.Vector3.new(115, -0.04, -234), 24, 22, true)

    for x = -200, 200, 64 do
        GeometryHelper.buildStreetLamp(landmarks, roblox.Vector3.new(x, 0, 91), 0)
        GeometryHelper.buildStreetLamp(landmarks, roblox.Vector3.new(x, 0, -191), 180)
        GeometryHelper.buildTree(landmarks, roblox.Vector3.new(x + 24, 0, 132), "Palm")
    end
    for z = -160, 380, 75 do
        GeometryHelper.buildStreetLamp(landmarks, roblox.Vector3.new(-219, 0, z), 90)
        GeometryHelper.buildStreetLamp(landmarks, roblox.Vector3.new(219, 0, z), -90)
    end

    local monas = GeometryHelper.makeModel("MonasMonument", landmarks)
    GeometryHelper.makePart({
        Name = "MerdekaSquare_Plaza",
        Size = roblox.Vector3.new(260, 0.6, 240),
        Position = roblox.Vector3.new(0, 0.3, 265),
        Color = stone,
        Material = roblox.Enum.Material.Concrete,
        Parent = monas,
    })
    for _, qx in ipairs({ -88, 88 }) do
        for _, qz in ipairs({ 205, 325 }) do
            GeometryHelper.makePart({
                Name = "ParkLawn",
                Size = roblox.Vector3.new(74, 0.3, 74),
                Position = roblox.Vector3.new(qx, 0.72, qz),
                Color = roblox.Color3.fromRGB(64, 126, 58),
                Material = roblox.Enum.Material.Grass,
                Parent = monas,
            })
            GeometryHelper.buildTree(monas, roblox.Vector3.new(qx - 18, 0.8, qz - 18), "Banyan")
            GeometryHelper.buildTree(monas, roblox.Vector3.new(qx + 18, 0.8, qz + 18), "Palm")
        end
    end

    for tier = 0, 3 do
        local sz = 96 - tier * 8
        GeometryHelper.makePart({
            Name = "Monas_Terrace_" .. tostring(tier),
            Size = roblox.Vector3.new(sz, 1.4, sz),
            Position = roblox.Vector3.new(0, 0.9 + tier * 1.4, 265),
            Color = marble,
            Material = roblox.Enum.Material.Marble,
            Parent = monas,
        })
    end
    for c = 0, 2 do
        local cw = 46 + c * 9
        GeometryHelper.makePart({
            Name = "Monas_CawanTier_" .. tostring(c),
            Size = roblox.Vector3.new(cw, 4.2, cw),
            Position = roblox.Vector3.new(0, 8.2 + c * 4.2, 265),
            Color = roblox.Color3.fromRGB(238, 236, 230),
            Material = roblox.Enum.Material.Marble,
            Parent = monas,
        })
    end
    GeometryHelper.makePart({
        Name = "Monas_CawanRim",
        Size = roblox.Vector3.new(66, 1.6, 66),
        Position = roblox.Vector3.new(0, 19.6, 265),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = monas,
    })

    for seg = 0, 9 do
        local w = 22 - seg * 1.25
        GeometryHelper.makePart({
            Name = "Monas_Shaft_" .. tostring(seg),
            Size = roblox.Vector3.new(w, 13.5, w),
            Position = roblox.Vector3.new(0, 26.5 + seg * 13.4, 265),
            Color = marble,
            Material = roblox.Enum.Material.Marble,
            Parent = monas,
        })
    end
    GeometryHelper.makePart({
        Name = "Monas_TopDeck",
        Size = roblox.Vector3.new(17, 3.2, 17),
        Position = roblox.Vector3.new(0, 155.5, 265),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = monas,
    })
    GeometryHelper.makePart({
        Name = "Monas_FlameBase",
        Size = roblox.Vector3.new(9, 7, 9),
        Position = roblox.Vector3.new(0, 160.5, 265),
        Color = gold,
        Material = roblox.Enum.Material.Neon,
        Parent = monas,
    })
    GeometryHelper.makePart({
        Name = "Monas_FlameMid",
        Size = roblox.Vector3.new(6.5, 9, 6.5),
        Position = roblox.Vector3.new(0, 167.5, 265),
        Color = roblox.Color3.fromRGB(250, 204, 21),
        Material = roblox.Enum.Material.Neon,
        Parent = monas,
    })
    local flameTip = GeometryHelper.makePart({
        Name = "Monas_GoldenFlame",
        Size = roblox.Vector3.new(3.6, 9, 3.6),
        Position = roblox.Vector3.new(0, 174.5, 265),
        Color = roblox.Color3.fromRGB(254, 240, 138),
        Material = roblox.Enum.Material.Neon,
        Parent = monas,
    })
    local flameLight = roblox.Instance.new("PointLight")
    flameLight.Brightness = 2.0
    flameLight.Range = 95
    flameLight.Color = roblox.Color3.fromRGB(253, 224, 71)
    flameLight.Parent = flameTip

    local stage = GeometryHelper.makePart({
        Name = "Monas_RallyStage",
        Size = roblox.Vector3.new(44, 3, 22),
        Position = roblox.Vector3.new(0, 1.5, 192),
        Color = roblox.Color3.fromRGB(30, 41, 59),
        Parent = monas,
    })
    GeometryHelper.addSign(stage, "MIMBAR KEHORMATAN MONAS")
    GeometryHelper.makePart({
        Name = "Monas_StageCanopy",
        Size = roblox.Vector3.new(46, 1.5, 24),
        Position = roblox.Vector3.new(0, 16, 192),
        Color = roblox.Color3.fromRGB(185, 28, 28),
        Parent = monas,
    })
    for _, sx in ipairs({ -20, 20 }) do
        GeometryHelper.makePart({
            Name = "StagePillar",
            Size = roblox.Vector3.new(1.5, 13, 1.5),
            Position = roblox.Vector3.new(sx, 9.5, 182),
            Color = roblox.Color3.fromRGB(201, 162, 39),
            Parent = monas,
        })
    end
    GeometryHelper.buildInteractiveTerminal(
        monas,
        "Terminal_MonasRallyStage",
        "WorldTerminal",
        roblox.Vector3.new(0, 3, 188),
        roblox.Color3.fromRGB(201, 162, 39),
        "Speak at Monas Rally Stage",
        "National Rally Podium",
        { PanelName = "PressBriefing" }
    )
    GeometryHelper.buildIndonesianFlag(monas, "MonasFlag_L", roblox.Vector3.new(-32, 0.6, 192), 26, false)
    GeometryHelper.buildIndonesianFlag(monas, "MonasFlag_R", roblox.Vector3.new(32, 0.6, 192), 26, false)

    GeometryHelper.buildCCTVCamera(
        monas,
        "CCTV_MonasSquare",
        "Monas Rally Square",
        roblox.Vector3.new(-35, 24, 180),
        roblox.Vector3.new(0, 4, 245)
    )
    GeometryHelper.makeSpawn(monas, "Spawn_Monas", roblox.Vector3.new(0, 2, 164))

    local skyline = GeometryHelper.makeModel("JakartaSkyline", landmarks)
    local towerPalette = {
        roblox.Color3.fromRGB(30, 41, 59),
        roblox.Color3.fromRGB(51, 65, 85),
        roblox.Color3.fromRGB(71, 85, 105),
    }
    local towerSpecs = {
        { x = -490, z = -220, w = 54, h = 140, d = 54 },
        { x = -490, z = 40, w = 60, h = 185, d = 52 },
        { x = -490, z = 240, w = 50, h = 125, d = 50 },
        { x = 490, z = -200, w = 58, h = 165, d = 54 },
        { x = 490, z = 20, w = 54, h = 145, d = 50 },
        { x = 490, z = 410, w = 62, h = 195, d = 56 },
        { x = -220, z = 540, w = 66, h = 175, d = 52 },
        { x = 0, z = 545, w = 74, h = 215, d = 58 },
        { x = 220, z = 540, w = 64, h = 160, d = 52 },
        { x = -320, z = -380, w = 56, h = 135, d = 50 },
        { x = 320, z = -380, w = 58, h = 155, d = 52 },
    }
    for idx, ts in ipairs(towerSpecs) do
        buildSkylineTower(
            skyline,
            "JakartaTower_" .. tostring(idx),
            roblox.Vector3.new(ts.x, 0, ts.z),
            ts.w,
            ts.h,
            ts.d,
            towerPalette[((idx - 1) % #towerPalette) + 1]
        )
    end
end

return LandmarksBuilder
