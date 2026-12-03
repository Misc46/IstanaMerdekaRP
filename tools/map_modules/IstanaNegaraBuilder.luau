--!strict
--[[
    IstanaNegaraBuilder.luau
    Builds Istana Negara (North Palace facing Jalan Veteran) with colonial windowed facades,
    grand stairs, 10 fluted pillars, Inauguration Hall, Credentials Hall, and enclosed
    State Secretary & Cabinet Secretary offices.
]]

local roblox = require("@lune/roblox")
local GeometryHelper = require("./GeometryHelper")

local IstanaNegaraBuilder = {}

function IstanaNegaraBuilder.build(mapFolder: any)
    local complex = GeometryHelper.makeModel("IstanaNegaraComplex", mapFolder)
    local white = roblox.Color3.fromRGB(248, 247, 244)
    local cream = roblox.Color3.fromRGB(238, 235, 228)
    local marble = roblox.Color3.fromRGB(232, 228, 220)
    local roofColor = roblox.Color3.fromRGB(115, 44, 34)
    local gold = roblox.Color3.fromRGB(201, 162, 39)
    local merah = roblox.Color3.fromRGB(185, 28, 28)
    local wood = roblox.Color3.fromRGB(82, 46, 24)

    -- Plinth & Grand North Steps facing Jalan Veteran
    GeometryHelper.makePart({
        Name = "IstanaNegara_Plinth",
        Size = roblox.Vector3.new(152, 3, 72),
        Position = roblox.Vector3.new(0, 1.5, -148),
        Color = marble,
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })
    for s = 0, 4 do
        GeometryHelper.makePart({
            Name = "NegaraStep_" .. tostring(s),
            Size = roblox.Vector3.new(40, 0.6, 2.2),
            Position = roblox.Vector3.new(0, 0.3 + s * 0.6, -190 + s * 1.4),
            Color = marble,
            Material = roblox.Enum.Material.Marble,
            Parent = complex,
        })
    end

    -- Exterior Windowed Facades
    GeometryHelper.buildWindowWall(
        complex,
        "NegaraSouthL",
        roblox.Vector3.new(-40, 3, -116),
        66,
        24,
        2,
        white,
        false,
        4
    )
    GeometryHelper.buildWindowWall(
        complex,
        "NegaraSouthR",
        roblox.Vector3.new(40, 3, -116),
        66,
        24,
        2,
        white,
        false,
        4
    )
    GeometryHelper.makePart({
        Name = "NegaraSouthHeader",
        Size = roblox.Vector3.new(14, 13, 2),
        Position = roblox.Vector3.new(0, 20.5, -116),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.buildSecurityDoor(complex, "Door_NegaraGarden", roblox.Vector3.new(0, 3, -116), 2, false)

    GeometryHelper.buildWindowWall(
        complex,
        "NegaraLeft",
        roblox.Vector3.new(-73, 3, -148),
        62,
        24,
        2,
        white,
        true,
        4
    )
    GeometryHelper.buildWindowWall(
        complex,
        "NegaraRight",
        roblox.Vector3.new(73, 3, -148),
        62,
        24,
        2,
        white,
        true,
        4
    )
    GeometryHelper.buildWindowWall(
        complex,
        "NegaraNorthL",
        roblox.Vector3.new(-40, 3, -179),
        66,
        24,
        2,
        white,
        false,
        4
    )
    GeometryHelper.buildWindowWall(
        complex,
        "NegaraNorthR",
        roblox.Vector3.new(40, 3, -179),
        66,
        24,
        2,
        white,
        false,
        4
    )
    GeometryHelper.makePart({
        Name = "NegaraNorthHeader",
        Size = roblox.Vector3.new(14, 13, 2),
        Position = roblox.Vector3.new(0, 20.5, -179),
        Color = white,
        Parent = complex,
    })

    -- Cornice & Tiered Roof
    GeometryHelper.makePart({
        Name = "NegaraCornice",
        Size = roblox.Vector3.new(158, 2, 76),
        Position = roblox.Vector3.new(0, 27.8, -148),
        Color = cream,
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "NegaraRoof",
        Size = roblox.Vector3.new(154, 3.2, 72),
        Position = roblox.Vector3.new(0, 30.2, -148),
        Color = roofColor,
        Material = roblox.Enum.Material.Slate,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "NegaraRoofTop",
        Size = roblox.Vector3.new(124, 4, 48),
        Position = roblox.Vector3.new(0, 33.5, -148),
        Color = roofColor,
        Material = roblox.Enum.Material.Slate,
        Parent = complex,
    })

    local sign = GeometryHelper.makePart({
        Name = "IstanaNegaraSign",
        Size = roblox.Vector3.new(38, 6.5, 2),
        Position = roblox.Vector3.new(0, 31.2, -184),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.addSign(sign, "ISTANA NEGARA • JAKARTA", roblox.Color3.fromRGB(15, 27, 45), gold)

    for i = 0, 9 do
        GeometryHelper.buildPillar(complex, roblox.Vector3.new(-54 + i * 12, 3, -183.5), 24, 1.2)
    end
    for _, sideX in ipairs({ -35.4, 35.4 }) do
        GeometryHelper.buildInteriorWainscot(
            complex,
            "NegaraWainscot",
            roblox.Vector3.new(sideX, 3, -148),
            58,
            true
        )
    end
    GeometryHelper.buildExecutiveDesk(complex, "StateSecDesk", roblox.Vector3.new(-56, 3.1, -148), 90)
    GeometryHelper.buildExecutiveDesk(complex, "CabSecDesk", roblox.Vector3.new(56, 3.1, -148), -90)

    -- Enclosed Wing Partitions
    GeometryHelper.buildDoorWall(
        complex,
        "Wall_StateSec",
        roblox.Vector3.new(-36, 3, -148),
        62,
        24,
        1.8,
        white,
        10,
        11,
        true
    )
    GeometryHelper.buildSecurityDoor(
        complex,
        "Door_StateSecretaryOffice",
        roblox.Vector3.new(-36, 3, -148),
        4,
        true
    )
    GeometryHelper.buildDoorWall(
        complex,
        "Wall_CabSec",
        roblox.Vector3.new(36, 3, -148),
        62,
        24,
        1.8,
        white,
        10,
        11,
        true
    )
    GeometryHelper.buildSecurityDoor(
        complex,
        "Door_CabinetSecretaryOffice",
        roblox.Vector3.new(36, 3, -148),
        4,
        true
    )

    GeometryHelper.buildSecurityDoor(
        complex,
        "Door_IstanaNegaraNorth",
        roblox.Vector3.new(0, 3, -179),
        2,
        false
    )
    GeometryHelper.buildMetalDetector(complex, "Detector_IstanaNegara", roblox.Vector3.new(0, 3, -172))
    GeometryHelper.buildCCTVCamera(
        complex,
        "CCTV_IstanaNegara",
        "Istana Negara Hall",
        roblox.Vector3.new(0, 20, -170),
        roblox.Vector3.new(0, 4, -145)
    )

    -- Inauguration Hall & Credentials Gallery Furnishings
    GeometryHelper.makePart({
        Name = "NegaraRedCarpet",
        Size = roblox.Vector3.new(14, 0.12, 54),
        Position = roblox.Vector3.new(0, 3.06, -148),
        Color = merah,
        Material = roblox.Enum.Material.Fabric,
        CanCollide = false,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "InaugurationStage",
        Size = roblox.Vector3.new(34, 2.2, 14),
        Position = roblox.Vector3.new(0, 4.1, -126),
        Color = roblox.Color3.fromRGB(15, 27, 45),
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "InaugurationPodium",
        Size = roblox.Vector3.new(4.5, 4.0, 2.8),
        Position = roblox.Vector3.new(0, 7.2, -130),
        Color = wood,
        Material = roblox.Enum.Material.Wood,
        Parent = complex,
    })
    GeometryHelper.buildIndonesianFlag(complex, "NegaraFlag_L", roblox.Vector3.new(-12, 5.2, -124), 12, false)
    GeometryHelper.buildIndonesianFlag(complex, "NegaraFlag_R", roblox.Vector3.new(12, 5.2, -124), 12, false)
    for row = 0, 2 do
        for _, col in ipairs({ -16, -9, 9, 16 }) do
            GeometryHelper.buildSeat(
                complex,
                "InaugurationSeat",
                roblox.Vector3.new(col, 4.0, -142 - row * 7),
                roblox.Vector3.new(3.5, 1.8, 3),
                merah,
                180
            )
        end
    end

    GeometryHelper.makePart({
        Name = "StateSecDesk",
        Size = roblox.Vector3.new(8, 3, 4),
        Position = roblox.Vector3.new(-54, 4.5, -148),
        Color = wood,
        Material = roblox.Enum.Material.Wood,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "CabSecDesk",
        Size = roblox.Vector3.new(8, 3, 4),
        Position = roblox.Vector3.new(54, 4.5, -148),
        Color = wood,
        Material = roblox.Enum.Material.Wood,
        Parent = complex,
    })
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(0, 25, -148), 80, 1.7)
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(-52, 25, -148), 55, 1.5)
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(52, 25, -148), 55, 1.5)

    GeometryHelper.buildSeat(
        complex,
        "StateSecChair",
        roblox.Vector3.new(-54, 4.1, -144),
        roblox.Vector3.new(3, 1.8, 3),
        gold,
        180
    )
    GeometryHelper.buildSeat(
        complex,
        "CabSecChair",
        roblox.Vector3.new(54, 4.1, -144),
        roblox.Vector3.new(3, 1.8, 3),
        gold,
        180
    )
    GeometryHelper.buildInteractiveTerminal(
        complex,
        "SweepBeacon_IstanaNegara",
        "BuildingSweepBeacon",
        roblox.Vector3.new(-16, 3, -158),
        roblox.Color3.fromRGB(220, 38, 38),
        "Sweep Istana Negara",
        "Paspampres Sweep Point",
        { ZoneId = "Sweep_IstanaNegara" }
    )

    GeometryHelper.makeSpawn(complex, "Spawn_IstanaNegara", roblox.Vector3.new(0, 4, -162))
end

return IstanaNegaraBuilder
