---
type: standard
title: LLM-Wiki Maintenance & CSDM Blast-Radius Protocol
okf_version: "0.3"
status: active
trust: human-attested
x-csdm-domain: foundation
x-csdm-entity: standard
x-owner: odd-brew
x-enforced-by: tools/okf_check.lua
---

# LLM-Wiki Maintenance & CSDM Blast-Radius Protocol

This repository pairs the **LLM-Wiki** pattern with **CSDM + OKF v0.3** frontmatter so architectural policies, service contracts, CI catalogs, and Lua configuration data stay synchronized over time.

Return to [`index.md`](index.md) or view recent history in [`log.md`](log.md).

---

## Step 1: Ingest & CSDM Blast-Radius Trace

Trigger this step whenever upstream [`dayightt/DaylightUI`](https://github.com/dayightt/DaylightUI) changes API/style keys (read-only inspection only), or when a PR/issue introduces new Colours, Looks, Presets, or invariants in `odd-brew/daylight-palettes`:

1. **Update technical service contract:** Diff upstream or PR changes against [`services/daylightui-tech-service.md`](services/daylightui-tech-service.md) and `foundation/*`.
2. **Trace CSDM blast radius:** Follow the CSDM relationship chain upward and across CIs:
   - `x-depends-on-tech-services` ([`services/daylightui-tech-service.md`](services/daylightui-tech-service.md) → [`services/palettes-app-service.md`](services/palettes-app-service.md))
   - `x-supports-offerings` ([`services/palettes-app-service.md`](services/palettes-app-service.md) → [`services/palettes-business-service.md`](services/palettes-business-service.md))
   - [`catalog/ci-inventory.md`](catalog/ci-inventory.md) to identify all impacted Colour Palette, Look Definition, Preset Recipe, or Runtime Snapshot CIs.
3. **Downgrade `trust` until human review:** On every OKF file modified by an agent, change frontmatter `trust: human-attested` to `trust: agent-drafted`. Reviewers restore `trust: human-attested` upon approving and merging the PR.
4. **Log the change:** Append a dated entry to [`log.md`](log.md) recording the source (upstream commit/PR/issue), impacted CSDM offerings and CIs, modified OKF files, and validation result.

---

## Step 2: Query / Guardrail Check (Pre-Generation)

Before an agent or contributor proposes or generates any new Colour, Look, or Preset:

1. Start at [`index.md`](index.md) and follow the CSDM routing table.
2. Read [`foundation/boundaries.md`](foundation/boundaries.md) first to verify no combat-color, Neon glow, forbidden key, or retired identifier violations.
3. Read [`foundation/colour-contract.md`](foundation/colour-contract.md), [`foundation/looks-and-presets-contract.md`](foundation/looks-and-presets-contract.md), and [`services/daylightui-tech-service.md`](services/daylightui-tech-service.md).
4. Check [`catalog/ci-inventory.md`](catalog/ci-inventory.md) to keep CI counts and standard bindings in sync.

---

## Step 3: Lint / Audit (Drift Prevention)

Run both automated checks on every PR and after any knowledge base edit so Markdown specs, CSDM relationships, and Lua code never drift:

```bash
lua5.1 tools/palettes_check.lua
lua5.1 tools/okf_check.lua
```

`tools/okf_check.lua` enforces:
- Valid OKF v0.3 YAML frontmatter (`type`, `title`) across all `knowledge/**/*.md` files.
- Unbroken CSDM relationship path resolution (`x-depends-on-tech-services`, `x-supports-offerings`, `x-governed-by`, `x-realizes-capabilities`, `x-delivered-by-app-service`).
- Zero broken internal relative links or `[[...]]` wikilinks.
- Exact numeric threshold parity between [`foundation/colour-contract.md`](foundation/colour-contract.md) (`max_lightness_lstar: 28`, `6.6`, `4.5`, `3.0`) and `tools/palettes_check.lua`, plus CI inventory parity against `Palettes/PalettesColors.lua` and `Palettes/PalettesLooks.lua`.
