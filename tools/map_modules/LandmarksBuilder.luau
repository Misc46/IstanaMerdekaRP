--!strict
--[[
    LandmarksBuilder.luau
    Builds Monas (Monumen Nasional), Merdeka Square, Jalan Medan Merdeka Utara,
    Jalan Veteran, surrounding avenues, and Motorcade Route markers.
]]

local roblox = require("@lune/roblox")
local GeometryHelper = require("./GeometryHelper")

local LandmarksBuilder = {}

function LandmarksBuilder.build(mapFolder: any)
    local landmarks = GeometryHelper.makeModel("CentralJakarta_RoadsAndMonas", mapFolder)
    local roadColor = roblox.Color3.fromRGB(45, 48, 54)
    local sidewalkColor = roblox.Color3.fromRGB(180, 180, 176)

    -- Base Jakarta Terrain Ground
    GeometryHelper.makePart({
        Name = "JakartaGround",
        Size = roblox.Vector3.new(1200, 2, 1100),
        Position = roblox.Vector3.new(0, -1, 50),
        Color = roblox.Color3.fromRGB(78, 118, 66),
        Material = roblox.Enum.Material.Grass,
        Parent = landmarks,
    })

    -- Major Central Jakarta Roads
    -- Jalan Medan Merdeka Utara (Z = 112)
    GeometryHelper.makePart({
        Name = "Jalan_MedanMerdekaUtara",
        Size = roblox.Vector3.new(700, 0.4, 34),
        Position = roblox.Vector3.new(0, 0.2, 112),
        Color = roadColor,
        Material = roblox.Enum.Material.Asphalt,
        Parent = landmarks,
    })
    -- Jalan Veteran (Z = -210)
    GeometryHelper.makePart({
        Name = "Jalan_Veteran",
        Size = roblox.Vector3.new(700, 0.4, 30),
        Position = roblox.Vector3.new(0, 0.2, -210),
        Color = roadColor,
        Material = roblox.Enum.Material.Asphalt,
        Parent = landmarks,
    })
    -- Jalan Medan Merdeka Barat (X = -240)
    GeometryHelper.makePart({
        Name = "Jalan_MedanMerdekaBarat",
        Size = roblox.Vector3.new(34, 0.4, 820),
        Position = roblox.Vector3.new(-240, 0.2, 100),
        Color = roadColor,
        Material = roblox.Enum.Material.Asphalt,
        Parent = landmarks,
    })
    -- Jalan Medan Merdeka Timur (X = +240)
    GeometryHelper.makePart({
        Name = "Jalan_MedanMerdekaTimur",
        Size = roblox.Vector3.new(34, 0.4, 820),
        Position = roblox.Vector3.new(240, 0.2, 100),
        Color = roadColor,
        Material = roblox.Enum.Material.Asphalt,
        Parent = landmarks,
    })
    -- Jalan Medan Merdeka Selatan (Z = 420)
    GeometryHelper.makePart({
        Name = "Jalan_MedanMerdekaSelatan",
        Size = roblox.Vector3.new(700, 0.4, 34),
        Position = roblox.Vector3.new(0, 0.2, 420),
        Color = roadColor,
        Material = roblox.Enum.Material.Asphalt,
        Parent = landmarks,
    })

    -- MONAS (Monumen Nasional) at (0, 0, 255)
    local monas = GeometryHelper.makeModel("MonasMonument", landmarks)
    GeometryHelper.makePart({
        Name = "MerdekaSquare_Plaza",
        Size = roblox.Vector3.new(260, 0.6, 220),
        Position = roblox.Vector3.new(0, 0.3, 255),
        Color = sidewalkColor,
        Material = roblox.Enum.Material.Concrete,
        Parent = monas,
    })
    -- Cawan Base
    GeometryHelper.makePart({
        Name = "Monas_Cawan",
        Size = roblox.Vector3.new(64, 14, 64),
        Position = roblox.Vector3.new(0, 7, 255),
        Color = roblox.Color3.fromRGB(242, 240, 236),
        Material = roblox.Enum.Material.Marble,
        Parent = monas,
    })
    -- Obelisk
    GeometryHelper.makePart({
        Name = "Monas_Obelisk",
        Size = roblox.Vector3.new(18, 140, 18),
        Position = roblox.Vector3.new(0, 84, 255),
        Color = roblox.Color3.fromRGB(248, 247, 244),
        Material = roblox.Enum.Material.Marble,
        Parent = monas,
    })
    -- Golden Flame (Lidah Api)
    GeometryHelper.makePart({
        Name = "Monas_GoldenFlame",
        Size = roblox.Vector3.new(12, 18, 12),
        Position = roblox.Vector3.new(0, 163, 255),
        Color = roblox.Color3.fromRGB(234, 179, 8),
        Material = roblox.Enum.Material.Neon,
        Parent = monas,
    })
    -- Monas Rally & Speech Stage
    local stage = GeometryHelper.makePart({
        Name = "Monas_RallyStage",
        Size = roblox.Vector3.new(40, 3, 22),
        Position = roblox.Vector3.new(0, 1.5, 195),
        Color = roblox.Color3.fromRGB(30, 41, 59),
        Parent = monas,
    })
    GeometryHelper.addSign(stage, "MIMBAR KEHORMATAN MONAS")
    GeometryHelper.buildInteractiveTerminal(
        monas,
        "Terminal_MonasRallyStage",
        "WorldTerminal",
        roblox.Vector3.new(0, 3, 190),
        roblox.Color3.fromRGB(201, 162, 39),
        "Speak at Monas Rally Stage",
        "National Rally Podium",
        { PanelName = "PressBriefing" }
    )

    -- Dashed Road Lane Markings & Streetlamps along Jalan Medan Merdeka Utara & Veteran
    for x = -220, 220, 32 do
        GeometryHelper.makePart({
            Name = "LaneDash_Utara",
            Size = roblox.Vector3.new(14, 0.1, 1.2),
            Position = roblox.Vector3.new(x, 0.45, 112),
            Color = roblox.Color3.fromRGB(248, 250, 252),
            CanCollide = false,
            Parent = landmarks,
        })
        GeometryHelper.makePart({
            Name = "LaneDash_Veteran",
            Size = roblox.Vector3.new(14, 0.1, 1.2),
            Position = roblox.Vector3.new(x, 0.45, -210),
            Color = roblox.Color3.fromRGB(248, 250, 252),
            CanCollide = false,
            Parent = landmarks,
        })
        if x % 64 == 0 then
            GeometryHelper.makePart({
                Name = "LampPost",
                Size = roblox.Vector3.new(0.8, 16, 0.8),
                Position = roblox.Vector3.new(x, 8, 94),
                Color = roblox.Color3.fromRGB(30, 41, 59),
                Material = roblox.Enum.Material.Metal,
                Parent = landmarks,
            })
            GeometryHelper.makePart({
                Name = "LampBulb",
                Size = roblox.Vector3.new(1.8, 0.8, 1.8),
                Position = roblox.Vector3.new(x, 16, 94),
                Color = roblox.Color3.fromRGB(253, 224, 71),
                Material = roblox.Enum.Material.Neon,
                Parent = landmarks,
            })
        end
    end

    GeometryHelper.buildCCTVCamera(
        monas,
        "CCTV_MonasSquare",
        "Monas Rally Square",
        roblox.Vector3.new(-35, 24, 180),
        roblox.Vector3.new(0, 4, 230)
    )
    GeometryHelper.makeSpawn(monas, "Spawn_Monas", roblox.Vector3.new(0, 2, 168))
end

return LandmarksBuilder
