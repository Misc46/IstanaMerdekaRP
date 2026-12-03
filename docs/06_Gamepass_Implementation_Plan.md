# 06. Gamepass Implementation Plan

## Creator Hub Setup & Asset Binding
1. Open **Roblox Creator Hub -> Associated Items -> Passes** for the published experience.
2. Create all 8 Gamepasses at the exact Robux prices below and paste their numeric Pass IDs into [`GamepassesConfig.luau`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/src/ReplicatedStorage/Shared/Config/GamepassesConfig.luau).

| Key | Pass Name | Price (Robux) | Server Enforcement Point |
| :--- | :--- | :---: | :--- |
| `VIP_PASS` | VIP PASS | 799 | `UniformService` (VIP Gold Nametag + Suit), `EconomyService` (+35% salary) |
| `FAST_XP_PASS` | FAST XP PASS | 499 | `RankXPService.awardXP` (2.0x multiplier) |
| `ELITE_PASPAMPRES_PASS` | ELITE PASPAMPRES PASS | 999 | `UniformService` (`Paspampres_Elite`), `JobRoleService` priority |
| `CABINET_ACCESS_PASS` | CABINET ACCESS PASS | 799 | `GamepassService.canBypassDepartmentLock("HighGovernment")` |
| `PRESIDENTIAL_CANDIDATE_PASS` | PRESIDENTIAL CANDIDATE PASS | 1499 | `ElectionService` candidate registration bypass |
| `SKIP_TRAINING_PASS` | SKIP TRAINING PASS | 699 | `RankXPService.applySkipTrainingIfOwned` (auto-rank 3 across all tracks) |
| `MOTORCADE_PACK` | MOTORCADE PACK | 899 | `VehicleMotorcadeService` (`PresidentialLimousine`, multi-tone sirens) |
| `PREMIUM_GOVERNMENT_PASS` | PREMIUM GOVERNMENT PASS | 1999 | `GamepassService.canBypassDepartmentLock` (all depts), +50% salary |

## Server-Authoritative Verification Flow
1. On `PlayerAdded`, `GamepassService.loadPlayerPasses(player)` queries `MarketplaceService:UserOwnsGamePassAsync(userId, passId)` for every pass with `passId > 0` and caches the boolean map.
2. When a player purchases mid-session, `MarketplaceService.PromptGamePassPurchaseFinished` updates the server cache immediately and notifies the client.
3. In Roblox Studio (`RunService:IsStudio()`), `/unlockstudio` enables all 8 passes locally for testing without spending Robux.
