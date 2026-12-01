---
type: concept
title: Player UI Capabilities
okf_version: "0.3"
status: active
trust: human-attested
x-csdm-domain: design-and-planning
x-csdm-entity: business-capability
x-owner: odd-brew
---

# Player UI Capabilities

This CSDM Design & Planning document defines the 4 core player-facing capabilities realized by the [`Palettes Business Service`](../services/palettes-business-service.md).

---

## 1. Non-Destructive UI Restyling

Players can transform the chrome palette and frame silhouettes of DaylightUI without ever corrupting their underlying DaylightUI SavedVariables, moving frame anchors, or overwriting combat/semantic colors (class, reaction, power, item quality, money, tooltips, chat, or text outline/shadow). Every override is session-scoped or cleanly snapshotted per [`foundation/boundaries.md`](../foundation/boundaries.md).

## 2. Visual Accessibility (WCAG Contrast Compliance)

Every built-in dark palette and user-created Custom palette enforces deterministic perceptual darkness (`L* <= 28`) and WCAG contrast floors (`>= 6.6:1` body text on background, `>= 4.5:1` primary inks on surfaces and selected-row accent washes, `>= 3.0:1` accent and dim text) as specified in [`foundation/colour-contract.md`](../foundation/colour-contract.md).

## 3. Combat-Safe Live Preview & Atomic Snapshot Restore

Players can preview and apply Colours, Looks, and 9-layer Presets live without `/reload` (batched via `DaylightUI.Batch`), queue changes safely during combat lockdown until `PLAYER_REGEN_ENABLED`, step back one change via `Undo`, or cleanly return to pre-Palettes state via `Reset Colours`, `Reset Looks`, or `Restore Daylight`.

## 4. Modular Theme Composition

Players can either apply a cohesive one-click 9-layer Preset (`Core` or `Novelty`), mix and match any of the 8 Looks categories independently with any Colour scheme, save up to 4 custom compositions in `My Presets`, or exchange portable `PAL2` share codes across characters and players.
