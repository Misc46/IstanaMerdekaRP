# 01. Full Game Design Document — PRESIDEN REPUBLIK INDONESIA: ISTANA MERDEKA ROLEPLAY

## 1. Executive Vision & Core Pillars

**PRESIDEN REPUBLIK INDONESIA: ISTANA MERDEKA ROLEPLAY** is a high-realism Indonesian political, diplomatic, security, and civic roleplay experience set in Central Jakarta. Inspired by the operational depth of *ERLC*, *Stateview Prison*, and *British Army RP*, the game prioritizes structured institutional roleplay, protocol, and statecraft over arcade combat.

### Core Design Pillars
1. **Authentic Indonesian Statecraft**: Real government structures (President RI-1, Vice President RI-2, Coordinating & Cabinet Ministers, State & Cabinet Secretaries, KSP, DPR RI, Governors, Mayors) paired with authentic Indonesian ranks (Paspampres, Polri `Bripda`–`Jenderal`, TNI `Prada`–`Jenderal/Laksamana/Marsekal`).
2. **Living Presidential Complex**: Fully explorable white colonial Istana Merdeka & Istana Negara interiors, Flag Ceremony Courtyard, Presidential Garden, Helipad, Motorcade Garage, Monas, Ministry District, Gedung Nusantara (DPR RI), Mabes Polri, Mabes TNI, Press Center, Diplomatic Hotel, and KPU Election Complex.
3. **Structured Roleplay Loops**: Every department has clear objectives—Ministers execute tasks and submit proposals; the President appoints officials, promulgates *Keppres* decrees, and sets *Siaga* security posture; Paspampres runs VIP diamond escorts, building sweeps, checkpoints, and live CCTV; Media covers live briefings; Citizens vote in democratic elections.
4. **Mobile-First & PC Responsive**: Clean Indonesian state UI (`#0F1B2D` Garuda Navy, `#F8F7F4` Istana Marble, `#B91C1C` Merah, `#C9A227` Gold) with responsive `UIScale`, touch-friendly buttons, and keyboard shortcuts (`1`–`5` for protocol animations).

---

## 2. Core Gameplay Loops by Department

| Department | Primary Spawn | Core Gameplay Loop |
| :--- | :--- | :--- |
| **High Government** | Istana Merdeka / Istana Negara / Ministry District | Review Nation Metrics -> Complete Ministry Tasks -> Submit Policy Proposals -> Debate & Approve Budgets -> Issue *Keppres* Decrees -> Chair Cabinet Meetings & State Ceremonies |
| **Paspampres (Security)** | Istana Merdeka / Istana Negara / Garage | Join 6-slot VIP Diamond Escort around RI-1 -> Conduct 6-point Palace Building Sweeps -> Screen visitors at Metal Detectors -> Monitor 14-camera CCTV Grid -> Command Motorcades |
| **Police (Polri)** | Mabes Polri | Staff perimeter checkpoints -> Lead Voorijder / Patwal road clearing -> Respond to metal detector weapon alerts -> Support Siaga 2/1 lockdowns |
| **Military (TNI)** | Mabes TNI | Operate Presidential Helipad (TNI AU) -> Lead Military Parades & Flag Ceremonies -> POM TNI ceremonial escorts -> Support capital defense under Siaga 1 |
| **Political & Regional** | DPR RI / KPU Complex | Debate national bills at Gedung Nusantara -> Endorse candidates -> Attend Governor/Mayor coordination summits -> Campaign at Monas |
| **Media (Press)** | Jakarta Press Center | Cover Press Conferences in Istana Merdeka -> Broadcast live updates -> Photograph State Visits & Independence Day ceremonies |
| **Public** | Monas / Diplomatic Hotel | Tour Monas & Merdeka Square -> Attend public speeches -> Register/Vote in Presidential Elections -> Earn daily rewards & progress into public service |

---

## 3. World & Security Systems

- **Security Doors (`SecurityDoor`)**: 11+ proximity-prompted doors enforcing role clearance levels (`L0`–`L5`) with smooth `TweenService` sliding and 5-second auto-close.
- **Metal Detectors (`MetalDetector`)**: 9+ walk-through scanners inspecting equipped/backpack tools; triggers green pass or red alarm + instant alert to Paspampres & Polri for unauthorized armed visitors.
- **CCTV Grid (`CCTVCamera`)**: 14 named cameras across Istana Merdeka, Istana Negara, Monas, DPR RI, Mabes Polri, Mabes TNI, Press Center, Diplomatic Hotel, and KPU. Authorized roles switch `Workspace.CurrentCamera` live with a single-click exit overlay.
- **Checkpoints (`SecurityCheckpoint`)**: 4 manned boom-arm gates (`Checkpoint_South`, `Checkpoint_East`, `Checkpoint_North`, `Checkpoint_Polri`) remotely controllable from the Paspampres Command UI.
- **Security Posture (`SIAGA_4` – `SIAGA_1`)**: Controlled by the President; `SIAGA_2` and `SIAGA_1` authorize tactical service weapons across Paspampres, Brimob, and TNI.

---

## 4. Vehicles & Motorcade System

7 drivable multi-part vehicles stored in `ServerStorage.Vehicles` and spawned via `VehicleMotorcadeService`:
1. `PresidentialMercedesSClass` (`RI 1` plate, twin fender flags)
2. `PresidentialLimousine` (`RI 1` armored stretch, `MOTORCADE_PACK`)
3. `ToyotaAlphardVVIP` (`RI 18` executive MPV)
4. `PaspampresSUV` (`PASPAMPRES` tactical SUV with strobe bar)
5. `PoliceEscortCar` (`POLRI` Patwal sedan with lightbar)
6. `MilitaryVehicle` (`TNI` armored 4x4)
7. `MotorcycleEscortUnit` (`BM-01` Voorijder escort motorcycle)

The **Motorcade Commander** (President, Paspampres Commander, Kapolri, Presidential Driver) can assemble up to 8 active vehicles into priority order (`Voorijder -> Police/Paspampres -> RI-1 -> Alphard -> Military`), select any of 5 Central Jakarta routes, activate synchronized `ESCORT` sirens, and broadcast a **Road Clearing Alert**.

---

## 5. Roleplay Events & Elections

- **10 Official Roleplay Events**: State Visit, Press Conference, Emergency Meeting, Cabinet Meeting, National Ceremony, Independence Day (17 Agustus), National Security Alert, Public Speech, Diplomatic Event, Military Parade. Ceremonial events automatically raise the *Sang Saka Merah Putih* flag in the Courtyard and reward all attendees within the venue radius.
- **Democratic Election State Machine**: `TERM_ACTIVE` -> `REGISTRATION` -> `CAMPAIGN` -> `DEBATE` -> `VOTING` -> `INAUGURATION`. Winning candidates are automatically inaugurated as **President (RI-1)** and **Vice President (RI-2)**.
