---
type: reference
title: Palettes Addon Application Service
okf_version: "0.3"
status: active
trust: human-attested
x-csdm-domain: manage-technical-services
x-csdm-entity: application-service
x-owner: odd-brew
x-supports-offerings: [services/palettes-business-service.md]
x-depends-on-tech-services: [services/daylightui-tech-service.md]
x-governed-by: [foundation/boundaries.md, foundation/colour-contract.md, foundation/looks-and-presets-contract.md]
---

# Palettes Addon Application Service

This CSDM Manage Technical Services document maps the runtime architecture of `Palettes` (`v1.0.1+`, `Interface: 16001`) that delivers [`services/palettes-business-service.md`](palettes-business-service.md) on top of [`services/daylightui-tech-service.md`](daylightui-tech-service.md).

---

## 1. Runtime Lua Modules (`Palettes/Palettes.toc`)

| Load Order | Module | Responsibility |
| :-: | :--- | :--- |
| 1 | `Palettes/PalettesColors.lua` | Pure Lua 5.1 dark palette registry (`sheet()`, `add()`, 53 palettes across 3 groups), WCAG contrast ratio (`ns.contrastRatio`), selected-row wash (`ns.accentWash`), `xpColors`, and optional `castGradient`. |
| 2 | `Palettes/PalettesCustom.lua` | Custom palette builder math, `L* <= 28` base lightness clamping (`ns.customBaseL`, `ns.deriveCustom`), and contrast floor recovery. |
| 3 | `Palettes/PalettesLooks.lua` | All 8 Looks category catalogs (`83` Look definitions), 20 9-layer Presets (`12` Core, `8` Novelty), `DaylightUI.Batch` application, `partyCastbar.height <= 14` clamping, `My Presets` 4-slot storage, `PAL2` share codes, and `/looks` slash handler. |
| 4 | `Palettes/Palettes.lua` | Core lifecycle, `DaylightUI.API.For("Palettes")` override registry, `ns.registerAppearanceThemes` (8 curated flagship themes for DaylightUI 1.21+ `my.AddTheme`), `syncBarGradients`, `syncBorderShadow`, `ns.activeChromeToggles()`, `Undo` history, SavedVariables adoption, `PLAYER_REGEN_ENABLED` queue, UI panel, and `/palettes` slash handler. |

---

## 2. SavedVariables Persistence

- **`PalettesAccount`:** Account-wide active palette, looks, preset, chrome toggles, snapshots, and `My Presets` slots (4 user-saved slots in a 2×2 grid).
- **`PalettesChar`:** Per-character opt-in (`only = true`) override slot supporting independent palette, Custom colour, looks, and `My Presets` slots per character.
- **Fallback safety:** Unknown or retired palette IDs fall back deterministically to `"ember"`; retired frame IDs (`lintel`, `sill`, `stamp`, `signboard`, `trough`) migrate silently via `ns.resolveFrame`.

---

## 3. Slash Commands

- **`/palettes`** (`SLASH_PALETTES1` in `Palettes/Palettes.lua`): Applies palettes, triggers `off` restore, or opens/controls the Palettes UI.
- **`/looks`** (`SLASH_LOOKS1` in `Palettes/PalettesLooks.lua`): Applies frame silhouettes by ID (resolving legacy aliases like `lintel` → `beam` while ignoring retired glow IDs `wick`/`draught`/`latch`).

---

## 4. Combat Lockdown Queuing

- Protected frame writes are never attempted during `InCombatLockdown()`.
- Pending palette, look, preset, and `PAL2` share applications are queued with `"Applies when combat ends."` and flushed automatically when the event frame receives `PLAYER_REGEN_ENABLED`.
- Managed Configuration Items are cataloged in [`catalog/ci-inventory.md`](../catalog/ci-inventory.md).
