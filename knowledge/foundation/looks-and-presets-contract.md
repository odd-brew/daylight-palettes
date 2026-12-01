---
type: standard
title: Looks Categories, Slant Alignment & 9-Layer Preset Standard
okf_version: "0.3"
status: active
trust: human-attested
x-csdm-domain: foundation
x-csdm-entity: standard
x-owner: odd-brew
x-enforced-by: tools/palettes_check.lua
---

# Looks Categories, Slant Alignment & 9-Layer Preset Standard

This CSDM Foundation standard defines the 8 Looks categories, baseline reset requirements, cast bar height clamping, slant geometry alignment, and the 9-layer Preset schema implemented in `Palettes/PalettesLooks.lua`.

See also [`boundaries.md`](boundaries.md), [`colour-contract.md`](colour-contract.md), and [`catalog/ci-inventory.md`](../catalog/ci-inventory.md).

---

## 1. The 8 Looks Categories & `Daylight Standard` Baseline

`Palettes/PalettesLooks.lua` organizes frame geometry and skinning into **8 independent Looks categories**. Every category **must** include a `Daylight Standard` baseline entry that restores DaylightUI's native appearance for that layer:

| # | Category Key | Short Label | Full Label | Mandatory Baseline ID |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `player_target` | `Player/Target` | Player & Target | `daylight_standard` (`isDefault = true`) |
| 2 | `focus` | `Focus` | Focus | `standard` |
| 3 | `tot` | `ToT` | Target of Target | `standard` |
| 4 | `party` | `Party` | Party | `standard` |
| 5 | `raid` | `Raid` | Raid | `standard` |
| 6 | `castbars` | `Cast Bars` | Cast Bars | `standard` |
| 7 | `actionbars` | `Action Bars` | Action Bars | `standard` |
| 8 | `nameplates` | `Nameplates` | Nameplates | `standard` |

- Categories `focus` and `tot` may also provide a `match` option that mirrors the active `player_target` frame silhouette.
- Module-absent safety: if a DaylightUI sub-module (e.g., `DaylightUI_Nameplates` or `DaylightUI_ActionBars`) is not loaded, Looks writes for that scope must skip cleanly without error.

---

## 2. `partyCastbar.height <= 14` Clamping Rule

Cast Bar looks apply across all 4 castbar units (`playerCastbar`, `targetCastbar`, `focusCastbar`, `partyCastbar`). Because party frames are compact:

- **`partyCastbar.height` MUST be clamped to `<= 14`** regardless of the taller height defined for `playerCastbar`, `targetCastbar`, or `focusCastbar`.
- **`partyCastbar.barFx.flip` MUST remain `false`** even on mirrored/flipped castbar looks (such as `slosh_vial`).

---

## 3. Bar Slant & Angle Alignment Rule

When defining slanted or dual-slanted unit frames, focus/ToT frames, cast bars, or nameplates:

- **Matched slant states:** Health bars, power bars, cast bars, and name tabs (`tabSlant = "frame"` vs `"off"`) must use consistent slant states and angles (`slant`, `slantOuter`, `ownAngle`, `lean`) so adjacent bars never shear against one another.
- **Explicit `slantUnder*` clearing on dual-slanted looks:** Any look that enables opposing/dual slants (`slant = true`, `slantOuter = true`, e.g. `chevron`, `horizon`, `marquee`) **must** explicitly set `slantUnder = false` and `slantUnderOuter = false` so DaylightUI does not leave stale underside slant bevels from a previously applied look.
- **Custom lean angle:** When a look deviates from DaylightUI's default `lean = 0.21` (e.g. `lean = 0.50` on `chevron` and `horizon`), it must set `ownAngle = true`; standard-angle looks must explicitly set `ownAngle = false, lean = 0.21`.

---

## 4. 9-Layer Preset Schema (`Core` vs `Novelty`)

A Preset in `Palettes/PalettesLooks.lua` is a cohesive, one-click full-UI recipe spanning **9 layers** (1 Colour layer + all 8 Looks layers):

| Layer # | Preset Field | Target Tab / Layer |
| :-: | :--- | :--- |
| 1 | `palette` | `Colours` tab (palette ID from `PalettesColors.lua`) |
| 2 | `frame` | `Looks > Player/Target` (`player_target`) |
| 3 | `focus` | `Looks > Focus` (`focus`) |
| 4 | `tot` | `Looks > ToT` (`tot`) |
| 5 | `party` | `Looks > Party` (`party`) |
| 6 | `raid` | `Looks > Raid` (`raid`) |
| 7 | `castbars` | `Looks > Cast Bars` (`castbars`) |
| 8 | `actionbars` | `Looks > Action Bars` (`actionbars`) |
| 9 | `nameplates` | `Looks > Nameplates` (`nameplates`) |

### Required Preset Metadata
Every preset table must provide:
- `id`, `name` (must not reuse [retired v0.4–v0.6 preset names](boundaries.md#retired-v04v06-preset-names))
- `tags` (short UI badges), `bestFor`, `mood`, `rationale`
- Optional chrome accent overrides: `borderColor` (`"accent"` / `"shell"`), `shadowColor` (`"accent"` / `"black"`) — governed by [`colour-contract.md`](colour-contract.md#5-v101-border--shadow-accent-rule).

### Sub-Tab Classification (`Core` vs `Novelty`)
Presets are partitioned into two sub-tabs (`v1.0.1+`: 20 total presets):
- **`Core`** (`category` omitted or `"core"`, 12 presets): Grounded WoW: Forever full-UI presets.
- **`Novelty`** (`category = "novelty"`, 8 presets): Out-of-world, retro, and accent-rimmed showcase presets (`spitfire`, `outrun_grid`, `toxic_arcade`, `starlight_cartridge`, `dungeon_crawler`, `arcade_cabinet`, `alchemical_lab`, `midnight_terminal`).
