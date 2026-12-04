-- PalettesThemes.lua: Full-stack DaylightUI 1.9 / 1.20 / 1.21+ General > Appearance > Themes
-- integration. Registers multi-stop accents (AddAccent), window open/close motions
-- (AddWindowMotion), procedural button glow animations (AddGlowStyle), and complete
-- Appearance themes (AddTheme) using DaylightUI's native slant-aware shell renderer
-- (shellStyle = "daylight") and default soft UI sounds.
-- Every registration is feature-detected so older DaylightUI builds no-op cleanly.

local _, ns = ...

local function copy3(c)
    if type(c) ~= "table" then return nil end
    return { c[1], c[2], c[3] }
end

local function clamp01(v)
    if type(v) ~= "number" then return 0 end
    if v < 0 then return 0 end
    if v > 1 then return 1 end
    return v
end

-- Exact superset of DaylightUI API.lua THEME_KEYS (General look keys only).
-- Never includes layout/anchors, scale, fontScale, softness, brightness, lastNames, or Nameplates.targetLight.
local APPEARANCE_THEME_ALLOWED_KEYS = {
    accent = true, accentColor = true, accentGradient = true,
    font = true, gameText = true, textOutline = true, textShadow = true,
    barTexture = true, barBack = true, windowBar = true, windowBack = true,
    shellStyle = true, windowMotion = true, buttonGlow = true, soundKinds = true,
    heavyBorder = true, gradientBorder = true, borderPx = true, cornerPx = true,
    borderAlpha = true, shadowPx = true, shadowAlpha = true, windowAlpha = true,
    windowTint = true, windowTintColor = true,
    borderColor = true, borderCustom = true, shadowColor = true, shadowCustom = true,
}

local APPEARANCE_THEME_HINT = "Applies colours, textures, borders, motion, glow, and frame style while keeping your font. Open Plugins > Palettes for full 9-layer Presets and unit-frame Looks."

local DEFAULT_SOUND_KINDS = {
    windows = "soft",
    clicks = "soft",
    toggles = "soft",
    snaps = "soft",
    confirms = "soft",
}

local function copySoundKinds()
    return {
        windows = DEFAULT_SOUND_KINDS.windows,
        clicks = DEFAULT_SOUND_KINDS.clicks,
        toggles = DEFAULT_SOUND_KINDS.toggles,
        snaps = DEFAULT_SOUND_KINDS.snaps,
        confirms = DEFAULT_SOUND_KINDS.confirms,
    }
end

-- ---------------------------------------------------------------------
-- 1. Window Motions (DaylightUI API 1.20: view.AddWindowMotion)
-- ---------------------------------------------------------------------

local WINDOW_MOTIONS = {
    {
        -- Heavy anvil drop from above with a subtle bottom-out settle; drops down on close.
        key = "weighted",
        label = "Weighted",
        open = function(m, t)
            local inv = 1 - t
            local settle = -5 * math.sin(t * math.pi) * inv
            m:Alpha(clamp01(t * 1.45))
            m:Offset(0, 64 * inv * inv + settle)
        end,
        close = function(m, t)
            m:Alpha(clamp01((1 - t) ^ 1.35))
            m:Offset(0, -52 * t * t)
        end,
    },
    {
        -- Razor-sharp horizontal lock-in from the right; crisp retreat right on close.
        key = "crisp",
        label = "Crisp",
        open = function(m, t)
            local inv = 1 - t
            m:Alpha(clamp01(t * 2.5))
            m:Offset(48 * inv * inv, 0)
        end,
        close = function(m, t)
            m:Alpha(clamp01(1 - t * 1.6))
            m:Offset(36 * t * t, 0)
        end,
    },
    {
        -- Wide arcade/HUD sweep from the left with slight overshoot; exits right on close.
        key = "swoop",
        label = "Swoop",
        open = function(m, t)
            local inv = 1 - t
            local overshoot = 6 * math.sin(t * math.pi) * inv
            m:Alpha(clamp01(t * 1.25))
            m:Offset(-90 * inv + overshoot, -16 * inv)
        end,
        close = function(m, t)
            m:Alpha(clamp01(1 - t))
            m:Offset(72 * t, -14 * t)
        end,
    },
    {
        -- Ethereal rising float with gentle sway; dissolves upward on close.
        key = "drift",
        label = "Drift",
        open = function(m, t)
            local inv = 1 - t
            m:Alpha(clamp01(math.sin(t * math.pi * 0.5)))
            m:Offset(14 * math.sin(inv * math.pi), -54 * inv)
        end,
        close = function(m, t)
            m:Alpha(clamp01(math.cos(t * math.pi * 0.5)))
            m:Offset(-10 * math.sin(t * math.pi), 44 * t)
        end,
    },
    {
        -- Instant CRT/terminal lock-in with minimal vertical micro-step.
        key = "snap",
        label = "Snap",
        open = function(m, t)
            local inv = 1 - t
            m:Alpha(clamp01(t * 3.5))
            m:Offset(0, -10 * inv * inv)
        end,
        close = function(m, t)
            m:Alpha(clamp01(1 - t * 2.8))
            m:Offset(0, 8 * t * t)
        end,
    },
}

