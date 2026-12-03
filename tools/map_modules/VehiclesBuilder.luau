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

    -- Chassis
    addWeldedPart({
        Name = "Chassis",
        Size = roblox.Vector3.new(w, h * 0.45, l),
        Position = roblox.Vector3.new(0, 1.8, 0),
        Color = bodyColor,
        Material = roblox.Enum.Material.Metal,
    })

    -- Cabin
    addWeldedPart({
        Name = "Cabin",
        Size = roblox.Vector3.new(w * 0.9, h * 0.48, l * 0.56),
        Position = roblox.Vector3.new(0, 1.8 + h * 0.42, l * 0.05),
        Color = bodyColor,
        Material = roblox.Enum.Material.Metal,
    })

    -- Windshield
    addWeldedPart({
        Name = "Windshield",
        Size = roblox.Vector3.new(w * 0.86, h * 0.38, l * 0.52),
        Position = roblox.Vector3.new(0, 1.8 + h * 0.42, l * 0.04),
        Color = roblox.Color3.fromRGB(20, 28, 38),
        Material = roblox.Enum.Material.Glass,
        Transparency = 0.35,
    })

    -- 4 Wheels
    local wheelOffsets = {
        roblox.Vector3.new(-w * 0.48, 1.1, -l * 0.34),
        roblox.Vector3.new(w * 0.48, 1.1, -l * 0.34),
        roblox.Vector3.new(-w * 0.48, 1.1, l * 0.34),
        roblox.Vector3.new(w * 0.48, 1.1, l * 0.34),
    }
    for idx, off in ipairs(wheelOffsets) do
        addWeldedPart({
            Name = "Wheel_" .. tostring(idx),
            Size = roblox.Vector3.new(1.1, 2.2, 2.2),
            Position = off,
            Color = roblox.Color3.fromRGB(20, 20, 22),
            Material = roblox.Enum.Material.Rubber,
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
