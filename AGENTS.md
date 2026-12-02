# Agent & Contributor Instructions — `odd-brew/daylight-palettes`

This repository maintains a Git-native **CSDM + OKF v0.3 + LLM-Wiki** governance layer under [`knowledge/`](knowledge/index.md).

## Mandatory Pre-Flight Protocol

Before proposing, generating, or modifying any **Colour**, **Look**, **Preset**, or DaylightUI integration code:

1. Start at [`knowledge/index.md`](knowledge/index.md) and follow its CSDM routing table.
2. Read [`knowledge/foundation/boundaries.md`](knowledge/foundation/boundaries.md) first (combat-color & layout immunity, Neon glow exclusion, forbidden DaylightUI keys, and retired/reserved identifiers).
3. Read the applicable contract:
   - [`knowledge/foundation/colour-contract.md`](knowledge/foundation/colour-contract.md) for palettes, WCAG floors, `L* <= 28`, 3-colour XP/cast gradients, and border/shadow accents.
   - [`knowledge/foundation/looks-and-presets-contract.md`](knowledge/foundation/looks-and-presets-contract.md) for the 8 Looks categories, `partyCastbar.height <= 14`, slant alignment, and 9-layer Presets (`Core` vs `Novelty`).
   - [`knowledge/services/daylightui-tech-service.md`](knowledge/services/daylightui-tech-service.md) for `DaylightUI.API.For("Palettes")` boundaries and upstream DaylightUI integration.

## Keeping `/knowledge` Synchronized

Follow [`knowledge/WIKI_WORKFLOW.md`](knowledge/WIKI_WORKFLOW.md) whenever a PR adds Colours, Looks, Presets, or changes thresholds/invariants:

- Update the affected files under `knowledge/` in the same PR.
- Downgrade `trust: human-attested` → `trust: agent-drafted` on any OKF page edited by an agent (reviewers restore `human-attested` on approval).
- Append a dated entry to [`knowledge/log.md`](knowledge/log.md).
- **Upstream safety:** `dayightt/DaylightUI` is strictly a read-only reference; never write to, fork, or alter anything in the upstream DaylightUI repository.

## Required Checks Before Opening a PR

```bash
luac5.1 -p Palettes/PalettesColors.lua Palettes/PalettesCustom.lua Palettes/PalettesLooks.lua Palettes/Palettes.lua tools/okf_check.lua
lua5.1 tools/palettes_check.lua
lua5.1 tools/okf_check.lua
```
