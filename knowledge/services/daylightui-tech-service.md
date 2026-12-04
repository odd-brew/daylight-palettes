---
type: reference
title: DaylightUI Upstream Technical Service
okf_version: "0.3"
status: active
trust: agent-drafted
x-csdm-domain: manage-technical-services
x-csdm-entity: technical-service
x-owner: odd-brew
x-upstream-repo: https://github.com/dayightt/DaylightUI
x-min-version: "2.4.5"
x-api-namespace: DaylightUI.API.For("Palettes")
---

# DaylightUI Upstream Technical Service

This CSDM Manage Technical Services document defines the upstream technical dependency on [`dayightt/DaylightUI`](https://github.com/dayightt/DaylightUI) (strictly read-only reference; never modified by `odd-brew/daylight-palettes`).

See [`foundation/boundaries.md`](../foundation/boundaries.md) for forbidden keys and [`WIKI_WORKFLOW.md`](../WIKI_WORKFLOW.md) for the CSDM blast-radius ingestion procedure.

---

## 1. Plugin Handle & `Override` Lifecycle

Palettes acquires its scoped API view via:

```lua
local view = DaylightUI.API.For("Palettes")
```

- **`view.Override(scope, path, value)` / `view.Override(scope, map)` (API 1.23+ / DaylightUI 2.6.2+):** Applies a non-persistent session override to a DaylightUI setting (`scope = "general"` by default; `"InfoPanel"` and `"UnitFrames"` for XP/cast bar gradients and live Look previews).
  - Never mutates DaylightUI's saved database; releasing via `DaylightUI.API.Off(handle)`, logging out, or user edits cleanly restores the player's own value (with crash-safe restoration and pre-login queueing on API 1.23+).
  - On API `1.23+`, Palettes passes batch maps (`{ [path] = value, ... }`) including color tables (`xp.customGradient.c1/c2`, `xp.bankedColor`, `xp.restedColor`, `casts.customGradient.c1..c3`) under one handle per scope for both XP/cast bar gradients (`Palettes/Palettes.lua`) and live Look previews (`Palettes/PalettesLooks.lua`), falling back cleanly to `barSnap` and individual `Override` calls on older DaylightUI builds.
  - One plugin owns a given setting at a time.
- **`DaylightUI.NotifyStyleChanged()`:** Triggered after chrome border/shadow or color changes so DaylightUI repaints affected shells.
- **Full-Stack Appearance Themes (`Palettes/PalettesThemes.lua`, DaylightUI API 1.8 / 1.9 / 1.20 / 1.21 / 1.23+):** Guarded via `if type(view.AddTheme) == "function" and type(ns.registerAppearanceThemes) == "function"` so Palettes registers companion building blocks (`view.AddAccent` 20 3-stop gradients, `view.AddWindowMotion` 5 animations, `view.AddGlowStyle` 5 procedural button glows, `view.AddFrameStyle` 7 native unit-frame styles derived from `PalettesLooks.lua`: `crest`, `beam`, `ledger`, `monolith`, `flagon`, `channel`, `slate`) and 20 Appearance Themes matching all 20 Palettes Presets 1-to-1 (**12 Core**: Hearthnight, Harvestide, Tidemark, Old Road, Vigil, Snug, Bastion Line, Dalaran Arcanum, Verdant Canopy, Blackrock Ledger, Sunwell Prism, Abyssal Forge; **8 Novelty**: Spitfire, Synthwave, Toxic Arcade, Starlight Cartridge, Dungeon Crawler, Arcade Cabinet, Alchemical Lab, Midnight Terminal) in **General > Appearance > Themes** across valid `THEME_KEYS` (colours, bar textures, window motion, button glow, borders/shadows/opacity, omitting `font` to preserve DaylightUI's default/player font), while keeping `shellStyle = "daylight"` (for native rounded corners, gradient/accent borders, and slanted unit-frame/nameplate alignment) and DaylightUI's default `"soft"` sounds, and degrading cleanly on older DaylightUI builds. When a Palettes Appearance Theme accent (`<plugin>:<accentKey>`) is active without a Palettes tab colour, `syncAppearanceThemeBars()` automatically pairs it with the preset's XP bar, optional cast bar gradient, and full Player + Target `PalettesLooks.lua` Look (`ns.lookOverrideMap`) via a single API 1.23+ batch `Override`, releasing them cleanly when switching back to Daylight or another accent.
- **No `hooksecurefunc`:** All runtime interaction uses DaylightUI's public API surface.

---

## 2. Batched Frame Writes (`DaylightUI.Batch`)

Every multi-key Looks write in `Palettes/PalettesLooks.lua` runs inside:

```lua
DaylightUI.Batch(fn)
```

Batching ensures all unit frame, cast bar, action bar, and nameplate settings for a Look or 9-layer Preset apply atomically with a single repaint pass.

---

## 3. `Style.RestColorsOf` Compatibility

Upstream `DaylightUI/Style.lua` resolves resting border, band, and shadow colors via `Style.RestColorsOf(look, heavy)`:

- Reads `look.borderColor` / `look.borderCustom` and `look.shadowColor` / `look.shadowCustom`.
- Palettes writes only valid DaylightUI tokens:
  - Global chrome (`syncBorderShadow` in `Palettes/Palettes.lua`): `general.borderColor` (`"accent"` / `"shell"` or released) and `general.shadowColor` (`"accent"` / `"black"` or released).
  - Unit-frame shells (`Palettes/PalettesLooks.lua`): `shell.borderColor` (`"shell"` / `"accent"`) and `shell.shadowColor` (`"black"` / `"accent"`).
- Never write invalid keys (`tab.borderColor`, `general.lastNames`, or `Nameplates` `tab.*` / `shell.*`).

---

## 4. Upstream Modules Targeted

| Upstream Module | Scope / Surface Used by Palettes | Notes |
| :--- | :--- | :--- |
| **`DaylightUI_UnitFrames`** | `player`, `target`, `focus`, `tot`, `party`, `raid`, `playerCastbar`, `targetCastbar`, `focusCastbar`, `partyCastbar` | Slant geometry, portraits, borders, shadows, `barFx`, and `partyCastbar.height <= 14` clamping. |
| **`DaylightUI_Nameplates`** | Nameplate bar geometry and look keys | Must skip cleanly if module is absent; never write `targetLight`, `tab.*`, or `shell.*`. |
| **`DaylightUI_ActionBars`** | Button shapes, borders, and chrome styling | Must skip cleanly if module is absent; never write Neon glow keys (`buttonGlow`). |
| **`DaylightUI_InfoPanel` (`InfoPanel`)** | `xp.customGradient`, `xp.bankedColor`, `xp.restedColor`, `xp.gradient`, `xp.color`, `casts.customGradient`, `casts.fill` | Snapshotted into `barSnap` before override and restored cleanly on Reset / Restore Daylight. |

---

## 5. Snapshot & Release Lifecycle

| Action | Handler | Behavior |
| :--- | :--- | :--- |
| **Reset Colours** | `ns.restoreColoursOnly` | Releases colour overrides and restores `barSnap` XP/cast gradient stops; leaves Looks and `Nameplates.targetLight` untouched. |
| **Reset Looks** | `ns.restoreLooksOnly` | Restores the player's pre-Palettes frame/look snapshot without touching active colours or `Nameplates.targetLight`. |
| **Restore Daylight** | `ns.restoreDaylightFull` | Releases all `Palettes` API overrides and restores all saved snapshots across Colours and Looks. |
| **Undo** | `ns.undoPalette` | Single-step rollback (`ns.captureUndo` → `ns.applyUndoShot`) to the immediately preceding state. |