-- ---------------------------------------------------------------------
-- 2. Procedural Button Glow Styles (DaylightUI API 1.9: view.AddGlowStyle)
-- ---------------------------------------------------------------------

local GLOW_STYLES = {
    {
        key = "hearth",
        label = "Hearth Pulse",
        lap = 3.2,
        draw = function(g, at, lo, hi, size)
            local wave = 0.35 + 0.45 * (0.5 - 0.5 * math.cos(at * math.pi * 2))
            g:Edge(1, 0, 1, wave * 0.65, wave, lo, hi)
            g:Edge(3, 0, 1, wave, wave * 0.65, hi, lo)
            g:Light(at, size * 1.15, hi, 0.75)
        end,
    },
    {
        key = "scanline",
        label = "Scanline Chase",
        lap = 1.6,
        draw = function(g, at, lo, hi, size)
            local opp = (at + 0.5) % 1
            g:Trail(at, 0.24, 0.90, lo, hi)
            g:Light(at, size, hi, 1.0)
            g:Trail(opp, 0.24, 0.75, hi, lo)
            g:Light(opp, size * 0.85, lo, 0.85)
        end,
    },
    {
        key = "stardust",
        label = "Stardust",
        lap = 2.8,
        draw = function(g, at, lo, hi, size)
            local opp = (at + 0.5) % 1
            local pulse = 0.5 + 0.5 * math.sin(at * math.pi * 2)
            g:Trail(at, 0.16, 0.65, lo, hi)
            g:Light(at, size * (0.85 + 0.25 * pulse), hi, 0.95)
            g:Light(opp, size * (0.70 + 0.25 * (1 - pulse)), lo, 0.70)
        end,
    },
    {
        key = "caustic",
        label = "Caustic",
        lap = 2.4,
        draw = function(g, at, lo, hi, size)
            local wave = 0.40 + 0.50 * (0.5 + 0.5 * math.sin(at * math.pi * 2))
            local opp = (at + 0.33) % 1
            g:Edge(2, 0, 1, wave * 0.70, wave, lo, hi)
            g:Edge(4, 0, 1, wave, wave * 0.70, hi, lo)
            g:Trail(at, 0.18, 0.80, lo, hi)
            g:Light(opp, size * 0.95, hi, 0.85)
        end,
    },
    {
        key = "marquee",
        label = "Marquee Bulbs",
        lap = 2.0,
        draw = function(g, at, lo, hi, size)
            for i = 0, 3 do
                local pos = (at + i * 0.25) % 1
                local bright = (i % 2 == 0) and 0.95 or 0.65
                local col = (i % 2 == 0) and hi or lo
                g:Light(pos, size * 0.75, col, bright)
            end
        end,
    },
}

-- ---------------------------------------------------------------------
-- 3. Companion Unit-Frame Styles (DaylightUI API 1.8: view.AddFrameStyle)
-- Derived directly from Palettes' battle-tested PalettesLooks.lua silhouettes
-- (crest 46, beam 42, ledger 36, monolith 34, flagon 32, channel 28, slate 22).
-- ---------------------------------------------------------------------

