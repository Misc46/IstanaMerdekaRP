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

local function buildSidewalkSegments(
    parent: any,
    name: string,
    alongZ: boolean,
    fixedCoord: number,
    rangeStart: number,
    rangeEnd: number,
    gaps: { { number } }
)
    local curbColor = roblox.Color3.fromRGB(242, 238, 232)
    local spans: { { number } } = {}
    local cur = rangeStart
    for _, gap in ipairs(gaps) do
        local gs, ge = gap[1], gap[2]
        if gs > cur + 0.5 then
            table.insert(spans, { cur, gs })
        end
        if ge > cur then
            cur = ge
        end
    end
    if rangeEnd > cur + 0.5 then
        table.insert(spans, { cur, rangeEnd })
    end

    for idx, span in ipairs(spans) do
        local s0, s1 = span[1], span[2]
        local len = s1 - s0
        local mid = (s0 + s1) / 2
        local size = if alongZ then roblox.Vector3.new(6, 0.56, len) else roblox.Vector3.new(len, 0.56, 6)
        local pos = if alongZ
            then roblox.Vector3.new(fixedCoord, 0.28, mid)
            else roblox.Vector3.new(mid, 0.28, fixedCoord)
        GeometryHelper.makePart({
            Name = name .. "_" .. tostring(idx),
            Size = size,
            CFrame = roblox.CFrame.new(pos),
            Color = curbColor,
            Material = roblox.Enum.Material.Pavement,
            Parent = parent,
        })
    end
end

local function buildRoadWithDashes(
    parent: any,
    name: string,
    pos: any,
    length: number,
    width: number,
    alongZ: boolean,
    dashSkipIntervals: { { number } }?
)
    local roadColor = roblox.Color3.fromRGB(224, 228, 236)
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

    local step = 28
    local xCur = -length / 2 + 16
    local baseCoord = if alongZ then pos.Z else pos.X
    local dashTopY = if alongZ then 0.45 else 0.41
    while xCur < length / 2 - 16 do
        local worldAxis = baseCoord + (if alongZ then -xCur else xCur)
        local skip = false
        if dashSkipIntervals then
            for _, iv in ipairs(dashSkipIntervals) do
                if worldAxis >= iv[1] and worldAxis <= iv[2] then
                    skip = true
                    break
                end
            end
        end
        if not skip then
            for _, yellowSide in ipairs({ -0.55, 0.55 }) do
                GeometryHelper.makePart({
                    Name = name .. "_YellowCenter",
                    Size = roblox.Vector3.new(26, 0.05, 0.42),
                    CFrame = cf * roblox.CFrame.new(xCur, dashTopY, yellowSide),
                    Color = roblox.Color3.fromRGB(234, 179, 8),
                    Material = roblox.Enum.Material.SmoothPlastic,
                    CanCollide = false,
                    Parent = parent,
                })
            end
            for _, laneSide in ipairs({ -width * 0.25, width * 0.25 }) do
                GeometryHelper.makePart({
                    Name = name .. "_LaneDash",
                    Size = roblox.Vector3.new(10, 0.05, 0.45),
                    CFrame = cf * roblox.CFrame.new(xCur, dashTopY, laneSide),
                    Color = roblox.Color3.fromRGB(246, 248, 250),
                    Material = roblox.Enum.Material.SmoothPlastic,
                    CanCollide = false,
                    Parent = parent,
                })
            end
        end
        xCur += step
    end
end

local function buildCrosswalk(
    parent: any,
    name: string,
    center: any,
    width: number,
    alongZ: boolean,
    topY: number
)
    local rot = if alongZ then math.rad(90) else 0
    local cf = roblox.CFrame.new(center) * roblox.CFrame.Angles(0, rot, 0)
    local stripes = math.floor(width / 5) - 1
    local startZ = -((stripes - 1) * 4.5) / 2
    for i = 0, stripes - 1 do
        GeometryHelper.makePart({
            Name = name .. "_" .. tostring(i + 1),
            Size = roblox.Vector3.new(6, 0.06, 2.2),
            CFrame = cf * roblox.CFrame.new(0, topY - 0.03, startZ + i * 4.5),
            Color = roblox.Color3.fromRGB(245, 247, 250),
            Material = roblox.Enum.Material.SmoothPlastic,
            CanCollide = false,
            Parent = parent,
        })
    end
