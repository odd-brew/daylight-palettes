## Palettes v0.10.0

A visual and geometry upgrade adopting **DaylightUI v2.4.0–v2.5.2** features: global **Accent borders** and **Tinted shadows** toggles, **11 new Looks** showcasing dual-angled bars, wide/tall portraits, hairline/ringless portraits, and new bar animations, **2 showcase Core Presets**, and **`Style.RestColorsOf`** compatibility.

### Added
- **Global Border & Shadow Toggles (`Colours` Tab):**
  - **Accent borders** (`general.borderColor = "accent"`) and **Tinted shadows** (`general.shadowColor = "accent"`) sit right next to **Accent follows class**, managed via `DaylightUI.API` overrides with live Preview Deck updates and clean revert on **Cancel Preview**, **Reset Colours**, and **Restore Daylight**.
- **11 New Looks Across 5 Categories (58 → 69 Total):**
  - **Player/Target (10 → 12, 6×2):** **Chevron Blade** (opposing dual-slanted 30px bar, steep `0.85` lean, tall 3D portrait, `hairline` ring) and **Monolith** (wide ringless class portrait, accent rim, `molten` fill FX with mirrored target fill).
  - **Focus (6 → 8, 4×2):** **Twin Bevel** (double-slanted 22px bar, tall hairline portrait, accent rim) and **Rimless Focus** (portrait-free 20px flat bar, 1px accent rim, `cinders` pulse FX).
  - **ToT (6 → 8, 4×2):** **Mirror Wedge** (opposing-slant 18px wedge, inward-flipped fill, hairline accent rim) and **Wide Crest** (compact 22px capsule with wide ringless class card and `% HP`).
  - **Cast Bars (9 → 12, 4×3):** **Daybreak Prism** (opposing-slant 22px glass bar, `daybreak` FX, accent rim), **Pixel Arc** (sharp 20px squared tube bar, `pixelarc` FX, accent-tinted shadow), and **Liquid Slosh** (rounded 18px glass bar, `slosh` FX, inward-flipped enemy/focus casts, `partyCastbar` height clamped `<= 14px`).
  - **Nameplates (6 → 8, 4×2):** **Split Chevron** (dual-angled 164×14 plate, `slantAngle = 0.85`, `pixelblaze` cast bar FX) and **Ward Triage** (rounded 172×18 silk plate, debuff cooldown swipe, class-colored friendly levels).
- **2 Showcase Core Presets (10 → 12, 6×2 Grid):**
  - **Sunwell Prism** (*Silvermoon* + *Chevron Blade* + *Twin Bevel* + *Mirror Wedge* + *Daybreak Prism* + *Split Chevron*)
  - **Abyssal Forge** (*Abyssal* + *Monolith* + *Rimless Focus* + *Wide Crest* + *Pixel Arc* + *Ward Triage*)
- **Preview Deck Parity:** Live preview rendering for dual slants, flipped ends, `slantAngle`, **Accent borders**, and **Tinted shadows**.

### Fixed
- **`Style.RestColorsOf` Compatibility:** Snapshots `general.borderColor`, `general.borderCustom`, `general.shadowColor`, and `general.shadowCustom`, and detects external DaylightUI edits to global border/shadow colors—surfacing `(customized)` instead of silently letting DaylightUI bypass Palettes' border palette.
- **Zero-Leak Look Switching:** Expanded all `player_target` looks and every category's **Daylight Standard** look with all new geometry, portrait box, border/shadow color, and flip keys so switching looks always resets cleanly.

### Install or update
1. You need DaylightUI installed first (v2.4.5+ recommended for all new features).
2. Download **Palettes-v0.10.0.zip** below.
3. Unzip it into `Interface/AddOns`, replacing your old `Palettes` folder.
4. In game, type `/reload`.

Found a bug? [Open an issue](https://github.com/odd-brew/daylight-palettes/issues/new/choose). Full details are in the [README](https://github.com/odd-brew/daylight-palettes#readme).
