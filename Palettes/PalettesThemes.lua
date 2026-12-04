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
}

-- ---------------------------------------------------------------------
-- 3. Complete Appearance Theme Definitions (5 Core + 3 Novelty)
-- Uses DaylightUI's native shellStyle = "daylight" so rounded corners,
-- accent/gradient borders, tinted shadows, and slanted unit frames/nameplates
-- all align natively.
-- ---------------------------------------------------------------------

local APPEARANCE_THEMES = {
    -- 5 Core themes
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
    -- 3 Novelty themes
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
}

ns.appearanceThemes = APPEARANCE_THEMES
ns.appearanceThemeAllowedKeys = APPEARANCE_THEME_ALLOWED_KEYS
ns.appearanceWindowMotions = WINDOW_MOTIONS
ns.appearanceGlowStyles = GLOW_STYLES

local function pluginPrefix(view)
    local name = type(view) == "table" and type(view.name) == "string" and view.name ~= "" and view.name or "Palettes"
    return name .. ":"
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
