## Palettes v1.0.1

A quick revision patch formalizing spec-driven **Accent borders** and **Tinted shadows** defaults across Presets and Colours while preserving full user control for custom setups.

### Changed
- **Core vs. Novelty Chrome Defaults:** All 12 **Core** presets explicitly set **Accent borders** and **Tinted shadows** to **off**, while all 8 **Novelty** presets set both to **on**.
- **Spec-Driven Future Colours & Presets:** Added `paletteChromeSpec` and `themeChromeSpec` support so any future colour palette or preset can independently specify **Accent borders** and **Tinted shadows** on or off in its spec, with live staging preview.
- **Full User Custom Override:** Users can still freely toggle **Accent borders** and **Tinted shadows** on or off at any time (staged or live) for custom setups.

### Install or update
1. You need DaylightUI installed first (v2.4.5+ recommended for all new features).
2. Download **Palettes-v1.0.1.zip** below.
3. Unzip it into `Interface/AddOns`, replacing your old `Palettes` folder.
4. In game, type `/reload`.

Found a bug? [Open an issue](https://github.com/odd-brew/daylight-palettes/issues/new/choose). Full details are in the [README](https://github.com/odd-brew/daylight-palettes#readme).
