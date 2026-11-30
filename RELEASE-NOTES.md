## Palettes v0.9.5

A UX polish release adding **inline-named My Presets**, full **Recipe pane sync**, **`(customized)` external DaylightUI edit detection**, and **custom override capture** inside `+ Save Current`.

### Added
- **Named My Presets (Inline Save & Rename):**
  - Clicking `+ Save Current` on an empty **My Presets** slot opens a compact inline input box pre-filled with a smart default name (e.g., `Hearthnight 1`, `Snug 1`, or `Custom 1`) where `Enter` saves and `Esc` cancels.
  - Existing **My Presets** slots can be renamed anytime via double-click or the subtle `Aa` rename button next to `×`.
- **Recipe Pane Sync for My Presets:**
  - Selecting or applying a **My Presets** slot updates the Recipe pane header to `[Slot Name] Recipe`, shows a concise auto-generated summary of its layers, and populates all 9 cells in the 3×3 Recipe grid (Colour + 8 Looks layers).
- **Detect & Label `(customized)` External DaylightUI Edits:**
  - Applying a Preset, My Preset, or Look records an applied fingerprint of the exact values written for Palettes-owned keys across all 8 Looks layers (strictly excluding frame anchors/positions, class/combat/reaction colors, `textOutline`, and `textShadow`).
  - When the Palettes panel opens or DaylightUI settings change externally, modified layers are detected automatically—appending `(customized)` to the active Preset/Recipe header, noting which layers were modified in DaylightUI, labeling diverged base looks as `[Look Name] (customized)` on the **Looks** sub-tabs, and offering a compact `Re-apply [Preset]` link to reset back to clean values.
- **Capture Custom DaylightUI Edits in `+ Save Current`:**
  - Saving a **My Presets** slot captures both the 9 base layer IDs and any live overrides on Palettes-owned keys (never capturing frame positions/anchors or combat/class colors).
  - Overridden layers are labeled `[Look Name] (customized)` in that saved preset's 3×3 Recipe grid, and previewing or applying the slot restores both base layers and saved overrides through the standard snapshot and combat-lockdown queue pipeline.

### Fixed
- **Seamless upgrade for existing profiles:** Installing v0.9.5 never modifies existing DaylightUI settings when no fingerprint is stored yet, and pre-v0.9.5 customized Player/Target looks (such as **Flagon**) resolve accurately as `[Look] (customized)` instead of falling back to **Beam**.

### Install or update
1. You need DaylightUI installed first.
2. Download **Palettes-v0.9.5.zip** below.
3. Unzip it into `Interface/AddOns`, replacing your old `Palettes` folder.
4. In game, type `/reload`.

Found a bug? [Open an issue](https://github.com/odd-brew/daylight-palettes/issues/new/choose). Full details are in the [README](https://github.com/odd-brew/daylight-palettes#readme).