local FRAME_STYLES = {
    {
        key = "crest",
        label = "Crest",
        desc = "Crest: tall heroic bar (46px) with classic framed tab, deep power bar, and bold portrait medallion.",
        row = false,
        line = false,
        ring = 0.72,
        sizes = {
            player = { height = 46, powerHeight = 11, tabHeight = 17 },
            target = { height = 46, powerHeight = 11, tabHeight = 17 },
            focus = { height = 34, powerHeight = 8, tabHeight = 15 },
            party = { height = 30, powerHeight = 7, tabHeight = 14, spacing = 44 },
        },
    },
    {
        key = "beam",
        label = "Beam",
        desc = "Beam: substantial classic bar (42px) with framed name tab and integrated power bar.",
        row = false,
        line = false,
        sizes = {
            player = { height = 42, powerHeight = 10, tabHeight = 16 },
            target = { height = 42, powerHeight = 10, tabHeight = 16 },
            focus = { height = 32, powerHeight = 8, tabHeight = 15 },
            party = { height = 28, powerHeight = 7, tabHeight = 14, spacing = 42 },
        },
    },
    {
        key = "ledger",
        label = "Ledger",
        desc = "Ledger: clean 36px classic bar with top name row and deep 10px inner power readout.",
        row = true,
        line = false,
        sizes = {
            player = { height = 36, powerHeight = 10, tabHeight = 16 },
            target = { height = 36, powerHeight = 10, tabHeight = 16 },
            focus = { height = 28, powerHeight = 8, tabHeight = 14 },
            party = { height = 26, powerHeight = 7, tabHeight = 13, spacing = 42 },
        },
    },
    {
        key = "monolith",
        label = "Monolith",
        desc = "Monolith: sturdy 34px slab with classic framed tab and 9px inner power bar.",
        row = false,
        line = false,
        sizes = {
            player = { height = 34, powerHeight = 9, tabHeight = 16 },
            target = { height = 34, powerHeight = 9, tabHeight = 16 },
            focus = { height = 28, powerHeight = 7, tabHeight = 14 },
            party = { height = 26, powerHeight = 6, tabHeight = 13, spacing = 42 },
        },
    },
    {
        key = "flagon",
        label = "Flagon",
        desc = "Flagon: mid-height bar (32px) with classic sculpted name tab and suspended power line underneath.",
        row = false,
        line = true,
        ring = 0.54,
        sizes = {
            player = { height = 32, powerHeight = 8, tabHeight = 16 },
            target = { height = 32, powerHeight = 8, tabHeight = 16 },
            focus = { height = 26, powerHeight = 6, tabHeight = 14 },
            party = { height = 24, powerHeight = 5, tabHeight = 13, spacing = 40 },
        },
    },
    {
        key = "channel",
        label = "Channel",
        desc = "Channel: sleek ribbon bar (28px) with bare top name row and clean power line underneath.",
        row = true,
        line = true,
        ring = 0.56,
        sizes = {
            player = { height = 28, powerHeight = 7, tabHeight = 15 },
            target = { height = 28, powerHeight = 7, tabHeight = 15 },
            focus = { height = 22, powerHeight = 5, tabHeight = 13 },
            party = { height = 20, powerHeight = 5, tabHeight = 12, spacing = 38 },
        },
    },
    {
        key = "slate",
        label = "Slate",
        desc = "Slate: compact minimal ribbon (22px) with bare name row above and crisp 4px power line underneath.",
        row = true,
        line = true,
        ring = 0.44,
        sizes = {
            player = { height = 22, powerHeight = 4, tabHeight = 15 },
            target = { height = 22, powerHeight = 4, tabHeight = 15 },
            focus = { height = 18, powerHeight = 3, tabHeight = 13 },
            party = { height = 18, powerHeight = 3, tabHeight = 12, spacing = 36 },
        },
    },
}

-- ---------------------------------------------------------------------
-- 4. Appearance Theme Definitions (1-to-1 with all 20 Palettes Presets)
-- 12 Core + 8 Novelty: exact same names, palette colours, and paired
-- PalettesLooks.lua Player + Target frames as the Presets tab.
-- Uses DaylightUI's native shellStyle = "daylight" and preserves the
-- player's DaylightUI font.
-- ---------------------------------------------------------------------

