## Palettes v1.2.0

Upgrades Palettes' **General > Appearance > Themes** integration (`DaylightUI` 2.6.1+ / API 1.21+) into complete, multi-sensory themes built strictly on DaylightUI's public APIs — combining multi-stop gradient accents, typography, bar textures, custom window open/close motions, and procedural button glow animations while keeping DaylightUI's native slant-aware borders and soft UI sounds.

### Added
- **Full-Stack Appearance Themes (`PalettesThemes.lua`, DaylightUI API 1.9 / 1.20 / 1.21+):**
  - **8 Multi-Stop Gradient Accents (`view.AddAccent`):** Registered 3-stop accents (`c1` / `c2` / `c3`) for **Ember**, **Alliance**, **Horde**, **Tide**, **Dalaran**, **Spitfire**, **Outrun**, and **Starlight**, available both on theme cards and individually in **General > Appearance > Color > Accent color**.
  - **4 Distinct Window Motions (`view.AddWindowMotion`):** **Weighted** (heavy anvil drop from above), **Crisp** (snappy horizontal lock-in from the right), **Swoop** (wide left-to-right arcade sweep), and **Drift** (rising ethereal float with gentle sway).
  - **3 Procedural Button Glow Styles (`view.AddGlowStyle`):** **Hearth Pulse**, **Scanline Chase**, and **Stardust** (paired alongside DaylightUI's built-in **Shine** and **Breathe** glows).
  - **Typography & Surface Textures:** Each of the 8 flagship themes now pairs a curated DaylightUI font (`Fira Sans`, `Barlow Condensed`, `Russo One`, `Lato`, `Poppins`, `Chakra Petch`), text outline/shadow, and built-in bar texture (`Grain`, `Brushed`, `Silk`, `Glass`, `Slant`, `Tube`), while keeping `shellStyle = "daylight"` (so rounded corners, gradient borders, tinted shadows, and slanted unit frames/nameplates align natively) and DaylightUI's default `"soft"` UI sounds.
- **Backward Compatibility:** Every `view.Add*` call is feature-detected so older DaylightUI builds degrade cleanly, and all legacy **Plugins > Palettes** Presets, Colours, Custom editor, Looks, `PAL2` share codes, Reset, and Undo flows remain unchanged.

### Install or update
1. You need DaylightUI installed first (**v2.6.1+** recommended so each theme card previews its own border, gradient, and tint).
2. Download **Palettes-v1.2.0.zip** below.
3. Unzip it into `Interface/AddOns`, replacing your old `Palettes` folder.
4. In game, type `/reload`.

Found a bug? [Open an issue](https://github.com/odd-brew/daylight-palettes/issues/new/choose). Full details are in the [README](https://github.com/odd-brew/daylight-palettes#readme).
