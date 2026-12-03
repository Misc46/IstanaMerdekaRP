# PRESIDEN REPUBLIK INDONESIA: ISTANA MERDEKA ROLEPLAY

A realistic Indonesian political, security, military, police, and civic roleplay experience set in Central Jakarta (Istana Merdeka, Istana Negara, Monas, DPR RI, Mabes Polri, Mabes TNI, Ministry District, Press Center, Diplomatic Hotel, and Government/KPU Complex).

## Toolchain Installed

- **Rokit** (`1.2.0`), **Rojo** (`7.7.1`), **Selene** (`0.33.0`), **StyLua** (`2.6.0`), **Lune** (`0.11.2`), **Luau CLI** (`0.748`)
- Note: Roblox Studio installer is located at `%LOCALAPPDATA%\Roblox\Versions\RobloxStudioInstaller.exe`. Once Roblox Studio is installed/launched, run `rojo plugin install` to install the Rojo Studio plugin.

## Quick Start

1. **Build & Verify the full `.rbxl` place**:
   ```powershell
   .\build.ps1
   ```
   This runs StyLua formatting check, Selene static analysis, Lune unit tests (`tests/run_tests.luau`), Rojo build (`build/base.rbxl`), Lune 3D Central Jakarta world & vehicle baker (`tools/build_world.luau`), and binary place verification (`tools/verify_place.luau`) producing `dist/IstanaMerdekaRP.rbxl`.

2. **Open in Roblox Studio**:
   - Open `dist/IstanaMerdekaRP.rbxl` directly in Roblox Studio, **or**
   - Run `rojo serve default.project.json` for live code sync while editing in Studio.

3. **Configure Gamepass Asset IDs**:
   - Create the 8 Gamepasses on Roblox Creator Hub (matching `docs/06_Gamepass_Implementation_Plan.md`).
   - Update the `passId` values in `src/ReplicatedStorage/Shared/Config/GamepassesConfig.luau`.

4. **Admin Access**:
   - Add your Roblox `UserId` to `ADMIN_USER_IDS` in `src/ReplicatedStorage/Shared/Config/GameConfig.luau` (Studio test mode automatically grants admin in local Studio sessions).

## Documentation & Blueprints

All 10 design, architecture, UI mockup, and building layout deliverables are in `docs/`:
- `docs/01_Full_Game_Design_Document.md`
- `docs/02_UI_Mockups.md` & `docs/mockups/index.html`
- `docs/03_Building_Layout_Plans.md` & `docs/layouts/index.html`
- `docs/04_Roblox_Folder_Structure.md`
- `docs/05_DataStore_Structure.md`
- `docs/06_Gamepass_Implementation_Plan.md`
- `docs/07_Monetization_Strategy.md`
- `docs/08_Complete_Role_Hierarchy.md`
- `docs/09_Rank_Progression_System.md`
- `docs/10_Future_Update_Roadmap.md`
