## Palettes v1.0.0

A milestone **1.0** release introducing **Core & Novelty Presets sub-tabs**, **8 brand-new Dark palettes** (53 total), **16 new Looks** (85 total), **8 Novelty Presets** showcasing DaylightUI v2.4.5+ accent borders and tinted shadows, the **universal 3-colour XP bar split**, and unified **Bar Slant & Angle Alignment** across every frame cluster.

### Added
- **Core & Novelty Presets Sub-Tabs (`Presets` Tab):**
  - **Core** (default, 6×2 grid) keeps all 12 grounded *WoW: Forever* presets front and center.
  - **Novelty** (4×2 grid) showcases 8 bold, stylistic, accent-rimmed presets: **Spitfire**, **Synthwave**, **Toxic Arcade**, **Starlight Cartridge**, **Dungeon Crawler**, **Arcade Cabinet**, **Alchemical Lab**, and **Midnight Terminal**.
  - Switching sub-tabs keeps **Preset Recipe** and **My Presets** anchored below without touching staged or applied settings.
- **8 New Dark Palettes (20 → 28 Dark, 45 → 53 Total):**
  - **Spitfire**, **Outrun**, **Mutagen**, **Starlight**, **Brazier**, **Marquee**, **Alembic**, and **Console** — all dark-only (`L* <= 28`), WCAG-verified, combat-color immune, with precomputed 3:1 class chrome shades across all 13 classes and matching 3-stop `castGradient` fills.
- **Universal 3-Colour Solid XP Bar Split:** Every palette now applies a clean 3-colour XP bar split (`xp = c1`, `banked = c2`, `rested = c3`) with full restore on `/palettes off`.
- **16 New Looks Across 3 Categories (69 → 85 Total):**
  - **Player/Target (12 → 20):** **Hot-Rod Flame**, **Horizon Grid**, **Bio-Tank**, **Starlight Ribbon**, **Brazier**, **Marquee**, **Alembic**, and **Console**.
  - **Cast Bars (12 → 19, `partyCastbar` height clamped `<= 14px`):** **Exhaust Flare**, **Laser Prism**, **Acid Slosh**, **Torch Arc**, **Coin Beam**, **Flask Slosh**, and **Scanline Bar**.
  - **Nameplates (8 → 9):** **Crypt Plate**.

### Fixed
- **Bar Slant & Angle Alignment:** Aligned slant, angle direction, and lean across player/target health & power bars, focus, ToT, cast bars, swing/resource bars, and nameplates so dual-slanted frames and hung cast bars form clean unbroken diagonals with zero sawtooth/chevron artifacts.
- **Clean Accent Border & Shadow Release:** Switching from a Novelty preset back to a Core preset (or toggling off **Accent borders** / **Tinted shadows**) cleanly releases `general.borderColor` / `general.shadowColor` overrides so Core presets keep their original borders.
- **Looks Grid Overflow & Dynamic Container Height:** Categories with 9+ options now use a 3-column grid at `w >= 600` and dynamically size the Looks container height to fit the tallest category without cards extending below the frame.
- **Live Cast Bar Preview:** Staging a preset in Player & Target preview mode now updates both Player and Target cast bars live.

### Install or update
1. You need DaylightUI installed first (v2.4.5+ recommended for all new features).
2. Download **Palettes-v1.0.0.zip** below.
3. Unzip it into `Interface/AddOns`, replacing your old `Palettes` folder.
4. In game, type `/reload`.

Found a bug? [Open an issue](https://github.com/odd-brew/daylight-palettes/issues/new/choose). Full details are in the [README](https://github.com/odd-brew/daylight-palettes#readme).
