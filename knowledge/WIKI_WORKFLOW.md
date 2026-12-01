---
type: standard
title: LLM-Wiki Maintenance Protocol
okf_version: "0.3"
status: active
trust: human-attested
x-enforced-by: tools/okf_check.lua
---

# LLM-Wiki Maintenance Protocol

This repository uses the **LLM-Wiki** pattern alongside **OKF v0.3** frontmatter so documentation, architectural boundaries, and Lua configuration data stay synchronized over time.

Return to [`index.md`](index.md) or view recent history in [`log.md`](log.md).

---

## Step 1: Ingest (Upstream Drift & PR Specs)

Trigger this step whenever upstream [`dayightt/DaylightUI`](https://github.com/dayightt/DaylightUI) changes API/style keys, or when a PR/issue introduces new Colours, Looks, Presets, or invariants in `odd-brew/daylight-palettes`:

1. **Diff against existing knowledge:** Compare the upstream change or PR spec against [`services/daylightui-api.md`](services/daylightui-api.md) and all standards under `standards/`.
2. **Update affected OKF pages:** Apply minimal, factual edits to the impacted Markdown files and their YAML frontmatter (`x-constraints`, `x-addon-version`, etc.).
3. **Downgrade `trust` until human review:** On every OKF file modified by an agent, change frontmatter `trust: human-attested` to `trust: agent-drafted`. Reviewers restore `trust: human-attested` upon approving and merging the PR.
4. **Log the change:** Append a dated entry to [`log.md`](log.md) summarizing the source (upstream commit/PR/issue), modified OKF files, and validation result.

---

## Step 2: Query / Guardrail Check (Pre-Generation)

Before an agent or contributor proposes or generates any new Colour, Look, or Preset:

1. Start at [`index.md`](index.md) and follow the routing table.
2. Read [`standards/boundaries.md`](standards/boundaries.md) first to verify no combat-color, Neon glow, forbidden key, or retired identifier violations.
3. Read [`standards/colour-contract.md`](standards/colour-contract.md) (for Colours, XP/cast gradients, and chrome accents) and/or [`standards/looks-and-presets-contract.md`](standards/looks-and-presets-contract.md) (for Looks and 9-layer Presets).
4. Cross-check upstream key validity against [`services/daylightui-api.md`](services/daylightui-api.md).

---

## Step 3: Lint / Audit (Drift Prevention)

Run both automated checks on every PR and after any knowledge base edit so Markdown specs and Lua code never drift:

```bash
lua5.1 tools/palettes_check.lua
lua5.1 tools/okf_check.lua
```

`tools/okf_check.lua` enforces:
- Every Markdown file under `knowledge/` contains valid YAML frontmatter with required `type` and `title` fields.
- Zero broken internal relative links or `[[...]]` wikilinks.
- Exact parity between numeric thresholds in [`standards/colour-contract.md`](standards/colour-contract.md) (`max_lightness_lstar: 28`, `min_contrast_text_bg: 6.6`, `min_contrast_surface_text: 4.5`, `min_contrast_accent_off: 3.0`) and the active assertions in `tools/palettes_check.lua`.
