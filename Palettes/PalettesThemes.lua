-- PalettesThemes.lua: Full-stack DaylightUI 1.20 / 1.21+ General > Appearance > Themes
-- integration. Registers multi-stop accents (AddAccent), window open/close motions
-- (AddWindowMotion), procedural shell renderers (AddShellStyle), button glow animations
-- (AddGlowStyle), UI sound sets (AddSoundSet), and complete Appearance themes (AddTheme).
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

local function unpackRGBA(c, fallbackR, fallbackG, fallbackB, fallbackA)
    if type(c) == "table" and type(c[1]) == "number" then
        return c[1], c[2] or 0, c[3] or 0, c[4] ~= nil and c[4] or (fallbackA or 1)
    end
    return fallbackR or 0, fallbackG or 0, fallbackB or 0, fallbackA or 1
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

local APPEARANCE_THEME_HINT = "Applies colours, typography, textures, shell borders, motion, glow, and sounds. Open Plugins > Palettes for full 9-layer Presets and unit-frame Looks."

-- ---------------------------------------------------------------------
-- 1. Window Motions (DaylightUI API 1.20: view.AddWindowMotion)
-- ---------------------------------------------------------------------

local WINDOW_MOTIONS = {
    {
        key = "weighted",
        label = "Weighted",
        open = function(m, t)
            local smooth = t * t * (3 - 2 * t)
            m:Alpha(smooth)
            m:Offset(0, 14 * (1 - t))
        end,
        close = function(m, t)
            m:Alpha(1 - t)
            m:Offset(0, -10 * t)
        end,
    },
    {
        key = "crisp",
        label = "Crisp",
        open = function(m, t)
            m:Alpha(clamp01(t * 1.35))
            m:Offset(0, -6 * (1 - t))
        end,
        close = function(m, t)
            m:Alpha(clamp01(1 - t * 1.25))
            m:Offset(0, -4 * t)
        end,
    },
    {
        key = "swoop",
        label = "Swoop",
        open = function(m, t)
            m:Alpha(t)
            m:Offset(-28 * (1 - t), 0)
        end,
        close = function(m, t)
            m:Alpha(1 - t)
            m:Offset(18 * t, -6 * t)
        end,
    },
    {
        key = "drift",
        label = "Drift",
        open = function(m, t)
            m:Alpha(math.sin(t * math.pi * 0.5))
            m:Offset(0, -18 * (1 - t))
        end,
        close = function(m, t)
            m:Alpha(math.cos(t * math.pi * 0.5))
            m:Offset(0, 12 * t)
        end,
    },
}

-- ---------------------------------------------------------------------
-- 2. Procedural Shell Styles (DaylightUI API 1.20: view.AddShellStyle)
-- ---------------------------------------------------------------------

local function ensureEdgeTex(layer, key, sublayer)
    local t = layer[key]
    if not t and type(layer.CreateTexture) == "function" then
        t = layer:CreateTexture(nil, "BORDER", nil, sublayer or 0)
        layer[key] = t
    end
    return t
end

local function placeEdges(layer, prefix, inset, thickness, r, g, b, a, sublayer)
    local top = ensureEdgeTex(layer, prefix .. "T", sublayer)
    local bot = ensureEdgeTex(layer, prefix .. "B", sublayer)
    local left = ensureEdgeTex(layer, prefix .. "L", sublayer)
    local right = ensureEdgeTex(layer, prefix .. "R", sublayer)
    if not (top and bot and left and right) then return end

    top:ClearAllPoints()
    top:SetPoint("TOPLEFT", layer, "TOPLEFT", inset, -inset)
    top:SetPoint("TOPRIGHT", layer, "TOPRIGHT", -inset, -inset)
    top:SetHeight(thickness)
    top:SetColorTexture(r, g, b, a)
    top:Show()

    bot:ClearAllPoints()
    bot:SetPoint("BOTTOMLEFT", layer, "BOTTOMLEFT", inset, inset)
    bot:SetPoint("BOTTOMRIGHT", layer, "BOTTOMRIGHT", -inset, inset)
    bot:SetHeight(thickness)
    bot:SetColorTexture(r, g, b, a)
    bot:Show()

    left:ClearAllPoints()
    left:SetPoint("TOPLEFT", layer, "TOPLEFT", inset, -(inset + thickness))
    left:SetPoint("BOTTOMLEFT", layer, "BOTTOMLEFT", inset, inset + thickness)
    left:SetWidth(thickness)
    left:SetColorTexture(r, g, b, a)
    left:Show()

    right:ClearAllPoints()
    right:SetPoint("TOPRIGHT", layer, "TOPRIGHT", -inset, -(inset + thickness))
    right:SetPoint("BOTTOMRIGHT", layer, "BOTTOMRIGHT", -inset, inset + thickness)
    right:SetWidth(thickness)
    right:SetColorTexture(r, g, b, a)
    right:Show()
