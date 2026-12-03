--!strict
--[[
    GameConfig.luau
    Core global constants, election durations, security posture levels, and admin configuration.
]]

local Types = require(script.Parent.Parent.Types)

local GameConfig = {}

GameConfig.GAME_TITLE = "PRESIDEN REPUBLIK INDONESIA: ISTANA MERDEKA ROLEPLAY"
GameConfig.DATASTORE_NAME = "IstanaMerdekaRP_Profiles_v1"
GameConfig.LEADERBOARD_XP_STORE = "IstanaMerdekaRP_TopXP_v1"
GameConfig.LEADERBOARD_CASH_STORE = "IstanaMerdekaRP_TopRupiah_v1"
GameConfig.SCHEMA_VERSION = 1

GameConfig.AUTOSAVE_INTERVAL_SECONDS = 120
GameConfig.SALARY_TICK_SECONDS = 180
GameConfig.MAX_MOTORCADE_VEHICLES = 8
GameConfig.MAX_ESCORT_SLOTS = 6

-- Add Roblox UserIds of studio/game administrators here
GameConfig.ADMIN_USER_IDS = {
    [1] = true,
}

GameConfig.STUDIO_TEST_MODE = true

GameConfig.SECURITY_LEVELS = {
    SIAGA_4 = {
        id = "SIAGA_4",
        label = "SIAGA IV - NORMAL",
        color = Color3.fromRGB(21, 128, 61),
        weaponsAuthorized = false,
        lockOuterGates = false,
        description = "Routine presidential palace operations. Public tours permitted at Monas & outer gates.",
    },
    SIAGA_3 = {
        id = "SIAGA_3",
        label = "SIAGA III - WASPADA",
        color = Color3.fromRGB(217, 119, 6),
        weaponsAuthorized = false,
        lockOuterGates = false,
        description = "Heightened alert. Mandatory metal detector screening and ID verification at all checkpoints.",
    },
    SIAGA_2 = {
        id = "SIAGA_2",
        label = "SIAGA II - SIAGA PENUH",
        color = Color3.fromRGB(234, 88, 12),
        weaponsAuthorized = true,
        lockOuterGates = true,
        description = "Elevated threat posture. Paspampres, Brimob & TNI authorized to draw service weapons.",
    },
    SIAGA_1 = {
        id = "SIAGA_1",
        label = "SIAGA I - LOCKDOWN ISTANA",
        color = Color3.fromRGB(185, 28, 28),
        weaponsAuthorized = true,
        lockOuterGates = true,
        description = "Full Presidential Complex lockdown. Immediate VIP escort perimeter around RI-1 & RI-2.",
    },
}

GameConfig.ELECTION_PHASE_DURATIONS = {
    TERM_ACTIVE = 600,
    REGISTRATION = 120,
    CAMPAIGN = 150,
    DEBATE = 120,
    VOTING = 120,
    INAUGURATION = 45,
}

GameConfig.DEPARTMENT_META = {
    HighGovernment = {
        id = "HighGovernment" :: Types.DepartmentId,
        displayName = "High Government",
        indonesianName = "Pemerintah Pusat",
        color = Color3.fromRGB(201, 162, 39),
        order = 1,
    },
    Security = {
        id = "Security" :: Types.DepartmentId,
        displayName = "Paspampres",
        indonesianName = "Pasukan Pengamanan Presiden",
        color = Color3.fromRGB(185, 28, 28),
        order = 2,
    },
    Police = {
        id = "Police" :: Types.DepartmentId,
        displayName = "Polri",
        indonesianName = "Kepolisian Negara RI",
        color = Color3.fromRGB(120, 82, 48),
        order = 3,
    },
    Military = {
        id = "Military" :: Types.DepartmentId,
        displayName = "TNI",
        indonesianName = "Tentara Nasional Indonesia",
        color = Color3.fromRGB(54, 83, 20),
        order = 4,
    },
    Political = {
        id = "Political" :: Types.DepartmentId,
        displayName = "Political & Regional",
        indonesianName = "Lembaga Politik & Daerah",
        color = Color3.fromRGB(37, 99, 235),
        order = 5,
    },
    Media = {
        id = "Media" :: Types.DepartmentId,
        displayName = "Press & Media",
        indonesianName = "Pers Istana",
        color = Color3.fromRGB(124, 58, 237),
        order = 6,
    },
    Public = {
        id = "Public" :: Types.DepartmentId,
        displayName = "Public & Citizens",
        indonesianName = "Masyarakat Umum",
        color = Color3.fromRGB(100, 116, 139),
        order = 7,
    },
}

return GameConfig
