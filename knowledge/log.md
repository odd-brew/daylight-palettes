---
type: log
title: Palettes Knowledge Base Change Log
okf_version: "0.3"
status: active
trust: agent-drafted
---

# Palettes Knowledge Base Change Log

Chronological audit trail of `/knowledge` bundle updates, upstream [`dayightt/DaylightUI`](https://github.com/dayightt/DaylightUI) drift ingestions, and validator runs. See [`WIKI_WORKFLOW.md`](WIKI_WORKFLOW.md) for the logging protocol.

---

## 2026-12-01 — Bootstrap OKF v0.3 + LLM-Wiki Governance Pilot (`v1.0.1+`)

- **Tracking Issue:** `odd-brew/daylight-palettes#73`
- **Baseline Verified:** `Palettes` `v1.0.1` (`Interface: 16001`) against `Palettes/PalettesColors.lua`, `Palettes/PalettesLooks.lua`, `Palettes/Palettes.lua`, `tools/palettes_check.lua`, and upstream `dayightt/DaylightUI` (`API.md`, `Style.lua`).
- **Inventory Recorded:**
  - 53 built-in dark palettes (28 Dark, 9 Class themes, 16 Realm themes).
  - 8 Looks categories (`player_target`, `focus`, `tot`, `party`, `raid`, `castbars`, `actionbars`, `nameplates`) each with a `Daylight Standard` baseline.
  - 20 full-UI 9-layer Presets (12 `Core`, 8 `Novelty`).
- **Files Created:**
  - [`index.md`](index.md)
  - [`standards/boundaries.md`](standards/boundaries.md)
  - [`standards/colour-contract.md`](standards/colour-contract.md)
  - [`standards/looks-and-presets-contract.md`](standards/looks-and-presets-contract.md)
  - [`services/daylightui-api.md`](services/daylightui-api.md)
  - [`WIKI_WORKFLOW.md`](WIKI_WORKFLOW.md)
  - [`log.md`](log.md)
  - `tools/okf_check.lua` (wired into `.github/workflows/checks.yml`)
- **Validation:** Verified YAML frontmatter, internal link integrity, and threshold parity (`L* <= 28`, `6.6:1`, `4.5:1`, `3.0:1`) against `tools/palettes_check.lua` with zero Lua runtime modifications.
