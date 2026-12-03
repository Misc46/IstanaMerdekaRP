--!strict
--[[
    VehiclesBuilder.luau
    Builds all 7 multi-part Indonesian presidential, security, police, military,
    and escort vehicles in ServerStorage.Vehicles with VehicleSeat, passenger seats,
    siren lightbars, license plates, and WeldConstraints.
]]

local roblox = require("@lune/roblox")
local GeometryHelper = require("./GeometryHelper")

local VehiclesBuilder = {}

local function buildVehicleModel(
    parent: any,
    id: string,
    bodyColor: any,
    accentColor: any,
    size: any,
    plateText: string,
    hasSirenBar: boolean,
    hasFlags: boolean,
    passengerCount: number
)
    local model = GeometryHelper.makeModel(id, parent)
    local w, h, l = size.X, size.Y, size.Z

    local seat = roblox.Instance.new("VehicleSeat")
    seat.Name = "DriveSeat"
    seat.Size = roblox.Vector3.new(2.2, 0.8, 2.2)
    seat.CFrame = roblox.CFrame.new(roblox.Vector3.new(-w * 0.22, 2.2, -l * 0.12))
    seat.Color = roblox.Color3.fromRGB(30, 30, 34)
    seat.Anchored = false
    seat.CanCollide = true
    seat.MaxSpeed = 95
    seat.Torque = 18
    seat.TurnSpeed = 2.5
    seat.Parent = model
    model.PrimaryPart = seat

    local function addWeldedPart(props: any): any
        props.Anchored = false
        props.Parent = model
        local part = GeometryHelper.makePart(props)
        local wc = roblox.Instance.new("WeldConstraint")
        wc.Part0 = seat
        wc.Part1 = part
        wc.Parent = part
        return part
    end

    -- Chassis & Lower Sill
    addWeldedPart({
        Name = "Chassis",
        Size = roblox.Vector3.new(w, h * 0.42, l),
        Position = roblox.Vector3.new(0, 1.75, 0),
        Color = bodyColor,
        Material = roblox.Enum.Material.Metal,
    })

    -- Cabin & Sloped Windshields (Modern Wedge Silhouette)
    addWeldedPart({
        Name = "Cabin",
        Size = roblox.Vector3.new(w * 0.88, h * 0.46, l * 0.46),
        Position = roblox.Vector3.new(0, 1.75 + h * 0.40, l * 0.04),
        Color = bodyColor,
        Material = roblox.Enum.Material.Metal,
    })
    addWeldedPart({
        Name = "SideGlass",
        Size = roblox.Vector3.new(w * 0.90, h * 0.34, l * 0.40),
        Position = roblox.Vector3.new(0, 1.75 + h * 0.40, l * 0.04),
        Color = roblox.Color3.fromRGB(16, 22, 30),
        Material = roblox.Enum.Material.Glass,
        Transparency = 0.25,
    })
    local frontSlope = GeometryHelper.makeWedge({
        Name = "FrontWindshield",
        Size = roblox.Vector3.new(w * 0.86, h * 0.42, l * 0.14),
        Position = roblox.Vector3.new(0, 1.75 + h * 0.38, -l * 0.26),
        Color = roblox.Color3.fromRGB(16, 22, 30),
        Material = roblox.Enum.Material.Glass,
        Transparency = 0.25,
        Anchored = false,
        Parent = model,
    })
    local fWc = roblox.Instance.new("WeldConstraint")
    fWc.Part0 = seat
    fWc.Part1 = frontSlope
    fWc.Parent = frontSlope

    local rearSlope = GeometryHelper.makeWedge({
        Name = "RearGlass",
        Size = roblox.Vector3.new(w * 0.86, h * 0.40, l * 0.12),
        CFrame = roblox.CFrame.new(0, 1.75 + h * 0.38, l * 0.32) * roblox.CFrame.Angles(0, math.rad(180), 0),
        Color = roblox.Color3.fromRGB(16, 22, 30),
        Material = roblox.Enum.Material.Glass,
        Transparency = 0.25,
        Anchored = false,
        Parent = model,
    })
    local rWc = roblox.Instance.new("WeldConstraint")
    rWc.Part0 = seat
    rWc.Part1 = rearSlope
    rWc.Parent = rearSlope

    -- Chrome Grille & Headlights / Taillights
    addWeldedPart({
        Name = "FrontGrille",
        Size = roblox.Vector3.new(w * 0.48, h * 0.22, 0.25),
        Position = roblox.Vector3.new(0, 1.65, -l / 2 - 0.05),
        Color = roblox.Color3.fromRGB(186, 192, 202),
        Material = roblox.Enum.Material.Metal,
    })
    for _, side in ipairs({ -1, 1 }) do
        addWeldedPart({
            Name = "Headlight_" .. tostring(side),
            Size = roblox.Vector3.new(w * 0.18, 0.45, 0.22),
            Position = roblox.Vector3.new(side * w * 0.35, 1.8, -l / 2 - 0.04),
            Color = roblox.Color3.fromRGB(248, 250, 252),
            Material = roblox.Enum.Material.Neon,
        })
        addWeldedPart({
            Name = "Taillight_" .. tostring(side),
            Size = roblox.Vector3.new(w * 0.22, 0.40, 0.22),
            Position = roblox.Vector3.new(side * w * 0.34, 1.8, l / 2 + 0.04),
            Color = roblox.Color3.fromRGB(220, 38, 38),
            Material = roblox.Enum.Material.Neon,
        })
    end

    -- 4 Cylindrical Wheels + Alloy Rims
    local wheelOffsets = {
        roblox.Vector3.new(-w * 0.49, 1.1, -l * 0.33),
        roblox.Vector3.new(w * 0.49, 1.1, -l * 0.33),
        roblox.Vector3.new(-w * 0.49, 1.1, l * 0.33),
        roblox.Vector3.new(w * 0.49, 1.1, l * 0.33),
    }
    for idx, off in ipairs(wheelOffsets) do
        addWeldedPart({
            Name = "Wheel_" .. tostring(idx),
            Size = roblox.Vector3.new(1.0, 2.2, 2.2),
            Position = off,
            Shape = roblox.Enum.PartType.Cylinder,
            Color = roblox.Color3.fromRGB(22, 22, 26),
            Material = roblox.Enum.Material.Rubber,
        })
        addWeldedPart({
            Name = "Rim_" .. tostring(idx),
            Size = roblox.Vector3.new(1.06, 1.25, 1.25),
            Position = off,
            Shape = roblox.Enum.PartType.Cylinder,
            Color = roblox.Color3.fromRGB(205, 210, 218),
            Material = roblox.Enum.Material.Metal,
            CanCollide = false,
        })
    end

    -- License Plate
    local plate = addWeldedPart({
        Name = "LicensePlate",
        Size = roblox.Vector3.new(2.6, 0.8, 0.2),
        Position = roblox.Vector3.new(0, 1.5, -l / 2 - 0.12),
        Color = roblox.Color3.fromRGB(185, 28, 28),
    })
    GeometryHelper.addSign(
        plate,
        plateText,
        roblox.Color3.fromRGB(185, 28, 28),
        roblox.Color3.fromRGB(255, 255, 255)
    )

    if hasSirenBar then
        addWeldedPart({
            Name = "SirenBarLeft",
            Size = roblox.Vector3.new(w * 0.32, 0.45, 0.8),
            Position = roblox.Vector3.new(-w * 0.18, 2.1 + h * 0.68, 0),
            Color = roblox.Color3.fromRGB(37, 99, 235),
            Material = roblox.Enum.Material.Neon,
        })
        addWeldedPart({
            Name = "SirenBarRight",
            Size = roblox.Vector3.new(w * 0.32, 0.45, 0.8),
            Position = roblox.Vector3.new(w * 0.18, 2.1 + h * 0.68, 0),
            Color = roblox.Color3.fromRGB(220, 38, 38),
            Material = roblox.Enum.Material.Neon,
        })
    end

    if hasFlags then
        for _, side in ipairs({ -1, 1 }) do
            addWeldedPart({
                Name = "FenderFlag_" .. tostring(side),
                Size = roblox.Vector3.new(0.15, 1.2, 0.8),
                Position = roblox.Vector3.new(side * w * 0.42, 2.8, -l * 0.42),
                Color = accentColor,
                Material = roblox.Enum.Material.Fabric,
            })
        end
    end

    for i = 1, passengerCount do
        local ps = roblox.Instance.new("Seat")
        ps.Name = "PassengerSeat_" .. tostring(i)
        ps.Size = roblox.Vector3.new(1.8, 0.8, 1.8)
        local row = math.floor((i - 1) / 2)
        local col = if i % 2 == 1 then 1 else -1
        ps.CFrame = roblox.CFrame.new(roblox.Vector3.new(col * w * 0.22, 2.2, l * 0.15 * row))
        ps.Anchored = false
        ps.Color = roblox.Color3.fromRGB(36, 36, 40)
        ps.Parent = model

        local wc = roblox.Instance.new("WeldConstraint")
        wc.Part0 = seat
        wc.Part1 = ps
        wc.Parent = ps
    end
