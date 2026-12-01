---
type: reference
title: Palettes Player-Facing Service & Offerings
okf_version: "0.3"
status: active
trust: human-attested
x-csdm-domain: sell-consume
x-csdm-entity: business-service
x-owner: odd-brew
x-realizes-capabilities: [design/capabilities.md]
x-delivered-by-app-service: services/palettes-app-service.md
---

# Palettes Player-Facing Service & Offerings

This CSDM Sell / Consume document defines the **Palettes Addon** Business Service and its 3 player-facing **Service Offerings**, realizing [`design/capabilities.md`](../design/capabilities.md) and delivered by [`services/palettes-app-service.md`](palettes-app-service.md).

---

## Service Offerings

| # | Service Offering | Scope & Tiers | Governing Standard |
| :-: | :--- | :--- | :--- |
| 1 | **Full-UI Presets** | One-click 9-layer recipes partitioned into `Core` (12 grounded WoW: Forever presets) and `Novelty` (8 out-of-world, retro, and accent-rimmed showcase presets), plus 4 user-saved `My Presets` slots. | [`foundation/looks-and-presets-contract.md`](../foundation/looks-and-presets-contract.md) |
| 2 | **Colour Schemes** | 53 built-in dark palettes across `Dark` (28), `Class themes` (9), and `Realm themes` (16), plus a live `Custom` palette builder (`L* <= 28`), optional *Accent follows class*, 3-colour split XP bars, and accent border/shadow toggles. | [`foundation/colour-contract.md`](../foundation/colour-contract.md) |
| 3 | **Frame Silhouettes** | Independent geometry and bar-FX customization across all 8 Looks categories (`Player/Target`, `Focus`, `ToT`, `Party`, `Raid`, `Cast Bars`, `Action Bars`, `Nameplates`), each backed by a `Daylight Standard` reset option. | [`foundation/looks-and-presets-contract.md`](../foundation/looks-and-presets-contract.md) |

---

## Player-Facing SLAs & Guarantees

- **Zero-`/reload` live apply:** Switching Colours, Looks, or 9-layer Presets repaints DaylightUI live in a single batched pass (`DaylightUI.Batch`), with `"Previewing your pick."` feedback and `"Reload to finish applying your changes?"` only when required.
- **Combat-safe queuing:** Changes triggered during combat lockdown never error or taint frames; they display `"Applies when combat ends."` and flush automatically on `PLAYER_REGEN_ENABLED`.
- **Snapshot & rollback safety:**
  - `Undo` steps back one change (`ns.undoPalette`).
  - `Reset Colours`, `Reset Looks`, and `Restore Daylight` release Palettes overrides and restore pre-Palettes snapshots without touching Neon's `Nameplates.targetLight` or frame anchors.
- **Account-wide or per-character persistence:** Players choose account-wide defaults (`PalettesAccount`) or character-only overrides (`PalettesChar`), with portable `PAL2` share codes.
