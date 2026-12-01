---
type: index
title: Daylight Palettes Configuration & Governance Knowledge Base
okf_version: "0.3"
status: active
trust: human-attested
x-repo: odd-brew/daylight-palettes
x-addon-version: "1.0.1+"
---

# Daylight Palettes Configuration & Governance Knowledge Base

This `/knowledge` bundle is the Git-native configuration governance layer for [`odd-brew/daylight-palettes`](https://github.com/odd-brew/daylight-palettes), structured with **Google's Open Knowledge Format (OKF v0.3)** and maintained via the **LLM-Wiki** protocol. It codifies non-negotiable addon invariants, data schemas, and upstream integration contracts without modifying Lua runtime behavior.

## Mandatory Pre-Flight Rule for Agents & Contributors

> **Before proposing, generating, or reviewing any new Colour, Look, or Preset**, you MUST read [`standards/boundaries.md`](standards/boundaries.md) first, followed by the relevant contract in `standards/`. Proposals that violate combat-color immunity, Neon glow separation, forbidden DaylightUI keys, WCAG contrast floors, or retired identifier guards must be rejected.

## Deterministic Routing Table

| Area | Document | Purpose |
| :--- | :--- | :--- |
| **Hard Guardrails** | [`standards/boundaries.md`](standards/boundaries.md) | Combat-color & layout immunity, Neon glow exclusion, forbidden DaylightUI keys, and retired/reserved identifiers. |
| **Colour Data Model** | [`standards/colour-contract.md`](standards/colour-contract.md) | `sheet()` schema, WCAG contrast floors, `L* <= 28` cap, 3-colour split XP bar rule, `castGradient`, and border/shadow accent precedence. |
| **Looks & Presets** | [`standards/looks-and-presets-contract.md`](standards/looks-and-presets-contract.md) | All 8 Looks categories, `Daylight Standard` baseline, `partyCastbar.height <= 14` clamp, bar slant alignment, and 9-layer Preset schema (`Core` vs `Novelty`). |
| **Upstream Integration** | [`services/daylightui-api.md`](services/daylightui-api.md) | `DaylightUI.API.For("Palettes")` contract (`Override`, `Batch`, `Style.RestColorsOf`, Reset/Restore/Undo snapshots, and `PLAYER_REGEN_ENABLED` combat queuing). |
| **Maintenance Protocol** | [`WIKI_WORKFLOW.md`](WIKI_WORKFLOW.md) | 3-step LLM-Wiki loop: Ingest (upstream drift & PR specs), Query/Guardrail Check, and Lint/Audit. |
| **Change Log** | [`log.md`](log.md) | Chronological record of knowledge base updates, upstream syncs, and validation runs. |
| **Catalog (Planned)** | `catalog/` *(reserved)* | Future machine-generated indexes of active Colours, Looks, and Presets derived from `PalettesColors.lua` and `PalettesLooks.lua`. |

## Automated Verification

Both configuration code and this OKF knowledge bundle are verified in CI (`.github/workflows/checks.yml`):

```bash
lua5.1 tools/palettes_check.lua
lua5.1 tools/okf_check.lua
```
