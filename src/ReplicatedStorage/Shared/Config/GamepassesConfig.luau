--!strict
--[[
    GamepassesConfig.luau
    All 8 official Gamepasses with exact Robux pricing, perks, and Creator Hub PassId bindings.
]]

local Types = require(script.Parent.Parent.Types)

local GamepassesConfig = {}

-- Replace passId = 0 with your live Roblox Creator Hub GamePass IDs before publishing.
GamepassesConfig.PASSES = {
    VIP_PASS = {
        key = "VIP_PASS",
        name = "VIP PASS",
        robuxPrice = 799,
        passId = 0,
        description = "Executive VIP status across Istana Merdeka with exclusive office access and 1.35x salary.",
        benefits = {
            "VIP Gold Nametag above character",
            "Exclusive VIP Office in Istana Negara",
            "Exclusive VIP Gold-Trim Suits",
            "+35% Extra Salary on every payday",
        },
    },
    FAST_XP_PASS = {
        key = "FAST_XP_PASS",
        name = "FAST XP PASS",
        robuxPrice = 499,
        passId = 0,
        description = "Accelerate your career progression across Paspampres, Polri, TNI, and Government.",
        benefits = {
            "Permanent 2x XP from all activities",
            "Faster rank promotions & bonus unlocks",
        },
    },
    ELITE_PASPAMPRES_PASS = {
        key = "ELITE_PASPAMPRES_PASS",
        name = "ELITE PASPAMPRES PASS",
        robuxPrice = 999,
        passId = 0,
        description = "Elite close-protection kit and priority access for Presidential Guard operatives.",
        benefits = {
            "Elite Paspampres Ops Uniform",
            "Special Tactical Equipment & Recon Binoculars",
            "Priority Queue for Paspampres & Group A slots",
        },
    },
    CABINET_ACCESS_PASS = {
        key = "CABINET_ACCESS_PASS",
        name = "CABINET ACCESS PASS",
        robuxPrice = 799,
        passId = 0,
        description = "Bypass rank prerequisites to serve immediately as a Cabinet or Coordinating Minister.",
        benefits = {
            "Immediate access to Cabinet & Coordinating Minister positions",
            "Instant Cabinet Batik uniform variant",
        },
    },
    PRESIDENTIAL_CANDIDATE_PASS = {
        key = "PRESIDENTIAL_CANDIDATE_PASS",
        name = "PRESIDENTIAL CANDIDATE PASS",
        robuxPrice = 1499,
        passId = 0,
        description = "Unlock immediate eligibility to run for President of Indonesia plus campaign tools.",
        benefits = {
            "Immediate eligibility for Presidential Election registration",
            "Enhanced Monas rally campaign features & slogan banner",
        },
    },
    SKIP_TRAINING_PASS = {
        key = "SKIP_TRAINING_PASS",
        name = "SKIP TRAINING PASS",
        robuxPrice = 699,
        passId = 0,
        description = "Automatically complete basic academy training and start at NCO / Sergeant / Brigadir.",
        benefits = {
            "Automatically complete basic academy",
            "Unlock entry-level & Rank 3 NCO ranks immediately",
        },
    },
    MOTORCADE_PACK = {
        key = "MOTORCADE_PACK",
        name = "MOTORCADE PACK",
        robuxPrice = 899,
        passId = 0,
        description = "Exclusive VVIP motorcade vehicles and multi-tone Indonesian emergency sirens.",
        benefits = {
            "Exclusive Presidential Limousine & Escort access",
            "Additional Wail / Yelp / Escort multi-tone sirens",
        },
    },
    PREMIUM_GOVERNMENT_PASS = {
        key = "PREMIUM_GOVERNMENT_PASS",
        name = "PREMIUM GOVERNMENT PASS",
        robuxPrice = 1999,
        passId = 0,
        description = "The ultimate statecraft bundle granting cross-department access, +50% salary, and regalia.",
        benefits = {
            "Access to all government departments (bypassing rank locks)",
            "+50% Increased Salary across all roles",
            "Premium State Regalia & Gold Ceremonial cosmetics",
        },
    },
} :: { [string]: Types.GamepassDefinition }

GamepassesConfig.ORDERED_KEYS = {
    "VIP_PASS",
    "FAST_XP_PASS",
    "ELITE_PASPAMPRES_PASS",
    "CABINET_ACCESS_PASS",
    "PRESIDENTIAL_CANDIDATE_PASS",
    "SKIP_TRAINING_PASS",
    "MOTORCADE_PACK",
    "PREMIUM_GOVERNMENT_PASS",
}

return GamepassesConfig
