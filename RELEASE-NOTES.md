## Palettes v1.1.0

Brings 8 curated flagship Palettes themes directly into DaylightUI 1.21+'s **General > Appearance > Themes** row (`my.AddTheme`) while keeping full UI recolouring, 3-stop gradients, XP/cast bar splits, and 9-layer frame presets in **Plugins > Palettes**.

### Added
- **8 Flagship Themes in General > Appearance > Themes (DaylightUI API 1.21+):**
  - **Core (dark shell borders & black shadows):** **Ember**, **Alliance**, **Horde**, **Tide**, and **Dalaran**.
  - **Novelty (accent borders & tinted shadows):** **Spitfire**, **Outrun**, and **Starlight**.
  - Uses single-colour accents and strictly whitelisted General Look keys only (never touching fonts, text outline/shadow, window opacity, button glow, or frame layouts), and loads cleanly as a no-op on older DaylightUI builds.

### Fixed
- **Clean Theme Card Interop:** Clicking a theme card in **General > Appearance > Themes** while a Palettes colour or preset is active cleanly lifts Palettes without conflicting with overrides or breaking `Reset Colours`, `Restore Daylight`, or `Undo`.

### Install or update
1. You need DaylightUI installed first (v2.5.6+ / API 1.21+ recommended for General > Appearance > Themes).
2. Download **Palettes-v1.1.0.zip** below.
3. Unzip it into `Interface/AddOns`, replacing your old `Palettes` folder.
4. In game, type `/reload`.

Found a bug? [Open an issue](https://github.com/odd-brew/daylight-palettes/issues/new/choose). Full details are in the [README](https://github.com/odd-brew/daylight-palettes#readme).
