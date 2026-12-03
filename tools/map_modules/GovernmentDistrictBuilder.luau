--!strict
--[[
    GovernmentDistrictBuilder.luau
    Builds detailed Central Jakarta complexes:
    - Ministry District (3 multi-story glass & limestone Ministries)
    - DPR RI (Gedung Nusantara with multi-rib parabolic green shells & Sidang Paripurna hall)
    - National Police HQ (Mabes Polri with Patwal vehicle bay & checkpoint)
    - TNI Headquarters (Mabes TNI with Parade Ground & tactical motorpool)
    - Jakarta Press Center (TVRI / Kompas / Metro TV studio booths + broadcast dish)
    - Grand Diplomatic Hotel (luxury tower with drop-off canopy & ballroom)
    - Government & KPU Complex (voting booths & election terminal)
]]

local roblox = require("@lune/roblox")
local GeometryHelper = require("./GeometryHelper")

local GovernmentDistrictBuilder = {}

local function buildOfficeBuilding(
    parent: any,
    name: string,
    signText: string,
    center: any,
    size: any,
    wallColor: any,
    accentColor: any,
    clearance: number,
    spawnTag: string,
    doorOffsetZ: number?
)
    local m = GeometryHelper.makeModel(name, parent)
    local w, h, d = size.X, size.Y, size.Z

    GeometryHelper.makePart({
        Name = "Floor",
        Size = roblox.Vector3.new(w + 6, 1.5, d + 6),
        Position = center + roblox.Vector3.new(0, 0.75, 0),
        Color = roblox.Color3.fromRGB(224, 222, 216),
        Material = roblox.Enum.Material.Marble,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "FrontSteps",
        Size = roblox.Vector3.new(26, 0.8, 6),
        Position = center + roblox.Vector3.new(0, 0.4, d / 2 + 5),
        Color = roblox.Color3.fromRGB(210, 208, 202),
        Material = roblox.Enum.Material.Marble,
        Parent = m,
    })

    GeometryHelper.buildWindowWall(
        m,
        "BackWall",
        center + roblox.Vector3.new(0, 1.5, -d / 2),
        w,
        h,
        2,
        wallColor,
        false,
        5
    )
    GeometryHelper.buildWindowWall(
        m,
        "LeftWall",
        center + roblox.Vector3.new(-w / 2, 1.5, 0),
        d,
        h,
        2,
        wallColor,
        true,
        4
    )
    GeometryHelper.buildWindowWall(
        m,
        "RightWall",
        center + roblox.Vector3.new(w / 2, 1.5, 0),
        d,
        h,
        2,
        wallColor,
        true,
        4
    )

    local sideW = (w - 10) / 2
    local sideCenter = 5 + sideW / 2
    GeometryHelper.buildWindowWall(
        m,
        "FrontWallL",
        center + roblox.Vector3.new(-sideCenter, 1.5, d / 2),
        sideW,
        h,
        2,
        wallColor,
        false,
        2
    )
    GeometryHelper.buildWindowWall(
        m,
        "FrontWallR",
        center + roblox.Vector3.new(sideCenter, 1.5, d / 2),
        sideW,
        h,
        2,
        wallColor,
        false,
        2
    )
    GeometryHelper.makePart({
        Name = "FrontDoorHeader",
        Size = roblox.Vector3.new(10, h - 11, 2),
        Position = center + roblox.Vector3.new(0, 12.5 + (h - 11) / 2, d / 2),
        Color = wallColor,
        Parent = m,
    })

    GeometryHelper.buildPillar(m, center + roblox.Vector3.new(-10, 1.5, d / 2 + 4), h - 2, 1.0)
    GeometryHelper.buildPillar(m, center + roblox.Vector3.new(10, 1.5, d / 2 + 4), h - 2, 1.0)
    GeometryHelper.makePart({
        Name = "PorticoCanopy",
        Size = roblox.Vector3.new(26, 1.6, 8),
        Position = center + roblox.Vector3.new(0, h + 0.5, d / 2 + 3),
        Color = accentColor,
        Parent = m,
    })

    GeometryHelper.makePart({
        Name = "Roof",
        Size = roblox.Vector3.new(w + 6, 3, d + 6),
        Position = center + roblox.Vector3.new(0, h + 3, 0),
        Color = accentColor,
        Parent = m,
    })

    local sign = GeometryHelper.makePart({
        Name = "BuildingSign",
        Size = roblox.Vector3.new(w * 0.58, 5.5, 1.5),
        Position = center + roblox.Vector3.new(0, h + 6.5, d / 2 + 1),
        Color = accentColor,
        Parent = m,
    })
    GeometryHelper.addSign(sign, signText)

    GeometryHelper.buildSecurityDoor(
        m,
        "Door_" .. name,
        center + roblox.Vector3.new(0, 1.5, d / 2),
        clearance,
        false
    )
    local innerZ = doorOffsetZ or (-d * 0.12)
    GeometryHelper.buildDoorWall(
        m,
        "InnerWall_" .. name,
        center + roblox.Vector3.new(0, 1.5, innerZ),
        w - 4,
        h,
        1.6,
        wallColor,
        10,
        11,
        false
    )
    GeometryHelper.buildSecurityDoor(
        m,
        "Door_Inner_" .. name,
        center + roblox.Vector3.new(0, 1.5, innerZ),
        clearance + 1,
        false
    )

    GeometryHelper.buildInteriorWainscot(
        m,
        "WainscotL_" .. name,
        center + roblox.Vector3.new(-w / 2 + 1.2, 1.5, 0),
        d - 6,
        true
    )
    GeometryHelper.buildInteriorWainscot(
        m,
        "WainscotR_" .. name,
        center + roblox.Vector3.new(w / 2 - 1.2, 1.5, 0),
        d - 6,
        true
    )
    GeometryHelper.buildExecutiveDesk(
        m,
        "InteriorDesk_" .. name,
        center + roblox.Vector3.new(0, 1.5, -d * 0.34),
        0
    )
    GeometryHelper.buildSeat(
        m,
        "InteriorSeat_" .. name,
        center + roblox.Vector3.new(0, 2.5, -d * 0.34 - 4.5),
        roblox.Vector3.new(3, 1.8, 3),
        accentColor,
        0
    )
    GeometryHelper.buildWallSconce(
        m,
        "SconceL_" .. name,
        center + roblox.Vector3.new(-w / 2 + 1.3, 11, 0),
        90
    )
    GeometryHelper.buildWallSconce(
        m,
        "SconceR_" .. name,
        center + roblox.Vector3.new(w / 2 - 1.3, 11, 0),
        -90
    )
    -- Paved Apron + Striped Parking Stalls (matching White House RP Screenshot_2026-12-02_213422.png)
    GeometryHelper.makePart({
        Name = "ApronPlaza_" .. name,
        Size = roblox.Vector3.new(w + 18, 0.35, 16),
        Position = center + roblox.Vector3.new(0, 0.18, d / 2 + 14),
        Color = roblox.Color3.fromRGB(242, 238, 232),
        Material = roblox.Enum.Material.Pavement,
        Parent = m,
    })
    for bay = -2, 2 do
        if bay ~= 0 then
            local bx = bay * 10
            GeometryHelper.makePart({
                Name = "ParkStripe_" .. tostring(bay),
                Size = roblox.Vector3.new(0.45, 0.05, 11),
                Position = center + roblox.Vector3.new(bx, 0.38, d / 2 + 15),
                Color = roblox.Color3.fromRGB(244, 246, 250),
                Material = roblox.Enum.Material.SmoothPlastic,
                CanCollide = false,
                Parent = m,
            })
        end
    end
    GeometryHelper.makeInteriorLight(m, center + roblox.Vector3.new(0, h - 2, d * 0.18), math.max(w, d), 1.6)
    GeometryHelper.makeInteriorLight(m, center + roblox.Vector3.new(0, h - 2, -d * 0.3), math.max(w, d), 1.6)
    GeometryHelper.buildMetalDetector(m, "Detector_" .. name, center + roblox.Vector3.new(0, 1.5, d / 2 - 7))
    GeometryHelper.buildCCTVCamera(
        m,
        "CCTV_" .. name,
        signText,
        center + roblox.Vector3.new(-w * 0.25, h - 2, d / 2 + 2),
        center + roblox.Vector3.new(0, 4, d / 2 + 25)
    )
    GeometryHelper.buildIndonesianFlag(
        m,
        "Flag_" .. name,
        center + roblox.Vector3.new(-w * 0.35, 1.5, d / 2 + 8),
        22,
        false
    )
    GeometryHelper.makeSpawn(m, spawnTag, center + roblox.Vector3.new(0, 2.5, d * 0.15))
    return m