end

local function placeBracketCorner(layer, prefix, anchor, xSign, ySign, thick, arm, r, g, b, a)
    local hBar = ensureEdgeTex(layer, prefix .. "H", 2)
    local vBar = ensureEdgeTex(layer, prefix .. "V", 2)
    if not (hBar and vBar) then return end

    hBar:ClearAllPoints()
    hBar:SetPoint(anchor, layer, anchor, 0, 0)
    hBar:SetSize(arm, thick)
    hBar:SetColorTexture(r, g, b, a)
    hBar:Show()

    vBar:ClearAllPoints()
    vBar:SetPoint(anchor, layer, anchor, 0, 0)
    vBar:SetSize(thick, arm)
    vBar:SetColorTexture(r, g, b, a)
    vBar:Show()
end

local SHELL_STYLES = {
    {
        key = "forged",
        label = "Forged Bezel",
        desc = "Heavy outer rim with an inset metallic highlight rule.",
        hide = { "border", "band", "bevel" },
        lean = false,
        layout = function(layer, look)
            if type(layer) ~= "table" or type(look) ~= "table" then return end
            local px = math.max(1, math.floor((tonumber(look.borderPx) or 2) + 0.5))
            local br, bg, bb, ba = unpackRGBA(look.border, 0.25, 0.20, 0.16, 1)
            local dr, dg, db, da = unpackRGBA(look.band, br, bg, bb, ba)
            placeEdges(layer, "palForgedOut", 0, px, br, bg, bb, ba, 0)
            placeEdges(layer, "palForgedIn", px + 1, 1,
                math.min(1, dr * 1.18 + 0.06),
                math.min(1, dg * 1.18 + 0.06),
                math.min(1, db * 1.18 + 0.06),
                clamp01(da * 0.72), 1)
        end,
    },
    {
        key = "etched",
        label = "Etched Hairline",
        desc = "Crisp hairline border with a delicate recessed inner frame.",
        hide = { "border", "band", "bevel" },
        lean = false,
        layout = function(layer, look)
            if type(layer) ~= "table" or type(look) ~= "table" then return end
            local px = math.max(1, math.min(2, math.floor((tonumber(look.borderPx) or 1) + 0.5)))
            local br, bg, bb, ba = unpackRGBA(look.border, 0.35, 0.42, 0.48, 1)
            placeEdges(layer, "palEtchOut", 0, px, br, bg, bb, ba, 0)
            placeEdges(layer, "palEtchIn", px + 2, 1, br, bg, bb, clamp01(ba * 0.42), 1)
        end,
    },
    {
        key = "brackets",
        label = "Corner Brackets",
        desc = "Subtle perimeter frame anchored by luminous HUD corner brackets.",
        hide = { "border", "band", "bevel" },
        lean = false,
        layout = function(layer, look)
            if type(layer) ~= "table" or type(look) ~= "table" then return end
            local px = math.max(1, math.floor((tonumber(look.borderPx) or 2) + 0.5))
            local br, bg, bb, ba = unpackRGBA(look.border, 0.22, 0.88, 1.0, 1)
            placeEdges(layer, "palBrkBase", 0, 1, br, bg, bb, clamp01(ba * 0.35), 0)
            local arm = math.max(6, px * 4 + 4)
            if type(look.w) == "number" and type(look.h) == "number" then
                local cap = math.floor(math.min(look.w, look.h) * 0.35)
                if cap >= 3 and arm > cap then arm = cap end
            end
            placeBracketCorner(layer, "palBrkTL", "TOPLEFT", 1, -1, px, arm, br, bg, bb, ba)
            placeBracketCorner(layer, "palBrkTR", "TOPRIGHT", -1, -1, px, arm, br, bg, bb, ba)
            placeBracketCorner(layer, "palBrkBL", "BOTTOMLEFT", 1, 1, px, arm, br, bg, bb, ba)
            placeBracketCorner(layer, "palBrkBR", "BOTTOMRIGHT", -1, 1, px, arm, br, bg, bb, ba)
        end,
    },
}

-- ---------------------------------------------------------------------
-- 3. Procedural Button Glow Styles (DaylightUI API 1.9: view.AddGlowStyle)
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
-- 4. UI Sound Sets (DaylightUI API 1.20: view.AddSoundSet)
-- Verified unmuted WoW: Forever UI FileDataIDs (never in DaylightUI Sound.GAME).
-- Omitted keys cleanly inherit DaylightUI's own soft UI sounds.
-- ---------------------------------------------------------------------

