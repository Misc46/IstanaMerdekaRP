--!strict
--[[
    MapLocationsConfig.luau
    Central Jakarta landmarks, GPS coordinates, CCTV camera definitions,
    building sweep checkpoints, and Motorcade routes.
]]

local MapLocationsConfig = {}

MapLocationsConfig.LANDMARKS = {
    { id = "IstanaMerdeka", name = "Istana Merdeka", position = Vector3.new(0, 4, -22) },
    { id = "IstanaNegara", name = "Istana Negara", position = Vector3.new(0, 4, -145) },
    { id = "PresidentialOffice", name = "Presidential Office", position = Vector3.new(0, 4, -42) },
    { id = "CabinetMeetingRoom", name = "Cabinet Meeting Room", position = Vector3.new(-42, 4, -22) },
    { id = "StateBanquetHall", name = "State Banquet Hall", position = Vector3.new(0, 4, -52) },
    { id = "PressRoom", name = "Presidential Press Room", position = Vector3.new(45, 4, -22) },
    { id = "FlagCourtyard", name = "Flag Ceremony Courtyard", position = Vector3.new(0, 4, 52) },
    { id = "PresidentialGarden", name = "Presidential Garden", position = Vector3.new(0, 4, -90) },
    { id = "Helipad", name = "Presidential Helipad", position = Vector3.new(-130, 4, -30) },
    { id = "MotorcadeGarage", name = "Presidential Motorcade Garage", position = Vector3.new(135, 4, -30) },
    { id = "Monas", name = "Monumen Nasional (Monas)", position = Vector3.new(0, 4, 240) },
    { id = "MinistryDistrict", name = "Ministry District", position = Vector3.new(-340, 4, -40) },
    { id = "DPRBuilding", name = "DPR RI (Gedung Nusantara)", position = Vector3.new(-340, 4, 360) },
    { id = "MabesPolri", name = "National Police HQ (Mabes Polri)", position = Vector3.new(350, 4, -60) },
    { id = "MabesTNI", name = "TNI Headquarters (Mabes TNI)", position = Vector3.new(350, 4, 120) },
    { id = "PressCenter", name = "Jakarta Press Center", position = Vector3.new(340, 4, 290) },
    { id = "DiplomaticHotel", name = "Grand Diplomatic Hotel", position = Vector3.new(-115, 4, -280) },
    { id = "GovComplex", name = "Government & KPU Complex", position = Vector3.new(115, 4, -280) },
}

MapLocationsConfig.MOTORCADE_ROUTES = {
    {
        id = "IstanaToMonas",
        name = "Istana Merdeka -> Monas Rally Stage",
        waypoints = {
            Vector3.new(135, 4, -10),
            Vector3.new(0, 4, 112),
            Vector3.new(0, 4, 185),
        },
    },
    {
        id = "IstanaToDPR",
        name = "Istana Merdeka -> DPR RI (Gedung Nusantara)",
        waypoints = {
            Vector3.new(0, 4, 112),
            Vector3.new(-240, 4, 112),
            Vector3.new(-240, 4, 360),
            Vector3.new(-300, 4, 360),
        },
    },
    {
        id = "IstanaToMabesTNI",
        name = "Istana Merdeka -> Mabes TNI",
        waypoints = {
            Vector3.new(0, 4, 112),
            Vector3.new(240, 4, 112),
            Vector3.new(305, 4, 120),
        },
    },
    {
        id = "IstanaToMabesPolri",
        name = "Istana Merdeka -> Mabes Polri",
        waypoints = {
            Vector3.new(0, 4, 112),
            Vector3.new(240, 4, 112),
            Vector3.new(240, 4, -60),
            Vector3.new(305, 4, -60),
        },
    },
    {
        id = "StateVisitLoop",
        name = "State Visit Loop (Diplomatic Hotel -> Istana Negara -> Istana Merdeka)",
        waypoints = {
            Vector3.new(-115, 4, -210),
            Vector3.new(0, 4, -210),
            Vector3.new(195, 4, -145),
            Vector3.new(195, 4, 112),
            Vector3.new(0, 4, 112),
            Vector3.new(0, 4, 52),
        },
    },
}

MapLocationsConfig.SWEEP_ZONES = {
    { id = "Sweep_Foyer", name = "Istana Merdeka Grand Foyer", position = Vector3.new(0, 4, 2) },
    { id = "Sweep_PresOffice", name = "Presidential Office", position = Vector3.new(0, 4, -42) },
    { id = "Sweep_Cabinet", name = "Cabinet Meeting Room", position = Vector3.new(-42, 4, -22) },
    { id = "Sweep_PressRoom", name = "Presidential Press Room", position = Vector3.new(45, 4, -22) },
    {
        id = "Sweep_IstanaNegara",
        name = "Istana Negara Credentials Hall",
        position = Vector3.new(0, 4, -145),
    },
    { id = "Sweep_Helipad", name = "Presidential Helipad", position = Vector3.new(-130, 4, -30) },
}

return MapLocationsConfig
