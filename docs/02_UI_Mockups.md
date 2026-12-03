# 02. UI Mockups & Design System

Interactive high-resolution visual mockups are included in [`docs/mockups/index.html`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/docs/mockups/index.html) along with standalone SVG screens:

- [`main_menu.svg`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/docs/mockups/main_menu.svg) — Main Menu Portal (Play, Jobs, Shop, Elections, Leaderboards, Settings)
- [`ingame_hud.svg`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/docs/mockups/ingame_hud.svg) — Persistent In-Game HUD (Rank/Role card, Siaga Alert banner, Rupiah/Daily Reward, XP bar, Notification stack, Action Dock)
- [`presidential_dashboard.svg`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/docs/mockups/presidential_dashboard.svg) — Presidential Dashboard (Security Posture, Keppres Decree composer, Appointments, National Events, Proposal Approvals)
- [`cabinet_portal.svg`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/docs/mockups/cabinet_portal.svg) — Cabinet & Ministry Portal (Nation KPI bars, Ministry Tasks, Proposal Submission)
- [`election_center.svg`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/docs/mockups/election_center.svg) — Pemilu Presiden Election Center (Phase timer, Candidate registration, Ballot Box)
- [`gamepass_shop.svg`](file:///C:/Users/Miscelouis/Projects/IstanaMerdekaRP/docs/mockups/gamepass_shop.svg) — 8-Card Gamepass Storefront (499–1999 Robux)

## Design Tokens (`ThemeConfig.luau`)

| Token | Hex | Usage |
| :--- | :--- | :--- |
| `Navy` | `#0F1B2D` | Primary modal & HUD card surfaces |
| `NavyLight` | `#182944` | Secondary interactive containers & buttons |
| `Marble` | `#F8F7F4` | High-contrast display headers |
| `Gold` | `#C9A227` | Garuda accents, borders, VIP & RI-1 badges |
| `Merah` | `#B91C1C` | Primary CTA, Siaga I Lockdown, Paspampres |
| `Emerald` | `#15803D` | Approved proposals, Rupiah balance, Siaga IV |
| `Amber` | `#D97706` | Siaga III Waspada, weapon auth warning |

## Responsive Scaling (`UIHelper.luau`)
- Viewport `< 750px` (Mobile Portrait/Compact): `UIScale = 0.78`, minimum 44px touch targets.
- Viewport `750px–1099px` (Tablet): `UIScale = 0.90`.
- Viewport `>= 1100px` (Desktop): `UIScale = 1.00`.
