--!strict
--[[
    Types.luau
    Central Luau type definitions shared across Server, Client, and Test suites.
]]

export type DepartmentId =
    "HighGovernment"
    | "Security"
    | "Police"
    | "Military"
    | "Political"
    | "Media"
    | "Public"

export type RankTrack = "Paspampres" | "Police" | "TNI" | "Civilian"

export type SecurityLevel = "SIAGA_4" | "SIAGA_3" | "SIAGA_2" | "SIAGA_1"

export type RoleDefinition = {
    id: string,
    name: string,
    indonesianTitle: string,
    department: DepartmentId,
    maxSlots: number,
    baseSalary: number,
    clearanceLevel: number,
    rankTrack: RankTrack,
    minRankIndex: number,
    requiredGamepass: string?,
    requiresAppointment: boolean,
    spawnTag: string,
    defaultUniformId: string,
    tools: { string },
    permissions: { string },
    teamColor: Color3,
    description: string,
}

export type RankDefinition = {
    index: number,
    name: string,
    code: string,
    xpRequired: number,
    salaryMultiplier: number,
    promotionBonus: number,
    unlocks: { string },
    branchVariants: { AD: string?, AL: string?, AU: string? }?,
}

export type GamepassDefinition = {
    key: string,
    name: string,
    robuxPrice: number,
    passId: number,
    description: string,
    benefits: { string },
}

export type VehicleDefinition = {
    id: string,
    name: string,
    category: string,
    maxSpeed: number,
    acceleration: number,
    turnRate: number,
    seats: number,
    allowedDepartments: { DepartmentId },
    allowedRoles: { string }?,
    minRankIndex: number,
    requiredGamepass: string?,
    sirenProfile: string,
    motorcadeSlotPriority: number,
    platePrefix: string,
    spawnBayTag: string,
}

export type UniformVariant = {
    id: string,
    name: string,
    department: DepartmentId,
    allowedRoles: { string }?,
    minRankIndex: number,
    requiredGamepass: string?,
    shirtColor: Color3,
    pantsColor: Color3,
    accentColor: Color3,
    hasTie: boolean,
    hasPeci: boolean,
    hasBeret: boolean,
    beretColor: Color3?,
    hasVest: boolean,
    vestColor: Color3?,
    hasSunglasses: boolean,
    hasEarpiece: boolean,
    hasGoldTrim: boolean,
    badgeLabel: string,
}

export type CabinetProposal = {
    id: string,
    authorUserId: number,
    authorName: string,
    ministry: string,
    category: string,
    title: string,
    summary: string,
    budgetCost: number,
    metricDelta: {
        economy: number,
        infrastructure: number,
        security: number,
        education: number,
        health: number,
    },
    status: "Pending" | "Approved" | "Rejected",
    createdAt: number,
    reviewedBy: string?,
}

export type PresidentialDecree = {
    id: string,
    number: string,
    title: string,
    body: string,
    issuedBy: string,
    issuedAt: number,
}

export type NationalAward = {
    id: string,
    name: string,
    recipientUserId: number,
    recipientName: string,
    grantedBy: string,
    reason: string,
    xpBonus: number,
    cashBonus: number,
    grantedAt: number,
}

export type NationMetrics = {
    economy: number,
    infrastructure: number,
    security: number,
    education: number,
    health: number,
    treasury: number,
}

export type ElectionPhase = "TERM_ACTIVE" | "REGISTRATION" | "CAMPAIGN" | "DEBATE" | "VOTING" | "INAUGURATION"

export type ElectionCandidate = {
    userId: number,
    name: string,
    partyName: string,
    slogan: string,
    platform: string,
    votes: number,
    speechesGiven: number,
}

export type ElectionState = {
    cycleNumber: number,
    phase: ElectionPhase,
    phaseEndsAt: number,
    candidates: { ElectionCandidate },
    currentPresidentName: string?,
    currentVicePresidentName: string?,
}

export type RoleplayEventDefinition = {
    id: string,
    name: string,
    indonesianName: string,
    venueName: string,
    venuePosition: Vector3,
    venueRadius: number,
    durationSeconds: number,
    initiatorRoles: { string },
    xpReward: number,
    cashReward: number,
    raisesFlag: boolean,
    description: string,
}

export type PlayerProfile = {
    schemaVersion: number,
    userId: number,
    rupiah: number,
    xp: number,
    totalXpEarned: number,
    trackRanks: {
        Paspampres: number,
        Police: number,
        TNI: number,
        Civilian: number,
    },
    lastRoleId: string,
    selectedUniforms: { [string]: string },
    dailyStreak: number,
    lastDailyClaimUtcDay: number,
    awards: { NationalAward },
    electionsWon: number,
    cabinetProposalsApproved: number,
    sweepsCompleted: number,
    eventsAttended: number,
    settings: {
        soundVolume: number,
        hudScale: number,
        language: string,
    },
    lastSaveTime: number,
}

return {}
