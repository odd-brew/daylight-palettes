---
type: standard
title: Architectural Boundaries & Retired Identifiers Policy
okf_version: "0.3"
status: active
trust: agent-drafted
x-csdm-domain: foundation
x-csdm-entity: policy
x-owner: odd-brew
x-enforced-by: tools/palettes_check.lua
---

# Architectural Boundaries & Retired Identifiers Policy

This CSDM Foundation policy defines the non-negotiable guardrails for `odd-brew/daylight-palettes` (`v1.0.1+`). Every Colour, Look, Preset, and UI change must satisfy these invariants.

Return to [`index.md`](../index.md) or review the upstream technical service boundary in [`services/daylightui-tech-service.md`](../services/daylightui-tech-service.md).

---

## 1. Combat-Color & Layout Immunity

Palettes recolors DaylightUI chrome surfaces and configures supported frame looks—it **never** alters gameplay readability or user layout positioning:

- **No anchor / position mutation:** Never move frame anchors or override user-placed frame coordinates.
- **No game-meaning color recoloring:** Never touch class colors, reaction colors, power colors, item quality colors, or money colors.
  - Never write `softness` or `brightness` keys (which would retint DaylightUI class colors).
  - Never define semantic ink keys in any palette table: `good`, `warn`, `bad`, `damage`, `money`.
  - Never overwrite `INK.GOOD`, `INK.MONEY`, or `INK.DAMAGE`.
- **Tooltip & chat immunity:** Never recolor `GameTooltipText` or `GameTooltipHeaderText`, and never introduce tooltip or chat backing plates (`tip`, `chatPlate`, `palettesPlate`, `palettesChatPlate`, or forced `windowAlpha` on session Overrides).
- **Typography (Overrides vs. Appearance Themes):** Session Overrides and Looks (`PalettesLooks.lua`) never write `textOutline`, `textShadow`, or font outline flags (`"OUTLINE"`, `"THICKOUTLINE"`). Full Appearance Themes registered via DaylightUI's one-time `view.AddTheme` API (`PalettesThemes.lua`) **may** specify `font`, `gameText`, `textOutline`, `textShadow`, and `windowAlpha`, since `ApplyTheme` copies them once into editable player settings.
- **No secure-hooking:** Do not call `hooksecurefunc` on DaylightUI or Blizzard frames; all integration goes through [`DaylightUI.API.For("Palettes")`](../services/daylightui-tech-service.md).

---

## 2. Glow Styles (Looks Separation vs. Appearance Themes)

Unit-frame Looks and 9-layer Presets (`PalettesLooks.lua`) keep Neon/glow separation intact, while DaylightUI's Appearance Theme API (`PalettesThemes.lua`) is permitted to register `view.AddGlowStyle` styles and set `general.buttonGlow`:

- **Excluded legacy Looks glow IDs:** `wick`, `draught`, `latch` remain retired in `PalettesLooks.lua` and `/looks`.
- **Excluded nameplate key:** Never write `Nameplates.targetLight` (and never save a `targetLight` snapshot on new Presets or `PAL2` share imports).
- **Legacy migration safety:** Legacy saved snapshots containing old `Looks:wick` / `Looks:draught` / `Looks:latch` values may only be restored during legacy cleanup, and `/looks wick` (or `draught` / `latch`) must never modify `general.buttonGlow` or `Nameplates.targetLight`.
- **Appearance Theme glows:** `PalettesThemes.lua` may register procedural button glows via `view.AddGlowStyle` (`hearth`, `scanline`, `stardust`, `caustic`, `marquee`) and assign `buttonGlow` inside `view.AddTheme` specs.

---

## 3. Forbidden & Invalid DaylightUI Keys

Never write the following keys to DaylightUI via `Override` or direct settings mutation:

| Forbidden Key / Pattern | Reason |
| :--- | :--- |
| `tab.borderColor` | Invalid key in DaylightUI; tabs inherit border treatment from the frame/shell. |
| `general.lastNames` | Forbidden global key; must never be written by Palettes. |
| `Nameplates` `tab.*` keys | Nameplates do not expose `tab.*` keys in DaylightUI. |
| `Nameplates` `shell.*` keys | Nameplates do not expose `shell.*` keys in DaylightUI. |

---

## 4. Retired & Reserved Identifiers

Do not reuse any reserved token, retired frame alias, retired light palette ID, or retired v0.4–v0.6 preset name when adding new content.

### Reserved Tokens
- `off`
- `none`
- `daylight`
- `custom`

### Retired Frame Aliases (Read-Only Migration Map)
These legacy v0.4–v0.5 frame IDs must never be re-allocated as new frame IDs; `ns.resolveFrame` and `PAL2` share parsing silently remap them to their replacements:

| Retired Frame ID | Canonical Replacement |
| :--- | :--- |
| `lintel` | `beam` |
| `sill` | `stream` |
| `stamp` | `slate` |
| `signboard` | `beam` |
| `trough` | `ledger` |

### Retired Light Palettes (Removed)
Palettes is dark-only (`group == "light"` and `windowAlpha` paths are removed). These IDs are permanently retired:
- `linen`
- `frost`
- `meadow`
- `petal`
- `bone-and-ash`
- `tidepool`

### Retired v0.4–v0.6 Preset Names
These historical preset names are retired and must not be reused:
- `Bellows`
- `Drawwell`
- `Settle`
- `After Hours`
