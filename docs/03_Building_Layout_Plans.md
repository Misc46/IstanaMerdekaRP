# 03. Building Layout Plans — Central Jakarta Masterplan

Interactive CAD-style architectural blueprints are available in [`docs/layouts/index.html`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/docs/layouts/index.html):

- [`central_jakarta_masterplan.svg`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/docs/layouts/central_jakarta_masterplan.svg) — Full Central Jakarta road grid, landmarks, and motorcade routes
- [`istana_merdeka_floorplan.svg`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/docs/layouts/istana_merdeka_floorplan.svg) — Istana Merdeka interior rooms, pillars, doors, metal detectors, and CCTV sightlines
- [`istana_negara_and_courtyard.svg`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/docs/layouts/istana_negara_and_courtyard.svg) — Istana Negara, Presidential Garden, Courtyard, Helipad & Motorcade Garage
- [`government_district_complexes.svg`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/docs/layouts/government_district_complexes.svg) — Ministry District, DPR RI, Mabes Polri, Mabes TNI, Press Center, Diplomatic Hotel, KPU

## Exact World Coordinate Table (Studs)

| Landmark / Building | Center `(X, Y, Z)` | Footprint `(W x D)` | Security & Access |
| :--- | :--- | :--- | :--- |
| **Istana Merdeka** | `(0, 0, -27.5)` | `164 x 80` | L1 Main Door, L2 Press Room, L3 Cabinet Room, Metal Detector, 5 CCTV |
| **Flag Ceremony Courtyard** | `(0, 0, 52)` | `180 x 72` | *Sang Saka Merah Putih* animated flagpole, South Checkpoint |
| **Presidential Garden** | `(0, 0, -90)` | `180 x 42` | Marble fountain, connects Istana Merdeka & Istana Negara |
| **Presidential Helipad** | `(-130, 0, -30)` | `44 x 44` | TNI AU & RI-1 landing zone, CCTV Overwatch |
| **Motorcade Garage** | `(135, 0, -30)` | `64 x 56` | `Bay_MotorcadeGarage` spawner, East Checkpoint |
| **Istana Negara** | `(0, 0, -148)` | `150 x 66` | L2 North Door, Metal Detector, North Checkpoint |
| **Monas & Merdeka Square** | `(0, 0, 255)` | `260 x 220` | 160-stud obelisk, Rally Stage at `Z=195`, Public Spawn |
| **Ministry District** | `(-340, 0, -40)` | `90 x 70` | L2 Clearance, Metal Detector, Minister Spawn |
| **DPR RI (Gedung Nusantara)** | `(-340, 0, 360)` | `105 x 85` | Twin curved green shells, L1 Clearance, DPR Spawn |
| **Mabes Polri** | `(350, 0, -60)` | `100 x 80` | L3 Clearance, `Bay_MabesPolri`, Checkpoint_Polri |
| **Mabes TNI** | `(350, 0, 120)` | `105 x 85` | L3 Clearance, `Bay_MabesTNI`, Parade Staging |
| **Press Center** | `(340, 0, 290)` | `80 x 64` | L1 Clearance, TVRI / Kompas / Metro TV Spawn |
| **Diplomatic Hotel** | `(-115, 0, -280)` | `95 x 70` | L0 Public/VIP, State Visit Motorcade Origin |
| **Government & KPU Complex** | `(115, 0, -280)` | `95 x 70` | L0 Public, Election Center & Governor/Mayor Spawn |
