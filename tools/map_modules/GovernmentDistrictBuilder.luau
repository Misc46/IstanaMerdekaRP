--!strict
--[[
    GovernmentDistrictBuilder.luau
    Builds Ministry District, DPR Building (Gedung Nusantara), National Police HQ (Mabes Polri),
    TNI Headquarters (Mabes TNI), Press Center, Diplomatic Hotel, and Government/KPU Complex.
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
    spawnTag: string
)
    local m = GeometryHelper.makeModel(name, parent)
    local w, h, d = size.X, size.Y, size.Z

    GeometryHelper.makePart({
        Name = "Floor",
        Size = roblox.Vector3.new(w, 1.5, d),
        Position = center + roblox.Vector3.new(0, 0.75, 0),
        Color = roblox.Color3.fromRGB(220, 220, 215),
        Material = roblox.Enum.Material.Marble,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "BackWall",
        Size = roblox.Vector3.new(w, h, 2),
        Position = center + roblox.Vector3.new(0, h / 2 + 1.5, -d / 2),
        Color = wallColor,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "LeftWall",
        Size = roblox.Vector3.new(2, h, d),
        Position = center + roblox.Vector3.new(-w / 2, h / 2 + 1.5, 0),
        Color = wallColor,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "RightWall",
        Size = roblox.Vector3.new(2, h, d),
        Position = center + roblox.Vector3.new(w / 2, h / 2 + 1.5, 0),
        Color = wallColor,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "FrontWallL",
        Size = roblox.Vector3.new(w * 0.42, h, 2),
        Position = center + roblox.Vector3.new(-w * 0.29, h / 2 + 1.5, d / 2),
        Color = wallColor,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "FrontWallR",
        Size = roblox.Vector3.new(w * 0.42, h, 2),
        Position = center + roblox.Vector3.new(w * 0.29, h / 2 + 1.5, d / 2),
        Color = wallColor,
        Parent = m,
    })
    GeometryHelper.makePart({
        Name = "Roof",
        Size = roblox.Vector3.new(w + 4, 3, d + 4),
        Position = center + roblox.Vector3.new(0, h + 3, 0),
        Color = accentColor,
        Parent = m,
    })

    local sign = GeometryHelper.makePart({
        Name = "BuildingSign",
        Size = roblox.Vector3.new(w * 0.55, 6, 1.5),
        Position = center + roblox.Vector3.new(0, h + 6, d / 2),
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
    GeometryHelper.buildSecurityDoor(
        m,
        "Door_Inner_" .. name,
        center + roblox.Vector3.new(0, 1.5, -d * 0.15),
        clearance + 1,
        false
    )
    GeometryHelper.makePart({
        Name = "InteriorDesk_" .. name,
        Size = roblox.Vector3.new(12, 3, 5),
        Position = center + roblox.Vector3.new(0, 3, -d * 0.3),
        Color = roblox.Color3.fromRGB(82, 46, 24),
        Material = roblox.Enum.Material.Wood,
        Parent = m,
    })
    GeometryHelper.buildSeat(
        m,
        "InteriorSeat_" .. name,
        center + roblox.Vector3.new(0, 2.5, -d * 0.3 - 4.5),
        roblox.Vector3.new(3, 1.8, 3),
        accentColor,
        0
    )
    GeometryHelper.makeInteriorLight(m, center + roblox.Vector3.new(0, h - 2, 0), math.max(w, d), 1.5)
    GeometryHelper.buildMetalDetector(m, "Detector_" .. name, center + roblox.Vector3.new(0, 1.5, d / 2 - 7))
    GeometryHelper.buildCCTVCamera(
        m,
        "CCTV_" .. name,
        signText,
        center + roblox.Vector3.new(-w * 0.25, h - 2, d / 2 + 2),
        center + roblox.Vector3.new(0, 4, d / 2 + 25)
    )
    GeometryHelper.makeSpawn(m, spawnTag, center + roblox.Vector3.new(0, 2, 0))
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

    -- 1. MINISTRY DISTRICT (West side X=-340: 3 Ministry Complexes)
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

    -- 2. DPR BUILDING / GEDUNG NUSANTARA (X=-340, Z=+360)
    local dpr = buildOfficeBuilding(
        district,
        "DPR_GedungNusantara",
        "DPR RI • GEDUNG NUSANTARA",
        roblox.Vector3.new(-340, 0, 360),
        roblox.Vector3.new(105, 32, 85),
        white,
        greenRoof,
        1,
        "Spawn_DPR"
    )
    -- Iconic Twin Curved Roof Shells
    GeometryHelper.makePart({
        Name = "DPR_ShellLeft",
        Size = roblox.Vector3.new(44, 16, 70),
        CFrame = roblox.CFrame.new(roblox.Vector3.new(-362, 42, 360))
            * roblox.CFrame.Angles(0, 0, math.rad(14)),
        Color = greenRoof,
        Parent = dpr,
    })
    GeometryHelper.makePart({
        Name = "DPR_ShellRight",
        Size = roblox.Vector3.new(44, 16, 70),
        CFrame = roblox.CFrame.new(roblox.Vector3.new(-318, 42, 360))
            * roblox.CFrame.Angles(0, 0, math.rad(-14)),
        Color = greenRoof,
        Parent = dpr,
    })

    -- 3. NATIONAL POLICE HQ / MABES POLRI (X=+350, Z=-60)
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

    -- 4. TNI HEADQUARTERS / MABES TNI (X=+350, Z=+120)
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

    -- 5. PRESS CENTER (X=+340, Z=+290)
    buildOfficeBuilding(
        district,
        "PressCenter",
        "JAKARTA PRESS CENTER (TVRI • KOMPAS • METRO TV)",
        roblox.Vector3.new(340, 0, 290),
        roblox.Vector3.new(80, 22, 64),
        white,
        purpleMedia,
        1,
        "Spawn_PressCenter"
    )

    -- 6. DIPLOMATIC HOTEL (X=-115, Z=-280)
    buildOfficeBuilding(
        district,
        "DiplomaticHotel",
        "GRAND DIPLOMATIC HOTEL JAKARTA",
        roblox.Vector3.new(-115, 0, -280),
        roblox.Vector3.new(95, 34, 70),
        white,
        roblox.Color3.fromRGB(201, 162, 39),
        0,
        "Spawn_DiplomaticHotel"
    )

    -- 7. GOVERNMENT & KPU ELECTION COMPLEX (X=+115, Z=-280)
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