local APPEARANCE_THEMES = {
    -- 12 Core Presets
    {
        key = "palettes_hearthnight", label = "Hearthnight", palette = "ember", category = "core",
        accentKey = "hearthnight", lookId = "beam",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "grain", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "weighted",
        buttonGlow = "hearth", customGlow = true, fallbackGlow = "breathe",
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 5, shadowPx = 6,
        borderAlpha = 1.0, shadowAlpha = 0.42, windowAlpha = 0.90,
        heavyBorder = false, gradientBorder = false,
        desc = "Ember slate, grain bars, Beam player/target frames, weighted motion, and hearth pulse glow.",
    },
    {
        key = "palettes_harvestide", label = "Harvestide", palette = "vanilla", category = "core",
        accentKey = "harvestide", lookId = "stream",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "silk", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "crisp",
        buttonGlow = "breathe", customGlow = false,
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 4, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.36, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = false,
        desc = "Warm Vanilla parchment darks, silk bars, Stream player/target frames, crisp motion, and breathing glow.",
    },
    {
        key = "palettes_tidemark", label = "Tidemark", palette = "tide", category = "core",
        accentKey = "tidemark", lookId = "slate",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "silk", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "crisp",
        buttonGlow = "breathe", customGlow = false,
        borderColor = "shell", shadowColor = "black",
        borderPx = 1, cornerPx = 2, shadowPx = 0,
        borderAlpha = 0.95, shadowAlpha = 0.25, windowAlpha = 0.86,
        heavyBorder = false, gradientBorder = false,
        desc = "Deep Tide sea-slate, silk bars, hairline borders, Slate player/target frames, crisp motion, and breathing glow.",
    },
    {
        key = "palettes_oldroad", label = "Old Road", palette = "forever", category = "core",
        accentKey = "oldroad", lookId = "crest",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "grain", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "weighted",
        buttonGlow = "hearth", customGlow = true, fallbackGlow = "breathe",
        borderColor = "shell", shadowColor = "black",
        borderPx = 3, cornerPx = 6, shadowPx = 6,
        borderAlpha = 1.0, shadowAlpha = 0.42, windowAlpha = 0.90,
        heavyBorder = false, gradientBorder = false,
        desc = "Classic Forever slate, grain bars, Crest 3D-portrait player/target frames, weighted motion, and hearth pulse glow.",
    },
    {
        key = "palettes_vigil", label = "Vigil", palette = "paladin", category = "core",
        accentKey = "vigil", lookId = "stream",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "brushed", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "crisp",
        buttonGlow = "shine", customGlow = false,
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 4, shadowPx = 5,
        borderAlpha = 1.0, shadowAlpha = 0.38, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = false,
        desc = "Paladin rose-gold slate, brushed bars, Stream player/target frames, crisp motion, and shine glow.",
    },
    {
        key = "palettes_snug", label = "Snug", palette = "gilded", category = "core",
        accentKey = "snug", lookId = "flagon",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "brushed", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "weighted",
        buttonGlow = "shine", customGlow = false,
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 6, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.40, windowAlpha = 0.90,
        heavyBorder = false, gradientBorder = false,
        desc = "Gilded obsidian and warm bronze, brushed bars, Flagon player/target frames, weighted motion, and shine glow.",
    },
    {
        key = "palettes_bastionline", label = "Bastion Line", palette = "sightline", category = "core",
        accentKey = "bastionline", lookId = "anvil",
        gameText = false, textOutline = "THICKOUTLINE", textShadow = true,
        barTexture = "grain", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "weighted",
        buttonGlow = "breathe", customGlow = false,
        borderColor = "shell", shadowColor = "black",
        borderPx = 3, cornerPx = 0, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.42, windowAlpha = 0.92,
        heavyBorder = true, gradientBorder = false,
        desc = "Sightline dark iron, grain bars, heavy square borders, Anvil player/target frames, weighted motion, and breathing glow.",
    },
    {
        key = "palettes_arcanum", label = "Dalaran Arcanum", palette = "kirintor", category = "core",
        accentKey = "arcanum", lookId = "channel",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "glass", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "drift",
        buttonGlow = "stardust", customGlow = true, fallbackGlow = "twinkle",
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 6, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.36, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = true,
        desc = "Dalaran arcane violet stone, glass bars, Channel player/target frames, drifting motion, gradient borders, and stardust glow.",
    },
    {
        key = "palettes_canopy", label = "Verdant Canopy", palette = "verdigris", category = "core",
        accentKey = "canopy", lookId = "trestle",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "silk", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "drift",
        buttonGlow = "breathe", customGlow = false,
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 4, shadowPx = 4,
        borderAlpha = 0.95, shadowAlpha = 0.34, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = false,
        desc = "Verdier forest-verdigris slate, silk bars, Trestle player/target frames, drifting motion, and breathing glow.",
    },
    {
        key = "palettes_blackrockledger", label = "Blackrock Ledger", palette = "blackrock", category = "core",
        accentKey = "blackrockledger", lookId = "ledger",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "grain", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "snap",
        buttonGlow = "hearth", customGlow = true, fallbackGlow = "breathe",
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 0, shadowPx = 3,
        borderAlpha = 1.0, shadowAlpha = 0.44, windowAlpha = 0.92,
        heavyBorder = true, gradientBorder = false,
        desc = "Blackrock basalt and ember, grain bars, square heavy borders, Ledger player/target frames, snap motion, and hearth glow.",
    },
    {
        key = "palettes_sunwell_prism", label = "Sunwell Prism", palette = "sunspire", category = "core",
        accentKey = "sunwell_prism", lookId = "chevron",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "glass", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "crisp",
        buttonGlow = "shine", customGlow = false,
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 2, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.38, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = true,
        desc = "Silvermoon sun-gold slate, glass bars, Chevron Blade player/target frames, crisp motion, gradient borders, and shine glow.",
    },
    {
        key = "palettes_abyssal_forge", label = "Abyssal Forge", palette = "abyssal", category = "core",
        accentKey = "abyssal_forge", lookId = "monolith",
        gameText = false, textOutline = "THICKOUTLINE", textShadow = true,
        barTexture = "brushed", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "weighted",
        buttonGlow = "hearth", customGlow = true, fallbackGlow = "breathe",
        borderColor = "shell", shadowColor = "black",
        borderPx = 3, cornerPx = 2, shadowPx = 5,
        borderAlpha = 1.0, shadowAlpha = 0.45, windowAlpha = 0.92,
        heavyBorder = true, gradientBorder = false,
        desc = "Abyssal deep-forge obsidian, brushed bars, Monolith player/target frames, weighted motion, and hearth pulse glow.",
    },
    -- 8 Novelty Presets
    {
        key = "palettes_spitfire", label = "Spitfire", palette = "spitfire", category = "novelty",
        accentKey = "spitfire", lookId = "hotrod",
        gameText = false, textOutline = "THICKOUTLINE", textShadow = true,
        barTexture = "slant", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "swoop",
        buttonGlow = "scanline", customGlow = true, fallbackGlow = "comet",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 3, cornerPx = 4, shadowPx = 5,
        borderAlpha = 1.0, shadowAlpha = 0.45, windowAlpha = 0.90,
        heavyBorder = true, gradientBorder = true,
        desc = "Volcanic charcoal, slant bars, Hot-Rod player/target frames, heavy flame-gradient borders, swoop motion, and scanline glow.",
    },
    {
        key = "palettes_outrun_grid", label = "Synthwave", palette = "outrun", category = "novelty",
        accentKey = "outrun_grid", lookId = "horizon",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "glass", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "swoop",
        buttonGlow = "scanline", customGlow = true, fallbackGlow = "comet",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 2, cornerPx = 6, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.42, windowAlpha = 0.86,
        heavyBorder = false, gradientBorder = true,
        desc = "Outrun midnight violet grid, glass bars, Horizon player/target frames, sunset-gradient borders, swoop motion, and scanline glow.",
    },
    {
        key = "palettes_toxic_arcade", label = "Toxic Arcade", palette = "mutagen", category = "novelty",
        accentKey = "toxic_arcade", lookId = "biotank",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "slant", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "swoop",
        buttonGlow = "caustic", customGlow = true, fallbackGlow = "comet",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 2, cornerPx = 3, shadowPx = 5,
        borderAlpha = 1.0, shadowAlpha = 0.44, windowAlpha = 0.90,
        heavyBorder = true, gradientBorder = true,
        desc = "Mutagen alchemical fel darks, slant bars, Bio-Tank player/target frames, heavy acid-gradient borders, swoop motion, and caustic glow.",
    },
    {
        key = "palettes_starlight_cartridge", label = "Starlight Cartridge", palette = "starlight", category = "novelty",
        accentKey = "starlight_cartridge", lookId = "starlight_ribbon",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "tube", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "drift",
        buttonGlow = "stardust", customGlow = true, fallbackGlow = "twinkle",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 2, cornerPx = 8, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.38, windowAlpha = 0.86,
        heavyBorder = false, gradientBorder = true,
        desc = "Starry midnight indigo, tube bars, Starlight Ribbon player/target frames, rose-gold gradient borders, drifting motion, and stardust glow.",
    },
    {
        key = "palettes_dungeon_crawler", label = "Dungeon Crawler", palette = "brazier", category = "novelty",
        accentKey = "dungeon_crawler", lookId = "brazier",
        gameText = false, textOutline = "THICKOUTLINE", textShadow = true,
        barTexture = "grain", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "weighted",
        buttonGlow = "hearth", customGlow = true, fallbackGlow = "breathe",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 3, cornerPx = 2, shadowPx = 6,
        borderAlpha = 1.0, shadowAlpha = 0.46, windowAlpha = 0.92,
        heavyBorder = true, gradientBorder = true,
        desc = "Brazier forge-coal darks, grain bars, Brazier player/target frames, heavy molten-copper borders, weighted motion, and hearth glow.",
    },
    {
        key = "palettes_arcade_cabinet", label = "Arcade Cabinet", palette = "marquee", category = "novelty",
        accentKey = "arcade_cabinet", lookId = "marquee",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "tube", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "swoop",
        buttonGlow = "marquee", customGlow = true, fallbackGlow = "shine",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 2, cornerPx = 6, shadowPx = 5,
        borderAlpha = 1.0, shadowAlpha = 0.42, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = true,
        desc = "Marquee cinema velvet darks, tube bars, Marquee player/target frames, warm gold-gradient borders, swoop motion, and marquee bulb glow.",
    },
    {
        key = "palettes_alchemical_lab", label = "Alchemical Lab", palette = "alembic", category = "novelty",
        accentKey = "alchemical_lab", lookId = "alembic",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "glass", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "drift",
        buttonGlow = "caustic", customGlow = true, fallbackGlow = "twinkle",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 2, cornerPx = 7, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.40, windowAlpha = 0.86,
        heavyBorder = false, gradientBorder = true,
        desc = "Alembic apothecary indigo glass, Alembic player/target frames, emerald-gradient borders, drifting motion, and caustic glow.",
    },
    {
        key = "palettes_midnight_terminal", label = "Midnight Terminal", palette = "console", category = "novelty",
        accentKey = "midnight_terminal", lookId = "console",
        gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "silk", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "snap",
        buttonGlow = "scanline", customGlow = true, fallbackGlow = "comet",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 1, cornerPx = 0, shadowPx = 3,
        borderAlpha = 1.0, shadowAlpha = 0.36, windowAlpha = 0.90,
        heavyBorder = false, gradientBorder = true,
        desc = "Console phosphor CRT terminal, silk bars, crisp square corners, Console player/target frames, instant snap motion, and scanline glow.",
    },
}

