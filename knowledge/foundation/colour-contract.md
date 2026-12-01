---
type: standard
title: Colour Palette Data Model, WCAG Floors & XP Bar Standard
okf_version: "0.3"
status: active
trust: human-attested
x-csdm-domain: foundation
x-csdm-entity: standard
x-owner: odd-brew
x-enforced-by: tools/palettes_check.lua
x-constraints:
  max_lightness_lstar: 28
  min_contrast_text_bg: 6.6
  min_contrast_surface_text: 4.5
  min_contrast_accent_off: 3.0
---

# Colour Palette Data Model, WCAG Floors & XP Bar Standard

This CSDM Foundation standard specifies the data model, perceptual lightness cap, WCAG contrast requirements, XP/cast bar gradient rules, and v1.0.1+ border/shadow accent precedence for `Palettes/PalettesColors.lua` and `Palettes/Palettes.lua`.

See also [`boundaries.md`](boundaries.md), [`looks-and-presets-contract.md`](looks-and-presets-contract.md), and [`catalog/ci-inventory.md`](../catalog/ci-inventory.md).

---

## 1. Built-In Palette Inventory & `sheet()` Data Model

Palettes ships **53 dark palettes** organized into 3 groups (`ns.groups`):
- `dark` (`Dark`): 28 palettes
- `class` (`Class themes`): 9 palettes (cosmetic chrome palettes; they do **not** alter combat class colors)
- `realm` (`Realm themes`): 16 palettes

### Required `sheet()` Fields

Every palette registered via `sheet()` in `Palettes/PalettesColors.lua` must define:

| Category | Required Fields | Notes |
| :--- | :--- | :--- |
| **Metadata** | `id`, `name`, `group`, `mood` | `id` must be lowercase kebab-case and not collide with [retired/reserved tokens](boundaries.md#4-retired--reserved-identifiers). |
| **Surfaces** | `window`, `background`, `border`, `band`, `bandLit` | Dark surfaces only; no `windowAlpha`, `tip`, or `chatPlate`. |
| **Accent Stops** | `c1`, `c2`, `c3` | `c1` and `c3` are decorative gradient ends (never text or hairline borders). `c2` is the primary visible highlight/accent. |
| **Text Inks** | `title`, `text`, `label`, `off` | In `Palettes/Palettes.lua`, `value` is always mapped equal to `title` (`title == value`). Never define `good`, `warn`, `bad`, `damage`, or `money`. |

`sheet()` automatically derives secondary surface roles from the core surface tokens:
- `sidebar`, `list` <- `window`
- `stage`, `fillBottom` <- `background`
- `card`, `control`, `track`, `fillTop`, `buttonBand` <- `band`
- `cardEdge`, `cardLit`, `controlHover`, `buttonBandMain`, `controlBorder`, `rowHover` <- `bandLit`
- `buttonBandOff`, `disabledBorder`, `emptyBorder` <- `border`

---

## 2. Perceptual Lightness Cap & WCAG Contrast Floors

All numeric thresholds below are enforced by `tools/palettes_check.lua` and mirrored in this document's `x-constraints` frontmatter (verified by `tools/okf_check.lua`):

| Constraint | Floor / Cap | Scope |
| :--- | :--- | :--- |
| **Max base lightness (`L*`)** | `<= 28` | Custom palette base lightness slider (`L* / 28` cap; `ns.customBaseL` must not exceed `28.1`). |
| **Body text on background** | `>= 6.6:1` | `ns.ratio(p.text, p.background) >= 6.6` (and custom palette damaged-state recovery floor). |
| **Primary inks on surfaces** | `>= 4.5:1` | `title`, `text`, and `label` must each clear `4.5:1` on both `background` and `band`. |
| **Accent & dim text on surfaces** | `>= 3.0:1` | `c2` and `off` must each clear `3.0:1` on both `background` and `band`. |
| **Selected-row accent wash** | `>= 4.5:1` | `ns.accentWash(accent, window, inks)` blends raw `c2` toward `window` until a light ink clears `4.5:1`; raw `c2` stays on a thin left edge only. |

---

## 3. Universal 3-Colour Split XP Bar Rule

Every palette automatically receives a 3-colour split XP bar definition inside `add(p)` in `Palettes/PalettesColors.lua`:

```lua
p.xpColors = { xp = p.c1, banked = p.c2, rested = p.c3 }
```

- **Default mapping:** `xp = c1`, `banked = c2`, `rested = c3`.
- **Explicit `xpColors` overrides:** High-contrast or novelty palettes (such as `spitfire` and `outrun`) may specify an explicit `xpColors = { xp = C(...), banked = C(...), rested = C(...) }` table.
- **Class-accent fallback:** When the user enables *Accent follows class* (`map.c2 ~= p.c2`), `syncBarGradients` falls back to `{ xp = map.c1, banked = map.c2, rested = map.c3 }` so the XP bar tracks the active class accent.
- **DaylightUI writes:** Applied to `InfoPanel` (`xp.customGradient`, `xp.bankedColor`, `xp.restedColor`) with `xp.gradient = false`, `xp.customGradient.count = 2`, `xp.color = "custom"`, and snapshotted for clean restoration.

---

## 4. Optional `castGradient`

Palettes (such as `spitfire`, `outrun`, `mutagen`, `starlight`, `brazier`, `marquee`, `alembic`, `console`) may declare an optional 3-stop `castGradient`:

```lua
castGradient = { C("#RRGGBB"), C("#RRGGBB"), C("#RRGGBB") }
```

When present, `syncBarGradients` snapshots and overrides DaylightUI's `InfoPanel` cast gradient stops and releases them cleanly on palette change or restore.

---

## 5. v1.0.1+ Border & Shadow Accent Rule

Palettes supports accent-tinted chrome borders (`general.borderColor`) and drop shadows (`general.shadowColor`) via DaylightUI's `Style.RestColorsOf` contract:

- **Defaults:** `"shell"` for `borderColor` (`accentBorders = false`) and `"black"` for `shadowColor` (`tintedShadows = false`).
- **Opt-in values:** `borderColor = "accent"` (`accentBorders = true`) and `shadowColor = "accent"` (`tintedShadows = true`).
- **Resolution precedence (`ns.activeChromeToggles()` in `Palettes/Palettes.lua`):**
  1. Saved baseline (`savedChromeToggles()`).
  2. Active Preset spec (`ns.themeChromeSpec(baseTheme)`).
  3. Active Palette spec (`ns.paletteChromeSpec(palette)`), overriding the preset when explicitly specified as a boolean or `"accent"` / `"shell"` / `"black"`.
  4. **User manual checkbox** (`ns.staged.accentBorders` / `ns.staged.tintedShadows`), which always wins when toggled by the player.
