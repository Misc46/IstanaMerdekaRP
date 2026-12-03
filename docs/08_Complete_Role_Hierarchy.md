# 08. Complete Role Hierarchy (7 Departments, 34 Roles)

```mermaid
flowchart TD
    RI1["President Republik Indonesia (1 slot, L5)"] --> RI2["Vice President (1 slot, L5)"]
    RI1 --> MENKO["Coordinating Ministers (4, L4)"]
    RI1 --> MENTERI["Cabinet Ministers (10, L4)"]
    RI1 --> SESNEG["State Secretary / Cabinet Secretary (1 each, L5)"]
    RI1 --> KSP["Presidential Staff Office (6, L4)"]
    RI1 --> DANPASPAM["Paspampres Commander (1, L5)"]
    DANPASPAM --> PASPAM["Group A/B/C, Sniper, Presidential Driver"]
    RI1 --> KAPOLRI["Kapolri (1, L5)"]
    KAPOLRI --> POLRI["Police General, Brimob, Traffic Police, Security Unit"]
    RI1 --> PANGLIMA["Panglima TNI (1, L5)"]
    PANGLIMA --> TNI["TNI AD, TNI AL, TNI AU, Military Police"]
```

| # | Role ID | Display Name | Department | Slots | Clearance | Base Salary (IDR) |
| :-: | :--- | :--- | :--- | :-: | :-: | ---: |
| 1 | `President` | President Republik Indonesia | HighGovernment | 1 | L5 | Rp 15.000.000 |
| 2 | `VicePresident` | Vice President | HighGovernment | 1 | L5 | Rp 12.000.000 |
| 3 | `CoordinatingMinister` | Coordinating Minister | HighGovernment | 4 | L4 | Rp 9.500.000 |
| 4 | `CabinetMinister` | Cabinet Minister | HighGovernment | 10 | L4 | Rp 8.000.000 |
| 5 | `StateSecretary` | State Secretary | HighGovernment | 1 | L5 | Rp 8.500.000 |
| 6 | `CabinetSecretary` | Cabinet Secretary | HighGovernment | 1 | L5 | Rp 8.500.000 |
| 7 | `PresidentialStaff` | Presidential Staff Office | HighGovernment | 6 | L4 | Rp 6.500.000 |
| 8 | `PaspampresGroupA` | Paspampres Group A | Security | 10 | L5 | Rp 5.500.000 |
| 9 | `PaspampresGroupB` | Paspampres Group B | Security | 8 | L5 | Rp 5.200.000 |
| 10 | `PaspampresGroupC` | Paspampres Group C | Security | 8 | L4 | Rp 5.000.000 |
| 11 | `PaspampresSniper` | Paspampres Sniper Team | Security | 4 | L5 | Rp 6.000.000 |
| 12 | `PaspampresCommander` | Paspampres Commander | Security | 1 | L5 | Rp 9.000.000 |
| 13 | `PresidentialDriver` | Presidential Driver | Security | 2 | L5 | Rp 5.500.000 |
| 14 | `Kapolri` | Kapolri | Police | 1 | L5 | Rp 9.200.000 |
| 15 | `PoliceGeneral` | Police General | Police | 3 | L4 | Rp 7.200.000 |
| 16 | `Brimob` | Brimob | Police | 8 | L4 | Rp 4.800.000 |
| 17 | `TrafficPolice` | Traffic Police | Police | 8 | L3 | Rp 4.200.000 |
| 18 | `PoliceSecurityUnit` | Security Unit | Police | 10 | L3 | Rp 3.800.000 |
| 19 | `PanglimaTNI` | Panglima TNI | Military | 1 | L5 | Rp 9.400.000 |
| 20 | `TNIAD` | TNI AD | Military | 10 | L4 | Rp 4.500.000 |
| 21 | `TNIAL` | TNI AL | Military | 8 | L4 | Rp 4.500.000 |
| 22 | `TNIAU` | TNI AU | Military | 8 | L4 | Rp 4.500.000 |
| 23 | `MilitaryPolice` | Military Police | Military | 6 | L4 | Rp 4.800.000 |
| 24 | `DPRMember` | DPR Member | Political | 12 | L3 | Rp 6.800.000 |
| 25 | `PartyChairman` | Party Chairman | Political | 6 | L3 | Rp 6.200.000 |
| 26 | `Governor` | Governor | Political | 6 | L3 | Rp 7.000.000 |
| 27 | `Mayor` | Mayor | Political | 6 | L2 | Rp 5.800.000 |
| 28 | `TVRIJournalist` | TVRI Journalist | Media | 4 | L2 | Rp 3.500.000 |
| 29 | `KompasJournalist` | Kompas Journalist | Media | 4 | L2 | Rp 3.500.000 |
| 30 | `MetroTVJournalist` | Metro TV Journalist | Media | 4 | L2 | Rp 3.500.000 |
| 31 | `PressPhotographer` | Press Photographer | Media | 4 | L2 | Rp 3.200.000 |
| 32 | `Citizen` | Citizen | Public | ∞ | L0 | Rp 1.500.000 |
| 33 | `BusinessOwner` | Business Owner | Public | 12 | L1 | Rp 2.800.000 |
| 34 | `Tourist` | Tourist | Public | ∞ | L0 | Rp 1.000.000 |
