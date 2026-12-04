# Changelog

## [1.2.0] - 2026-12-03

### Added
- **Full-Stack DaylightUI Appearance Themes (`Palettes/PalettesThemes.lua`, API 1.9 / 1.20 / 1.21+):** Expanded the 8 curated flagship themes in **General > Appearance > Themes** (**Ember**, **Alliance**, **Horde**, **Tide**, **Dalaran**, **Spitfire**, **Outrun**, **Starlight**) beyond colours and borders using strictly public DaylightUI APIs:
  - **8 Multi-Stop Gradient Accents (`view.AddAccent`):** 3-stop accents derived from each palette's `c1`/`c2`/`c3` stops, enabling rich gradient theme cards and sweeping `gradientBorder` window frames on Dalaran, Spitfire, Outrun, and Starlight.
  - **4 Distinct Window Motions (`view.AddWindowMotion`):** **Weighted** (heavy drop from above with settle), **Crisp** (snappy horizontal lock-in from the right), **Swoop** (wide banked sweep from the left, exiting right), and **Drift** (rising float with gentle sway, dissolving upward).
  - **3 Procedural Button Glow Styles (`view.AddGlowStyle`):** **Hearth Pulse**, **Scanline Chase**, and **Stardust** (plus built-in **Shine** and **Breathe**).
  - **Curated Typography & Bar Textures:** Paired built-in DaylightUI fonts (`fira`, `barlow`, `russo`, `lato`, `poppins`, `chakra`), text outline/shadow, bar textures (`grain`, `brushed`, `silk`, `glass`, `slant`, `tube`), and window/border/shadow opacities.
