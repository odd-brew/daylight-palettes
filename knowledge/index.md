---
type: index
title: Daylight Palettes CSDM & Configuration Governance Knowledge Base
okf_version: "0.3"
status: active
trust: agent-drafted
x-repo: odd-brew/daylight-palettes
x-addon-version: "1.0.1+"
x-owner: odd-brew
---

# Daylight Palettes CSDM & Configuration Governance Knowledge Base

This `/knowledge` bundle models [`odd-brew/daylight-palettes`](https://github.com/odd-brew/daylight-palettes) as a Git-native **Common Service Data Model (CSDM)** service portfolio using **Google's Open Knowledge Format (OKF v0.3)** and the **LLM-Wiki** maintenance loop—governing configuration data as code without modifying Lua runtime behavior.

## Mandatory Pre-Flight Rule for Agents & Contributors

> **Before proposing, generating, or reviewing any configuration change** (Colour, Look, Preset, or DaylightUI integration), you MUST read [`foundation/boundaries.md`](foundation/boundaries.md) and the relevant `foundation/` standards and `services/` contracts first. Proposals that violate combat-color immunity, Neon glow separation, forbidden DaylightUI keys, WCAG contrast floors, or retired identifier guards must be rejected.

## CSDM Service Portfolio Routing Table

| CSDM Domain | Document | CSDM Entity | Purpose |
| :--- | :--- | :--- | :--- |
| **Foundation** | [`foundation/boundaries.md`](foundation/boundaries.md) | `policy` | Combat-color & layout immunity, Neon glow exclusion, forbidden DaylightUI keys, and retired/reserved identifiers. |
| **Foundation** | [`foundation/colour-contract.md`](foundation/colour-contract.md) | `standard` | `sheet()` data model, WCAG contrast floors, `L* <= 28` cap, 3-colour split XP bar rule, `castGradient`, and border/shadow accent precedence. |
| **Foundation** | [`foundation/looks-and-presets-contract.md`](foundation/looks-and-presets-contract.md) | `standard` | All 8 Looks categories, `Daylight Standard` baseline, `partyCastbar.height <= 14` clamp, bar slant alignment, and 9-layer Preset schema (`Core` vs `Novelty`). |
| **Design & Planning** | [`design/capabilities.md`](design/capabilities.md) | `business-capability` | Core player-facing capabilities delivered by Palettes. |
| **Sell / Consume** | [`services/palettes-business-service.md`](services/palettes-business-service.md) | `business-service` | Player-facing Palettes Business Service, its 3 Service Offerings, and player SLAs. |
| **Manage Technical Services** | [`services/palettes-app-service.md`](services/palettes-app-service.md) | `application-service` | Runtime Lua modules, SavedVariables persistence (`My Presets`), slash commands, and combat lockdown queuing. |
| **Manage Technical Services** | [`services/daylightui-tech-service.md`](services/daylightui-tech-service.md) | `technical-service` | Upstream `dayightt/DaylightUI` technical service (`DaylightUI.API.For("Palettes")`, `Override`, `Batch`, `Style.RestColorsOf`, upstream modules). |
| **Configuration Items** | [`catalog/ci-inventory.md`](catalog/ci-inventory.md) | `configuration-item-catalog` | Governed Lua CI classes (Colour Palettes, Look Definitions, Preset Recipes, Runtime Snapshots), counts, and standard bindings. |
| **Governance Ops** | [`WIKI_WORKFLOW.md`](WIKI_WORKFLOW.md) | `standard` | 3-step LLM-Wiki & CSDM blast-radius maintenance protocol (Ingest, Query/Guardrail Check, Lint/Audit). |
| **Governance Ops** | [`log.md`](log.md) | `log` | Chronological audit trail of knowledge base updates, CSDM blast-radius traces, and validation runs. |

## CSDM Dependency Graph

> **Interactive Diagram:** View the live diagram on [GitHub Pages](https://odd-brew.github.io/daylight-palettes/service-diagram.html) (auto-deployed from `knowledge/` via `.github/workflows/pages.yml`), or open [`service-diagram.html`](service-diagram.html) locally over HTTP (e.g., `python3 -m http.server 8000` → `/knowledge/service-diagram.html`) to render the CSDM Service Map and Runtime Data Flow dynamically from `knowledge/**/*.md`.

```text
design/capabilities.md (business-capability)
  └── realized by ──► services/palettes-business-service.md (business-service + 3 offerings)
        └── delivered by ──► services/palettes-app-service.md (application-service)
              ├── governed by ──► foundation/boundaries.md, foundation/colour-contract.md, foundation/looks-and-presets-contract.md
              ├── manages CIs ──► catalog/ci-inventory.md (configuration-item-catalog)
              └── depends on  ──► services/daylightui-tech-service.md (upstream technical-service)
```

## Automated Verification

```bash
lua5.1 tools/palettes_check.lua
lua5.1 tools/okf_check.lua
```
