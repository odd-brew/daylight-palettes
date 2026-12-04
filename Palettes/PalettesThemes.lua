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

local APPEARANCE_THEME_HINT = "Applies colours, typography, textures, borders, motion, and glow. Open Plugins > Palettes for full 9-layer Presets and unit-frame Looks."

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
-- Native DaylightUI frame pieces (no StandIn, no hooks, combat-safe).
-- ---------------------------------------------------------------------

local FRAME_STYLES = {
    {
        key = "slimline",
        label = "Slimline",
        desc = "Slimline: a compact bar with the name row above it and a hairline power line underneath.",
        row = true,
        line = true,
        ring = 0.50,
        sizes = {
            player = { height = 22, powerHeight = 4, tabHeight = 14 },
            target = { height = 22, powerHeight = 4, tabHeight = 14 },
            party = { height = 18, powerHeight = 3, tabHeight = 12, spacing = 38 },
        },
    },
    {
        key = "crest",
        label = "Crest",
        desc = "Crest: a balanced framed bar with a crisp top name row and centered portrait ring.",
        row = true,
        line = false,
        ring = 0.56,
        sizes = {
            player = { height = 30, powerHeight = 8, tabHeight = 15 },
            target = { height = 30, powerHeight = 8, tabHeight = 15 },
        },
    },
}

-- ---------------------------------------------------------------------
-- 4. Complete Appearance Theme Definitions (8 Core + 8 Novelty)
-- Uses DaylightUI's native shellStyle = "daylight" so rounded corners,
-- accent/gradient borders, tinted shadows, and slanted unit frames/nameplates
-- all align natively.
-- ---------------------------------------------------------------------