local SOUND_SETS = {
    {
        key = "hearth",
        label = "Hearth",
        sounds = {
            toggle = 567407,
            snap = 567407,
            apply = 567409,
            done = 567409,
        },
    },
    {
        key = "iron",
        label = "Iron",
        sounds = {
            toggle = 567407,
            snap = 567416,
            apply = 1489541,
            done = 567416,
        },
    },
    {
        key = "arcane",
        label = "Arcane",
        sounds = {
            toggle = 568016,
            snap = 568016,
            apply = 1489459,
            done = 567409,
        },
    },
    {
        key = "arcade",
        label = "Arcade",
        sounds = {
            toggle = 567416,
            snap = 567416,
            apply = 1489541,
            done = 1489459,
        },
    },
}

-- ---------------------------------------------------------------------
-- 5. Complete Appearance Theme Definitions (5 Core + 3 Novelty)
-- ---------------------------------------------------------------------

local APPEARANCE_THEMES = {
    -- 5 Core themes
    {
        key = "palettes_ember", palette = "ember", category = "core",
        accentKey = "ember",
        font = "fira", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "grain", barBack = "daylight", windowBar = "general", windowBack = "general",
        shellStyle = "forged", windowMotion = "weighted",
        buttonGlow = "hearth", customGlow = true, fallbackGlow = "breathe",
        soundSet = "hearth",
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 5, shadowPx = 6,
        borderAlpha = 1.0, shadowAlpha = 0.42, windowAlpha = 0.90,
        heavyBorder = false, gradientBorder = false,
        desc = "Warm ember slate, grain bars, forged bezels, weighted motion, and hearth pulse glow.",
    },
    {
        key = "palettes_alliance", palette = "sapphire-crown", category = "core",
        accentKey = "alliance",
        font = "barlow", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "brushed", barBack = "daylight", windowBar = "general", windowBack = "general",
        shellStyle = "etched", windowMotion = "crisp",
        buttonGlow = "shine", customGlow = false,
        soundSet = nil, -- DaylightUI soft sounds
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 4, shadowPx = 5,
        borderAlpha = 1.0, shadowAlpha = 0.38, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = false,
        desc = "Royal navy surfaces, brushed bars, etched hairline frames, crisp motion, and shine glow.",
    },
    {
        key = "palettes_horde", palette = "ironbanner", category = "core",
        accentKey = "horde",
        font = "russo", gameText = false, textOutline = "THICKOUTLINE", textShadow = true,
        barTexture = "grain", barBack = "daylight", windowBar = "general", windowBack = "general",
        shellStyle = "forged", windowMotion = "weighted",
        buttonGlow = "hearth", customGlow = true, fallbackGlow = "breathe",
        soundSet = "iron",
        borderColor = "shell", shadowColor = "black",
        borderPx = 3, cornerPx = 2, shadowPx = 6,
        borderAlpha = 1.0, shadowAlpha = 0.45, windowAlpha = 0.92,
        heavyBorder = true, gradientBorder = false,
        desc = "Blackened iron surfaces, bold Russo type, forged bezels, weighted motion, and iron audio.",
    },
    {
        key = "palettes_tidemark", palette = "tide", category = "core",
        accentKey = "tidemark",
        font = "lato", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "silk", barBack = "daylight", windowBar = "general", windowBack = "general",
        shellStyle = "etched", windowMotion = "crisp",
        buttonGlow = "breathe", customGlow = false,
        soundSet = nil, -- DaylightUI soft sounds
        borderColor = "shell", shadowColor = "black",
        borderPx = 1, cornerPx = 2, shadowPx = 0,
        borderAlpha = 0.95, shadowAlpha = 0.25, windowAlpha = 0.86,
        heavyBorder = false, gradientBorder = false,
        desc = "Deep sea-slate surfaces, silk bars, etched hairlines, crisp motion, and calm breathing glow.",
    },
    {
        key = "palettes_kirintor", palette = "kirintor", category = "core",
        accentKey = "kirintor",
        font = "poppins", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "glass", barBack = "daylight", windowBar = "general", windowBack = "general",
        shellStyle = "etched", windowMotion = "drift",
        buttonGlow = "stardust", customGlow = true, fallbackGlow = "twinkle",
        soundSet = "arcane",
        borderColor = "shell", shadowColor = "black",
        borderPx = 2, cornerPx = 6, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.36, windowAlpha = 0.88,
        heavyBorder = false, gradientBorder = true,
        desc = "Arcane violet stone, glass bars, drifting windows, stardust glow, and crystalline chimes.",
    },
    -- 3 Novelty themes
    {
        key = "palettes_spitfire", palette = "spitfire", category = "novelty",
        accentKey = "spitfire",
        font = "russo", gameText = false, textOutline = "THICKOUTLINE", textShadow = true,
        barTexture = "slant", barBack = "daylight", windowBar = "general", windowBack = "general",
        shellStyle = "brackets", windowMotion = "swoop",
        buttonGlow = "scanline", customGlow = true, fallbackGlow = "comet",
        soundSet = "iron",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 3, cornerPx = 4, shadowPx = 5,
        borderAlpha = 1.0, shadowAlpha = 0.45, windowAlpha = 0.90,
        heavyBorder = true, gradientBorder = true,
        desc = "Volcanic charcoal, slant bars, HUD corner brackets, swooping motion, and scanline chase glow.",
    },
    {
        key = "palettes_outrun", palette = "outrun", category = "novelty",
        accentKey = "outrun",
        font = "chakra", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "glass", barBack = "daylight", windowBar = "general", windowBack = "general",
        shellStyle = "brackets", windowMotion = "swoop",
        buttonGlow = "scanline", customGlow = true, fallbackGlow = "comet",
        soundSet = "arcade",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 2, cornerPx = 6, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.42, windowAlpha = 0.86,
        heavyBorder = false, gradientBorder = true,
        desc = "Midnight violet grid, Chakra tech type, corner brackets, swoop motion, and arcade audio.",
    },
    {
        key = "palettes_starlight", palette = "starlight", category = "novelty",
        accentKey = "starlight",
        font = "poppins", gameText = false, textOutline = "OUTLINE", textShadow = true,
        barTexture = "tube", barBack = "daylight", windowBar = "general", windowBack = "general",
        shellStyle = "brackets", windowMotion = "drift",
        buttonGlow = "stardust", customGlow = true, fallbackGlow = "twinkle",
        soundSet = "arcane",
        borderColor = "accent", shadowColor = "accent",
        borderPx = 2, cornerPx = 8, shadowPx = 4,
        borderAlpha = 1.0, shadowAlpha = 0.38, windowAlpha = 0.86,
        heavyBorder = false, gradientBorder = true,
        desc = "Starry midnight indigo, tube bars, corner brackets, drifting windows, and stardust shimmer.",
    },
}