end

local function buildDriveway(
    parent: any,
    name: string,
    pos: any,
    length: number,
    width: number,
    alongZ: boolean
)
    local roadColor = roblox.Color3.fromRGB(224, 228, 236)
    local rot = if alongZ then math.rad(90) else 0
    local cf = roblox.CFrame.new(pos) * roblox.CFrame.Angles(0, rot, 0)
    GeometryHelper.makePart({
        Name = name,
        Size = roblox.Vector3.new(length, 0.34, width),
        CFrame = cf * roblox.CFrame.new(0, 0.17, 0),
        Color = roadColor,
        Material = roblox.Enum.Material.Asphalt,
        Parent = parent,
    })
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
        Name = "Podium",
        Size = roblox.Vector3.new(w + 8, 16, d + 8),
        Position = pos + roblox.Vector3.new(0, 8, 0),
        Color = roblox.Color3.fromRGB(228, 226, 220),
        Material = roblox.Enum.Material.Concrete,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "Core",
        Size = roblox.Vector3.new(w - 2, h, d - 2),
        Position = pos + roblox.Vector3.new(0, h / 2, 0),
        Color = color,
        Material = roblox.Enum.Material.Concrete,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "GlassCurtain",
        Size = roblox.Vector3.new(w, h * 0.88, d),
        Position = pos + roblox.Vector3.new(0, h / 2 + 4, 0),
        Color = roblox.Color3.fromRGB(48, 82, 112),
        Material = roblox.Enum.Material.Glass,
        Transparency = 0.25,
        Parent = m,
    })
    for fy = 24, h - 10, 14 do
        GeometryHelper.makePart({
            Name = "Spandrel_" .. tostring(fy),
            Size = roblox.Vector3.new(w + 0.6, 1.4, d + 0.6),
            Position = pos + roblox.Vector3.new(0, fy, 0),
            Color = roblox.Color3.fromRGB(148, 160, 174),
            Material = roblox.Enum.Material.Metal,
            CanCollide = false,
            Parent = m,
        })
    end
    GeometryHelper.makePart({
        Name = "SetbackCrown",
        Size = roblox.Vector3.new(w * 0.72, 10, d * 0.72),
        Position = pos + roblox.Vector3.new(0, h + 5, 0),
        Color = color,
        Material = roblox.Enum.Material.Concrete,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "CrownBeacon",
        Size = roblox.Vector3.new(w * 0.45, 2.4, d * 0.45),
        Position = pos + roblox.Vector3.new(0, h + 11.2, 0),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = m,
    })
end

