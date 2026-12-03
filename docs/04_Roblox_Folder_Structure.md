# 04. Roblox Folder Structure & Architecture

## Repository & Rojo Mapping (`default.project.json`)

```text
IstanaMerdekaRP/
├── default.project.json
├── rokit.toml / selene.toml / stylua.toml / .luaurc
├── build.ps1
├── dist/IstanaMerdekaRP.rbxl
├── src/
│   ├── ReplicatedFirst/
│   │   └── LoadingScreen.client.luau
│   ├── ReplicatedStorage/Shared/
│   │   ├── Types.luau
│   │   ├── Config/ (GameConfig, RolesConfig, RanksConfig, GamepassesConfig, VehiclesConfig, UniformsConfig, EconomyConfig, RoleplayEventsConfig, MapLocationsConfig)
│   │   ├── Network/Remotes.luau
│   │   └── Utils/ (MathUtil, ValidationUtil, Signal)
│   ├── ServerScriptService/
│   │   ├── Bootstrap.server.luau
│   │   └── Services/ (15 modular services)
│   └── StarterPlayer/StarterPlayerScripts/
│       ├── ClientBootstrap.client.luau
│       ├── UI/ (ThemeConfig, UIHelper)
│       └── Controllers/ (10 client controllers)
├── tools/
│   ├── build_world.luau
│   ├── verify_place.luau
│   └── map_modules/ (GeometryHelper, IstanaMerdekaBuilder, IstanaNegaraBuilder, LandmarksBuilder, GovernmentDistrictBuilder, VehiclesBuilder)
└── tests/run_tests.luau
```

## Service Dependency Graph

```mermaid
flowchart TD
    Boot[Bootstrap.server.luau] --> DS[DataStoreService]
    Boot --> AE[AntiExploitService]
    Boot --> GP[GamepassService]
    DS --> EC[EconomyService]
    GP --> EC
    EC --> XP[RankXPService]
    XP --> JR[JobRoleService]
    UN[UniformService] --> JR
    JR --> SW[SecurityWorldService]
    JR --> CB[CabinetService]
    JR --> RE[RoleplayEventService]
    CB --> PR[PresidentService]
    RE --> PR
    SW --> PP[PaspampresService]
    JR --> VM[VehicleMotorcadeService]
    JR --> EL[ElectionService]
    PR --> AD[AdminService]
```