local APPEARANCE_THEMES = {
    -- 8 Core themes (first 5 preserved in original order for stability)
    {
        key = "palettes_ember", palette = "ember", category = "core",
        accentKey = "ember",
        font = "fira", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "grain", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "weighted",
        buttonGlow = "hearth", customGlow = true, fallbackGlow = "breathe",
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 5, shadowPx = 6,
        borderAlpha = 1.0, shadowAlpha = 0.42, windowAlpha = 0.90,
        heavyBorder = false, gradientBorder = false,
        desc = "Warm ember slate, grain bars, Fira Sans type, weighted motion, and hearth pulse glow.",
    },
    {
        key = "palettes_alliance", palette = "sapphire-crown", category = "core",
        accentKey = "alliance",
        font = "barlow", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "brushed", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "crisp",
        buttonGlow = "shine", customGlow = false,
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 4, shadowPx = 5,
        borderAlpha = 1.0, shadowAlpha = 0.38, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = false,
        desc = "Royal navy surfaces, brushed bars, Barlow Condensed type, crisp motion, and shine glow.",
    },
    {
        key = "palettes_horde", palette = "ironbanner", category = "core",
        accentKey = "horde",
        font = "russo", gameText = false, textOutline = "THICKOUTLINE", textShadow = true,
        barTexture = "grain", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "weighted",
        buttonGlow = "hearth", customGlow = true, fallbackGlow = "breathe",
        borderColor = "shell", shadowColor = "black",
        borderPx = 3, cornerPx = 2, shadowPx = 6,
        borderAlpha = 1.0, shadowAlpha = 0.45, windowAlpha = 0.92,
        heavyBorder = true, gradientBorder = false,
        desc = "Blackened iron surfaces, bold Russo type, heavy dark borders, weighted motion, and hearth pulse glow.",
    },
    {
        key = "palettes_tidemark", palette = "tide", category = "core",
        accentKey = "tidemark",
        font = "lato", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "silk", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "crisp",
        buttonGlow = "breathe", customGlow = false,
        borderColor = "shell", shadowColor = "black",
        borderPx = 1, cornerPx = 2, shadowPx = 0,
        borderAlpha = 0.95, shadowAlpha = 0.25, windowAlpha = 0.86,
        heavyBorder = false, gradientBorder = false,
        desc = "Deep sea-slate surfaces, silk bars, hairline borders, crisp motion, and calm breathing glow.",
    },
    {
        key = "palettes_kirintor", palette = "kirintor", category = "core",
        accentKey = "kirintor",
        font = "poppins", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "glass", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "drift",
        buttonGlow = "stardust", customGlow = true, fallbackGlow = "twinkle",
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 6, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.36, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = true,
        desc = "Arcane violet stone, glass bars, drifting windows, gradient borders, and stardust glow.",
    },
    -- 3 Original Novelty themes (preserved in original order for stability)
    {
        key = "palettes_spitfire", palette = "spitfire", category = "novelty",
        accentKey = "spitfire",
        font = "russo", gameText = false, textOutline = "THICKOUTLINE", textShadow = true,
        barTexture = "slant", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "swoop",
        buttonGlow = "scanline", customGlow = true, fallbackGlow = "comet",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 3, cornerPx = 4, shadowPx = 5,
        borderAlpha = 1.0, shadowAlpha = 0.45, windowAlpha = 0.90,
        heavyBorder = true, gradientBorder = true,
        desc = "Volcanic charcoal, slant bars, heavy flame-gradient borders, tinted shadows, swoop motion, and scanline glow.",
    },
    {
        key = "palettes_outrun", palette = "outrun", category = "novelty",
        accentKey = "outrun",
        font = "chakra", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "glass", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "swoop",
        buttonGlow = "scanline", customGlow = true, fallbackGlow = "comet",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 2, cornerPx = 6, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.42, windowAlpha = 0.86,
        heavyBorder = false, gradientBorder = true,
        desc = "Midnight violet grid, Chakra tech type, sunset-gradient borders, neon-tinted shadows, swoop motion, and scanline glow.",
    },
    {
        key = "palettes_starlight", palette = "starlight", category = "novelty",
        accentKey = "starlight",
        font = "poppins", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "tube", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "drift",
        buttonGlow = "stardust", customGlow = true, fallbackGlow = "twinkle",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 2, cornerPx = 8, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.38, windowAlpha = 0.86,
        heavyBorder = false, gradientBorder = true,
        desc = "Starry midnight indigo, tube bars, rose-gold gradient borders, tinted shadows, drifting windows, and stardust glow.",
    },
    -- 3 Expanded Core themes
    {
        key = "palettes_gilded", palette = "gilded", category = "core",
        accentKey = "gilded",
        font = "archivo", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "brushed", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "weighted",
        buttonGlow = "shine", customGlow = false,
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 3, shadowPx = 5,
        borderAlpha = 1.0, shadowAlpha = 0.40, windowAlpha = 0.90,
        heavyBorder = false, gradientBorder = true,
        desc = "Obsidian and burnished gold, brushed bars, Archivo Narrow type, weighted motion, and warm shine glow.",
    },
    {
        key = "palettes_pine", palette = "pine", category = "core",
        accentKey = "pine",
        font = "inter", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "silk", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "drift",
        buttonGlow = "breathe", customGlow = false,
        borderColor = "shell", shadowColor = "black",
        borderPx = 1, cornerPx = 6, shadowPx = 4,
        borderAlpha = 0.95, shadowAlpha = 0.34, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = false,
        desc = "Deep evergreen slate, silk bars, Inter type, soft rounded corners, drifting motion, and breathing glow.",
    },
    {
        key = "palettes_dusk", palette = "dusk", category = "core",
        accentKey = "dusk",
        font = "atkinson", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "tube", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "crisp",
        buttonGlow = "stardust", customGlow = true, fallbackGlow = "twinkle",
        borderColor = "shell", shadowColor = "black",
        borderPx = 1, cornerPx = 5, shadowPx = 3,
        borderAlpha = 0.95, shadowAlpha = 0.32, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = false,
        desc = "Soft twilight charcoal, tube bars, Atkinson Hyperlegible type, crisp motion, and subtle stardust glow.",
    },
    -- 5 Expanded Novelty themes (completing all 8 castGradient palettes)
    {
        key = "palettes_mutagen", palette = "mutagen", category = "novelty",
        accentKey = "mutagen",
        font = "chakra", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "slant", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "swoop",
        buttonGlow = "caustic", customGlow = true, fallbackGlow = "comet",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 2, cornerPx = 3, shadowPx = 5,
        borderAlpha = 1.0, shadowAlpha = 0.44, windowAlpha = 0.90,
        heavyBorder = true, gradientBorder = true,
        desc = "Alchemical fel darks, slant bars, Chakra tech type, heavy acid-gradient borders, swoop motion, and caustic glow.",
    },
    {
        key = "palettes_brazier", palette = "brazier", category = "novelty",
        accentKey = "brazier",
        font = "russo", gameText = false, textOutline = "THICKOUTLINE", textShadow = true,
        barTexture = "grain", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "weighted",
        buttonGlow = "hearth", customGlow = true, fallbackGlow = "breathe",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 3, cornerPx = 2, shadowPx = 6,
        borderAlpha = 1.0, shadowAlpha = 0.46, windowAlpha = 0.92,
        heavyBorder = true, gradientBorder = true,
        desc = "Forge-coal charcoal, grain bars, Russo bold type, heavy molten-copper borders, weighted motion, and hearth pulse glow.",
    },
    {
        key = "palettes_marquee", palette = "marquee", category = "novelty",
        accentKey = "marquee",
        font = "barlow", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "tube", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "swoop",
        buttonGlow = "marquee", customGlow = true, fallbackGlow = "shine",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 2, cornerPx = 6, shadowPx = 5,
        borderAlpha = 1.0, shadowAlpha = 0.42, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = true,
        desc = "Cinema velvet darks, tube bars, Barlow Condensed type, warm gold-gradient borders, swoop motion, and marquee bulb glow.",
    },
    {
        key = "palettes_alembic", palette = "alembic", category = "novelty",
        accentKey = "alembic",
        font = "poppins", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "glass", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "drift",
        buttonGlow = "caustic", customGlow = true, fallbackGlow = "twinkle",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 2, cornerPx = 7, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.40, windowAlpha = 0.86,
        heavyBorder = false, gradientBorder = true,
        desc = "Apothecary indigo glass, Poppins type, emerald-gradient borders, tinted shadows, drifting motion, and caustic glow.",
    },
    {
        key = "palettes_console", palette = "console", category = "novelty",
        accentKey = "console",
        font = "expressway", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "silk", barBack = "daylight", windowBar = "general", windowBack = "general",
        windowMotion = "snap",
        buttonGlow = "scanline", customGlow = true, fallbackGlow = "comet",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 1, cornerPx = 0, shadowPx = 3,
        borderAlpha = 1.0, shadowAlpha = 0.36, windowAlpha = 0.90,
        heavyBorder = false, gradientBorder = true,
        desc = "Phosphor CRT terminal, silk bars, crisp square corners, Expressway type, instant snap motion, and scanline glow.",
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