end

function VehiclesBuilder.buildAll(vehiclesFolder: any)
    local black = roblox.Color3.fromRGB(16, 18, 24)
    local gold = roblox.Color3.fromRGB(201, 162, 39)
    local merah = roblox.Color3.fromRGB(220, 38, 38)
    local white = roblox.Color3.fromRGB(244, 244, 246)
    local olive = roblox.Color3.fromRGB(64, 88, 34)

    buildVehicleModel(
        vehiclesFolder,
        "PresidentialMercedesSClass",
        black,
        merah,
        roblox.Vector3.new(7.4, 3.8, 16),
        "RI 1",
        false,
        true,
        3
    )
    buildVehicleModel(
        vehiclesFolder,
        "PresidentialLimousine",
        black,
        gold,
        roblox.Vector3.new(7.6, 4.0, 22),
        "RI 1",
        false,
        true,
        5
    )
    buildVehicleModel(
        vehiclesFolder,
        "ToyotaAlphardVVIP",
        black,
        gold,
        roblox.Vector3.new(7.2, 4.8, 16),
        "RI 18",
        false,
        false,
        5
    )
    buildVehicleModel(
        vehiclesFolder,
        "PaspampresSUV",
        roblox.Color3.fromRGB(24, 24, 28),
        merah,
        roblox.Vector3.new(7.4, 4.6, 16),
        "PASPAMPRES",
        true,
        false,
        3
    )
    buildVehicleModel(
        vehiclesFolder,
        "PoliceEscortCar",
        white,
        roblox.Color3.fromRGB(37, 99, 235),
        roblox.Vector3.new(7.2, 3.8, 15.5),
        "POLRI",
        true,
        false,
        3
    )
    buildVehicleModel(
        vehiclesFolder,
        "MilitaryVehicle",
        olive,
        gold,
        roblox.Vector3.new(8.2, 5.2, 17),
        "TNI",
        true,
        false,
        5
    )
    buildVehicleModel(
        vehiclesFolder,
        "MotorcycleEscortUnit",
        white,
        gold,
        roblox.Vector3.new(2.8, 3.2, 7.5),
        "BM-01",
        true,
        false,
        0
    )
end

return VehiclesBuilder
