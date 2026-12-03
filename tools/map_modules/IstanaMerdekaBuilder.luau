--!strict
--[[
    IstanaMerdekaBuilder.luau
    Complete White Colonial Presidential Palace complex:
    - Detailed Istana Merdeka (framed glass windows, cornice molding, tiered terracotta roof,
      Garuda pediment, red carpet foyer, enclosed Presidential Office, Cabinet Meeting Room,
      State Banquet Hall, Presidential Press Room)
    - Flag Ceremony Courtyard with Reviewing Stand, Palms & Sang Saka Merah Putih
    - Presidential Garden with tiered Fountain, Banyan trees & stone walkways
    - Presidential Helipad with detailed Super Puma Helicopter
    - Presidential Motorcade Garage + Wrought-Iron Perimeter Fencing & 3 Checkpoints
]]

local roblox = require("@lune/roblox")
local GeometryHelper = require("./GeometryHelper")

local IstanaMerdekaBuilder = {}

function IstanaMerdekaBuilder.build(mapFolder: any)
    local complex = GeometryHelper.makeModel("IstanaMerdekaComplex", mapFolder)
    local white = roblox.Color3.fromRGB(248, 247, 244)
    local cream = roblox.Color3.fromRGB(238, 235, 228)
    local marble = roblox.Color3.fromRGB(232, 228, 220)
    local roofColor = roblox.Color3.fromRGB(115, 44, 34)
    local gold = roblox.Color3.fromRGB(201, 162, 39)
    local merah = roblox.Color3.fromRGB(185, 28, 28)
    local wood = roblox.Color3.fromRGB(82, 46, 24)

    -- 1. ISTANA MERDEKA PLINTH, TERRACE & GRAND STEPS (X[-82..+82], Z[-67.5..+17])
    GeometryHelper.makePart({
        Name = "IstanaMerdeka_Plinth",
        Size = roblox.Vector3.new(164, 3, 86),
        Position = roblox.Vector3.new(0, 1.5, -26),
        Color = marble,
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })

    for s = 0, 4 do
        GeometryHelper.makePart({
            Name = "GrandStep_" .. tostring(s),
            Size = roblox.Vector3.new(48, 0.6, 2.2),
            Position = roblox.Vector3.new(0, 0.3 + s * 0.6, 23 - s * 1.4),
            Color = marble,
            Material = roblox.Enum.Material.Marble,
            Parent = complex,
        })
    end

    -- Exterior Windowed Facades
    -- Front Wall (Z = 10)
    GeometryHelper.buildWindowWall(
        complex,
        "PalaceFrontL",
        roblox.Vector3.new(-43, 3, 10),
        74,
        26,
        2,
        white,
        false,
        5
    )
    GeometryHelper.buildWindowWall(
        complex,
        "PalaceFrontR",
        roblox.Vector3.new(43, 3, 10),
        74,
        26,
        2,
        white,
        false,
        5
    )
    GeometryHelper.makePart({
        Name = "PalaceFrontHeader",
        Size = roblox.Vector3.new(12, 15, 2),
        Position = roblox.Vector3.new(0, 21.5, 10),
        Color = white,
        Parent = complex,
    })

    -- Side Window Walls (X = -80 and X = +80, shortened to avoid corner overlap)
    GeometryHelper.buildWindowWall(
        complex,
        "PalaceLeftWall",
        roblox.Vector3.new(-80, 3, -27.5),
        73,
        26,
        2,
        white,
        true,
        5
    )
    GeometryHelper.buildWindowWall(
        complex,
        "PalaceRightWall",
        roblox.Vector3.new(80, 3, -27.5),
        73,
        26,
        2,
        white,
        true,
        5
    )

    -- Back Wall (Z = -65) with rear garden doorway + flanking windows
    GeometryHelper.buildWindowWall(
        complex,
        "PalaceBackL",
        roblox.Vector3.new(-43, 3, -65),
        74,
        26,
        2,
        white,
        false,
        5
    )
    GeometryHelper.buildWindowWall(
        complex,
        "PalaceBackR",
        roblox.Vector3.new(43, 3, -65),
        74,
        26,
        2,
        white,
        false,
        5
    )
    GeometryHelper.makePart({
        Name = "PalaceBackHeader",
        Size = roblox.Vector3.new(12, 15, 2),
        Position = roblox.Vector3.new(0, 21.5, -65),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.buildSecurityDoor(complex, "Door_BanquetGarden", roblox.Vector3.new(0, 3, -65), 2, false)

    -- Cornice Molding, Veranda Roof & Tiered Hipped Terracotta Roof
    GeometryHelper.makePart({
        Name = "PalaceCornice",
        Size = roblox.Vector3.new(168, 2.2, 90),
        Position = roblox.Vector3.new(0, 29.8, -26),
        Color = cream,
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "PalaceRoofLower",
        Size = roblox.Vector3.new(164, 3.5, 86),
        Position = roblox.Vector3.new(0, 32.5, -26),
        Color = roofColor,
        Material = roblox.Enum.Material.Slate,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "PalaceRoofUpper",
        Size = roblox.Vector3.new(132, 4.5, 58),
        Position = roblox.Vector3.new(0, 36.2, -27.5),
        Color = roofColor,
        Material = roblox.Enum.Material.Slate,
        Parent = complex,
    })

    -- Classical Colonial Entablature, Golden Garuda Crest & Balustrade Parapet (real Istana Merdeka 1.png silhouette)
    GeometryHelper.makePart({
        Name = "PorticoEntablature",
        Size = roblox.Vector3.new(56, 5.2, 4.4),
        Position = roblox.Vector3.new(0, 32.8, 15.8),
        Color = white,
        Material = roblox.Enum.Material.Concrete,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "PorticoCrownCap",
        Size = roblox.Vector3.new(58.5, 1.4, 5.4),
        Position = roblox.Vector3.new(0, 36.1, 15.8),
        Color = cream,
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })
    -- Sculpted Gold Garuda Pancasila Front Crest
    for _, side in ipairs({ -1, 1 }) do
        GeometryHelper.makePart({
            Name = "GarudaWing_" .. tostring(side),
            Size = roblox.Vector3.new(3.4, 2.2, 0.5),
            CFrame = roblox.CFrame.new(side * 2.1, 33.4, 18.25)
                * roblox.CFrame.Angles(0, 0, math.rad(side * 22)),
            Color = gold,
            Material = roblox.Enum.Material.Metal,
            CanCollide = false,
            Parent = complex,
        })
    end
    GeometryHelper.makePart({
        Name = "GarudaShield",
        Size = roblox.Vector3.new(2.2, 3.0, 0.7),
        Position = roblox.Vector3.new(0, 33.3, 18.35),
        Color = gold,
        Material = roblox.Enum.Material.Metal,
        CanCollide = false,
        Parent = complex,
    })
    -- Symmetrical East & West Arched Colonnade Wing Pavilions (1.png layout)
    for _, side in ipairs({ -1, 1 }) do
        local wingX = side * 94
        GeometryHelper.makePart({
            Name = "WingPlinth_" .. tostring(side),
            Size = roblox.Vector3.new(24, 3, 22),
            Position = roblox.Vector3.new(wingX, 1.5, 10),
            Color = marble,
            Material = roblox.Enum.Material.Pavement,
            Parent = complex,
        })
        GeometryHelper.buildArchPortal(
            complex,
            "WingArch_" .. tostring(side),
            roblox.Vector3.new(wingX, 3, 10),
            24,
            24,
            3.2,
            white,
            false
        )
        GeometryHelper.makePart({
            Name = "WingRoof_" .. tostring(side),
            Size = roblox.Vector3.new(24.5, 2.2, 22.5),
            Position = roblox.Vector3.new(wingX, 28.1, 10),
            Color = cream,
            Material = roblox.Enum.Material.Marble,
            Parent = complex,
        })
    end

    -- 12 Iconic Front Colonial Pillars + Terrace Balustrade
    for i = 0, 11 do
        local px = -66 + i * 12
        GeometryHelper.buildPillar(complex, roblox.Vector3.new(px, 3, 15.5), 26, 1.3)
    end

    -- 2. FURNISHED INTERIOR ROOMS (Properly enclosed with DoorWalls!)
    -- West Wing Partition (X = -22, Z[-65..+10]) -> Cabinet Meeting Room
    GeometryHelper.buildDoorWall(
        complex,
        "Wall_CabinetWing",
        roblox.Vector3.new(-22, 3, -27.5),
        75,
        26,
        1.8,
        white,
        10,
        11,
        true
    )
    GeometryHelper.buildSecurityDoor(complex, "Door_CabinetRoom", roblox.Vector3.new(-22, 3, -27.5), 3, true)

    -- East Wing Partition (X = +22, Z[-65..+10]) -> Presidential Press Room
    GeometryHelper.buildDoorWall(
        complex,
        "Wall_PressWing",
        roblox.Vector3.new(22, 3, -27.5),
        75,
        26,
        1.8,
        white,
        10,
        11,
        true
    )
    GeometryHelper.buildSecurityDoor(complex, "Door_PressRoom", roblox.Vector3.new(22, 3, -27.5), 2, true)

    -- Center Wing Dividers: Foyer (Z[-18..+10]) -> Presidential Office (Z[-46..-18]) -> Banquet Hall (Z[-65..-46])
    GeometryHelper.buildDoorWall(
        complex,
        "Wall_PresOfficeSouth",
        roblox.Vector3.new(0, 3, -18),
        44,
        26,
        1.8,
        white,
        10,
        11,
        false
    )
    GeometryHelper.buildSecurityDoor(
        complex,
        "Door_PresidentialOffice",
        roblox.Vector3.new(0, 3, -18),
        4,
        false
    )
    GeometryHelper.buildDoorWall(
        complex,
        "Wall_BanquetSouth",
        roblox.Vector3.new(0, 3, -46),
        44,
        26,
        1.8,
        white,
        10,
        11,
        false
    )
    GeometryHelper.buildSecurityDoor(
        complex,
        "Door_StateBanquetHall",
        roblox.Vector3.new(0, 3, -46),
        3,
        false
    )

    -- Grand Foyer Carpet & Chandelier
    GeometryHelper.makePart({
        Name = "FoyerRedCarpet",
        Size = roblox.Vector3.new(10, 0.12, 26),
        Position = roblox.Vector3.new(0, 3.06, -4),
        Color = merah,
        Material = roblox.Enum.Material.Fabric,
        CanCollide = false,
        Parent = complex,
    })
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(0, 26.5, -4), 65, 1.7)
    for _, sx in ipairs({ -20, 20 }) do
        GeometryHelper.buildInteriorWainscot(
            complex,
            "FoyerWainscot",
            roblox.Vector3.new(sx, 3, -4),
            26,
            true
        )
        GeometryHelper.buildWallSconce(
            complex,
            "FoyerSconce",
            roblox.Vector3.new(sx + (if sx < 0 then 0.6 else -0.6), 11, -4),
            if sx < 0 then 90 else -90
        )
    end

    -- 2A. Cabinet Meeting Room Furnishings
    GeometryHelper.makePart({
        Name = "CabinetCarpet",
        Size = roblox.Vector3.new(38, 0.12, 52),
        Position = roblox.Vector3.new(-50, 3.06, -24),
        Color = roblox.Color3.fromRGB(120, 24, 28),
        Material = roblox.Enum.Material.Fabric,
        CanCollide = false,
        Parent = complex,
    })
    GeometryHelper.buildInteriorWainscot(
        complex,
        "CabWainscotW",
        roblox.Vector3.new(-78.5, 3, -27.5),
        72,
        true
    )
    GeometryHelper.buildInteriorWainscot(
        complex,
        "CabWainscotN",
        roblox.Vector3.new(-50, 3, -63.5),
        54,
        false
    )
    for _, wz in ipairs({ -15, -42 }) do
        GeometryHelper.buildCurtainPair(
            complex,
            "CabCurtain_" .. tostring(wz),
            roblox.Vector3.new(-78.4, 8, wz),
            14,
            10,
            true,
            roblox.Color3.fromRGB(140, 28, 32)
        )
    end
    GeometryHelper.makePart({
        Name = "CabinetConferenceTable",
        Size = roblox.Vector3.new(14, 3, 30),
        Position = roblox.Vector3.new(-50, 4.5, -24),
        Color = wood,
        Material = roblox.Enum.Material.Wood,
        Parent = complex,
    })
    for c = -2, 2 do
        for _, side in ipairs({ { x = -10, rot = -90 }, { x = 10, rot = 90 } }) do
            GeometryHelper.buildSeat(
                complex,
                "CabinetSeat",
                roblox.Vector3.new(-50 + side.x, 4.2, -24 + c * 5.5),
                roblox.Vector3.new(2.8, 1.8, 2.8),
                roblox.Color3.fromRGB(24, 28, 38),
                side.rot
            )
        end
    end
    GeometryHelper.buildSeat(
        complex,
        "PresidentCabinetSeat",
        roblox.Vector3.new(-50, 4.2, -43),
        roblox.Vector3.new(3.2, 2.0, 3.2),
        gold,
        180
    )
    local cabScreen = GeometryHelper.makePart({
        Name = "CabinetAgendaScreen",
        Size = roblox.Vector3.new(20, 9, 0.8),
        Position = roblox.Vector3.new(-50, 14, -62.5),
        Color = roblox.Color3.fromRGB(15, 27, 45),
        Parent = complex,
    })
    GeometryHelper.addSign(cabScreen, "SIDANG KABINET PARIPURNA • RI-1")
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(-50, 26.5, -24), 75, 1.6)
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "Terminal_CabinetPortal",
        "WorldTerminal",
        roblox.Vector3.new(-35, 3, -6),
        gold,
        "Open Cabinet Portal",
        "Cabinet Agenda Terminal",
        { PanelName = "Cabinet" }
    )

    -- 2B. Presidential Press Room Furnishings
    local pressBackdrop = GeometryHelper.makePart({
        Name = "PressBackdrop",
        Size = roblox.Vector3.new(28, 10, 1),
        Position = roblox.Vector3.new(50, 8, -46),
        Color = roblox.Color3.fromRGB(15, 27, 45),
        Parent = complex,
    })
    GeometryHelper.addSign(pressBackdrop, "KONFERENSI PERS ISTANA MERDEKA")
    GeometryHelper.makePart({
        Name = "PressStage",
        Size = roblox.Vector3.new(28, 1.2, 10),
        Position = roblox.Vector3.new(50, 3.6, -40),
        Color = wood,
        Material = roblox.Enum.Material.Wood,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "PressPodium",
        Size = roblox.Vector3.new(4, 4.2, 2.5),
        Position = roblox.Vector3.new(50, 6.2, -37),
        Color = wood,
        Material = roblox.Enum.Material.Wood,
        Parent = complex,
    })
    for row = 0, 2 do
        for col = -1, 1 do
            GeometryHelper.buildSeat(
                complex,
                "PressSeat_" .. tostring(row),
                roblox.Vector3.new(50 + col * 8, 4.0, -24 + row * 7),
                roblox.Vector3.new(5.5, 1.6, 2.6),
                roblox.Color3.fromRGB(30, 41, 59),
                180
            )
        end
    end
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(50, 26.5, -24), 75, 1.6)
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "Terminal_IstanaPressPodium",
        "WorldTerminal",
        roblox.Vector3.new(43, 3, -37),
        roblox.Color3.fromRGB(168, 85, 247),
        "Deliver Press Briefing",
        "Presidential Press Podium",
        { PanelName = "PressBriefing" }
    )

    -- 2C. Presidential Office (RI-1) Furnishings (Screenshot_2026-12-02_213335.png executive look)
    GeometryHelper.makePart({
        Name = "OfficeCarpet",
        Size = roblox.Vector3.new(38, 0.14, 24),
        Position = roblox.Vector3.new(0, 3.07, -32),
        Color = roblox.Color3.fromRGB(36, 62, 118),
        Material = roblox.Enum.Material.Fabric,
        CanCollide = false,
        Parent = complex,
    })
    GeometryHelper.buildInteriorWainscot(
        complex,
        "PresWainscotWN",
        roblox.Vector3.new(-20.6, 3, -39.5),
        11,
        true
    )
    GeometryHelper.buildInteriorWainscot(
        complex,
        "PresWainscotWS",
        roblox.Vector3.new(-20.6, 3, -20.5),
        4,
        true
    )
    GeometryHelper.buildInteriorWainscot(
        complex,
        "PresWainscotEN",
        roblox.Vector3.new(20.6, 3, -39.5),
        11,
        true
    )
    GeometryHelper.buildInteriorWainscot(
        complex,
        "PresWainscotES",
        roblox.Vector3.new(20.6, 3, -20.5),
        4,
        true
    )
    GeometryHelper.buildWallSconce(complex, "PresSconceW", roblox.Vector3.new(-20.4, 10.5, -32), 90)
    GeometryHelper.buildWallSconce(complex, "PresSconceE", roblox.Vector3.new(20.4, 10.5, -32), -90)
    GeometryHelper.buildCurtainPair(
        complex,
        "PresOfficeDrapes",
        roblox.Vector3.new(0, 8, -44.6),
        14,
        14,
        false,
        roblox.Color3.fromRGB(24, 42, 82)
    )
    GeometryHelper.buildExecutiveDesk(complex, "PresidentialDesk", roblox.Vector3.new(0, 3.1, -34), 0)
    GeometryHelper.buildSeat(
        complex,
        "PresidentDeskChair",
        roblox.Vector3.new(0, 4.2, -38.5),
        roblox.Vector3.new(3, 2, 3),
        gold,
        0
    )
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "Terminal_PresidentDesk",
        "WorldTerminal",
        roblox.Vector3.new(8, 3, -34),
        gold,
        "Open Presidential Dashboard",
        "RI-1 Executive Terminal",
        { PanelName = "President" }
    )
    GeometryHelper.makePart({
        Name = "PresidentialSofaBase",
        Size = roblox.Vector3.new(3.6, 1.4, 10),
        Position = roblox.Vector3.new(-15.5, 3.7, -33),
        Color = roblox.Color3.fromRGB(224, 214, 194),
        Material = roblox.Enum.Material.Leather,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "PresidentialSofaBack",
        Size = roblox.Vector3.new(1.0, 2.8, 10),
        Position = roblox.Vector3.new(-17.0, 4.6, -33),
        Color = roblox.Color3.fromRGB(224, 214, 194),
        Material = roblox.Enum.Material.Leather,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "PresidentialCoffeeTable",
        Size = roblox.Vector3.new(2.8, 1.6, 5.2),
        Position = roblox.Vector3.new(-10.5, 3.8, -33),
        Color = wood,
        Material = roblox.Enum.Material.Wood,
        Parent = complex,
    })
    GeometryHelper.buildIndonesianFlag(complex, "OfficeFlag_RI", roblox.Vector3.new(-19, 3, -41.5), 10, false)
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(0, 26.5, -32), 55, 1.6)

    -- 2D. State Banquet Hall Furnishings
    GeometryHelper.makePart({
        Name = "BanquetTable",
        Size = roblox.Vector3.new(8, 3, 12),
        Position = roblox.Vector3.new(0, 4.5, -55.5),
        Color = roblox.Color3.fromRGB(248, 248, 248),
        Material = roblox.Enum.Material.Fabric,
        Parent = complex,
    })
    for b = -1, 1 do
        GeometryHelper.buildSeat(
            complex,
            "BanquetSeatL",
            roblox.Vector3.new(-7, 4.1, -55.5 + b * 4.5),
            roblox.Vector3.new(2.6, 1.8, 2.6),
            merah,
            90
        )
        GeometryHelper.buildSeat(
            complex,
            "BanquetSeatR",
            roblox.Vector3.new(7, 4.1, -55.5 + b * 4.5),
            roblox.Vector3.new(2.6, 1.8, 2.6),
            merah,
            -90
        )
    end
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(0, 26.5, -55.5), 55, 1.6)

    -- Main Entrance Security Door + Metal Detector
    GeometryHelper.buildSecurityDoor(
        complex,
        "Door_IstanaMerdekaMain",
        roblox.Vector3.new(0, 3, 10),
        1,
        false
    )
    GeometryHelper.buildMetalDetector(complex, "Detector_IstanaMerdekaFoyer", roblox.Vector3.new(0, 3, 3))

    -- 3. FLAG CEREMONY COURTYARD (Z[+18..+88])
    GeometryHelper.makePart({
        Name = "CeremonyCourtyard_Ground",
        Size = roblox.Vector3.new(190, 0.5, 74),
        Position = roblox.Vector3.new(0, 0.25, 53),
        Color = roblox.Color3.fromRGB(244, 240, 234),
        Material = roblox.Enum.Material.Pavement,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "Courtyard_CeremonialWalk",
        Size = roblox.Vector3.new(26, 0.12, 72),
        Position = roblox.Vector3.new(0, 0.56, 53),
        Color = roblox.Color3.fromRGB(246, 244, 238),
        Material = roblox.Enum.Material.Marble,
        CanCollide = false,
        Parent = complex,
    })
    for _, lx in ipairs({ -58, 58 }) do
        GeometryHelper.makePart({
            Name = "FrontParterreLawn_" .. tostring(lx),
            Size = roblox.Vector3.new(46, 0.22, 46),
            Position = roblox.Vector3.new(lx, 0.61, 53),
            Color = roblox.Color3.fromRGB(238, 246, 232),
            Material = roblox.Enum.Material.Grass,
            Parent = complex,
        })
    end
    -- Front East Lawn Fountain (matching real Istana Merdeka right-hand courtyard fountain in 1.png)
    GeometryHelper.makePart({
        Name = "FrontFountainRim",
        Size = roblox.Vector3.new(1.4, 18, 18),
        CFrame = roblox.CFrame.new(58, 1.0, 53) * roblox.CFrame.Angles(0, 0, math.rad(90)),
        Shape = roblox.Enum.PartType.Cylinder,
        Color = marble,
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "FrontFountainWater",
        Size = roblox.Vector3.new(0.4, 15.2, 15.2),
        CFrame = roblox.CFrame.new(58, 1.58, 53) * roblox.CFrame.Angles(0, 0, math.rad(90)),
        Shape = roblox.Enum.PartType.Cylinder,
        Color = roblox.Color3.fromRGB(56, 189, 248),
        Material = roblox.Enum.Material.Glass,
        Transparency = 0.22,
        Parent = complex,
    })
    local frontNozzle = GeometryHelper.makePart({
        Name = "FrontFountainNozzle",
        Size = roblox.Vector3.new(5.5, 2.2, 2.2),
        CFrame = roblox.CFrame.new(58, 3.8, 53) * roblox.CFrame.Angles(0, 0, math.rad(90)),
        Shape = roblox.Enum.PartType.Cylinder,
        Color = marble,
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })
    local spray = roblox.Instance.new("ParticleEmitter")
    spray.Rate = 24
    spray.Lifetime = roblox.NumberRange.new(0.9, 1.4)
    spray.Speed = roblox.NumberRange.new(12, 18)
    spray.Size = roblox.NumberSequence.new(0.45)
    spray.Parent = frontNozzle
    -- Subtle marble monument plaque beside central stairs + ceremonial cones outside south gate (1.png)
    local plaque = GeometryHelper.makePart({
        Name = "IstanaMerdeka_MonumentPlaque",
        Size = roblox.Vector3.new(14, 3.2, 1.4),
        Position = roblox.Vector3.new(-32, 2.1, 24),
        Color = roblox.Color3.fromRGB(15, 27, 45),
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })
    GeometryHelper.addSign(plaque, "ISTANA MERDEKA • REPUBLIK INDONESIA")
    for c = -2, 2 do
        GeometryHelper.makePart({
            Name = "CeremonyCone_" .. tostring(c),
            Size = roblox.Vector3.new(1.2, 2.0, 1.2),
            Position = roblox.Vector3.new(c * 9, 1.0, 93),
            Color = roblox.Color3.fromRGB(234, 88, 12),
            Material = roblox.Enum.Material.SmoothPlastic,
            CanCollide = false,
            Parent = complex,
        })
    end
    -- Flagpole Plinth + True Merah-Putih Ceremonial Flag
    GeometryHelper.makePart({
        Name = "FlagPlinth",
        Size = roblox.Vector3.new(14, 1.5, 14),
        Position = roblox.Vector3.new(0, 0.75, 52),
        Color = marble,
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })
    GeometryHelper.buildIndonesianFlag(
        complex,
        "SangSakaMerahPutih",
        roblox.Vector3.new(0, 1.5, 52),
        48,
        true
    )
    -- Courtyard Palm Avenue & Hedges
    for _, px in ipairs({ -74, -46, 46, 74 }) do
        for _, pz in ipairs({ 34, 68 }) do
            GeometryHelper.buildTree(complex, roblox.Vector3.new(px, 0.5, pz), "Palm")
        end
    end
    for _, hx in ipairs({ -30, 30 }) do
        GeometryHelper.buildTree(complex, roblox.Vector3.new(hx, 0.5, 36), "Hedge")
        GeometryHelper.buildTree(complex, roblox.Vector3.new(hx, 0.5, 68), "Hedge")
    end

    -- 4. PRESIDENTIAL GARDEN (Z[-112..-68])
    GeometryHelper.makePart({
        Name = "PresidentialGarden_Lawn",
        Size = roblox.Vector3.new(190, 0.4, 46),
        Position = roblox.Vector3.new(0, 0.2, -90),
        Color = roblox.Color3.fromRGB(238, 246, 232),
        Material = roblox.Enum.Material.Grass,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "GardenWalkNS",
        Size = roblox.Vector3.new(14, 0.18, 46),
        Position = roblox.Vector3.new(0, 0.48, -90),
        Color = roblox.Color3.fromRGB(244, 240, 234),
        Material = roblox.Enum.Material.Pavement,
        CanCollide = false,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "GardenWalkEW",
        Size = roblox.Vector3.new(150, 0.18, 10),
        Position = roblox.Vector3.new(0, 0.43, -90),
        Color = roblox.Color3.fromRGB(244, 240, 234),
        Material = roblox.Enum.Material.Pavement,
        CanCollide = false,
        Parent = complex,
    })
    -- Multi-Tier Marble Water Fountain (horizontal upright cylinder rotated around Z!)
    GeometryHelper.makePart({
        Name = "FountainBasin",
        Size = roblox.Vector3.new(2, 20, 20),
        CFrame = roblox.CFrame.new(0, 1.1, -90) * roblox.CFrame.Angles(0, 0, math.rad(90)),
        Shape = roblox.Enum.PartType.Cylinder,
        Color = marble,
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "FountainWater",
        Size = roblox.Vector3.new(0.5, 16.5, 16.5),
        CFrame = roblox.CFrame.new(0, 1.95, -90) * roblox.CFrame.Angles(0, 0, math.rad(90)),
        Shape = roblox.Enum.PartType.Cylinder,
        Color = roblox.Color3.fromRGB(56, 189, 248),
        Material = roblox.Enum.Material.Glass,
        Transparency = 0.22,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "FountainSpire",
        Size = roblox.Vector3.new(7, 3.6, 3.6),
        CFrame = roblox.CFrame.new(0, 4.5, -90) * roblox.CFrame.Angles(0, 0, math.rad(90)),
        Shape = roblox.Enum.PartType.Cylinder,
        Color = gold,
        Material = roblox.Enum.Material.Metal,
        Parent = complex,
    })
    for _, gx in ipairs({ -66, -34, 34, 66 }) do
        GeometryHelper.buildTree(complex, roblox.Vector3.new(gx, 0.4, -80), "Banyan")
        GeometryHelper.buildTree(complex, roblox.Vector3.new(gx, 0.4, -100), "Palm")
    end

    -- 5. PRESIDENTIAL HELIPAD & SUPER PUMA HELICOPTER (X[-155..-105], Z[-55..-5])
    GeometryHelper.makePart({
        Name = "PresidentialHelipad_Pad",
        Size = roblox.Vector3.new(48, 1.2, 48),
        Position = roblox.Vector3.new(-130, 0.6, -30),
        Color = roblox.Color3.fromRGB(51, 65, 85),
        Material = roblox.Enum.Material.Concrete,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "HelipadRing",
        Size = roblox.Vector3.new(28, 0.15, 28),
        Position = roblox.Vector3.new(-130, 1.25, -30),
        Color = gold,
        CanCollide = false,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "HelipadInner",
        Size = roblox.Vector3.new(24, 0.18, 24),
        Position = roblox.Vector3.new(-130, 1.28, -30),
        Color = roblox.Color3.fromRGB(51, 65, 85),
        CanCollide = false,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "Helipad_H_L",
        Size = roblox.Vector3.new(2.2, 0.2, 12),
        Position = roblox.Vector3.new(-134, 1.32, -30),
        Color = white,
        CanCollide = false,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "Helipad_H_R",
        Size = roblox.Vector3.new(2.2, 0.2, 12),
        Position = roblox.Vector3.new(-126, 1.32, -30),
        Color = white,
        CanCollide = false,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "Helipad_H_Mid",
        Size = roblox.Vector3.new(8, 0.2, 2.2),
        Position = roblox.Vector3.new(-130, 1.32, -30),
        Color = white,
        CanCollide = false,
        Parent = complex,
    })

    local heli = GeometryHelper.makeModel("Presidential_SuperPuma", complex)
    GeometryHelper.makePart({
        Name = "HeliBody",
        Size = roblox.Vector3.new(8, 6.2, 20),
        Position = roblox.Vector3.new(-130, 5.2, -30),
        Color = white,
        Material = roblox.Enum.Material.Metal,
        Parent = heli,
    })
    GeometryHelper.makeWedge({
        Name = "HeliNose",
        Size = roblox.Vector3.new(7.6, 5.2, 6),
        CFrame = roblox.CFrame.new(-130, 4.7, -43),
        Color = roblox.Color3.fromRGB(30, 41, 59),
        Material = roblox.Enum.Material.Glass,
        Parent = heli,
    })
    GeometryHelper.makePart({
        Name = "HeliStripe",
        Size = roblox.Vector3.new(8.2, 1.4, 20.2),
        Position = roblox.Vector3.new(-130, 4.8, -30),
        Color = merah,
        Parent = heli,
    })
    GeometryHelper.makePart({
        Name = "HeliTail",
        Size = roblox.Vector3.new(2.2, 2.8, 16),
        Position = roblox.Vector3.new(-130, 6.4, -12),
        Color = white,
        Parent = heli,
    })
    GeometryHelper.makePart({
        Name = "HeliRotor1",
        Size = roblox.Vector3.new(28, 0.35, 1.4),
        Position = roblox.Vector3.new(-130, 9.2, -30),
        Color = roblox.Color3.fromRGB(24, 24, 28),
        Parent = heli,
    })
    GeometryHelper.makePart({
        Name = "HeliRotor2",
        Size = roblox.Vector3.new(1.4, 0.35, 28),
        Position = roblox.Vector3.new(-130, 9.2, -30),
        Color = roblox.Color3.fromRGB(24, 24, 28),
        Parent = heli,
    })

    -- 6. PRESIDENTIAL MOTORCADE GARAGE (X[+105..+170], Z[-60..0])
    GeometryHelper.makePart({
        Name = "MotorcadeGarage_Floor",
        Size = roblox.Vector3.new(64, 0.8, 56),
        Position = roblox.Vector3.new(135, 0.4, -30),
        Color = roblox.Color3.fromRGB(71, 85, 105),
        Material = roblox.Enum.Material.Concrete,
        Parent = complex,
    })
    for _, gx in ipairs({ 105, 135, 165 }) do
        for _, gz in ipairs({ -56, -30, -4 }) do
            GeometryHelper.makePart({
                Name = "GaragePillar",
                Size = roblox.Vector3.new(2.4, 15, 2.4),
                Position = roblox.Vector3.new(gx, 7.5, gz),
                Color = white,
                Parent = complex,
            })
        end
    end
    GeometryHelper.makePart({
        Name = "MotorcadeGarage_Roof",
        Size = roblox.Vector3.new(68, 2.4, 60),
        Position = roblox.Vector3.new(135, 16.2, -30),
        Color = roofColor,
        Material = roblox.Enum.Material.Slate,
        Parent = complex,
    })
    local bay = GeometryHelper.makePart({
        Name = "MotorcadeSpawnBay",
        Size = roblox.Vector3.new(12, 0.3, 22),
        Position = roblox.Vector3.new(135, 0.9, -15),
        Color = gold,
        CanCollide = false,
        Parent = complex,
    })
    bay:AddTag("Bay_MotorcadeGarage")
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(135, 14, -30), 65, 1.5)
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "Terminal_MotorcadeGarage",
        "WorldTerminal",
        roblox.Vector3.new(112, 0.8, -10),
        gold,
        "Open Vehicle Fleet",
        "Motorcade Garage Terminal",
        { PanelName = "Vehicles" }
    )

    -- 7. PASPAMPRES 5 SWEEP BEACONS
    local sweepColor = roblox.Color3.fromRGB(220, 38, 38)
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "SweepBeacon_Foyer",
        "BuildingSweepBeacon",
        roblox.Vector3.new(-8, 3, -2),
        sweepColor,
        "Sweep Grand Foyer",
        "Paspampres Sweep Point",
        { ZoneId = "Sweep_Foyer" }
    )
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "SweepBeacon_PresOffice",
        "BuildingSweepBeacon",
        roblox.Vector3.new(-8, 3, -34),
        sweepColor,
        "Sweep Presidential Office",
        "Paspampres Sweep Point",
        { ZoneId = "Sweep_PresOffice" }
    )
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "SweepBeacon_Cabinet",
        "BuildingSweepBeacon",
        roblox.Vector3.new(-62, 3, -22),
        sweepColor,
        "Sweep Cabinet Room",
        "Paspampres Sweep Point",
        { ZoneId = "Sweep_Cabinet" }
    )
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "SweepBeacon_PressRoom",
        "BuildingSweepBeacon",
        roblox.Vector3.new(62, 3, -22),
        sweepColor,
        "Sweep Press Room",
        "Paspampres Sweep Point",
        { ZoneId = "Sweep_PressRoom" }
    )
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "SweepBeacon_Helipad",
        "BuildingSweepBeacon",
        roblox.Vector3.new(-108, 0.5, -30),
        sweepColor,
        "Sweep Helipad",
        "Paspampres Sweep Point",
        { ZoneId = "Sweep_Helipad" }
    )

    -- 8. ORNATE WROUGHT-IRON PERIMETER FENCING & 3 CHECKPOINTS
    GeometryHelper.buildFenceSegment(complex, roblox.Vector3.new(-95, 0, 90), 150, false)
    GeometryHelper.buildFenceSegment(complex, roblox.Vector3.new(95, 0, 90), 150, false)
    GeometryHelper.buildFenceSegment(complex, roblox.Vector3.new(-170, 0, -45), 270, true)
    GeometryHelper.buildFenceSegment(complex, roblox.Vector3.new(170, 0, -91), 178, true)
    GeometryHelper.buildFenceSegment(complex, roblox.Vector3.new(170, 0, 66), 48, true)

    GeometryHelper.buildCheckpoint(complex, "Checkpoint_South", roblox.Vector3.new(0, 0, 90), 0)
    GeometryHelper.buildCheckpoint(complex, "Checkpoint_East", roblox.Vector3.new(170, 0, 20), 90)
    GeometryHelper.buildCheckpoint(complex, "Checkpoint_North", roblox.Vector3.new(0, 0, -188), 0)

    -- CCTV Cameras
    GeometryHelper.buildCCTVCamera(
        complex,
        "CCTV_MerdekaFront",
        "Istana Merdeka Front",
        roblox.Vector3.new(-28, 22, 16),
        roblox.Vector3.new(0, 4, 60)
    )
    GeometryHelper.buildCCTVCamera(
        complex,
        "CCTV_SouthGate",
        "South Checkpoint",
        roblox.Vector3.new(-16, 14, 88),
        roblox.Vector3.new(0, 4, 95)
    )
    GeometryHelper.buildCCTVCamera(
        complex,
        "CCTV_Cabinet",
        "Cabinet Meeting Room",
        roblox.Vector3.new(-68, 20, -4),
        roblox.Vector3.new(-50, 4, -24)
    )
    GeometryHelper.buildCCTVCamera(
        complex,
        "CCTV_Helipad",
        "Presidential Helipad",
        roblox.Vector3.new(-106, 18, -8),
        roblox.Vector3.new(-130, 3, -30)
    )
    GeometryHelper.buildCCTVCamera(
        complex,
        "CCTV_Garage",
        "Motorcade Garage",
        roblox.Vector3.new(106, 15, -8),
        roblox.Vector3.new(135, 3, -30)
    )

    -- Spawns
    GeometryHelper.makeSpawn(complex, "Spawn_IstanaMerdeka", roblox.Vector3.new(0, 4, 28))
    GeometryHelper.makeSpawn(complex, "Spawn_MotorcadeGarage", roblox.Vector3.new(120, 2, -30))
end

return IstanaMerdekaBuilder
