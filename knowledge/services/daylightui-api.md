---
type: reference
title: DaylightUI Upstream Integration Service
okf_version: "0.3"
status: active
trust: human-attested
x-service-owner: odd-brew
x-upstream-repo: https://github.com/dayightt/DaylightUI
x-api-namespace: DaylightUI.API.For("Palettes")
---

# DaylightUI Upstream Integration Service

This reference documents the exact integration contract between `odd-brew/daylight-palettes` (`v1.0.1+`) and upstream [`dayightt/DaylightUI`](https://github.com/dayightt/DaylightUI).

See [`standards/boundaries.md`](../standards/boundaries.md) for forbidden keys and [`WIKI_WORKFLOW.md`](../WIKI_WORKFLOW.md) for the upstream drift ingestion procedure.

---

## 1. Plugin Handle & `Override` Lifecycle

Palettes obtains a scoped plugin view via:

```lua
local view = DaylightUI.API.For("Palettes")
```

- **`view.Override(scope, path, value)`:** Applies a non-persistent session override to a DaylightUI setting (default `scope = "general"`; `InfoPanel` is used for XP and cast bar gradient flags).
  - Overrides are **never** written into DaylightUI's saved database; releasing the handle via `DaylightUI.API.Off(handle)`, logging out, or the player manually editing the setting restores the player's own value.
  - One plugin may own a given setting at a time.
- **`DaylightUI.NotifyStyleChanged()`:** Called after chrome border/shadow or color overrides change so DaylightUI repaints affected shells.
- **No `hooksecurefunc`:** Palettes never hooks DaylightUI internals or Blizzard secure frames.

---

## 2. Batched Frame Writes (`DaylightUI.Batch`)

Every multi-key Looks write in `Palettes/PalettesLooks.lua` runs inside:

```lua
DaylightUI.Batch(fn)
```

Batching ensures all unit frame, cast bar, action bar, and nameplate settings for a Look or 9-layer Preset are applied atomically so DaylightUI repaints frames **once** rather than once per key.

---

## 3. `Style.RestColorsOf` Compatibility

Upstream `DaylightUI/Style.lua` resolves resting border, band, and shadow colors through `Style.RestColorsOf(look, heavy)`:

- Reads `look.borderColor` / `look.borderCustom` and `look.shadowColor` / `look.shadowCustom` (defaulting to `Style.BORDER`, `Style.BAND`, and black when unset).
- Palettes stays compatible with `Style.RestColorsOf` by writing only valid DaylightUI tokens:
  - Global chrome overrides (`syncBorderShadow` in `Palettes/Palettes.lua`): `general.borderColor` (`"accent"` / `"shell"` or released) and `general.shadowColor` (`"accent"` / `"black"` or released).
  - Unit-frame shell overrides (`Palettes/PalettesLooks.lua`): `shell.borderColor` (`"shell"` / `"accent"`) and `shell.shadowColor` (`"black"` / `"accent"`).
- Never write invalid keys (`tab.borderColor`, `general.lastNames`, or `Nameplates` `tab.*` / `shell.*`).

---

## 4. Snapshot & Release Behavior (`Reset`, `Restore Daylight`, `Undo`)

Palettes maintains clean, reversible state across all user reset and undo paths:

| Action | Handler | Scope & Behavior |
| :--- | :--- | :--- |
| **Reset Colours** | `ns.restoreColoursOnly` | Releases colour overrides, restores `barSnap` XP/cast gradient stops, and leaves user Looks and `Nameplates.targetLight` untouched. |
| **Reset Looks** | `ns.restoreLooksOnly` | Restores the player's pre-Palettes frame/look snapshot without touching active colours or `Nameplates.targetLight` (unless restoring a legacy v0.4.2 glow snapshot). |
| **Restore Daylight** | `ns.restoreDaylightFull` | Full reset across Colours and Looks; releases all `Palettes` API overrides and restores saved snapshots. |
| **Undo** | `ns.undoPalette` | Single-step rollback (`ns.captureUndo` -> `ns.applyUndoShot`) sitting beside Reset; steps back to the immediately preceding palette/look state rather than resetting to Daylight defaults. |

---

## 5. Combat Lockdown Queuing (`PLAYER_REGEN_ENABLED`)

World of Warcraft blocks protected frame mutations during combat lockdown:

- When a palette, look, preset, or `PAL2` share code is applied during combat, Palettes queues the pending change and displays `"Applies when combat ends."`.
- `Palettes/Palettes.lua` registers `PLAYER_REGEN_ENABLED` on its event frame and flushes the queued write as soon as combat ends, preserving undo history cleanly.
