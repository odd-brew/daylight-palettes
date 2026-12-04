---
type: log
title: Palettes CSDM Knowledge Base Change Log
okf_version: "0.3"
status: active
trust: agent-drafted
x-csdm-domain: foundation
x-csdm-entity: audit-log
x-owner: odd-brew
---

# Palettes CSDM Knowledge Base Change Log

Chronological audit trail of `/knowledge` bundle updates, CSDM blast-radius traces, upstream [`dayightt/DaylightUI`](https://github.com/dayightt/DaylightUI) drift ingestions, and validator runs. See [`WIKI_WORKFLOW.md`](WIKI_WORKFLOW.md) for the logging protocol.

---

## 2026-12-01 — Bootstrap CSDM-Structured OKF v0.3 + LLM-Wiki Governance Pilot (`v1.0.1+`)

- **Tracking Issue:** `odd-brew/daylight-palettes#76` (evolving initial pilot `#73` / `#74` into full 4-domain CSDM portfolio)
- **Baseline Verified:** `Palettes` `v1.0.1` (`Interface: 16001`) against `Palettes/PalettesColors.lua`, `Palettes/PalettesLooks.lua`, `Palettes/Palettes.lua`, `tools/palettes_check.lua`, and upstream `dayightt/DaylightUI` (`API.md`, `Style.lua`, module tree).
- **CSDM Service Portfolio & CI Inventory Recorded:**
  - **Design & Planning:** 4 player capabilities in [`design/capabilities.md`](design/capabilities.md).
  - **Sell / Consume:** 1 Business Service + 3 Service Offerings (`Full-UI Presets`, `Colour Schemes`, `Frame Silhouettes`) in [`services/palettes-business-service.md`](services/palettes-business-service.md).
  - **Manage Technical Services:** Application Service ([`services/palettes-app-service.md`](services/palettes-app-service.md)) and Upstream Technical Service ([`services/daylightui-tech-service.md`](services/daylightui-tech-service.md)).
  - **Foundation Policies & Standards:** [`foundation/boundaries.md`](foundation/boundaries.md), [`foundation/colour-contract.md`](foundation/colour-contract.md), [`foundation/looks-and-presets-contract.md`](foundation/looks-and-presets-contract.md).
  - **Configuration Items ([`catalog/ci-inventory.md`](catalog/ci-inventory.md)):** 53 Colour Palette CIs (28 Dark, 9 Class, 16 Realm), 83 Look Definition CIs across 8 categories, 20 Preset Recipe CIs (12 Core, 8 Novelty) + 4 `My Presets` slots, and Runtime Snapshot CIs.
- **Validation:** `lua5.1 tools/okf_check.lua` verifies OKF v0.3 frontmatter, CSDM relationship graph resolution, internal links, WCAG/`L*` threshold parity against `tools/palettes_check.lua`, and CI inventory parity against Lua source with zero Lua runtime modifications.

---

## 2026-12-01 — Add Dynamic Runtime CSDM Service Diagram (`knowledge/service-diagram.html`)

- **Change:** Added self-contained interactive viewer [`service-diagram.html`](service-diagram.html) that fetches [`index.md`](index.md) and discovers/parses all `knowledge/**/*.md` OKF v0.3 frontmatter and Markdown tables/sections dynamically on load (with a local folder-picker fallback for `file://` usage).
- **Impacted CSDM Scope:** Read-only visualization across all 4 CSDM domains (`Design & Planning`, `Sell / Consume`, `Manage Technical Services`, `Foundation` + `Configuration Items`); zero Lua runtime or CI changes.
- **Modified Files:** [`service-diagram.html`](service-diagram.html), [`index.md`](index.md) (`trust: agent-drafted`), [`log.md`](log.md).
- **Validation:** Verified with `lua5.1 tools/okf_check.lua`, `lua5.1 tools/palettes_check.lua`, `bash tools/secret_scan.sh`, and runtime HTTP load test against `knowledge/`.

---

## 2026-12-01 — Publish Dynamic CSDM Service Diagram via GitHub Pages (`.github/workflows/pages.yml`)

- **Change:** Added `.github/workflows/pages.yml` to deploy `knowledge/` (with `.nojekyll` so raw OKF Markdown files are served verbatim and `index.html` mirrored from [`service-diagram.html`](service-diagram.html)) to GitHub Pages whenever `knowledge/**` updates on `main`.
- **Modified Files:** `.github/workflows/pages.yml`, [`index.md`](index.md), [`log.md`](log.md).
- **Validation:** Verified with `lua5.1 tools/okf_check.lua`, `lua5.1 tools/palettes_check.lua`, and `bash tools/secret_scan.sh`.

---

## 2026-12-01 — Register 8 Flagship Palettes Themes in DaylightUI 1.21+ General > Appearance (`my.AddTheme`)

- **Tracking Issue:** `odd-brew/daylight-palettes#80`
- **Change:** Registered 8 curated flagship themes (**5 Core**: Ember, Alliance, Horde, Tide, Dalaran with `borderColor = "shell"` / `shadowColor = "black"`; **3 Novelty**: Spitfire, Outrun, Starlight with `borderColor = "accent"` / `shadowColor = "accent"`) using single-colour custom accents (`accent = "custom"`, `accentColor = c2`) via guarded `view.AddTheme` in `Palettes/Palettes.lua`, hardened `lift()` / `onSettingRun` interop when `API.ApplyTheme` runs while a palette is active, and added automated tests in `tools/palettes_check.lua`.
- **Modified Files:** `Palettes/Palettes.lua`, `tools/palettes_check.lua`, [`services/daylightui-tech-service.md`](services/daylightui-tech-service.md), [`services/palettes-app-service.md`](services/palettes-app-service.md), [`log.md`](log.md).
- **Validation:** Verified with `luac5.1 -p`, `lua5.1 tools/palettes_check.lua`, `lua5.1 tools/okf_check.lua`, and `bash tools/secret_scan.sh`.

---

## 2026-12-01 — Add Root `AGENTS.md` Pointer & Validator Check

- **Change:** Added root `AGENTS.md` routing coding agents and contributors through [`index.md`](index.md), [`foundation/boundaries.md`](foundation/boundaries.md), [`foundation/colour-contract.md`](foundation/colour-contract.md), [`foundation/looks-and-presets-contract.md`](foundation/looks-and-presets-contract.md), [`services/daylightui-tech-service.md`](services/daylightui-tech-service.md), and [`WIKI_WORKFLOW.md`](WIKI_WORKFLOW.md) (with explicit read-only upstream `dayightt/DaylightUI` policy), and added `AGENTS.md` routing verification to `tools/okf_check.lua`.
- **Modified Files:** `AGENTS.md`, `tools/okf_check.lua`, [`log.md`](log.md).
- **Validation:** Verified with `luac5.1 -p tools/okf_check.lua`, `lua5.1 tools/okf_check.lua`, and `bash tools/secret_scan.sh`.

---

## 2026-12-04 — DaylightUI 2.6.2 (API 1.23+) Batch/Color-Table `Override`s & Appearance Theme Bar Sync

- **Upstream Source:** `dayightt/DaylightUI` `v2.6.2` (API `1.23` / `1.24`: batch map & color-table `view.Override` with crash-safe restoration and pre-login queueing).
- **Change:**
  - Added `ns.lookOverrideMap` in `Palettes/PalettesLooks.lua`, `ns.appearanceThemePaletteForAccent` / `ns.applyAppearanceThemeFrameStyle` in `Palettes/PalettesThemes.lua`, and wired `syncAppearanceThemeBars()` in `Palettes/Palettes.lua` (on `general.accent` changes and login) so active Palettes Appearance Themes automatically pair with their palette's 3-colour XP bar, optional cast bar gradient, and full Player + Target `PalettesLooks.lua` Look via API `1.23+` batch `Override`s, releasing them cleanly when switching back to Daylight.
  - Upgraded `syncBarGradients` (`Palettes/Palettes.lua`) and live Look previews (`Palettes/PalettesLooks.lua`) to use API `1.23+` batch/table `view.Override(scope, map)` with backward-compatible `< 1.23` fallback.
  - Aligned `Palettes/PalettesThemes.lua` **1-to-1 with all 20 Palettes Presets** (**12 Core**: Hearthnight, Harvestide, Tidemark, Old Road, Vigil, Snug, Bastion Line, Dalaran Arcanum, Verdant Canopy, Blackrock Ledger, Sunwell Prism, Abyssal Forge; **8 Novelty**: Spitfire, Synthwave, Toxic Arcade, Starlight Cartridge, Dungeon Crawler, Arcade Cabinet, Alchemical Lab, Midnight Terminal; preserving DaylightUI's default font), **5 window motions** (`+snap`), **5 procedural button glows** (`+caustic`, `+marquee`), and **7 native companion unit-frame styles** derived from `PalettesLooks.lua` (`crest`, `beam`, `ledger`, `monolith`, `flagon`, `channel`, `slate` via `view.AddFrameStyle`).
- **Impacted CSDM Scope:** [`foundation/boundaries.md`](foundation/boundaries.md), [`services/daylightui-tech-service.md`](services/daylightui-tech-service.md) → [`services/palettes-app-service.md`](services/palettes-app-service.md) → [`services/palettes-business-service.md`](services/palettes-business-service.md).
- **Modified Files:** `Palettes/PalettesThemes.lua`, `Palettes/Palettes.lua`, `Palettes/PalettesLooks.lua`, `tools/palettes_check.lua`, [`foundation/boundaries.md`](foundation/boundaries.md), [`services/daylightui-tech-service.md`](services/daylightui-tech-service.md), [`log.md`](log.md).
- **Validation:** Verified with `luac5.1 -p`, `lua5.1 tools/palettes_check.lua`, `lua5.1 tools/okf_check.lua`, and `bash tools/secret_scan.sh`.
