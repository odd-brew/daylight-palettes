---
type: reference
title: Governed Configuration Items (CI) Inventory
okf_version: "0.3"
status: active
trust: human-attested
x-csdm-domain: manage-technical-services
x-csdm-entity: configuration-item-catalog
x-owner: odd-brew
x-governed-by: [foundation/boundaries.md, foundation/colour-contract.md, foundation/looks-and-presets-contract.md]
---

# Governed Configuration Items (CI) Inventory

This CSDM Configuration Item catalog maps every configuration data class managed by [`services/palettes-app-service.md`](../services/palettes-app-service.md) in Lua source files to its current `v1.0.1+` counts and governing `foundation/` standards.

---

## CI Class Inventory

| CI Class | Source File | Active Count (`v1.0.1+`) | Governing Standard(s) |
| :--- | :--- | :--- | :--- |
| **Colour Palette CIs** | `Palettes/PalettesColors.lua` (+ `Palettes/PalettesCustom.lua`) | **53** built-in dark palettes (`28` Dark, `9` Class themes, `16` Realm themes) + `1` live Custom builder slot | [`foundation/colour-contract.md`](../foundation/colour-contract.md), [`foundation/boundaries.md`](../foundation/boundaries.md) |
| **Look Definition CIs** | `Palettes/PalettesLooks.lua` | **83** Look definitions across **8** categories (`20` Player/Target, `8` Focus, `8` ToT, `6` Party, `6` Raid, `19` Cast Bars, `9` Action Bars, `7` Nameplates) | [`foundation/looks-and-presets-contract.md`](../foundation/looks-and-presets-contract.md), [`foundation/boundaries.md`](../foundation/boundaries.md) |
| **Preset Recipe CIs** | `Palettes/PalettesLooks.lua` | **20** built-in 9-layer Presets (`12` Core, `8` Novelty) + `4` user-saved `My Presets` slots | [`foundation/looks-and-presets-contract.md`](../foundation/looks-and-presets-contract.md), [`foundation/colour-contract.md`](../foundation/colour-contract.md) |
| **Runtime Snapshot CIs** | `Palettes/Palettes.lua`, `Palettes/PalettesLooks.lua` | Session-scoped `barSnap` (InfoPanel XP/cast stops), pre-Palettes frame snapshots (`PalettesAccount` / `PalettesChar`), and single-step `lookUndo` snapshots | [`foundation/boundaries.md`](../foundation/boundaries.md), [`services/daylightui-tech-service.md`](../services/daylightui-tech-service.md) |

---

## Automated Parity Binding

`tools/okf_check.lua` continuously verifies that:
- All **53** Colour Palette CIs (`28` Dark, `9` Class, `16` Realm) in `Palettes/PalettesColors.lua` match [`foundation/colour-contract.md`](../foundation/colour-contract.md).
- All **8** Looks categories and **20** Preset Recipe CIs (`12` Core, `8` Novelty) in `Palettes/PalettesLooks.lua` match [`foundation/looks-and-presets-contract.md`](../foundation/looks-and-presets-contract.md).
- All 4 WCAG / `L*` numeric thresholds in [`foundation/colour-contract.md`](../foundation/colour-contract.md) match `tools/palettes_check.lua`.