ns.appearanceThemes = APPEARANCE_THEMES
ns.appearanceThemeAllowedKeys = APPEARANCE_THEME_ALLOWED_KEYS
ns.appearanceWindowMotions = WINDOW_MOTIONS
ns.appearanceShellStyles = SHELL_STYLES
ns.appearanceGlowStyles = GLOW_STYLES
ns.appearanceSoundSets = SOUND_SETS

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

    local soundKinds
    if type(spec.soundSet) == "string" and caps.sounds then
        local setKey = prefix .. spec.soundSet
        soundKinds = {
            windows = "soft",
            clicks = "soft",
            toggles = setKey,
            snaps = setKey,
            confirms = setKey,
        }
    else
        soundKinds = {
            windows = "soft",
            clicks = "soft",
            toggles = "soft",
            snaps = "soft",
            confirms = "soft",
        }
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
        shellStyle = (caps.shells and type(spec.shellStyle) == "string") and (prefix .. spec.shellStyle) or nil,
        windowMotion = (caps.motions and type(spec.windowMotion) == "string") and (prefix .. spec.windowMotion) or nil,
        buttonGlow = glowVal,
        soundKinds = soundKinds,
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
        shells = false,
        glows = false,
        sounds = false,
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

    if type(view.AddShellStyle) == "function" then
        local shellCount = 0
        for i = 1, #SHELL_STYLES do
            local s = SHELL_STYLES[i]
            local ok, added = pcall(view.AddShellStyle, s.key, {
                label = s.label,
                desc = s.desc,
                hide = s.hide,
                layout = s.layout,
                lean = s.lean == true,
            })
            if ok and added ~= false then shellCount = shellCount + 1 end
        end
        caps.shells = shellCount > 0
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

    if type(view.AddSoundSet) == "function" then
        local soundCount = 0
        for i = 1, #SOUND_SETS do
            local ss = SOUND_SETS[i]
            local ok, added = pcall(view.AddSoundSet, ss.key, {
                label = ss.label,
                sounds = ss.sounds,
            })
            if ok and added ~= false then soundCount = soundCount + 1 end
        end
        caps.sounds = soundCount > 0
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