ns.appearanceThemes = APPEARANCE_THEMES
ns.appearanceThemeAllowedKeys = APPEARANCE_THEME_ALLOWED_KEYS
ns.appearanceWindowMotions = WINDOW_MOTIONS
ns.appearanceGlowStyles = GLOW_STYLES
ns.appearanceFrameStyles = FRAME_STYLES
ns.appearanceThemePluginName = "Palettes"

local function pluginPrefix(view)
    local name = type(view) == "table" and type(view.name) == "string" and view.name ~= "" and view.name or "Palettes"
    return name .. ":"
end

function ns.appearanceThemeFrameStyle(spec, pluginName)
    if type(spec) ~= "table" then return nil end
    if type(spec.lookId) == "string" and spec.lookId ~= "" then return spec.lookId end
    if type(spec.frameStyle) ~= "string" or spec.frameStyle == "" then return nil end
    if spec.customFrameStyle then
        local name = (type(pluginName) == "string" and pluginName ~= "") and pluginName or ns.appearanceThemePluginName or "Palettes"
        return name .. ":" .. spec.frameStyle
    end
    return spec.frameStyle
end

local themeFrameLookHandles = nil
local themeFrameLookId = nil

function ns.releaseAppearanceThemeFrameStyle(d)
    local list = themeFrameLookHandles
    themeFrameLookHandles = nil
    themeFrameLookId = nil
    if type(list) ~= "table" or #list == 0 then return end
    local api = type(d) == "table" and d.API or nil
    if type(api) ~= "table" or type(api.Off) ~= "function" then return end
    local function dropAll()
        for i = #list, 1, -1 do
            pcall(api.Off, list[i])
        end
    end
    if type(d.Batch) == "function" then
        pcall(d.Batch, dropAll)
    else
        dropAll()
    end
