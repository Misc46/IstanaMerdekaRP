--!strict
--[[
    IstanaMerdekaBuilder.luau
    Builds Istana Merdeka (fully explorable with Presidential Office, Cabinet Meeting Room,
    State Banquet Hall, Presidential Press Room, Grand Foyer), Flag Ceremony Courtyard,
    Presidential Garden, Presidential Helipad, Presidential Motorcade Garage,
    and 3 manned Security Checkpoints.
]]

local roblox = require("@lune/roblox")
local GeometryHelper = require("./GeometryHelper")

local IstanaMerdekaBuilder = {}

function IstanaMerdekaBuilder.build(mapFolder: any)
    local complex = GeometryHelper.makeModel("IstanaMerdekaComplex", mapFolder)
    local white = roblox.Color3.fromRGB(248, 247, 244)
    local marble = roblox.Color3.fromRGB(232, 228, 220)
    local roofColor = roblox.Color3.fromRGB(110, 44, 34)
    local gold = roblox.Color3.fromRGB(201, 162, 39)

    -- 1. ISTANA MERDEKA MAIN PALACE (X[-80..+80], Z[-65..+10])
    GeometryHelper.makePart({
        Name = "IstanaMerdeka_Plinth",
        Size = roblox.Vector3.new(164, 3, 80),
        Position = roblox.Vector3.new(0, 1.5, -27.5),
        Color = marble,
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })

    -- Grand Front Steps facing Courtyard
    for s = 0, 4 do
        GeometryHelper.makePart({
            Name = "GrandStep_" .. tostring(s),
            Size = roblox.Vector3.new(44, 0.6, 3),
            Position = roblox.Vector3.new(0, 0.3 + s * 0.6, 18 - s * 1.5),
            Color = marble,
            Material = roblox.Enum.Material.Marble,
            Parent = complex,
        })
    end

    -- Outer Walls with Front & Rear Doorways
    GeometryHelper.makePart({
        Name = "PalaceWall_Back",
        Size = roblox.Vector3.new(160, 26, 2),
        Position = roblox.Vector3.new(0, 16, -65),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "PalaceWall_Left",
        Size = roblox.Vector3.new(2, 26, 75),
        Position = roblox.Vector3.new(-80, 16, -27.5),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "PalaceWall_Right",
        Size = roblox.Vector3.new(2, 26, 75),
        Position = roblox.Vector3.new(80, 16, -27.5),
        Color = white,
        Parent = complex,
    })
    -- Front Wall Left/Right of main entrance
    GeometryHelper.makePart({
        Name = "PalaceWall_FrontL",
        Size = roblox.Vector3.new(74, 26, 2),
        Position = roblox.Vector3.new(-43, 16, 10),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "PalaceWall_FrontR",
        Size = roblox.Vector3.new(74, 26, 2),
        Position = roblox.Vector3.new(43, 16, 10),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "PalaceWall_FrontHeader",
        Size = roblox.Vector3.new(12, 15, 2),
        Position = roblox.Vector3.new(0, 21.5, 10),
        Color = white,
        Parent = complex,
    })

    -- Roof & Garuda Pediment
    GeometryHelper.makePart({
        Name = "PalaceRoof",
        Size = roblox.Vector3.new(166, 3, 82),
        Position = roblox.Vector3.new(0, 30.5, -27.5),
        Color = roofColor,
        Material = roblox.Enum.Material.Slate,
        Parent = complex,
    })
    local pediment = GeometryHelper.makePart({
        Name = "GarudaPediment",
        Size = roblox.Vector3.new(38, 9, 3),
        Position = roblox.Vector3.new(0, 34, 13),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.addSign(pediment, "ISTANA MERDEKA • REPUBLIK INDONESIA", white, gold)

    -- 12 Iconic Front Colonial Pillars
    for i = 0, 11 do
        local px = -66 + i * 12
        GeometryHelper.buildPillar(complex, roblox.Vector3.new(px, 3, 15), 26, 1.3)
    end

    -- Interior Partitions & Named Furnished Rooms
    -- 1A. Cabinet Meeting Room (West Wing X[-78..-22], Z[-62..+8])
    GeometryHelper.makePart({
        Name = "CabinetPartitionWall",
        Size = roblox.Vector3.new(2, 24, 52),
        Position = roblox.Vector3.new(-22, 15, -30),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.buildSecurityDoor(complex, "Door_CabinetRoom", roblox.Vector3.new(-22, 3, 2), 3, true)
    GeometryHelper.makePart({
        Name = "CabinetConferenceTable",
        Size = roblox.Vector3.new(14, 3, 30),
        Position = roblox.Vector3.new(-48, 4.5, -24),
        Color = roblox.Color3.fromRGB(92, 52, 28),
        Material = roblox.Enum.Material.Wood,
        Parent = complex,
    })
    for c = -2, 2 do
        for _, side in ipairs({ { x = -10, rot = -90 }, { x = 10, rot = 90 } }) do
            GeometryHelper.buildSeat(
                complex,
                "CabinetSeat",
                roblox.Vector3.new(-48 + side.x, 4.2, -24 + c * 5.5),
                roblox.Vector3.new(2.8, 1.8, 2.8),
                roblox.Color3.fromRGB(24, 28, 38),
                side.rot
            )
        end
    end
    GeometryHelper.buildSeat(
        complex,
        "PresidentCabinetSeat",
        roblox.Vector3.new(-48, 4.2, -43),
        roblox.Vector3.new(3.2, 2.0, 3.2),
        gold,
        180
    )
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(-48, 26, -24), 70, 1.5)
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(0, 26, -24), 75, 1.6)
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(48, 26, -24), 70, 1.5)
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
    local cabScreen = GeometryHelper.makePart({
        Name = "CabinetAgendaScreen",
        Size = roblox.Vector3.new(18, 9, 0.8),
        Position = roblox.Vector3.new(-48, 12, -62),
        Color = roblox.Color3.fromRGB(15, 27, 45),
        Parent = complex,
    })
    GeometryHelper.addSign(cabScreen, "SIDANG KABINET PARIPURNA • RI-1")

    -- 1B. Presidential Press Room (East Wing X[+22..+78], Z[-62..+8])
    GeometryHelper.makePart({
        Name = "PressPartitionWall",
        Size = roblox.Vector3.new(2, 24, 52),
        Position = roblox.Vector3.new(22, 15, -30),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.buildSecurityDoor(complex, "Door_PressRoom", roblox.Vector3.new(22, 3, 2), 2, true)
    local pressBackdrop = GeometryHelper.makePart({
        Name = "PressBackdrop",
        Size = roblox.Vector3.new(24, 10, 1),
        Position = roblox.Vector3.new(48, 8, -42),
        Color = roblox.Color3.fromRGB(15, 27, 45),
        Parent = complex,
    })
    GeometryHelper.addSign(pressBackdrop, "KONFERENSI PERS ISTANA MERDEKA")
    GeometryHelper.makePart({
        Name = "PressPodium",
        Size = roblox.Vector3.new(4, 4.2, 2.5),
        Position = roblox.Vector3.new(48, 5.1, -36),
        Color = roblox.Color3.fromRGB(82, 46, 24),
        Material = roblox.Enum.Material.Wood,
        Parent = complex,
    })
    for row = 0, 2 do
        for col = -1, 1 do
            GeometryHelper.buildSeat(
                complex,
                "PressSeat_" .. tostring(row),
                roblox.Vector3.new(48 + col * 7, 4.0, -24 + row * 7),
                roblox.Vector3.new(5.5, 1.6, 2.6),
                roblox.Color3.fromRGB(30, 41, 59),
                180
            )
        end
    end
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "Terminal_IstanaPressPodium",
        "WorldTerminal",
        roblox.Vector3.new(44, 3, -36),
        roblox.Color3.fromRGB(168, 85, 247),
        "Deliver Press Briefing",
        "Presidential Press Podium",
        { PanelName = "PressBriefing" }
    )

    -- 1C. Presidential Office & State Banquet Hall (Center-North)
    GeometryHelper.buildSecurityDoor(
        complex,
        "Door_PresidentialOffice",
        roblox.Vector3.new(-10, 3, -34),
        4,
        false
    )
    GeometryHelper.buildSecurityDoor(
        complex,
        "Door_StateBanquetHall",
        roblox.Vector3.new(10, 3, -46),
        3,
        false
    )
    GeometryHelper.makePart({
        Name = "PresidentialDesk",
        Size = roblox.Vector3.new(10, 3.2, 5),
        Position = roblox.Vector3.new(0, 4.6, -42),
        Color = roblox.Color3.fromRGB(78, 42, 22),
        Material = roblox.Enum.Material.Wood,
        Parent = complex,
    })
    GeometryHelper.buildSeat(
        complex,
        "PresidentDeskChair",
        roblox.Vector3.new(0, 4.2, -46.5),
        roblox.Vector3.new(3, 2, 3),
        gold,
        0
    )
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "Terminal_PresidentDesk",
        "WorldTerminal",
        roblox.Vector3.new(7, 3, -42),
        gold,
        "Open Presidential Dashboard",
        "RI-1 Executive Terminal",
        { PanelName = "President" }
    )
    GeometryHelper.makePart({
        Name = "PresidentialSofaL",
        Size = roblox.Vector3.new(3.5, 2.8, 10),
        Position = roblox.Vector3.new(-12, 4.4, -40),
        Color = roblox.Color3.fromRGB(185, 28, 28),
        Material = roblox.Enum.Material.Fabric,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "BanquetTable",
        Size = roblox.Vector3.new(10, 3, 18),
        Position = roblox.Vector3.new(0, 4.5, -54),
        Color = roblox.Color3.fromRGB(245, 245, 245),
        Material = roblox.Enum.Material.Fabric,
        Parent = complex,
    })
    for b = -1, 1 do
        GeometryHelper.buildSeat(
            complex,
            "BanquetSeatL",
            roblox.Vector3.new(-8, 4.1, -54 + b * 6),
            roblox.Vector3.new(2.6, 1.8, 2.6),
            roblox.Color3.fromRGB(185, 28, 28),
            90
        )
        GeometryHelper.buildSeat(
            complex,
            "BanquetSeatR",
            roblox.Vector3.new(8, 4.1, -54 + b * 6),
            roblox.Vector3.new(2.6, 1.8, 2.6),
            roblox.Color3.fromRGB(185, 28, 28),
            -90
        )
    end
    GeometryHelper.makePart({
        Name = "BanquetChandelier",
        Size = roblox.Vector3.new(8, 3, 8),
        Position = roblox.Vector3.new(0, 26, -54),
        Color = gold,
        Material = roblox.Enum.Material.Neon,
        Parent = complex,
    })

    -- Main Entrance Security Door + Metal Detector
    GeometryHelper.buildSecurityDoor(
        complex,
        "Door_IstanaMerdekaMain",
        roblox.Vector3.new(0, 3, 10),
        1,
        false
    )
    GeometryHelper.buildMetalDetector(complex, "Detector_IstanaMerdekaFoyer", roblox.Vector3.new(0, 3, 3))

    -- 2. FLAG CEREMONY COURTYARD (Z[+18..+85])
    GeometryHelper.makePart({
        Name = "CeremonyCourtyard_Ground",
        Size = roblox.Vector3.new(180, 0.5, 72),
        Position = roblox.Vector3.new(0, 0.25, 52),
        Color = roblox.Color3.fromRGB(210, 206, 198),
        Material = roblox.Enum.Material.Concrete,
        Parent = complex,
    })
    local flagModel = GeometryHelper.makeModel("SangSakaMerahPutih", complex)
    flagModel:AddTag("CeremonialFlag")
    flagModel:SetAttribute("TopY", 44)
    flagModel:SetAttribute("LowY", 14)
    GeometryHelper.makePart({
        Name = "Flagpole",
        Size = roblox.Vector3.new(1, 48, 1),
        Position = roblox.Vector3.new(0, 24, 52),
        Color = roblox.Color3.fromRGB(226, 232, 240),
        Material = roblox.Enum.Material.Metal,
        Parent = flagModel,
    })
    GeometryHelper.makePart({
        Name = "FlagCloth",
        Size = roblox.Vector3.new(12, 4, 0.3),
        Position = roblox.Vector3.new(6.5, 44, 52),
        Color = roblox.Color3.fromRGB(220, 38, 38),
        Material = roblox.Enum.Material.Fabric,
        Parent = flagModel,
    })

    -- 3. PRESIDENTIAL GARDEN (Z[-108..-68])
    GeometryHelper.makePart({
        Name = "PresidentialGarden_Lawn",
        Size = roblox.Vector3.new(180, 0.4, 42),
        Position = roblox.Vector3.new(0, 0.2, -90),
        Color = roblox.Color3.fromRGB(64, 128, 56),
        Material = roblox.Enum.Material.Grass,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "GardenFountain",
        Size = roblox.Vector3.new(16, 2, 16),
        Position = roblox.Vector3.new(0, 1, -90),
        Color = marble,
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })

    -- 4. PRESIDENTIAL HELIPAD (X[-155..-105], Z[-55..-5])
    GeometryHelper.makePart({
        Name = "PresidentialHelipad_Pad",
        Size = roblox.Vector3.new(44, 1, 44),
        Position = roblox.Vector3.new(-130, 0.5, -30),
        Color = roblox.Color3.fromRGB(51, 65, 85),
        Material = roblox.Enum.Material.Concrete,
        Parent = complex,
    })
    local heliSign = GeometryHelper.makePart({
        Name = "Helipad_H",
        Size = roblox.Vector3.new(12, 0.2, 12),
        Position = roblox.Vector3.new(-130, 1.1, -30),
        Color = gold,
        Parent = complex,
    })
    local _ = heliSign

    -- Parked Presidential Super Puma Helicopter
    local heli = GeometryHelper.makeModel("Presidential_SuperPuma", complex)
    GeometryHelper.makePart({
        Name = "HeliBody",
        Size = roblox.Vector3.new(8, 6, 22),
        Position = roblox.Vector3.new(-130, 4.5, -30),
        Color = white,
        Material = roblox.Enum.Material.Metal,
        Parent = heli,
    })
    GeometryHelper.makePart({
        Name = "HeliStripe",
        Size = roblox.Vector3.new(8.2, 1.4, 22.2),
        Position = roblox.Vector3.new(-130, 4.5, -30),
        Color = roblox.Color3.fromRGB(185, 28, 28),
        Parent = heli,
    })
    GeometryHelper.makePart({
        Name = "HeliTail",
        Size = roblox.Vector3.new(2, 2.5, 14),
        Position = roblox.Vector3.new(-130, 5.5, -14),
        Color = white,
        Parent = heli,
    })
    GeometryHelper.makePart({
        Name = "HeliRotor",
        Size = roblox.Vector3.new(26, 0.4, 1.5),
        Position = roblox.Vector3.new(-130, 8.2, -30),
        Color = roblox.Color3.fromRGB(24, 24, 28),
        Parent = heli,
    })

    -- 5. PRESIDENTIAL MOTORCADE GARAGE (X[+105..+170], Z[-60..0])
    GeometryHelper.makePart({
        Name = "MotorcadeGarage_Floor",
        Size = roblox.Vector3.new(64, 0.8, 56),
        Position = roblox.Vector3.new(135, 0.4, -30),
        Color = roblox.Color3.fromRGB(71, 85, 105),
        Material = roblox.Enum.Material.Concrete,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "MotorcadeGarage_Roof",
        Size = roblox.Vector3.new(64, 2, 56),
        Position = roblox.Vector3.new(135, 16, -30),
        Color = white,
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
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(135, 13, -30), 65, 1.4)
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

    -- 5B. Paspampres 5 Istana Merdeka / Helipad Sweep Beacons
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
        roblox.Vector3.new(-7, 3, -38),
        sweepColor,
        "Sweep Presidential Office",
        "Paspampres Sweep Point",
        { ZoneId = "Sweep_PresOffice" }
    )
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "SweepBeacon_Cabinet",
        "BuildingSweepBeacon",
        roblox.Vector3.new(-58, 3, -22),
        sweepColor,
        "Sweep Cabinet Room",
        "Paspampres Sweep Point",
        { ZoneId = "Sweep_Cabinet" }
    )
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "SweepBeacon_PressRoom",
        "BuildingSweepBeacon",
        roblox.Vector3.new(58, 3, -22),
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

    -- 6. PERIMETER DECORATIVE BLACK FENCING (with East Gate driveway gap!) & 3 CHECKPOINTS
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
        roblox.Vector3.new(-28, 22, 14),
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
        roblox.Vector3.new(-48, 4, -24)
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
    GeometryHelper.makeSpawn(complex, "Spawn_IstanaMerdeka", roblox.Vector3.new(0, 4, 24))
    GeometryHelper.makeSpawn(complex, "Spawn_MotorcadeGarage", roblox.Vector3.new(120, 2, -30))
end

return IstanaMerdekaBuilder
