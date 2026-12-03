--!strict
--[[
    EconomyConfig.luau
    Salary multipliers, Daily Reward streak (Day 1-7), and XP reward values.
]]

local EconomyConfig = {}

EconomyConfig.STARTING_RUPIAH = 2500000

EconomyConfig.DAILY_REWARDS = {
    { day = 1, cash = 1000000, xp = 50 },
    { day = 2, cash = 1500000, xp = 75 },
    { day = 3, cash = 2250000, xp = 100 },
    { day = 4, cash = 3000000, xp = 140 },
    { day = 5, cash = 4000000, xp = 180 },
    { day = 6, cash = 5500000, xp = 240 },
    { day = 7, cash = 10000000, xp = 400 },
}

EconomyConfig.XP_REWARDS = {
    CABINET_MEETING = 120,
    PROPOSAL_SUBMITTED = 65,
    PROPOSAL_APPROVED = 140,
    VIP_PROTECTION_TICK = 35,
    BUILDING_SWEEP_COMPLETE = 110,
    CHECKPOINT_SCREENING = 25,
    STATE_EVENT_PARTICIPATION = 150,
    PATROL_TICK = 30,
    PRESS_COVERAGE = 45,
    ELECTION_SPEECH = 60,
    ELECTION_VOTE = 40,
}

EconomyConfig.ROLEPLAY_BONUSES = {
    PROPOSAL_APPROVED_CASH = 1500000,
    BUILDING_SWEEP_CASH = 650000,
    VIP_ESCORT_TICK_CASH = 250000,
    DECREE_ISSUED_XP = 90,
}

return EconomyConfig