end

function ns.applyAppearanceThemeFrameStyle(spec, d, pluginName)
    local wantLook = type(spec) == "table" and type(spec.lookId) == "string" and spec.lookId or nil
    if not wantLook or wantLook == "" then
        ns.releaseAppearanceThemeFrameStyle(d)
        return false
    end
    if themeFrameLookHandles and themeFrameLookId == wantLook then
        return true
    end
    ns.releaseAppearanceThemeFrameStyle(d)
    if type(ns.lookOverrideMap) ~= "function" then return false end
    local map = ns.lookOverrideMap(wantLook)
    if type(map) ~= "table" or next(map) == nil then return false end

    local api = type(d) == "table" and d.API or nil
    if type(api) ~= "table" or type(api.For) ~= "function" then return false end
    local okV, view = pcall(api.For, "Palettes")
    if not okV or type(view) ~= "table" or type(view.Override) ~= "function" then return false end

    local useBatch = api.major == 1 and type(api.minor) == "number" and api.minor >= 23
    local held = {}
    if useBatch then
        local ok, handle = pcall(view.Override, "UnitFrames", map)
        if ok and type(handle) == "table" then
            held[1] = handle
        end
    else
        local function applyEach()
            for k, v in pairs(map) do
                local ok, handle = pcall(view.Override, "UnitFrames", k, v)
                if ok and type(handle) == "table" then held[#held + 1] = handle end
            end
        end
        if type(d.Batch) == "function" then
            pcall(d.Batch, applyEach)
        else
            applyEach()
        end
    end
    if #held > 0 then
        themeFrameLookHandles = held
        themeFrameLookId = wantLook
        return true
    end
    return false
end

function ns.onAppearanceThemeUnitFrameSetting(path)
    if path == "look.style" or path == "player.style" or path == "target.style" then
        themeFrameLookId = nil
    end
end

function ns.appearanceThemePaletteForAccent(accentVal, pluginName)
    if type(accentVal) ~= "string" or accentVal == "" then return nil, nil end
    local name = (type(pluginName) == "string" and pluginName ~= "") and pluginName or ns.appearanceThemePluginName or "Palettes"
    local prefix = name .. ":"
    if accentVal:sub(1, #prefix) ~= prefix then return nil, nil end
    local accentKey = accentVal:sub(#prefix + 1)
    if accentKey == "" then return nil, nil end
    for i = 1, #APPEARANCE_THEMES do
        local spec = APPEARANCE_THEMES[i]
        if spec.accentKey == accentKey then
            local p = type(ns.byId) == "table" and ns.byId[spec.palette] or nil
            return p, spec
        end
    end
    return nil, nil
end

function ns.buildAppearanceAccentStops(spec)
    if type(spec) ~= "table" or type(spec.palette) ~= "string" then return nil end
    local p = type(ns.byId) == "table" and ns.byId[spec.palette] or nil
    if type(p) ~= "table" then return nil end
    local stops = {}
    if type(p.c1) == "table" then stops[#stops + 1] = copy3(p.c1) end
    if type(p.c2) == "table" then stops[#stops + 1] = copy3(p.c2) end
    if type(p.c3) == "table" then stops[#stops + 1] = copy3(p.c3) end
    if #stops == 0 then return nil end
    return stops
end

function ns.buildAppearanceTheme(spec, caps)
    if type(spec) ~= "table" or type(spec.palette) ~= "string" then return nil end
    local p = type(ns.byId) == "table" and ns.byId[spec.palette] or nil
    if type(p) ~= "table" then return nil end
    local c2 = copy3(p.c2)
    local tint = copy3(p.window or p.background)
    if not c2 or not tint then return nil end

    caps = type(caps) == "table" and caps or {}
    local prefix = type(caps.prefix) == "string" and caps.prefix or "Palettes:"

    local accentVal = "custom"
    if caps.accents and type(spec.accentKey) == "string" then
        accentVal = prefix .. spec.accentKey
    end

    local glowVal
    if spec.customGlow then
        if caps.glows and type(spec.buttonGlow) == "string" then
            glowVal = prefix .. spec.buttonGlow
        else
            glowVal = spec.fallbackGlow
        end
    else
        glowVal = spec.buttonGlow
    end

    local raw = {
        accent = accentVal,
        accentColor = copy3(c2),
        font = spec.font,
        gameText = spec.gameText == true,
        textOutline = spec.textOutline,
        textShadow = spec.textShadow ~= false,
        barTexture = spec.barTexture,
        barBack = spec.barBack,
        windowBar = spec.windowBar,
        windowBack = spec.windowBack,
        shellStyle = "daylight",
        windowMotion = (caps.motions and type(spec.windowMotion) == "string") and (prefix .. spec.windowMotion) or nil,
        buttonGlow = glowVal,
        soundKinds = copySoundKinds(),
        windowTint = "custom",
        windowTintColor = tint,
        borderColor = spec.borderColor,
        shadowColor = spec.shadowColor,
        borderPx = spec.borderPx,
        cornerPx = spec.cornerPx,
        shadowPx = spec.shadowPx,
        borderAlpha = spec.borderAlpha,
        shadowAlpha = spec.shadowAlpha,
        windowAlpha = spec.windowAlpha,
        heavyBorder = spec.heavyBorder == true,
        gradientBorder = spec.gradientBorder == true,
    }

    local settings = {}
    for k, v in pairs(raw) do
        if APPEARANCE_THEME_ALLOWED_KEYS[k] and v ~= nil then
            settings[k] = v
        end
    end

    local desc = type(spec.desc) == "string" and (spec.desc .. " " .. APPEARANCE_THEME_HINT) or APPEARANCE_THEME_HINT
    return {
        label = spec.label or p.name or spec.key,
        desc = desc,
        settings = settings,
    }
end

function ns.registerAppearanceThemes(view)
    if type(view) ~= "table" then return 0 end

    local caps = {
        prefix = pluginPrefix(view),
        accents = false,
        motions = false,
        glows = false,
    }

    -- Register companion 1.9 / 1.20 building blocks first so themes can reference them.
    if type(view.AddAccent) == "function" then
        local accentCount = 0
        for i = 1, #APPEARANCE_THEMES do
            local spec = APPEARANCE_THEMES[i]
            local p = type(ns.byId) == "table" and ns.byId[spec.palette] or nil
            local stops = ns.buildAppearanceAccentStops(spec)
            if type(spec.accentKey) == "string" and stops then
                local ok, added = pcall(view.AddAccent, spec.accentKey, {
                    label = (p and p.name) or spec.label or spec.accentKey,
                    stops = stops,
                })
                if ok and added ~= false then accentCount = accentCount + 1 end
            end
        end
        caps.accents = accentCount > 0
    end

    if type(view.AddWindowMotion) == "function" then
        local motionCount = 0
        for i = 1, #WINDOW_MOTIONS do
            local m = WINDOW_MOTIONS[i]
            local ok, added = pcall(view.AddWindowMotion, m.key, {
                label = m.label,
                open = m.open,
                close = m.close,
            })
            if ok and added ~= false then motionCount = motionCount + 1 end
        end
        caps.motions = motionCount > 0
    end

    if type(view.AddGlowStyle) == "function" then
        local glowCount = 0
        for i = 1, #GLOW_STYLES do
            local g = GLOW_STYLES[i]
            local ok, added = pcall(view.AddGlowStyle, g.key, {
                label = g.label,
                lap = g.lap,
                draw = g.draw,
            })
            if ok and added ~= false then glowCount = glowCount + 1 end
        end
        caps.glows = glowCount > 0
    end

    if type(view.AddFrameStyle) == "function" then
        for i = 1, #FRAME_STYLES do
            local fs = FRAME_STYLES[i]
            pcall(view.AddFrameStyle, fs.key, {
                label = fs.label,
                desc = fs.desc,
                row = fs.row == true,
                line = fs.line == true,
                ring = fs.ring,
                sizes = fs.sizes,
            })
        end
    end

    if type(view.AddTheme) ~= "function" then return 0 end

    local count = 0
    for i = 1, #APPEARANCE_THEMES do
        local spec = APPEARANCE_THEMES[i]
        local def = ns.buildAppearanceTheme(spec, caps)
        if def then
            local ok, added = pcall(view.AddTheme, spec.key, def)
            if ok and added ~= false then count = count + 1 end
        end
    end
    return count
end