function LandmarksBuilder.build(mapFolder: any)
    local landmarks = GeometryHelper.makeModel("CentralJakarta_RoadsAndMonas", mapFolder)
    local marble = roblox.Color3.fromRGB(246, 244, 238)
    local stone = roblox.Color3.fromRGB(242, 238, 232)
    local gold = roblox.Color3.fromRGB(234, 179, 8)

    GeometryHelper.makePart({
        Name = "JakartaGround",
        Size = roblox.Vector3.new(3600, 2, 3600),
        Position = roblox.Vector3.new(0, -1, 100),
        Color = roblox.Color3.fromRGB(238, 246, 232),
        Material = roblox.Enum.Material.Grass,
        Parent = landmarks,
    })

    local ewSkip = { { -272, -206 }, { 206, 272 } }
    local nsSkip = { { -244, -176 }, { 78, 146 }, { 386, 454 } }

    buildRoadWithDashes(
        landmarks,
        "Jalan_MedanMerdekaUtara",
        roblox.Vector3.new(0, 0, 112),
        514,
        34,
        false,
        ewSkip
    )
    buildRoadWithDashes(landmarks, "Jalan_Veteran", roblox.Vector3.new(0, 0, -210), 514, 30, false, ewSkip)
    buildRoadWithDashes(
        landmarks,
        "Jalan_MedanMerdekaSelatan",
        roblox.Vector3.new(0, 0, 420),
        514,
        34,
        false,
        ewSkip
    )
    buildRoadWithDashes(
        landmarks,
        "Jalan_MedanMerdekaBarat",
        roblox.Vector3.new(-240, 0.04, 100),
        820,
        34,
        true,
        nsSkip
    )
    buildRoadWithDashes(
        landmarks,
        "Jalan_MedanMerdekaTimur",
        roblox.Vector3.new(240, 0.04, 100),
        820,
        34,
        true,
        nsSkip
    )

    -- Segmented sidewalks: stopped cleanly outside intersections & driveways (zero Z-fighting or cut-throughs)
    buildSidewalkSegments(landmarks, "Sidewalk_UtaraN", false, 92, -223, 223, { { -18, 18 } })
    buildSidewalkSegments(landmarks, "Sidewalk_UtaraS", false, 132, -223, 223, {})
    buildSidewalkSegments(
        landmarks,
        "Sidewalk_VeteranN",
        false,
        -228,
        -223,
        223,
        { { -127, -103 }, { 103, 127 } }
    )
    buildSidewalkSegments(landmarks, "Sidewalk_VeteranS", false, -192, -223, 223, {})
    buildSidewalkSegments(landmarks, "Sidewalk_SelatanN", false, 400, -223, 223, {})
    buildSidewalkSegments(landmarks, "Sidewalk_SelatanS", false, 440, -223, 223, {})

    buildSidewalkSegments(landmarks, "Sidewalk_BaratE", true, -220, -310, 510, {
        { -231, -189 },
        { 89, 135 },
        { 397, 443 },
    })
    buildSidewalkSegments(landmarks, "Sidewalk_BaratW", true, -260, -310, 510, {
        { -52, -28 },
        { 346, 374 },
    })
    buildSidewalkSegments(landmarks, "Sidewalk_TimurW", true, 220, -310, 510, {
        { -231, -189 },
        { 8, 32 },
        { 89, 135 },
        { 397, 443 },
    })
    buildSidewalkSegments(landmarks, "Sidewalk_TimurE", true, 260, -310, 510, {
        { -73, -47 },
        { 107, 133 },
        { 278, 302 },
    })

    for _, iz in ipairs({ -210, 112, 420 }) do
        local w = if iz == -210 then 28 else 32
        buildCrosswalk(
            landmarks,
            "Crosswalk_BaratE_" .. tostring(iz),
            roblox.Vector3.new(-218, 0, iz),
            w,
            false,
            0.44
        )
        buildCrosswalk(
            landmarks,
            "Crosswalk_TimurW_" .. tostring(iz),
            roblox.Vector3.new(218, 0, iz),
            w,
            false,
            0.44
        )
    end
    for _, ix in ipairs({ -240, 240 }) do
        buildCrosswalk(
            landmarks,
            "Crosswalk_VeteranN_" .. tostring(ix),
            roblox.Vector3.new(ix, 0, -230),
            32,
            true,
            0.48
        )
        buildCrosswalk(
            landmarks,
            "Crosswalk_VeteranS_" .. tostring(ix),
            roblox.Vector3.new(ix, 0, -190),
            32,
            true,
            0.48
        )
        buildCrosswalk(
            landmarks,
            "Crosswalk_UtaraN_" .. tostring(ix),
            roblox.Vector3.new(ix, 0, 90),
            32,
            true,
            0.48
        )
        buildCrosswalk(
            landmarks,
            "Crosswalk_UtaraS_" .. tostring(ix),
            roblox.Vector3.new(ix, 0, 134),
            32,
            true,
            0.48
        )
        buildCrosswalk(
            landmarks,
            "Crosswalk_SelatanN_" .. tostring(ix),
            roblox.Vector3.new(ix, 0, 398),
            32,
            true,
            0.48
        )
        buildCrosswalk(
            landmarks,
            "Crosswalk_SelatanS_" .. tostring(ix),
            roblox.Vector3.new(ix, 0, 442),
            32,
            true,
            0.48
        )
    end

    buildDriveway(landmarks, "Driveway_IstanaSouth", roblox.Vector3.new(0, 0, 89), 14, 22, true)
    buildDriveway(landmarks, "Driveway_IstanaEast", roblox.Vector3.new(197, 0, 20), 52, 22, false)
    buildDriveway(landmarks, "Driveway_Ministry", roblox.Vector3.new(-278, 0, -40), 42, 22, false)
    buildDriveway(landmarks, "Driveway_DPR", roblox.Vector3.new(-278, 0, 360), 42, 26, false)
    buildDriveway(landmarks, "Driveway_Polri", roblox.Vector3.new(278, 0, -60), 42, 24, false)
    buildDriveway(landmarks, "Driveway_TNI", roblox.Vector3.new(278, 0, 120), 42, 24, false)
    buildDriveway(landmarks, "Driveway_Press", roblox.Vector3.new(278, 0, 290), 42, 22, false)
    buildDriveway(landmarks, "Driveway_Hotel", roblox.Vector3.new(-115, 0, -234), 24, 22, true)
    buildDriveway(landmarks, "Driveway_KPU", roblox.Vector3.new(115, 0, -234), 24, 22, true)

    for x = -200, 200, 64 do
        if x < -26 or x > 12 then
            GeometryHelper.buildStreetLamp(landmarks, roblox.Vector3.new(x, 0, 91), 0)
        end
        if math.abs(x) > 16 then
            GeometryHelper.buildStreetLamp(landmarks, roblox.Vector3.new(x, 0, -191), 180)
        end
        GeometryHelper.buildTree(landmarks, roblox.Vector3.new(x + 24, 0, 132), "Palm")
    end
    for z = -160, 380, 75 do
        GeometryHelper.buildStreetLamp(landmarks, roblox.Vector3.new(-219, 0, z), 90)
        GeometryHelper.buildStreetLamp(landmarks, roblox.Vector3.new(219, 0, z), -90)
    end
    for _, iz in ipairs({ -210, 112, 420 }) do
        GeometryHelper.buildTrafficLight(
            landmarks,
            "TrafficLight_W_" .. tostring(iz),
            roblox.Vector3.new(-220, 0, iz - 21),
            -90
        )
        GeometryHelper.buildTrafficLight(
            landmarks,
            "TrafficLight_E_" .. tostring(iz),
            roblox.Vector3.new(220, 0, iz + 21),
            90
        )
    end

    local monas = GeometryHelper.makeModel("MonasMonument", landmarks)
    GeometryHelper.makePart({
        Name = "MerdekaSquare_Plaza",
        Size = roblox.Vector3.new(260, 0.6, 240),
        Position = roblox.Vector3.new(0, 0.3, 265),
        Color = stone,
        Material = roblox.Enum.Material.Pavement,
        Parent = monas,
    })
    for _, qx in ipairs({ -88, 88 }) do
        for _, qz in ipairs({ 205, 325 }) do
            GeometryHelper.makePart({
                Name = "ParkLawn",
                Size = roblox.Vector3.new(74, 0.3, 74),
                Position = roblox.Vector3.new(qx, 0.72, qz),
                Color = roblox.Color3.fromRGB(238, 246, 232),
                Material = roblox.Enum.Material.Grass,
                Parent = monas,
            })
            GeometryHelper.buildTree(monas, roblox.Vector3.new(qx - 18, 0.8, qz - 18), "Banyan")
            GeometryHelper.buildTree(monas, roblox.Vector3.new(qx + 18, 0.8, qz + 18), "Palm")
        end
    end

    for tier = 0, 3 do
        local sz = 92 - tier * 10
        GeometryHelper.makePart({
            Name = "Monas_Terrace_" .. tostring(tier),
            Size = roblox.Vector3.new(sz, 1.2, sz),
            Position = roblox.Vector3.new(0, 1.2 + tier * 1.2, 265),
            Color = marble,
            Material = roblox.Enum.Material.Marble,
            Parent = monas,
        })
    end
    GeometryHelper.makePart({
        Name = "Monas_CawanThroat",
        Size = roblox.Vector3.new(28, 3.4, 28),
        Position = roblox.Vector3.new(0, 7.1, 265),
        Color = roblox.Color3.fromRGB(238, 236, 230),
        Material = roblox.Enum.Material.Marble,
        Parent = monas,
    })
    for c = 0, 3 do
        local cw = 36 + c * 8
        GeometryHelper.makePart({
            Name = "Monas_CawanTier_" .. tostring(c),
            Size = roblox.Vector3.new(cw, 2.8, cw),
            Position = roblox.Vector3.new(0, 10.2 + c * 2.8, 265),
            Color = roblox.Color3.fromRGB(242, 240, 234),
            Material = roblox.Enum.Material.Marble,
            Parent = monas,
        })
    end
    GeometryHelper.makePart({
        Name = "Monas_CawanGoldTrim",
        Size = roblox.Vector3.new(61.6, 0.5, 61.6),
        Position = roblox.Vector3.new(0, 20.0, 265),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = monas,
    })
    GeometryHelper.makePart({
        Name = "Monas_CawanDeck",
        Size = roblox.Vector3.new(62, 1.1, 62),
        Position = roblox.Vector3.new(0, 20.8, 265),
        Color = marble,
        Material = roblox.Enum.Material.Marble,
        Parent = monas,
    })

    for seg = 0, 9 do
        local w = 20.5 - seg * 1.12
        GeometryHelper.makePart({
            Name = "Monas_Shaft_" .. tostring(seg),
            Size = roblox.Vector3.new(w, 13.5, w),
            Position = roblox.Vector3.new(0, 28.1 + seg * 13.5, 265),
            Color = marble,
            Material = roblox.Enum.Material.Marble,
            Parent = monas,
        })
    end
    GeometryHelper.makePart({
        Name = "Monas_TopGoldBand",
        Size = roblox.Vector3.new(15.2, 0.8, 15.2),
        Position = roblox.Vector3.new(0, 156.0, 265),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = monas,
    })
    GeometryHelper.makePart({
        Name = "Monas_TopDeck",
        Size = roblox.Vector3.new(15.0, 2.2, 15.0),
        Position = roblox.Vector3.new(0, 157.5, 265),
        Color = marble,
        Material = roblox.Enum.Material.Marble,
        Parent = monas,
    })
    GeometryHelper.makePart({
        Name = "Monas_FlamePedestal",
        Size = roblox.Vector3.new(9.5, 3.0, 9.5),
        Position = roblox.Vector3.new(0, 160.1, 265),
        Color = roblox.Color3.fromRGB(201, 162, 39),
        Material = roblox.Enum.Material.Metal,
        Parent = monas,
    })
    GeometryHelper.makePart({
        Name = "Monas_FlameBase",
        Size = roblox.Vector3.new(7.4, 6.4, 7.4),
        Position = roblox.Vector3.new(0, 164.8, 265),
        Color = gold,
        Material = roblox.Enum.Material.Metal,
        Parent = monas,
    })
    GeometryHelper.makePart({
        Name = "Monas_FlameMid",
        Size = roblox.Vector3.new(5.0, 8.0, 5.0),
        Position = roblox.Vector3.new(0, 172.0, 265),
        Color = roblox.Color3.fromRGB(245, 194, 24),
        Material = roblox.Enum.Material.Neon,
        Parent = monas,
    })
    local flameTip = GeometryHelper.makePart({
        Name = "Monas_GoldenFlame",
        Size = roblox.Vector3.new(2.8, 8.0, 2.8),
        Position = roblox.Vector3.new(0, 180.0, 265),
        Color = roblox.Color3.fromRGB(254, 224, 96),
        Material = roblox.Enum.Material.Neon,
        Parent = monas,
    })
    local flameLight = roblox.Instance.new("PointLight")
    flameLight.Brightness = 0.75
    flameLight.Range = 30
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
        -- Outer Jakarta Thamrin/Sudirman Misty Horizon Ring
        { x = -740, z = -360, w = 72, h = 240, d = 64 },
        { x = -780, z = 120, w = 80, h = 290, d = 68 },
        { x = -720, z = 460, w = 66, h = 210, d = 60 },
        { x = 740, z = -340, w = 76, h = 260, d = 66 },
        { x = 780, z = 180, w = 74, h = 280, d = 64 },
        { x = 720, z = 480, w = 68, h = 220, d = 60 },
        { x = -460, z = 780, w = 82, h = 250, d = 70 },
        { x = 460, z = 780, w = 84, h = 265, d = 70 },
        { x = 0, z = -660, w = 76, h = 230, d = 64 },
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