- **Native Chrome & Default Audio Compatibility:** Explicitly keeps `shellStyle = "daylight"` (preserving DaylightUI's native rounded corners, accent/gradient borders, tinted shadows, and slanted unit-frame/nameplate alignment) and DaylightUI's default `"soft"` UI sounds, with dynamic `view.name` key prefixing for isolated `Palettes (Test)` installs and feature-detected graceful degradation on older DaylightUI builds.

## [1.1.0] - 2026-12-01

### Added
- **DaylightUI 1.21+ General > Appearance > Themes (`my.AddTheme`):** Registered 8 curated flagship Palettes themes directly in DaylightUI's **General > Appearance > Themes** showcase row (guarded behind `if type(view.AddTheme) == "function"` for backward compatibility with older DaylightUI builds):
  - **5 Core themes** (`borderColor = "shell"`, `shadowColor = "black"`): **Ember**, **Alliance**, **Horde**, **Tide**, and **Dalaran**.
  - **3 Novelty themes** (`borderColor = "accent"`, `shadowColor = "accent"`): **Spitfire**, **Outrun**, and **Starlight**.
  - Uses single-colour custom accents (`accent = "custom"`, `accentColor = c2`) and strictly whitelisted General Look keys only (never modifying typography, opacity, glow, or frame/layout keys), with a clear tooltip note pointing players to **Plugins > Palettes** for full UI recolouring, gradients, XP/cast bar colours, and frame looks.

### Fixed
- **Appearance Theme Interop (`Palettes.lua`):** Hardened `lift()` and `onSettingRun()` so clicking any card in **General > Appearance > Themes** while a Palettes colour or preset is active cleanly lifts Palettes, forgets stale override handles, clears `accentBorders` / `tintedShadows` flags, and preserves `Reset Colours`, `Restore Daylight`, and `Undo` safety.

## [1.0.1] - 2026-11-30

### Changed
- **Spec-Driven Accent Borders & Tinted Shadows (`Palettes.lua`, `PalettesLooks.lua`):** All 12 **Core** presets keep **Accent borders** and **Tinted shadows** off (`false`), while all 8 **Novelty** presets turn them on (`true`). Added `ns.paletteChromeSpec()` and `ns.themeChromeSpec()` so any future colour palette or preset can independently opt **Accent borders** (`accentBorders = true|false` / `borderColor = "accent"|"shell"`) and **Tinted shadows** (`tintedShadows = true|false` / `shadowColor = "accent"|"black"`) on or off per its spec, with live staging preview and full user toggle override for custom setups.

## [1.0.0] - 2026-11-30

### Added
- **Core & Novelty Presets Sub-Tabs (`Presets` Tab):** Split the Presets tab into a single-row **Core** (default, 12 grounded *WoW: Forever* presets in a 6×2 grid) and **Novelty** (8 stylistic/retro accent-rimmed showcase presets in a 4×2 grid) sub-tab bar while keeping the shared **Preset Recipe** card and **My Presets** slots anchored below. Switching sub-tabs swaps only the visible preset cards without mutating staged or applied settings.
- **8 Brand-New Dark Colour Palettes (20 → 28 Dark, 45 → 53 Total):**
  - **Spitfire**, **Outrun**, **Mutagen**, **Starlight**, **Brazier**, **Marquee**, **Alembic**, and **Console** — all dark-only (`L* <= 28`), WCAG-verified across both `background` and `band` surfaces, combat-color immune, with precomputed 3:1 class chrome shades across all 13 classes and matching 3-stop `castGradient` fills.
- **Universal 3-Colour Solid XP Bar Split:** Every palette now drives a crisp 3-colour XP bar split (`xp = c1`, `banked = c2`, `rested = c3`, with Spitfire's `#FFF7EB` flame-white rested accent) with clean restore on `/palettes off`.
- **16 New Looks Across 3 Categories (69 → 85 Total):**
  - **Player/Target (12 → 20):** **Hot-Rod Flame**, **Horizon Grid**, **Bio-Tank**, **Starlight Ribbon**, **Brazier**, **Marquee**, **Alembic**, and **Console**.
  - **Cast Bars (12 → 19, `partyCastbar` height clamped `<= 14px`):** **Exhaust Flare**, **Laser Prism**, **Acid Slosh**, **Torch Arc**, **Coin Beam**, **Flask Slosh**, **Scanline Bar**, plus an updated **Pixel Arc** (`silk` texture, rounded `8px` corners, Core-compatible `shell` border / `black` shadow).
  - **Nameplates (8 → 9):** **Crypt Plate** (unslanted 156×12 dungeon plate with matte fill and accent-rimmed preview).
- **8 Novelty Presets (`borderColor = "accent"`, `shadowColor = "accent"`):** **Spitfire**, **Synthwave**, **Toxic Arcade**, **Starlight Cartridge**, **Dungeon Crawler**, **Arcade Cabinet**, **Alchemical Lab**, and **Midnight Terminal** — all showcasing DaylightUI v2.4.5+ accent borders and tinted shadows with live Preview Deck staging.

### Fixed
- **Bar Slant & Angle Alignment:** Enforced unified slant, angle direction, and lean across player/target health, power, focus, ToT, cast bars, swing/druid/combo bars, and nameplates (`slantUnder = false`, `lean = 0.50` on dual-slanted unit frames/nameplates; `ownAngle = false`, `lean = 0.21` on hung cast bars so they inherit the parent frame slope cleanly; `tab.slant = "off"` on flat frames).
- **Core Preset Border & Shadow Override Release:** Reverted Core looks to `shell` borders and `black` shadows and released `general.borderColor` / `general.shadowColor` overrides cleanly when switching from Novelty presets back to Core presets or turning accent borders / tinted shadows off.
- **Looks Grid Overflow & Dynamic Height:** Automatically switches Looks categories with 9+ options (`Player/Target`, `Cast Bars`, `Action Bars`, `Nameplates`) to a 3-column grid at `w >= 600` and computes the Looks container height dynamically from the tallest category so cards never extend below the window frame.
- **Live Preset Preview Cast Bars:** Previewing presets in Player & Target mode now updates both `playerCastbar` and `targetCastbar` live before applying.

## [0.10.0] - 2026-11-30

### Added
- **DaylightUI v2.4.5 Global Border & Shadow Toggles:** Added opt-in **Accent borders** (`general.borderColor = "accent"`) and **Tinted shadows** (`general.shadowColor = "accent"`) checkboxes on the **Colours** tab right next to **Accent follows class**, backed by `DaylightUI.API.For("Palettes").Override(...)` with live staging, immediate Preview Deck updates, and clean revert on `Cancel Preview`, `Reset Colours`, and `Restore Daylight`.
- **11 New Looks Across 5 Categories (58 → 69 Total):**
  - **Player/Target (10 → 12, 6×2):** **Chevron Blade** (opposing dual-slanted 30px bar, `lean = 0.85`, tall 3D portrait, `hairline` ring) and **Monolith** (wide ringless class portrait, accent rim, `molten` health FX with target-only `barFx.health.flip = true`).
  - **Focus (6 → 8, 4×2):** **Twin Bevel** (double-slanted 22px bar, tall hairline portrait, accent rim) and **Rimless Focus** (portrait-free 20px flat bar, 1px accent rim, `cinders` FX).
  - **ToT (6 → 8, 4×2):** **Mirror Wedge** (opposing-slant 18px wedge, inward-flipped fill, hairline accent rim) and **Wide Crest** (compact 22px capsule with wide ringless class card and `% HP`).
  - **Cast Bars (9 → 12, 4×3):** **Daybreak Prism** (opposing-slant 22px glass bar, `daybreak` FX, accent rim), **Pixel Arc** (sharp 20px squared tube bar, `pixelarc` FX, accent-tinted shadow), and **Liquid Slosh** (rounded 18px glass bar, `slosh` FX, inward-flipped enemy/focus casts, keeping `partyCastbar` height clamped `<= 14px`).
  - **Nameplates (6 → 8, 4×2):** **Split Chevron** (dual-angled 164×14 plate, `slantAngle = 0.85`, `pixelblaze` cast bar FX) and **Ward Triage** (rounded 172×18 silk plate, `debuffSwipe = true`, class-colored friendly level text).
- **2 Showcase Core Presets & 6×2 Grid (10 → 12 Total):** Added **Sunwell Prism** (`sunspire` + Chevron Blade + Twin Bevel + Mirror Wedge + Daybreak Prism + Split Chevron) and **Abyssal Forge** (`abyssal` + Monolith + Rimless Focus + Wide Crest + Pixel Arc + Ward Triage).
- **Preview Deck Parity:** Updated the Preview Deck header, Action Bars slots, and Nameplates fallback renderer to reflect dual-end slants, flipped ends, `slantAngle`, **Accent borders**, and **Tinted shadows** live before applying.

### Fixed
- **`Style.RestColorsOf` Compatibility & External Edit Detection:** Snapshots `general.borderColor`, `general.borderCustom`, `general.shadowColor`, and `general.shadowCustom`, and detects external DaylightUI edits to global border/shadow colors—surfacing `(customized)` instead of silently letting `Style.RestColorsOf` bypass Palettes' border palette.
- **Zero-Leak Geometry & FX Switching:** Expanded all `player_target` looks and every category's `Daylight Standard` look with `slantOuter`, `slantUnder`, `slantUnderOuter`, `ownAngle`, `lean`, `portraitBox`, `shell.borderColor`, `shell.shadowColor`, and `barFx.health.flip` so switching looks never leaves stale settings behind.

## [0.9.5] - 2026-11-29

### Added
- **Named My Presets (Inline Save & Rename):** Clicking `+ Save Current` on an empty **My Presets** slot now opens a compact inline input pre-filled with a smart default name (e.g., `Hearthnight 1`, `Snug 1`, or `Custom 1`) where `Enter` saves and `Esc` cancels. Existing slots can be renamed anytime via double-click or the subtle `Aa` rename button next to `×`.
- **Recipe Pane Sync for My Presets:** Selecting or applying a **My Presets** slot updates the Recipe pane header to `[Slot Name] Recipe`, shows a concise auto-generated summary of its layers, and populates all 9 cells in the 3×3 Recipe grid.
- **External DaylightUI Edit Detection (`(customized)`):** Applying any Preset, My Preset, or Look records a fingerprint of the exact values written for Palettes-owned keys across all 8 Looks layers (strictly excluding frame positions/anchors, class/combat/reaction colors, `textOutline`, and `textShadow`). External DaylightUI edits are detected on panel open and live `SettingChanged` events, appending `(customized)` to the active Preset/Recipe header and diverged Looks cards, listing modified layers, and offering a compact `Re-apply [Preset]` link to reset cleanly.
- **Capture Live Custom Overrides in `+ Save Current`:** Saving a **My Presets** slot captures both the 9 base layer IDs and any live overrides on Palettes-owned keys, marks overridden layers as `[Look Name] (customized)` in the 3×3 Recipe grid, and restores both base layers and custom overrides through the standard preview, snapshot, and combat-lockdown queue pipeline.

### Fixed
- **Pre-v0.9.5 customized Player/Target looks:** Upgrading without an existing `appliedFingerprint` no longer modifies any live settings or falls back to `Beam` when a saved look (such as **Flagon**) was tweaked in DaylightUI—it resolves directly to `Flagon (customized)`.

## [0.9.0] - 2026-11-27

### Added
- **+10 Colour Palettes (35 → 45 Total):** Added 5 **Dark** palettes (**Verdier**, **Abyssal**, **Cinderclay**, **Lichen**, **Twilight** — 20 total) and 5 **Realm** palettes (**Dalaran**, **Silvermoon**, **Blackrock**, **Stranglethorn**, **Winterspring** — 16 total), all dark-only (`L* <= 28`), WCAG-verified, combat-color immune, and with precomputed class chrome shades.
- **+12 Looks Across All 8 Categories (46 → 58 Total):**
  - **Player/Target (10, 5×2):** **Anvil** and **Channel** (with `tide` health bar FX and full snapshot restore).
  - **Focus (6, 3×2):** **Watch Plate**.
  - **ToT (6, 3×2):** **Angled Chip**.
  - **Party (6, 3×2):** **Squad Ribbon** and **Ward Stack**.
  - **Raid (6, 3×2):** **Triage Cells**.
  - **Cast Bars (9, 3×3):** **Arcane Comet** (`comet` FX) and **Interrupt Flare** (`pixelsparks` FX), keeping `partyCastbar` height clamped `<= 14px`.
  - **Action Bars (9, 3×3):** **Hex Cell** (`hexagon` mask) and **Chamfered Octagon** (`octagon` mask) with live Preview Deck masks.
  - **Nameplates (6, 3×2):** **Angled Blade**.
- **+4 Core Presets & 5×2 Grid (6 → 10 Total):** Added **Bastion Line**, **Dalaran Arcanum**, **Verdant Canopy**, and **Blackrock Ledger** in a compact 5×2 Presets grid so the **Preset Recipe** and **My Presets** cards stay cleanly in frame.
- **Slash Commands:** `/palettes` and `/looks` now recognize all new palette, look, and preset IDs and display names across all 8 categories, with full combat lockdown queuing.

### Fixed
- **Staged preset overrides:** Selecting an already-applied palette, frame, or extra look while a base preset with a different recipe value is staged now highlights, previews, and applies the override cleanly instead of reverting to the base preset's recipe.

## [0.8.0] - 2026-11-27

### Added
- **Nameplates (8th Looks Category & 9th Preset Layer):** Added **Nameplates** to the single-row **Looks** sub-tab bar (shortening `Player & Target` to `Player/Target` with tooltip so all 8 tabs fit cleanly) with 5 distinct, combat-color-immune silhouettes (**Daylight Standard**, **Razor Strip**, **Sculpted Plate**, **Crisp Flat**, and **Triage Bar**).
- **9-Layer Preset Recipes & My Presets:** Assigned a matching Nameplate look to all 6 core presets (**Hearthnight** → Sculpted Plate, **Harvestide** → Daylight Standard, **Tidemark** → Razor Strip, **Old Road** → Sculpted Plate, **Vigil** → Triage Bar, **Snug** → Daylight Standard), expanded the **Preset Recipe** card to a 3×3 grid (9 layers), and saved/restored the 9th layer in **My Presets**.
- **Live DaylightUI Nameplates Preview Deck:** Added **Nameplates** to the Preview Deck selector with bidirectional Looks sub-tab sync, rendering DaylightUI's real live Enemy Target and Friendly nameplate samples side-by-side (with a safe fallback strip when `DaylightUI_Nameplates` is not loaded/enabled).
- **Daylight Standard Across Every Looks Category:** Added a **Daylight Standard** option in the first position of all 8 Looks categories so any individual layer can be restored to DaylightUI's native defaults without resetting the rest of your setup.
- **Safety, Snapshots & `/looks`:** Full pre-write Nameplates snapshots for **Reset Looks**, **Restore Daylight**, and **Undo**, combat lockdown queuing (`finishLooksCombat`), module-absent safety guard, and `/looks` support for nameplate look names (`standard`, `razor`, `sculpted`, `flat`, `triage`).

### Fixed
- **Preview Deck helper text:** Shortened the Preview Deck footer hint so it no longer collides with the `Zoom` slider at ~760px width.

## [0.7.1] - 2026-11-26

### Fixed
- **My Presets delete button:** Fixed the `x` delete button on saved **My Presets** slots flickering its tooltip on hover and failing to delete when clicked. The delete button now stays visible on populated slots, highlights on hover, and cleanly deletes the preset (and reverts any staged preview of that slot).

## [0.7.0] - 2026-11-26

### Added
- **6 Core Presets & My Presets (4 slots):** Curated **Presets** down to 6 distinct full-UI recipes (**Hearthnight**, **Harvestide**, **Tidemark**, **Old Road** featuring `Crest`, **Vigil**, and **Snug**) in a 3×2 grid, paired with an 8-layer **Preset Recipe** card and a 2×2 **My Presets** save/load strip for your own combinations.
- **7 Looks Categories & Live Previews:** Expanded **Looks** into 7 single-row sub-tabs (**Player & Target**, **Focus**, **ToT**, **Party**, **Raid**, **Cast Bars**, **Action Bars**) synced bidirectionally with the Preview Deck, with dynamic `Currently: [Look]` Match labels and a live 8-icon Action Bars preview that renders DaylightUI's real button shapes (`circle`, `shield`), borders, corners, shadows, and icon zoom.
- **Live Preview Deck on Colours:** Replaced the mock mini-strip on the **Colours** tab with the full live DaylightUI Preview Deck used on Presets and Looks.
- **Multi-Tab Staging & Safe Reset:** Selections now accumulate across **Presets**, **Colours**, and all **Looks** sub-tabs so you can start from a preset or colour, tweak individual frame looks across tabs, and commit everything together with a single **Apply Live** or **Apply (Reloads UI)** click—or back out cleanly with **Cancel Preview** or **Undo**. Reset buttons now stage a non-destructive preview before applying.

### Fixed
- **Eliminated client lockups on preset/look preview:** Coalesced DaylightUI `OptionsPanel.Refresh` calls during batched preview writes and scoped Preview Deck refreshes to the active mode, resolving the multi-minute client freeze when clicking presets or frame looks.
- **ToT preview visibility:** Fixed Target of Target previews rendering blank by ensuring valid power bar height and explicit frame visibility on live sample frames.

## [0.6.0] - 2026-11-26

### Added
- **Live Player + Target Preview Deck:** Presets and Looks now show DaylightUI's live Player and Target unit frames side by side (horizontally aligned regardless of auras or cast bars) with a synced Zoom slider. The Preview Deck automatically hides on the Colours tab.
- **Live colour preview:** Clicking any palette on **Colours** or any preset on **Presets** now previews those colours across DaylightUI immediately without writing saved settings. Pressing Escape, switching to another DaylightUI page, or unselecting cleanly reverts to your saved settings—and base DaylightUI Appearance edits are always preserved.
- **DaylightUI-native rounded cards & category filters:** Presets and Looks now use 2-column rounded DaylightUI cards (`W.Round`), and Colours uses category filter pills (**Dark (15)**, **Class themes (9)**, **Realm themes (11)**, and **Custom Palette**) with a 3-column swatch grid and full hover description strip so every tab fits cleanly without scrolling.

### Changed
- **Realm theme names:** Renamed Realm theme display names to iconic WoW names (**Azeroth**, **Horde**, **Alliance**, **Stormwind**, **Ironforge**, **Darnassus**, **Gnomeregan**, **Orgrimmar**, **Undercity**, **Thunder Bluff**, **Darkspear**). Internal palette IDs are unchanged so existing profiles and presets continue working seamlessly.

### Removed
- **Share code UI:** Removed the Share code rows from the Colours tab and Custom Palette editor, as DaylightUI's built-in profile sharing covers Palettes settings.

## [0.5.4] - 2026-11-26

### Removed
- Glow styles (`Wick`, `Draught`, `Latch`) have been removed from Palettes, as DaylightUI's Neon plugin covers glows. The Looks tab now shows only **Frame looks** and **Reset Looks**, and Presets pair a palette with a frame look.
- Palettes no longer writes button glow or `Nameplates.targetLight` settings. Existing DaylightUI / Neon glow settings are left untouched, and glow saved variables are dropped on `/reload`.
- **Reset Looks** and **Restore Daylight** still restore pre-Palettes glow settings for users who applied a glow before this update.
- `PAL2` share codes now omit the glow suffix; older `PAL2` codes with a trailing glow still import cleanly and ignore the glow.

## [0.5.3] - 2026-11-23

### Changed
- Palettes now sits under **DaylightUI Plugins** in the in-game AddOns list.

## [0.5.2] - 2026-11-23

### Fixed
- Since 0.5.0, a picked frame look or glow was applied again on every login and `/reload`, which overwrote changes you made in DaylightUI's own settings, such as your Player and Target frames. A look or glow now applies only when you pick it, and your later DaylightUI edits stay. A fresh install doesn't change your frames until you apply something. Restore Daylight and Reset Looks work as before.

## [0.5.1] - 2026-11-23

### Changed
- On DaylightUI's Appearance page, the Palettes section and its dropdown are now called **Colours**, to match the Colours tab. The description and help text now say that editing Accent or Window tint switches Palettes colours off.

## [0.5.0] - 2026-11-22

### Changed
- Frame styles are now seven Player and Target frame looks: Flagon, Trestle, Beam, Stream, Ledger, Crest and Slate. Each one is built from DaylightUI's own unit frame settings and sets your Player and Target frame size, border, name, portrait and text. Focus, Party, Raid, Arena and your other frames are never touched.
- Clicking a look on the Looks tab previews it on Player and Target right away. Apply keeps it. Leaving the tab, the page or the window puts yours back. In combat it waits until combat ends.
- Applying a frame look or a glow, Reset Looks, and `/looks` followed by a look or glow name no longer ask you to reload. Presets and Colours still do.
- Flagon also sets the bar textures, colours and Flow animation on Player and Target. Choosing another look, Reset Looks or Undo puts yours back.
- Presets now use the new looks. Crest is on the Looks tab only.
- The old names lintel, sill, stamp, signboard and trough still work in `/looks` and in share codes, and switch to the closest new look. Copy writes only the seven new names.
- Reset Looks, Restore Daylight and Undo put back the exact Player and Target settings you had before Palettes changed them.

### Fixed
- A frame style left over from earlier versions is set back to Daylight once, so it no longer sits in your DaylightUI settings.

### Known
- Beam's portrait has a slanted outer edge.
- Flagon's Flow bar animation needs DaylightUI's Motion effects turned on. Palettes doesn't turn them on for you.

## [0.4.3] - 2026-11-22

### Fixed
- Clicking a frame style on the Looks tab now previews it on your player and target frames right away. Apply keeps it. Leaving the Looks tab, the page or the window without Apply puts your saved style back.

## [0.4.2] - 2026-11-22

### Fixed
- The Apply button is no longer cut off on the Presets, Colours and Looks tabs. The options list now stops above it, including after you resize the window.
- Hovered rows no longer show a stray "HOVER" label.

## [0.4.1] - 2026-11-22

### Changed
- The first tab on Plugins > Palettes is now **Presets** (it was Themes). The tabs are Presets, Colours and Looks.
- Clicking a row on any tab previews it. **Apply** saves it. The picked row fills with your accent, darkened so the text stays readable, and shows a check mark. Preset rows show their palette and their frame + glow as two pills.
- Each tab has one reset in the tab row: **Restore Daylight** on Presets (colours, frame, glows and the preset), **Reset Colours** on Colours (colours only) and **Reset Looks** on Looks (the saved frame and glows only). The separate "off" row on Colours is gone; Reset Colours turns colours off from that tab.
- Copy and spacing fixes across the page.

### Fixed
- Game Menu buttons (Options, Log Out, Exit Game) now pick up your colours. Apply, a Custom Save, Appearance > Palette and slash commands try to restyle them right away, then ask "Reload to finish applying your changes?" with **Reload now** and **Later**. Until you reload, those buttons may keep their old colours until you hover them. A change made in combat waits to ask until combat ends.

## [0.4.0] - 2026-11-22

### Added
- Frame styles and glow styles from Looks now live in Palettes. The seven frames are Lintel, Sill, Stamp, Trestle, Flagon, Signboard and Trough. The three glows are Wick, Draught and Latch. The saved keys stay `Looks:lintel`, `Looks:wick` and so on.
- Ten Themes, separate from the colour palettes: Hearthnight, Harvestide, Tidemark, Old Road, Vigil, Snug, Bellows, Drawwell, Settle and After Hours. A Theme sets a palette, a frame style and a glow. Each Themes row shows that palette, frame and glow by name, and the palette's background, band and accent beside the frame glyph. Pick one on Plugins > Palettes > Themes, or with `/looks hearthnight`. `/palettes` still takes palette names only.
- Plugins > Palettes is one page with three tabs: Themes, Colours and Looks. Each tab's first row is its reset. Restore Daylight puts colours, the frame style and the glows back and clears the Theme. Restore colours puts colours back only. Restore looks puts the saved frame style and glows back only, and leaves a look set in Daylight's own menus alone when Palettes has no snapshot.
- Share codes are versioned. PAL2 carries the Theme name when one is on, plus the palette, frame and glow, for example `PAL2-hearthnight-ember-lintel-wick`. Copy and Apply sit on the Colours tab. PAL1 and `PAL2-C` still load Custom colours; a `PAL2-C` frame and glow apply when you Save. A bad code shows "That isn't a Palettes share code."

### Changed
- Changing one part of a Theme (a palette, a frame, a glow, or Custom colours) keeps the Theme name and shows it as "Hearthnight (changed)". Picking that Theme again, or applying a code that matches it exactly, clears the mark. If the current palette, frame and glow already match a Theme, that Theme shows as on.
- Restore Daylight, `/palettes off` and `/looks off` put Daylight's colours, frame style and glows back, and clear the Theme. With no saved look they leave the frame and glows alone. A pick made in combat waits until combat ends. Restore colours and Restore looks each put back only their own part, and mark a Theme changed when one was on. Restore looks with no snapshot changes nothing.
- The Theme, the frame, the glow and the Restore snapshot follow Save for this character only, and travel with a Daylight profile the same way a palette does. A profile with no Theme, frame or glow keys leaves those alone.
- The add-on notes and the in-game blurb now cover colours, frame styles and glow styles. Class and combat colours stay Daylight's.

### Notes
- On Daylight plugin API 1.7 or 1.8, colours still work and only the Colours tab shows; Themes, frames and glows stay hidden. Palettes still needs API 1.7 or later.
- If the standalone Looks add-on is also loaded, Palettes keeps colours, does not register those styles again, and asks you to turn Looks off.

## [0.3.1] - 2026-11-21

### Added
- Palettes follows a shared or switched Daylight profile. On import or switch, it uses that profile's palette, Accent follows class, and Custom colors. Save for this character only stays your own switch. A profile with no Palettes settings keeps your current look. Existing users keep their palette and Custom colors.
- If the profile used a palette this version doesn't have, Ember is used and chat shows: "Palettes: That profile's palette isn't in this version, so Ember is on instead. Your layout is unchanged."
- If the profile's Custom base is too light, it is darkened and chat shows: "Palettes: Custom base was darkened so text stays readable."

### Notes
- A v0.3.0 export with Palettes off does not turn Palettes off on import; you keep your current look. Exports from 0.3.1 do turn Palettes off when that's what was shared.

## [0.3.0] - 2026-11-21

### Added
- Vanilla and Forever in the Dark group, after Sightline. Vanilla is "Dark oak and pewter chrome." Forever is "Near-black soot, weathered bronze trim."
- Share codes in the Custom editor, in the form PAL1-RRGGBB-RRGGBB (base, then accent). The Share code row has Copy and Apply. Copy puts the draft in the field, and on the clipboard when the game allows it; the button reads "Copied." for a moment. Apply loads the preview only; Save is what applies it in game. A bad or empty code leaves the draft alone and shows "That isn't a Palettes share code." A valid code shows "Applied. Save to keep it." If the base is too light, it is darkened and the note reads "Base was darkened so text stays readable."
- While a palette is on and Daylight's micro-menu style is on, micro-menu icons follow the palette accent. There is no new Palettes setting. Palette off, Restore Daylight colors, or the style switch off puts the player's own icon color back.

### Changed
- Crownwall, Rogue, Gilded, Warrior, Deepforge and Gravelight were retuned. Crownwall's description is now "Pale castle stone, banner blue."

## [0.2.0] - 2026-11-21

### Added
- Each palette row shows a three-color swatch: background, band and accent.
- Undo in the Plugins > Palettes header. One step back to the previous palette, for this session only. It greys out after you use it, and when nothing has changed yet. There is no Redo.
- A pick made in combat marks the row PENDING and shows "Applies when combat ends." under the list. Undo cancels that waiting pick.
- A Custom palette above Dark, described as "Your own colors." Click it to apply your last saved colors and open the editor. Hue, Saturation and Lightness sliders for the base and the accent; the base stays dark so text stays readable. Back leaves without saving. Reset to Ember asks first, then copies Ember's colors into the editor. Save writes the colors. Custom follows "Save for this character only."

### Notes
- Moving a Custom slider changes only the preview until you Save. If the accent is hard to see, "Accent is hard to see on this base." appears, but Save still works.
- Some text changes color after a /reload.

## [0.1.1] - 2026-11-20

### Changed
- Palettes are account-wide by default, with a per-character option. The "Use this palette on every character" setting is replaced by a "Save for this character only" checkbox, and Accent follows class is saved the same way.
- Unticking "Save for this character only" clears that character's own pick.
- Upgrading from 0.1.0 keeps your look: the first character to log in sets the account palette, and any character with a different palette gets "Save for this character only" ticked automatically.

### Removed
- Accent from setting.

## [0.1.0] - 2026-11-20

First public release.

### Added
- 33 dark palettes for DaylightUI's windows, panels, borders, accent and text, in three groups: Dark (13), Class themes (9) and Realm themes (11).
- Plugins > Palettes page with a swatch and short description for each palette.
- Palette dropdown on DaylightUI's Appearance page, synced with the Plugins page.
- `/palettes` slash command: pick a palette by name, see the current one, or `/palettes off` to restore DaylightUI's colors.
- Accent follows class: a readable shade of your class color as the window accent.
- Accent from: use another palette's accent, limited to accents with enough contrast.
- Use this palette on every character, or keep it per character.
- Restore Daylight colors button.
- While a palette is on, name tabs on unit, party and raid frames, the micro-menu plates (when DaylightUI's micro-menu style is on) and Dark health mode follow it.

### Notes
- Palette changes made in combat apply when combat ends.
- Class, reaction, power, item quality and money colors are never changed.
