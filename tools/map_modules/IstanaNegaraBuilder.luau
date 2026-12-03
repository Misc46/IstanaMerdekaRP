--!strict
--[[
    IstanaNegaraBuilder.luau
    Builds Istana Negara (North Palace facing Jalan Veteran) with Credentials Hall,
    Inauguration Hall, State/Cabinet Secretary Offices, and security checkpoints.
]]

local roblox = require("@lune/roblox")
local GeometryHelper = require("./GeometryHelper")

local IstanaNegaraBuilder = {}

function IstanaNegaraBuilder.build(mapFolder: any)
    local complex = GeometryHelper.makeModel("IstanaNegaraComplex", mapFolder)
    local white = roblox.Color3.fromRGB(248, 247, 244)
    local marble = roblox.Color3.fromRGB(232, 228, 220)
    local roofColor = roblox.Color3.fromRGB(110, 44, 34)
    local gold = roblox.Color3.fromRGB(201, 162, 39)

    GeometryHelper.makePart({
        Name = "IstanaNegara_Plinth",
        Size = roblox.Vector3.new(150, 3, 66),
        Position = roblox.Vector3.new(0, 1.5, -148),
        Color = marble,
        Material = roblox.Enum.Material.Marble,
        Parent = complex,
    })

    GeometryHelper.makePart({
        Name = "NegaraWall_South",
        Size = roblox.Vector3.new(146, 24, 2),
        Position = roblox.Vector3.new(0, 15, -116),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "NegaraWall_Left",
        Size = roblox.Vector3.new(2, 24, 62),
        Position = roblox.Vector3.new(-73, 15, -148),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "NegaraWall_Right",
        Size = roblox.Vector3.new(2, 24, 62),
        Position = roblox.Vector3.new(73, 15, -148),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "NegaraWall_NorthL",
        Size = roblox.Vector3.new(67, 24, 2),
        Position = roblox.Vector3.new(-40, 15, -179),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "NegaraWall_NorthR",
        Size = roblox.Vector3.new(67, 24, 2),
        Position = roblox.Vector3.new(40, 15, -179),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "NegaraRoof",
        Size = roblox.Vector3.new(154, 3, 70),
        Position = roblox.Vector3.new(0, 28.5, -148),
        Color = roofColor,
        Material = roblox.Enum.Material.Slate,
        Parent = complex,
    })

    local sign = GeometryHelper.makePart({
        Name = "IstanaNegaraSign",
        Size = roblox.Vector3.new(34, 7, 2),
        Position = roblox.Vector3.new(0, 31, -180),
        Color = white,
        Parent = complex,
    })
    GeometryHelper.addSign(sign, "ISTANA NEGARA • JAKARTA", white, gold)

    for i = 0, 9 do
        GeometryHelper.buildPillar(complex, roblox.Vector3.new(-54 + i * 12, 3, -183), 24, 1.2)
    end

    GeometryHelper.buildSecurityDoor(
        complex,
        "Door_IstanaNegaraNorth",
        roblox.Vector3.new(0, 3, -179),
        2,
        false
    )
    GeometryHelper.buildSecurityDoor(
        complex,
        "Door_StateSecretaryOffice",
        roblox.Vector3.new(-36, 3, -148),
        4,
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
        "Door_InaugurationHall",
        roblox.Vector3.new(0, 3, -130),
        3,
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

    -- Credentials & Inauguration Hall Furnishings
    GeometryHelper.makePart({
        Name = "InaugurationStage",
        Size = roblox.Vector3.new(34, 2.5, 14),
        Position = roblox.Vector3.new(0, 4.25, -124),
        Color = roblox.Color3.fromRGB(15, 27, 45),
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "StateSecDesk",
        Size = roblox.Vector3.new(8, 3, 4),
        Position = roblox.Vector3.new(-54, 4.5, -148),
        Color = roblox.Color3.fromRGB(82, 46, 24),
        Material = roblox.Enum.Material.Wood,
        Parent = complex,
    })
    GeometryHelper.makePart({
        Name = "CabSecDesk",
        Size = roblox.Vector3.new(8, 3, 4),
        Position = roblox.Vector3.new(54, 4.5, -148),
        Color = roblox.Color3.fromRGB(82, 46, 24),
        Material = roblox.Enum.Material.Wood,
        Parent = complex,
    })
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(0, 24, -148), 75, 1.6)
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(-48, 24, -148), 55, 1.4)
    GeometryHelper.makeInteriorLight(complex, roblox.Vector3.new(48, 24, -148), 55, 1.4)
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
        roblox.Vector3.new(-14, 3, -155),
        roblox.Color3.fromRGB(220, 38, 38),
        "Sweep Istana Negara",
        "Paspampres Sweep Point",
        { ZoneId = "Sweep_IstanaNegara" }
    )

    GeometryHelper.makeSpawn(complex, "Spawn_IstanaNegara", roblox.Vector3.new(0, 4, -155))
end

return IstanaNegaraBuilder