end

function GovernmentDistrictBuilder.build(mapFolder: any)
    local district = GeometryHelper.makeModel("CentralJakarta_Districts", mapFolder)
    local white = roblox.Color3.fromRGB(246, 245, 240)
    local navy = roblox.Color3.fromRGB(15, 27, 45)
    local greenRoof = roblox.Color3.fromRGB(22, 101, 52)
    local brownPolri = roblox.Color3.fromRGB(110, 74, 42)
    local oliveTNI = roblox.Color3.fromRGB(54, 83, 20)
    local purpleMedia = roblox.Color3.fromRGB(88, 28, 135)
    local gold = roblox.Color3.fromRGB(201, 162, 39)

    buildOfficeBuilding(
        district,
        "MinistryDistrict_HQ",
        "KEMENTERIAN KOORDINATOR RI",
        roblox.Vector3.new(-340, 0, -40),
        roblox.Vector3.new(90, 28, 70),
        white,
        navy,
        2,
        "Spawn_MinistryDistrict"
    )
    buildOfficeBuilding(
        district,
        "Ministry_Keuangan",
        "KEMENTERIAN KEUANGAN RI",
        roblox.Vector3.new(-340, 0, -145),
        roblox.Vector3.new(84, 26, 60),
        white,
        navy,
        2,
        "Spawn_MinistryDistrict"
    )
    buildOfficeBuilding(
        district,
        "Ministry_Pertahanan",
        "KEMENTERIAN PERTAHANAN RI",
        roblox.Vector3.new(-340, 0, 65),
        roblox.Vector3.new(84, 26, 60),
        white,
        navy,
        3,
        "Spawn_MinistryDistrict"
    )
    for _, mz in ipairs({ -92, 12 }) do
        GeometryHelper.buildTree(district, roblox.Vector3.new(-292, 0, mz), "Banyan")
    end

    local dpr = buildOfficeBuilding(
        district,
        "DPR_GedungNusantara",
        "DPR RI • GEDUNG NUSANTARA",
        roblox.Vector3.new(-340, 0, 360),
        roblox.Vector3.new(112, 32, 88),
        white,
        greenRoof,
        1,
        "Spawn_DPR"
    )
    GeometryHelper.makePart({
        Name = "DPR_GlassAtrium",
        Size = roblox.Vector3.new(76, 17, 70),
        Position = roblox.Vector3.new(-340, 42.5, 360),
        Color = roblox.Color3.fromRGB(74, 118, 152),
        Material = roblox.Enum.Material.Glass,
        Transparency = 0.25,
        Parent = dpr,
    })
    for i = 1, 6 do
        local t0 = (i - 1) / 6
        local t1 = i / 6
        local x0 = -394 + 52 * t0
        local y0 = 34.5 + 26 * math.sin(t0 * math.pi / 2)
        local x1 = -394 + 52 * t1
        local y1 = 34.5 + 26 * math.sin(t1 * math.pi / 2)
        local dx = x1 - x0
        local dy = y1 - y0
        local segLen = math.sqrt(dx * dx + dy * dy) + 0.6
        local mx = (x0 + x1) / 2
        local my = (y0 + y1) / 2
        local ang = math.atan2(dy, dx)

        GeometryHelper.makePart({
            Name = "DPR_ShellL_" .. tostring(i),
            Size = roblox.Vector3.new(segLen, 2.2, 76),
            CFrame = roblox.CFrame.new(mx, my, 360) * roblox.CFrame.Angles(0, 0, ang),
            Color = greenRoof,
            Material = roblox.Enum.Material.Metal,
            Parent = dpr,
        })
        GeometryHelper.makePart({
            Name = "DPR_ShellR_" .. tostring(i),
            Size = roblox.Vector3.new(segLen, 2.2, 76),
            CFrame = roblox.CFrame.new(-680 - mx, my, 360) * roblox.CFrame.Angles(0, 0, -ang),
            Color = greenRoof,
            Material = roblox.Enum.Material.Metal,
            Parent = dpr,
        })
    end
    GeometryHelper.makePart({
        Name = "DPR_SkylightSpine",
        Size = roblox.Vector3.new(5.5, 2.0, 72),
        Position = roblox.Vector3.new(-340, 60.8, 360),
        Color = roblox.Color3.fromRGB(165, 210, 238),
        Material = roblox.Enum.Material.Glass,
        Transparency = 0.2,
        Parent = dpr,
    })
    for row = 0, 2 do
        GeometryHelper.buildSeat(
            dpr,
            "DPR_BenchL_" .. tostring(row),
            roblox.Vector3.new(-362, 2.5, 340 - row * 7),
            roblox.Vector3.new(20, 1.8, 3.2),
            roblox.Color3.fromRGB(22, 101, 52),
            0
        )
        GeometryHelper.buildSeat(
            dpr,
            "DPR_BenchR_" .. tostring(row),
            roblox.Vector3.new(-318, 2.5, 340 - row * 7),
            roblox.Vector3.new(20, 1.8, 3.2),
            roblox.Color3.fromRGB(22, 101, 52),
            0
        )
    end

    local polri = buildOfficeBuilding(
        district,
        "MabesPolri",
        "MABES POLRI • KEPOLISIAN RI",
        roblox.Vector3.new(350, 0, -60),
        roblox.Vector3.new(100, 26, 80),
        white,
        brownPolri,
        3,
        "Spawn_MabesPolri"
    )
    local polriBay = GeometryHelper.makePart({
        Name = "PolriSpawnBay",
        Size = roblox.Vector3.new(14, 0.4, 24),
        Position = roblox.Vector3.new(285, 0.2, -60),
        Color = brownPolri,
        CanCollide = false,
        Parent = polri,
    })
    polriBay:AddTag("Bay_MabesPolri")
    GeometryHelper.buildInteractiveTerminal(
        polri,
        "Terminal_PolriGarage",
        "WorldTerminal",
        roblox.Vector3.new(296, 0, -45),
        brownPolri,
        "Spawn Polri Fleet",
        "Mabes Polri Fleet Terminal",
        { PanelName = "Vehicles" }
    )
    GeometryHelper.buildCheckpoint(polri, "Checkpoint_Polri", roblox.Vector3.new(275, 0, -25), 90)

    local tni = buildOfficeBuilding(
        district,
        "MabesTNI",
        "MABES TNI • TENTARA NASIONAL INDONESIA",
        roblox.Vector3.new(350, 0, 120),
        roblox.Vector3.new(105, 26, 85),
        white,
        oliveTNI,
        3,
        "Spawn_MabesTNI"
    )
    GeometryHelper.makePart({
        Name = "TNI_ParadeGround",
        Size = roblox.Vector3.new(80, 0.4, 60),
        Position = roblox.Vector3.new(350, 0.2, 200),
        Color = roblox.Color3.fromRGB(242, 238, 232),
        Material = roblox.Enum.Material.Pavement,
        Parent = tni,
    })
    local tniBay = GeometryHelper.makePart({
        Name = "TNISpawnBay",
        Size = roblox.Vector3.new(14, 0.4, 24),
        Position = roblox.Vector3.new(285, 0.2, 120),
        Color = oliveTNI,
        CanCollide = false,
        Parent = tni,
    })
    tniBay:AddTag("Bay_MabesTNI")
    GeometryHelper.buildInteractiveTerminal(
        tni,
        "Terminal_TNIGarage",
        "WorldTerminal",
        roblox.Vector3.new(296, 0, 135),
        oliveTNI,
        "Spawn TNI Vehicles",
        "Mabes TNI Motorpool",
        { PanelName = "Vehicles" }
    )

    local press = buildOfficeBuilding(
        district,
        "PressCenter",
        "JAKARTA PRESS CENTER (TVRI • KOMPAS • METRO TV)",
        roblox.Vector3.new(340, 0, 290),
        roblox.Vector3.new(84, 22, 64),
        white,
        purpleMedia,
        1,
        "Spawn_PressCenter"
    )
    GeometryHelper.makePart({
        Name = "BroadcastSpire",
        Size = roblox.Vector3.new(2, 22, 2),
        Position = roblox.Vector3.new(340, 36, 290),
        Color = gold,
        Material = roblox.Enum.Material.Metal,
        Parent = press,
    })

    local hotel = buildOfficeBuilding(
        district,
        "DiplomaticHotel",
        "GRAND DIPLOMATIC HOTEL JAKARTA",
        roblox.Vector3.new(-115, 0, -280),
        roblox.Vector3.new(96, 42, 70),
        white,
        gold,
        0,
        "Spawn_DiplomaticHotel"
    )
    GeometryHelper.makePart({
        Name = "HotelTowerUpper",
        Size = roblox.Vector3.new(72, 28, 48),
        Position = roblox.Vector3.new(-115, 58, -280),
        Color = roblox.Color3.fromRGB(100, 145, 185),
        Material = roblox.Enum.Material.Glass,
        Transparency = 0.25,
        Parent = hotel,
    })

    local kpu = buildOfficeBuilding(
        district,
        "GovernmentKPUComplex",
        "KOMISI PEMILIHAN UMUM (KPU RI)",
        roblox.Vector3.new(115, 0, -280),
        roblox.Vector3.new(95, 26, 70),
        white,
        roblox.Color3.fromRGB(185, 28, 28),
        0,
        "Spawn_GovComplex"
    )
    for b = 1, 4 do
        GeometryHelper.makePart({
            Name = "BallotBooth_" .. tostring(b),
            Size = roblox.Vector3.new(5, 8, 5),
            Position = roblox.Vector3.new(88 + b * 11, 5.5, -264),
            Color = roblox.Color3.fromRGB(15, 27, 45),
            Parent = kpu,
        })
    end
    GeometryHelper.buildInteractiveTerminal(
        kpu,
        "Terminal_KPU_Ballot",
        "WorldTerminal",
        roblox.Vector3.new(115, 1.5, -268),
        roblox.Color3.fromRGB(185, 28, 28),
        "Open Election Ballot & Registration",
        "KPU RI Election Terminal",
        { PanelName = "Elections" }
    )
end

return GovernmentDistrictBuilder
