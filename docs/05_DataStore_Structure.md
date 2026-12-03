# 05. DataStore Structure (`DataStoreService.luau`)

## Store Keys & Versioning
- **Primary Profile Store**: `IstanaMerdekaRP_Profiles_v1` (Key: `Player_<UserId>`)
- **Ordered Leaderboard (XP)**: `IstanaMerdekaRP_TopXP_v1`
- **Ordered Leaderboard (Rupiah)**: `IstanaMerdekaRP_TopRupiah_v1`
- **Schema Version**: `1` (with `migrateProfile(raw, userId)` forward-compatibility)
- **Studio Fallback**: Automatic in-memory store when `StudioAccessToApisNotAllowed` is detected.

## PlayerProfile Schema (`v1`)

```json
{
  "schemaVersion": 1,
  "userId": 12345678,
  "rupiah": 2500000,
  "xp": 0,
  "totalXpEarned": 0,
  "trackRanks": {
    "Paspampres": 1,
    "Police": 1,
    "TNI": 1,
    "Civilian": 1
  },
  "lastRoleId": "Citizen",
  "selectedUniforms": {},
  "dailyStreak": 0,
  "lastDailyClaimUtcDay": 0,
  "awards": [],
  "electionsWon": 0,
  "cabinetProposalsApproved": 0,
  "sweepsCompleted": 0,
  "eventsAttended": 0,
  "settings": {
    "soundVolume": 0.8,
    "hudScale": 1.0,
    "language": "ID"
  },
  "lastSaveTime": 1764687600
}
```

## Persistence & Budget Strategy
- **Load**: `PlayerAdded` with 3-attempt exponential backoff (`0.5s`, `1.0s`).
- **Autosave**: Every `120` seconds (`GameConfig.AUTOSAVE_INTERVAL_SECONDS`).
- **Safe Flush**: `PlayerRemoving` + `game:BindToClose` saves all connected profiles before server shutdown.
- **Request Budget**: For a 50-player server, 1 load/join + 1 autosave/2min = ~25 writes/min, well within Roblox's `60 + numPlayers * 10` = `560 req/min` limit.
