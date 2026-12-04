-- Frame looks and Presets. A frame look is a bundle of DaylightUI
-- settings for the player and target frames. Palettes never registers a frame
-- style and never writes UnitFrames look.style, so every other frame stays put.
-- A Preset sets one palette and one frame look. Palettes stay color-only.
-- The snapshot lives in Palettes' saved data and profile settings, never LooksDB.
-- A pick waits out combat. API 1.7 and 1.8 keep colors and hide this page.

local _, ns = ...

local NEED_STYLES = "Palettes: Daylight UI is missing the settings frame looks need, so only colors are available."
local BOTH = "Palettes: Looks is also loaded. Turn Looks off; frame looks now live in Palettes."

-- One row per look. Every look carries the same keys, so switching never leaves
-- a value from the last one behind. Widths are settings: 187 draws 188 wide.
-- Trestle's 0.80 portrait scale draws a 55 px socket, so its name row is
-- 162.3 x 16 and the whole look is 225.3 x 55.
local LOOK_SPECS = {
    flagon = {
        style = "daylight", width = 187, height = 32, powerHeight = 11, ribbonGap = 2, tabHeight = 16, slant = true,
        border = 3, corner = 6, shadow = 4,
        portrait = "class", portraitLook = "socket", portraitShape = "round", ring = "class", ringWidth = "thin", scale = 0.80,
        dragon = false, nameOnBar = true, namePos = "bar",
        tabWidth = "fit", tabSlant = "frame", tabCorner = 6, tabShadow = 2,
        bigNumber = false, playerHealth = "both", targetHealth = "percentboth",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 11, big = 18, barFxStyle = "flow",
    },
    trestle = {
        style = "ribbon", width = 187, height = 24, powerHeight = 5, ribbonGap = 2, tabHeight = 16, slant = true,
        border = 3, corner = 4, shadow = 4,
        portrait = "class", portraitLook = "socket", portraitShape = "round", ring = "class", ringWidth = "normal", scale = 0.80,
        dragon = false, nameOnBar = false, namePos = "bar",
        tabWidth = "fit", tabSlant = "frame", tabCorner = 4, tabShadow = 2,
        bigNumber = false, playerHealth = "value", targetHealth = "percent",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 12, big = 18,
    },
    beam = {
        style = "daylight", width = 200, height = 42, powerHeight = 10, ribbonGap = 2, tabHeight = 16, slant = true,
        border = 6, corner = 2, shadow = 4,
        portrait = "class", portraitLook = "socket", portraitShape = "angled", ring = "dark", ringWidth = "thin", scale = 1.0,
        dragon = false, nameOnBar = false, namePos = "bar",
        tabWidth = "full", tabSlant = "frame", tabCorner = 2, tabShadow = 2,
        bigNumber = true, playerHealth = "both", targetHealth = "percent",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 11, big = 18,
    },
    stream = {
        style = "ribbon", width = 210, height = 24, powerHeight = 5, ribbonGap = 3, tabHeight = 16, slant = true,
        border = 4, corner = 2, shadow = 3,
        portrait = "class", portraitLook = "socket", portraitShape = "round", ring = "class", ringWidth = "thin", scale = 0.80,
        dragon = false, nameOnBar = false, namePos = "bar",
        tabWidth = "fit", tabSlant = "frame", tabCorner = 2, tabShadow = 2,
        bigNumber = false, playerHealth = "value", targetHealth = "percent",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 12, big = 18,
    },
    ledger = {
        style = "daylight", width = 196, height = 36, powerHeight = 10, ribbonGap = 2, tabHeight = 16, slant = false,
        border = 4, corner = 0, shadow = 2,
        portrait = "none", portraitLook = "socket", portraitShape = "square", ring = "dark", ringWidth = "normal", scale = 1.0,
        dragon = false, nameOnBar = true, namePos = "above",
        tabWidth = "fit", tabSlant = "off", tabCorner = 0, tabShadow = 0,
        bigNumber = false, playerHealth = "both", targetHealth = "percentboth",
        showPowerText = true, powerFormat = "percent", targetLevel = "foot",
        percent = 11, big = 18,
    },
    crest = {
        style = "daylight", width = 192, height = 46, powerHeight = 11, ribbonGap = 2, tabHeight = 17, slant = true,
        border = 8, corner = 8, shadow = 6,
        portrait = "3d", portraitLook = "classic", portraitShape = "round", ring = "class", ringWidth = "thick", scale = 1.05,
        dragon = true, nameOnBar = false, namePos = "bar",
        tabWidth = "fit", tabSlant = "frame", tabCorner = 6, tabShadow = 4,
        bigNumber = true, playerHealth = "value", targetHealth = "percent",
        showPowerText = false, powerFormat = "value", targetLevel = "ring",
        percent = 11, big = 22,
    },
    slate = {
        style = "ribbon", width = 188, height = 22, powerHeight = 4, ribbonGap = 2, tabHeight = 15, slant = false,
        border = 4, corner = 0, shadow = 2,
        portrait = "none", portraitLook = "socket", portraitShape = "square", ring = "dark", ringWidth = "thin", scale = 1.0,
        dragon = false, nameOnBar = false, namePos = "bar",
        tabWidth = "fit", tabSlant = "off", tabCorner = 0, tabShadow = 0,
        bigNumber = false, playerHealth = "value", targetHealth = "percent",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 11, big = 18,
    },
    anvil = {
        style = "daylight", width = 196, height = 32, powerHeight = 8, ribbonGap = 2, tabHeight = 0, slant = false,
        border = 5, corner = 0, shadow = 4,
        portrait = "3d", portraitLook = "classic", portraitShape = "square", ring = "dark", ringWidth = "thick", scale = 0.95,
        dragon = false, nameOnBar = true, namePos = "bar",
        tabWidth = "fit", tabSlant = "off", tabCorner = 0, tabShadow = 0,
        bigNumber = false, playerHealth = "both", targetHealth = "percent",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 11, big = 18,
    },
    channel = {
        style = "ribbon", width = 200, height = 28, powerHeight = 7, ribbonGap = 3, tabHeight = 15, slant = false,
        border = 2, corner = 6, shadow = 3,
        portrait = "class", portraitLook = "socket", portraitShape = "round", ring = "class", ringWidth = "thin", scale = 0.85,
        dragon = false, nameOnBar = false, namePos = "above",
        tabWidth = "fit", tabSlant = "off", tabCorner = 4, tabShadow = 2,
        bigNumber = false, playerHealth = "both", targetHealth = "percentboth",
        showPowerText = true, powerFormat = "percent", targetLevel = "foot",
        percent = 11, big = 18, barFxStyle = "tide",
    },
    chevron = {
        style = "daylight", width = 196, height = 30, powerHeight = 8, ribbonGap = 2, tabHeight = 15,
        slant = true, slantOuter = true, slantUnder = false, slantUnderOuter = false, ownAngle = true, lean = 0.50,
        border = 3, corner = 2, shadow = 4, shellBorderColor = "shell", shellShadowColor = "black",
        portrait = "3d", portraitLook = "socket", portraitShape = "square", portraitBox = "tall",
        ring = "class", ringWidth = "hairline", scale = 0.95,
        dragon = false, nameOnBar = false, namePos = "bar",
        tabWidth = "fit", tabSlant = "frame", tabCorner = 2, tabShadow = 2,
        bigNumber = false, playerHealth = "both", targetHealth = "percent",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 11, big = 18,
    },
    monolith = {
        style = "daylight", width = 204, height = 34, powerHeight = 9, ribbonGap = 2, tabHeight = 16,
        slant = false, slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
        border = 3, corner = 2, shadow = 4, shellBorderColor = "shell", shellShadowColor = "black",
        portrait = "class", portraitLook = "socket", portraitShape = "square", portraitBox = "wide",
        ring = "dark", ringWidth = "none", scale = 0.95,
        dragon = false, nameOnBar = true, namePos = "bar",
        tabWidth = "fit", tabSlant = "off", tabCorner = 2, tabShadow = 2,
        bigNumber = false, playerHealth = "both", targetHealth = "percentboth",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 11, big = 18, barFxStyle = "molten", playerBarFxFlip = false, targetBarFxFlip = true,
    },
    hotrod = {
        style = "daylight", width = 187, height = 32, powerHeight = 11, ribbonGap = 2, tabHeight = 16,
        slant = true, slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
        border = 3, corner = 6, shadow = 5, shellBorderColor = "accent", shellShadowColor = "accent",
        portrait = "3d", portraitLook = "socket", portraitShape = "angled", portraitBox = "square",
        ring = "class", ringWidth = "thin", scale = 0.90,
        dragon = false, nameOnBar = true, namePos = "bar",
        tabWidth = "fit", tabSlant = "frame", tabCorner = 6, tabShadow = 2,
        bigNumber = false, playerHealth = "both", targetHealth = "percentboth",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 11, big = 18, barFxStyle = "flow",
    },
    horizon = {
        style = "ribbon", width = 210, height = 28, powerHeight = 5, ribbonGap = 3, tabHeight = 16,
        slant = true, slantOuter = true, slantUnder = false, slantUnderOuter = false, ownAngle = true, lean = 0.50,
        border = 1, corner = 2, shadow = 4, shellBorderColor = "accent", shellShadowColor = "accent",
        portrait = "class", portraitLook = "socket", portraitShape = "round", portraitBox = "square",
        ring = "class", ringWidth = "hairline", scale = 0.80,
        dragon = false, nameOnBar = false, namePos = "bar",
        tabWidth = "fit", tabSlant = "frame", tabCorner = 2, tabShadow = 2,
        bigNumber = false, playerHealth = "value", targetHealth = "percent",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 12, big = 18,
    },
    biotank = {
        style = "daylight", width = 196, height = 32, powerHeight = 8, ribbonGap = 2, tabHeight = 0,
        slant = false, slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
        border = 4, corner = 0, shadow = 5, shellBorderColor = "accent", shellShadowColor = "accent",
        portrait = "3d", portraitLook = "classic", portraitShape = "square", portraitBox = "wide",
        ring = "dark", ringWidth = "hairline", scale = 0.95,
        dragon = false, nameOnBar = true, namePos = "bar",
        tabWidth = "fit", tabSlant = "off", tabCorner = 0, tabShadow = 0,
        bigNumber = false, playerHealth = "both", targetHealth = "percent",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 11, big = 18,
    },
    starlight_ribbon = {
        style = "ribbon", width = 200, height = 28, powerHeight = 7, ribbonGap = 3, tabHeight = 15,
        slant = false, slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
        border = 2, corner = 6, shadow = 4, shellBorderColor = "accent", shellShadowColor = "accent",
        portrait = "class", portraitLook = "socket", portraitShape = "round", portraitBox = "square",
        ring = "class", ringWidth = "thin", scale = 0.85,
        dragon = false, nameOnBar = false, namePos = "above",
        tabWidth = "fit", tabSlant = "off", tabCorner = 4, tabShadow = 2,
        bigNumber = false, playerHealth = "both", targetHealth = "percentboth",
        showPowerText = true, powerFormat = "percent", targetLevel = "foot",
        percent = 11, big = 18, barFxStyle = "tide",
    },
    brazier = {
        style = "daylight", width = 194, height = 30, powerHeight = 8, ribbonGap = 2, tabHeight = 15,
        slant = false, slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
        border = 3, corner = 0, shadow = 4, shellBorderColor = "accent", shellShadowColor = "accent",
        portrait = "3d", portraitLook = "classic", portraitShape = "square", portraitBox = "square",
        ring = "dark", ringWidth = "thick", scale = 0.95,
        dragon = false, nameOnBar = true, namePos = "bar",
        tabWidth = "fit", tabSlant = "off", tabCorner = 0, tabShadow = 2,
        bigNumber = false, playerHealth = "both", targetHealth = "percentboth",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 11, big = 18,
    },
    marquee = {
        style = "daylight", width = 198, height = 30, powerHeight = 7, ribbonGap = 2, tabHeight = 15,
        slant = true, slantOuter = true, slantUnder = false, slantUnderOuter = false, ownAngle = true, lean = 0.50,
        border = 2, corner = 2, shadow = 4, shellBorderColor = "accent", shellShadowColor = "accent",
        portrait = "class", portraitLook = "socket", portraitShape = "square", portraitBox = "wide",
        ring = "class", ringWidth = "hairline", scale = 0.90,
        dragon = false, nameOnBar = true, namePos = "bar",
        tabWidth = "fit", tabSlant = "frame", tabCorner = 2, tabShadow = 2,
        bigNumber = false, playerHealth = "both", targetHealth = "percent",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 11, big = 18,
    },
    alembic = {
        style = "ribbon", width = 196, height = 28, powerHeight = 6, ribbonGap = 3, tabHeight = 15,
        slant = false, slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
        border = 2, corner = 6, shadow = 4, shellBorderColor = "accent", shellShadowColor = "accent",
        portrait = "class", portraitLook = "socket", portraitShape = "round", portraitBox = "square",
        ring = "class", ringWidth = "thin", scale = 0.88,
        dragon = false, nameOnBar = false, namePos = "above",
        tabWidth = "fit", tabSlant = "off", tabCorner = 4, tabShadow = 2,
        bigNumber = false, playerHealth = "both", targetHealth = "percentboth",
        showPowerText = true, powerFormat = "percent", targetLevel = "foot",
        percent = 11, big = 18, barFxStyle = "tide",
    },
    console = {
        style = "ribbon", width = 192, height = 24, powerHeight = 4, ribbonGap = 2, tabHeight = 0,
        slant = false, slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
        border = 2, corner = 0, shadow = 3, shellBorderColor = "accent", shellShadowColor = "accent",
        portrait = "none", portraitLook = "socket", portraitShape = "square", portraitBox = "square",
        ring = "dark", ringWidth = "none", scale = 0.85,
        dragon = false, nameOnBar = true, namePos = "bar",
        tabWidth = "fit", tabSlant = "off", tabCorner = 0, tabShadow = 0,
        bigNumber = false, playerHealth = "value", targetHealth = "percent",
        showPowerText = false, powerFormat = "value", targetLevel = "foot",
        percent = 11, big = 18,
    },
    daylight_standard = {
        style = "daylight", width = 187, height = 43, powerHeight = 11, ribbonGap = 4, tabHeight = 16,
        slant = true, slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
        shellOwn = false, border = 8, corner = 6, shadow = 4, shellBorderColor = "shell", shellShadowColor = "black",
        portrait = "class", portraitLook = "socket", portraitShape = "round", portraitBox = "square", ring = "class", ringWidth = "normal", scale = 1.0,
        dragon = false, nameOnBar = false, namePos = "bar",
        tabOwn = false, tabWidth = "fit", tabSlant = "frame", tabCorner = 6, tabShadow = 4,
        bigNumber = true, playerHealth = "value", targetHealth = "percent",
        showPowerText = false, powerFormat = "value", targetLevel = "ring",
        percent = 12, big = 22,
    },
}

local FRAMES = {
    { id = "daylight_standard", name = "Daylight Standard", isDefault = true, desc = "Restores DaylightUI's native 187x43 slanted Player & Target frames with global border settings.", bestFor = "Daylight Default" },
    { id = "flagon", name = "Flagon", desc = "Slanted bar with round class socket and flowing health FX for smooth combat feedback.", bestFor = "All-Rounder, Solo Leveling" },
    { id = "trestle", name = "Trestle", desc = "Slim slanted bar with hung power rail and top name tab to save vertical screen space.", bestFor = "DPS, 5-Man Dungeons" },
    { id = "beam", name = "Beam", desc = "Tall slanted bar with angled portrait and big HP numbers for instant peripheral reads.", bestFor = "Tanking, Dungeons & Raids" },
    { id = "stream", name = "Stream", desc = "Slim slanted ribbon with floating name and class-ring portrait to cut mid-screen bulk.", bestFor = "Healing, Ranged DPS" },
    { id = "ledger", name = "Ledger", desc = "Square portrait-free bar with dual health and power readouts for clean resource tracking.", bestFor = "Mana Management, Raiding" },
    { id = "crest", name = "Crest", desc = "Tall hero bar with 3D portrait, thick class ring, and big numbers for classic presence.", bestFor = "Solo Questing, Tanking" },
    { id = "slate", name = "Slate", desc = "Flat 22px portrait-free strip with hairline power bar for the smallest combat footprint.", bestFor = "20/40-Man Raiding, Minimalists" },
    { id = "anvil", name = "Anvil", desc = "Flat 32px squared bar with square 3D portrait and thick dark rim for sturdy tank/melee reads.", bestFor = "Tanking, Melee DPS, Solo Questing" },
    { id = "channel", name = "Channel", desc = "Rounded 28px ribbon with separated power rail, power numbers, and gentle tide fill FX.", bestFor = "Casters, Healing, All-Rounder" },
    { id = "chevron", name = "Chevron Blade", desc = "Opposing dual-slanted 30px bar with steep lean, tall 3D portrait, and hairline ring.", bestFor = "Melee DPS, Dungeons, PvP" },
    { id = "monolith", name = "Monolith", desc = "Wide 34px ringless-portrait frame with panoramic class card, accent rim, and mirrored molten fill FX.", bestFor = "Tanking, Solo Questing, High-Contrast Setups" },
    { id = "hotrod", name = "Hot-Rod Flame", desc = "Slanted 32px charcoal bar with 3px accent-rimmed border, tinted shadow, angled 3D portrait, and animated flow fill.", bestFor = "Melee DPS, Dungeons, PvP" },
    { id = "horizon", name = "Horizon Grid", desc = "Dual-slanted 28px neon-trimmed ribbons with 1px accent borders, accent shadow glow, and hairline class ring.", bestFor = "Ranged DPS, PvP, Raiding" },
    { id = "biotank", name = "Bio-Tank", desc = "Squared 32px containment frame with wide square portrait, thick 4px accent rim, and tinted shadow.", bestFor = "Tanking, Melee DPS, Dungeons" },
    { id = "starlight_ribbon", name = "Starlight Ribbon", desc = "Rounded 28px ribbon with separated power rail, round class ring, accent trim, and tide fill.", bestFor = "Healing & Triage, Casters, Questing" },
    { id = "brazier", name = "Brazier", desc = "Squared 30px dungeon-stone frame with thick dark class/portrait ring, accent rim, and tinted shadow.", bestFor = "Dungeons, Solo Questing, Melee DPS" },
    { id = "marquee", name = "Marquee", desc = "Dual-slanted 30px arcade frame at 0.50 lean with wide portrait box, accent border, and tinted shadow.", bestFor = "PvP, Arena, Fast-Paced Cleave" },
    { id = "alembic", name = "Alembic", desc = "28px laboratory frame with round class-ring portrait, tide fill animation, and accent trim.", bestFor = "Healing & Triage, Casters, Dungeons" },
    { id = "console", name = "Console", desc = "Low-profile 24px portrait-free console bar with slim power rail and accent rim.", bestFor = "Raiding, Minimalists, Low-Distraction Play" },
}

-- Only these two frames are ever written. Everything else DaylightUI keeps is the player's.
local UNITS = { "player", "target" }
local STYLES = { "daylight", "ribbon" }
local SIZE_FIELDS = { "height", "powerHeight", "tabHeight" }

local function unitPairs(unit, spec)
    local isPlayer = unit == "player"
    local list = {}
    local function put(key, value) list[#list + 1] = { unit .. "." .. key, value } end
    local slantOn = spec.slant == true
    local outerOn = slantOn and spec.slantOuter == true
    local underInner = slantOn and spec.slantUnder == true
    local underOuter = outerOn and spec.slantUnderOuter == true
    local ownAng = slantOn and spec.ownAngle == true
    local leanVal = ownAng and (spec.lean or 0.21) or 0.21
    put("style", spec.style)
    put("width", spec.width)
    put("height", spec.height)
    put("powerHeight", spec.powerHeight)
    put("ribbonGap", spec.ribbonGap)
    put("tabHeight", spec.tabHeight)
    put("slant", slantOn)
    put("slantOuter", outerOn)
    put("slantUnder", underInner)
    put("slantUnderOuter", underOuter)
    put("ownAngle", ownAng)
    put("lean", leanVal)
    put("powerSlant", slantOn)
    put("powerSlantBoth", outerOn)
    put("powerSlantUnder", isPlayer and underInner or underOuter)
    put("powerSlantUnderLeft", isPlayer and underOuter or underInner)
    put("powerOwnAngle", ownAng)
    put("powerLean", leanVal)
    put("strata", "MEDIUM")
    put("showPower", true)
    put("powerAt", "inside")
    put("portraitAt", "frame")
    put("showName", true)
    put("showPercent", true)
    put("showLevel", not isPlayer)
    put("shell.own", spec.shellOwn ~= false)
    put("shell.borderPx", spec.border)
    put("shell.cornerPx", spec.corner)
    put("shell.shadowPx", spec.shadow)
    put("shell.borderColor", spec.shellBorderColor or "shell")
    put("shell.shadowColor", spec.shellShadowColor or "black")
    put("tab.own", spec.tabOwn ~= false)
    put("tab.width", spec.tabWidth)
    put("tab.at", "outer")
    put("tab.slant", slantOn and (spec.tabSlant or "frame") or "off")
    put("tab.align", "center")
    put("tab.color", "dark")
    put("tab.borderPx", 4)
    put("tab.cornerPx", spec.tabCorner)
    put("tab.shadowPx", spec.tabShadow)
    put("portrait", spec.portrait)
    put("portraitLook", spec.portraitLook)
    put("portraitShape", spec.portraitShape)
    put("portraitBox", spec.portraitBox or "square")
    put("portraitRing", spec.ring)
    put("portraitRingWidth", spec.ringWidth)
    put("portraitRingLine", true)
    put("portraitScale", spec.scale)
    if isPlayer then
        put("portraitDragon", spec.dragon)
        put("portraitDragonColor", "class")
    end
    put("nameOnBar", spec.nameOnBar)
    put("namePos", spec.namePos)
    put("nameX", 0)
    put("nameY", 0)
    put("bigNumber", spec.bigNumber)
    put("healthText", isPlayer and spec.playerHealth or spec.targetHealth)
    put("percentSign", true)
    put("healthTextPos", "inner")
    put("healthTextX", 0)
    put("healthTextY", 0)
    put("showPowerText", spec.showPowerText)
    put("powerFormat", spec.powerFormat)
    put("powerPercentSign", true)
    put("powerTextPos", "inner")
    if not isPlayer then put("levelPos", spec.targetLevel) end
    list[#list + 1] = { unit .. "Text.name", 12 }
    list[#list + 1] = { unit .. "Text.percent", spec.percent }
    list[#list + 1] = { unit .. "Text.big", spec.big }
    list[#list + 1] = { unit .. "Text.power", 0 }
    return list
end

-- FRAME_KEYS is the one key list every look fills. The sizes keys keep a style
-- swap from writing old heights back over a look. Flagon/Channel/Monolith add the extras.
local FRAME_KEYS = {}
local FRAME_VALUES = {}
local SIZE_KEYS = {}
local SIZE_BY_LOOK = {}
local EXTRA_KEYS = {}
local EXTRA_VALUES = {}

local function buildFrames()
    for u = 1, #UNITS do
        local unit = UNITS[u]
        local keys = unitPairs(unit, LOOK_SPECS.flagon)
        for i = 1, #keys do FRAME_KEYS[#FRAME_KEYS + 1] = keys[i][1] end
        for s = 1, #STYLES do
            for f = 1, #SIZE_FIELDS do
                SIZE_KEYS[#SIZE_KEYS + 1] = unit .. ".sizes." .. STYLES[s] .. "." .. SIZE_FIELDS[f]
            end
        end
    end
    for id, spec in pairs(LOOK_SPECS) do
        local values, sizes = {}, {}
        for u = 1, #UNITS do
            local unit = UNITS[u]
            local list = unitPairs(unit, spec)
            for i = 1, #list do values[list[i][1]] = list[i][2] end
            for f = 1, #SIZE_FIELDS do
                local key = unit .. ".sizes." .. spec.style .. "." .. SIZE_FIELDS[f]
                sizes[#sizes + 1] = key
                values[key] = spec[SIZE_FIELDS[f]]
            end
        end
        FRAME_VALUES[id] = values
        SIZE_BY_LOOK[id] = sizes
    end
    local extras = {
        { "media.health", "daylight" }, { "media.healthBack", "daylight" },
        { "media.power", "daylight" }, { "media.powerBack", "daylight" },
        { "colorHealth", "global" }, { "colorPower", "global" },
        { "backHealth", "global" }, { "backPower", "global" },
        { "barFx.health.style", "flow" }, { "barFx.health.speed", 1 }, { "barFx.health.strength", 1 },
        { "barFx.health.colors", "bar" }, { "barFx.health.react", true }, { "barFx.health.reactSize", 1 },
        { "barFx.health.flip", false },
    }
    for u = 1, #UNITS do
        for i = 1, #extras do
            local key = UNITS[u] .. "." .. extras[i][1]
            EXTRA_KEYS[#EXTRA_KEYS + 1] = key
            EXTRA_VALUES[key] = extras[i][2]
        end
    end
end
buildFrames()

local THEMES = {
    {
        id = "hearthnight", name = "Hearthnight",
        palette = "ember", frame = "beam", focus = "compact_beam", tot = "match",
        party = "framed", raid = "framed", castbars = "molten", actionbars = "classic",
        nameplates = "sculpted",
        tags = { "Beam", "Molten" },
        bestFor = "Dungeons, Raiding, DPS & Tanks",
        mood = "Warm ember frames and fiery casts for high-focus combat.",
        rationale = "Pairs Ember's dark contrast with Beam's bold portrait bars, framed group plates, Sculpted nameplates, and Molten casts so interrupts and threat spikes stand out in dim instances.",
    },
    {
        id = "harvestide", name = "Harvestide",
        palette = "vanilla", frame = "stream", focus = "slim_ribbon", tot = "match",
        party = "standard", raid = "tiles", castbars = "silk", actionbars = "classic",
        nameplates = "standard",
        tags = { "Stream", "Silk" },
        bestFor = "All-Rounder, Solo Leveling, Group Questing",
        mood = "Warm classic ribbons and soft bars for relaxed sessions.",
        rationale = "Blends Vanilla tones with Stream's airy ribbons, standard party portraits, Daylight Standard nameplates, and Silk cast bars for a readable, low-fatigue UI across quests and dungeons.",
    },
    {
        id = "tidemark", name = "Tidemark",
        palette = "tide", frame = "slate", focus = "minimal_slate", tot = "slim_bar",
        party = "compact", raid = "tight", castbars = "tide", actionbars = "flat",
        nameplates = "razor",
        tags = { "Slate", "Tight Grid" },
        bestFor = "20/40-Man Raiding, DPS, Minimalists",
        mood = "Portrait-free, razor-thin frames for maximum screen view.",
        rationale = "Strips portraits, shadows, and extra borders across every layer—pairing Tide with Slate, Tight Raid Grid, Razor Strip nameplates, and Crisp Flat buttons so encounter mechanics own the screen.",
    },
    {
        id = "oldroad", name = "Old Road",
        palette = "forever", frame = "crest", focus = "compact_beam", tot = "match",
        party = "framed", raid = "framed", castbars = "brushed", actionbars = "heavy",
        nameplates = "sculpted",
        tags = { "Crest", "Heavy Rim" },
        bestFor = "Tanking, Solo & Group Questing, Classic Feel",
        mood = "Tall 3D hero portraits and heavy steel for classic weight.",
        rationale = "Combines Forever's dark palette with Crest's 3D portraits, thick-bordered group frames, Sculpted nameplates, Brushed casts, and Heavy Rim buttons for unmistakable peripheral clarity.",
    },
    {
        id = "vigil", name = "Vigil",
        palette = "paladin", frame = "stream", focus = "slim_ribbon", tot = "match",
        party = "healer", raid = "matte", castbars = "silk", actionbars = "circle",
        nameplates = "triage",
        tags = { "Healer Grid", "Medallion" },
        bestFor = "Healing & Triage, 5-Man Dungeons, Raiding",
        mood = "Triage-ready party grids, vertical raid bars, medallions.",
        rationale = "Built for healers: pairs Paladin accents and low-profile Stream player bars with tall Healer Grid party frames, Vertical Healer raid cells, Triage nameplates, and Silk cast tracking.",
    },
    {
        id = "snug", name = "Snug",
        palette = "gilded", frame = "flagon", focus = "match", tot = "match",
        party = "standard", raid = "tiles", castbars = "flow", actionbars = "circle",
        nameplates = "standard",
        tags = { "Flagon", "Living Flow" },
        bestFor = "All-Rounder, Solo Leveling, 5-Man Dungeons",
        mood = "Gilded trim with animated flow bars and round buttons.",
        rationale = "Matches Gilded's warm metallic accents with Flagon's flowing health bars, Daylight Standard nameplates, Living Flow casts, and Rounded Medallion buttons for a cohesive, animated everyday setup.",
    },
    {
        id = "bastionline", name = "Bastion Line",
        palette = "sightline", frame = "anvil", focus = "watch_plate", tot = "crisp_square",
        party = "ward_stack", raid = "tight", castbars = "interrupt_flare", actionbars = "chamfer_oct",
        nameplates = "flat",
        tags = { "Anvil", "Crisp Flat" },
        bestFor = "PvP, Arena, Melee Cleave",
        mood = "Squared 3D steel, flat plates, and high-contrast trim for fast target swaps.",
        rationale = "Pairs Sightline's color-blind safe contrast with Anvil's squared 3D portraits, Watch Plate focus, Interrupt Flare casts, and Crisp Flat nameplates so kicks and target swaps read instantly in chaotic PvP.",
    },
    {
        id = "arcanum", name = "Dalaran Arcanum",
        palette = "kirintor", frame = "channel", focus = "match", tot = "slim_bar",
        party = "squad_ribbon", raid = "tiles", castbars = "arcane_comet", actionbars = "hex_cell",
        nameplates = "razor",
        tags = { "Channel", "Comet" },
        bestFor = "Casters, Mana Management, Raiding",
        mood = "Runic violet stone, separated power rails, and comet-trailed spell casts.",
        rationale = "Unites Dalaran's royal amethyst palette with Channel's separated power numbers, Arcane Comet glass casts, and Hex Cell buttons—giving mana-dependent casters clear resource pacing and spell rhythm feedback.",
    },
    {
        id = "canopy", name = "Verdant Canopy",
        palette = "verdigris", frame = "trestle", focus = "compact_beam", tot = "angled_chip",
        party = "squad_ribbon", raid = "triage_cells", castbars = "silk", actionbars = "shield",
        nameplates = "angled_blade",
        tags = { "Trestle", "Angled Blade" },
        bestFor = "5-Man Dungeons, Hybrid Triage, Questing",
        mood = "Oxidized verdigris slate, slanted blades, and agile dungeon-ready frames.",
        rationale = "Showcases Verdier's oxidized bronze-green slate alongside Trestle's slim hung-power bar, Angled Chip ToT, Triage Cells raid grid, and Angled Blade nameplates for fast-paced 5-man and 20-man runs.",
    },
    {
        id = "blackrockledger", name = "Blackrock Ledger",
        palette = "blackrock", frame = "ledger", focus = "minimal_slate", tot = "slim_bar",
        party = "compact", raid = "triage_cells", castbars = "matte", actionbars = "borderless",
        nameplates = "razor",
        tags = { "Ledger", "Clean Matte" },
        bestFor = "20/40-Man Raiding, Resource Discipline",
        mood = "Volcanic basalt darks, portrait-free dual readouts, and zero-distraction matte bars.",
        rationale = "Pairs Blackrock's soot-dark volcanic palette with Ledger's dual health/power numbers, Clean Matte iconless casts, and Borderless Zoom action bars to eliminate visual clutter across multi-hour raid nights.",
    },
    {
        id = "sunwell_prism", name = "Sunwell Prism",
        palette = "sunspire", frame = "chevron", focus = "twin_bevel", tot = "mirror_wedge",
        party = "squad_ribbon", raid = "tiles", castbars = "daybreak_prism", actionbars = "shield",
        nameplates = "split_chevron",
        tags = { "Chevron", "Daybreak" },
        bestFor = "Dungeons, Cleave DPS, Radiant Themes",
        mood = "Dual-slanted crimson-gold chevrons and radiant daybreak casts.",
        rationale = "Unites Silvermoon's gilded crimson palette with Chevron Blade's steep opposing cuts, Twin Bevel focus, Mirror Wedge ToT, Daybreak Prism casts, and Split Chevron nameplates for sharp directional reads.",
    },
    {
        id = "abyssal_forge", name = "Abyssal Forge",
        palette = "abyssal", frame = "monolith", focus = "borderless_strip", tot = "wide_badge",
        party = "ward_stack", raid = "triage_cells", castbars = "pixel_arc", actionbars = "hex_cell",
        nameplates = "ward_triage",
        tags = { "Monolith", "Pixel Arc" },
        bestFor = "Tanking, Raiding, High-Contrast Triage",
        mood = "Wide ringless monolith bars, molten fills, and pixel-arc casts.",
        rationale = "Pairs Abyssal's deep trench tones with Monolith's panoramic ringless portraits and mirrored molten FX, Rimless Focus, Wide Crest ToT, Pixel Arc casts, and Ward Triage nameplates for clear raid awareness.",
    },
    {
        id = "spitfire", name = "Spitfire", category = "novelty",
        palette = "spitfire", borderColor = "accent", shadowColor = "accent",
        frame = "hotrod", focus = "compact_beam", tot = "angled_chip",
        party = "framed", raid = "framed", castbars = "exhaust_flare", actionbars = "heavy",
        nameplates = "angled_blade",
        tags = { "Hot-Rod Flame", "Accent Rim" },
        bestFor = "Melee DPS, Dungeons, PvP",
        mood = "90s hot-rod flames, orange-rimmed frames, and spark-tipped casts.",
        rationale = "Showcases Spitfire's crimson-to-yellow flame palette with hot-orange accent borders, tinted shadows, Hot-Rod Flame flow bars, Exhaust Flare casts, and slanted Angled Blade nameplates.",
    },
    {
        id = "outrun_grid", name = "Synthwave", category = "novelty",
        palette = "outrun", borderColor = "accent", shadowColor = "accent",
        frame = "horizon", focus = "match", tot = "match",
        party = "squad_ribbon", raid = "tiles", castbars = "laser_prism", actionbars = "hex_cell",
        nameplates = "split_chevron",
        tags = { "Horizon Grid", "Neon Rim" },
        bestFor = "Ranged DPS, PvP, Raiding",
        mood = "Midnight violet grid, electric cyan borders, and laser-prism casts.",
        rationale = "Showcases Outrun's laser-pink and cyan palette with electric-cyan accent borders, tinted shadows, Horizon Grid ribbons, Laser Prism glass casts, Hex Cell buttons, and Split Chevron plates.",
    },
    {
        id = "toxic_arcade", name = "Toxic Arcade", category = "novelty",
        palette = "mutagen", borderColor = "accent", shadowColor = "accent",
        frame = "biotank", focus = "watch_plate", tot = "crisp_square",
        party = "ward_stack", raid = "tight", castbars = "acid_slosh", actionbars = "chamfer_oct",
        nameplates = "flat",
        tags = { "Bio-Tank", "Acid Slosh" },
        bestFor = "Melee DPS, Dungeons, PvP",
        mood = "Acid-lime slime, radioactive black-green, and sloshing bio-tanks.",
        rationale = "Pairs Mutagen's obsidian and acid-lime palette with Bio-Tank containment frames, Acid Slosh wave casts, and Chamfered Octagon buttons for a 90s arcade look.",
    },
    {
        id = "starlight_cartridge", name = "Starlight Cartridge", category = "novelty",
        palette = "starlight", borderColor = "accent", shadowColor = "accent",
        frame = "starlight_ribbon", focus = "match", tot = "compact_pill",
        party = "squad_ribbon", raid = "tiles", castbars = "pixel_arc", actionbars = "circle",
        nameplates = "ward_triage",
        tags = { "Starlight", "Pixel Arc" },
        bestFor = "Healing & Triage, Casters, Questing",
        mood = "Midnight cosmos, rose-gold stardust, and pixel-arc casts.",
        rationale = "Combines Starlight's midnight indigo and rose-gold palette with accent-rimmed Starlight Ribbons, Pixel Arc casts, and Rounded Medallion buttons.",
    },
    {
        id = "dungeon_crawler", name = "Dungeon Crawler", category = "novelty",
        palette = "brazier", borderColor = "accent", shadowColor = "accent",
        frame = "brazier", focus = "watch_plate", tot = "crisp_square",
        party = "ward_stack", raid = "tight", castbars = "torch_arc", actionbars = "chamfer_oct",
        nameplates = "crypt_plate",
        tags = { "Brazier", "Torch Arc" },
        bestFor = "Dungeons, Solo Questing, Melee DPS",
        mood = "Torchlit dungeon stone, iron rims, and crisp arc casts.",
        rationale = "Pairs Brazier's torchlit stone palette with Brazier unit frames, Torch Arc cast bars, and Crypt Plate nameplates for a 16-bit dungeon-crawler silhouette.",
    },
    {
        id = "arcade_cabinet", name = "Arcade Cabinet", category = "novelty",
        palette = "marquee", borderColor = "accent", shadowColor = "accent",
        frame = "marquee", focus = "twin_bevel", tot = "mirror_wedge",
        party = "squad_ribbon", raid = "tiles", castbars = "coin_beam", actionbars = "hex_cell",
        nameplates = "split_chevron",
        tags = { "Marquee", "Coin Beam" },
        bestFor = "PvP, Arena, Fast-Paced Cleave",
        mood = "Coin-op marquee violet, neon trim, and prism casts.",
        rationale = "Combines Marquee's high-contrast arcade accents with Marquee dual-slanted unit frames, Coin Beam casts, and Split Chevron nameplates for fast-paced PvP.",
    },
    {
        id = "alchemical_lab", name = "Alchemical Lab", category = "novelty",
        palette = "alembic", borderColor = "accent", shadowColor = "accent",
        frame = "alembic", focus = "match", tot = "slim_bar",
        party = "squad_ribbon", raid = "triage_cells", castbars = "flask_slosh", actionbars = "circle",
        nameplates = "ward_triage",
        tags = { "Alembic", "Flask Slosh" },
        bestFor = "Healing & Triage, Casters, Dungeons",
        mood = "Bubbling flasks, emerald-gold trim, and sloshing casts.",
        rationale = "Pairs Alembic's apothecary palette with Alembic frames, Flask Slosh cast bars, and Triage Cells raid frames for clear healing and caster feedback.",
    },
    {
        id = "midnight_terminal", name = "Midnight Terminal", category = "novelty",
        palette = "console", borderColor = "accent", shadowColor = "accent",
        frame = "console", focus = "minimal_slate", tot = "slim_bar",
        party = "compact", raid = "tight", castbars = "scanline_bar", actionbars = "borderless",
        nameplates = "razor",
        tags = { "Console", "Scanline Bar" },
        bestFor = "Raiding, Minimalists, Low-Distraction Play",
        mood = "CRT console slate, crisp readouts, zero-clutter bars.",
        rationale = "Combines Console's terminal palette with unslanted Console frames, Scanline Bar casts, and Razor nameplates for low-distraction raid readability.",
    },
}
ns.themes = THEMES

local PRESET_CATEGORIES = {
    { key = "core", label = "Core", tooltip = "Grounded WoW: Forever full-UI presets." },
    { key = "novelty", label = "Novelty", tooltip = "Out-of-world, retro, and accent-rimmed showcase presets." },
}
ns.presetCategories = PRESET_CATEGORIES

-- 8 single-row Looks sub-tab categories (Issues #34, #42).
local LOOK_CATEGORIES = {
    { key = "player_target", short = "Player/Target", label = "Player & Target", tooltip = "Player & Target" },
    { key = "focus", short = "Focus", label = "Focus" },
    { key = "tot", short = "ToT", label = "Target of Target", tooltip = "Target of Target" },
    { key = "party", short = "Party", label = "Party" },
    { key = "raid", short = "Raid", label = "Raid" },
    { key = "castbars", short = "Cast Bars", label = "Cast Bars" },
    { key = "actionbars", short = "Action Bars", label = "Action Bars" },
    { key = "nameplates", short = "Nameplates", label = "Nameplates" },
}
ns.lookCategories = LOOK_CATEGORIES

local CASTBAR_UNITS = { "playerCastbar", "targetCastbar", "focusCastbar", "partyCastbar" }

local EXTRA_LOOKS = {
    focus = {
        { id = "standard", name = "Daylight Standard",
          desc = "Restores DaylightUI's native 153x34 slanted Focus frame with round portrait and global border settings.",
          bestFor = "Daylight Default",
          settings = {
              style = "daylight", width = 153, height = 34, powerHeight = 7, slant = true,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              portrait = "class", portraitLook = "socket", portraitShape = "round", portraitBox = "square",
              portraitRing = "class", portraitRingWidth = "normal", portraitScale = 1.0,
              nameOnBar = false, namePos = "bar", tabHeight = 16, bigNumber = false,
              showPower = true, showPowerText = false, showLevel = true,
              ["tab.own"] = false, ["shell.own"] = false,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.style"] = "none",
          } },
        { id = "match", name = "Match Player & Target", isMatch = true,
          desc = "Mirrors your active Player & Target style so focus stays visually unified with targets.",
          bestFor = "All-Rounder, Visual Consistency" },
        { id = "compact_beam", name = "Compact Beam",
          desc = "Slanted mini-frame with square class icon and full tab for clear interrupt tracking.",
          bestFor = "DPS Interrupts, PvP",
          settings = {
              style = "daylight", width = 186, height = 28, powerHeight = 5, slant = true,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              portrait = "class", portraitLook = "socket", portraitShape = "square", portraitBox = "square",
              portraitRing = "class", portraitRingWidth = "normal", portraitScale = 0.9,
              nameOnBar = false, namePos = "above", tabHeight = 16, bigNumber = false,
              showPower = true, showPowerText = false, showLevel = false,
              ["tab.own"] = true, ["tab.width"] = "full", ["tab.slant"] = "frame", ["tab.cornerPx"] = 4, ["tab.shadowPx"] = 2,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 6, ["shell.shadowPx"] = 5,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.style"] = "none",
          } },
        { id = "slim_ribbon", name = "Slim Ribbon",
          desc = "Light slanted ribbon with round class icon and fitted tab for low-clutter CC watches.",
          bestFor = "Healing, Crowd Control",
          settings = {
              style = "ribbon", width = 176, height = 20, powerHeight = 4, ribbonGap = 2, slant = true,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              portrait = "class", portraitLook = "socket", portraitShape = "round", portraitBox = "square",
              portraitRing = "class", portraitRingWidth = "thin", portraitScale = 0.85,
              nameOnBar = false, namePos = "above", tabHeight = 14, bigNumber = false,
              showPower = true, showPowerText = false, showLevel = false,
              ["tab.own"] = true, ["tab.width"] = "fit", ["tab.slant"] = "frame", ["tab.cornerPx"] = 4, ["tab.shadowPx"] = 2,
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 4, ["shell.shadowPx"] = 3,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.style"] = "none",
          } },
        { id = "minimal_slate", name = "Minimal Slate",
          desc = "Flat, portrait-free bar with name on health and zero shadow for tight raid layouts.",
          bestFor = "Raiding, Minimalists",
          settings = {
              style = "ribbon", width = 164, height = 18, powerHeight = 3, ribbonGap = 1, slant = false,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              portrait = "none", portraitBox = "square", nameOnBar = true, namePos = "bar", bigNumber = false,
              showPower = true, showPowerText = false, showLevel = false,
              ["tab.slant"] = "off",
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 0,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.style"] = "none",
          } },
        { id = "watch_plate", name = "Watch Plate",
          desc = "Squared 24px portrait-free bar with full top name tab and crisp 2px rim for PvP/arena focus.",
          bestFor = "PvP, Arena, Co-Tank Tracking",
          settings = {
              style = "daylight", width = 180, height = 24, powerHeight = 5, ribbonGap = 2, tabHeight = 15, slant = false,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              portrait = "none", portraitLook = "socket", portraitShape = "square", portraitBox = "square",
              portraitRing = "dark", portraitRingWidth = "thin", portraitScale = 0.9,
              nameOnBar = false, namePos = "above", bigNumber = false,
              showPower = true, showPowerText = false, showLevel = false,
              ["tab.own"] = true, ["tab.width"] = "full", ["tab.slant"] = "off", ["tab.cornerPx"] = 0, ["tab.shadowPx"] = 2,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 3,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.style"] = "none",
          } },
        { id = "twin_bevel", name = "Twin Bevel",
          desc = "Double-slanted 22px bar with tall hairline portrait and accent-tinted border.",
          bestFor = "Arena Focus, Interrupt Tracking",
          settings = {
              style = "daylight", width = 182, height = 22, powerHeight = 5, ribbonGap = 2, tabHeight = 15, slant = true,
              slantOuter = true, slantUnder = false, slantUnderOuter = false, ownAngle = true, lean = 0.50,
              portrait = "class", portraitLook = "socket", portraitShape = "square", portraitBox = "tall",
              portraitRing = "class", portraitRingWidth = "hairline", portraitScale = 0.9,
              nameOnBar = false, namePos = "above", bigNumber = false,
              showPower = true, showPowerText = false, showLevel = false,
              ["tab.own"] = true, ["tab.width"] = "fit", ["tab.slant"] = "frame", ["tab.cornerPx"] = 2, ["tab.shadowPx"] = 2,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 2, ["shell.shadowPx"] = 3,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.style"] = "none",
          } },
        { id = "borderless_strip", name = "Rimless Focus",
          desc = "Portrait-free 20px bar with flat ends, 1px rim, and cinders pulse FX.",
          bestFor = "Raiding, Low-Clutter Priority Targets",
          settings = {
              style = "ribbon", width = 172, height = 20, powerHeight = 4, ribbonGap = 1, slant = false,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              portrait = "none", portraitBox = "square", nameOnBar = true, namePos = "bar", bigNumber = false,
              showPower = true, showPowerText = false, showLevel = false,
              ["tab.slant"] = "off",
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 0,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.style"] = "cinders",
          } },
    },
    tot = {
        { id = "standard", name = "Daylight Standard",
          desc = "Restores DaylightUI's native 94x22 slanted Target of Target frame with global border settings.",
          bestFor = "Daylight Default",
          settings = {
              width = 94, height = 22, slant = true, slantOuter = false, slantUnder = false, slantUnderOuter = false,
              ownAngle = false, lean = 0.21, showPower = false, powerHeight = 4,
              portrait = "none", portraitShape = "round", portraitBox = "square", portraitRingWidth = "normal",
              namePos = "bar", showPercent = false,
              ["shell.own"] = false, ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.flip"] = false,
          } },
        { id = "match", name = "Match Player & Target", isMatch = true,
          desc = "Copies your Player & Target border and slant for a seamless target cluster.",
          bestFor = "All-Rounder, Visual Consistency" },
        { id = "compact_pill", name = "Compact Pill",
          desc = "Rounded capsule with soft shadow and % HP to spot aggro swaps at a glance.",
          bestFor = "Dungeons, Tanking",
          settings = {
              width = 118, height = 22, slant = false, slantOuter = false, slantUnder = false, slantUnderOuter = false,
              ownAngle = false, lean = 0.21, showPower = false, powerHeight = 4,
              portrait = "none", portraitShape = "round", portraitBox = "square", portraitRingWidth = "normal",
              namePos = "bar", showPercent = true,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 8, ["shell.shadowPx"] = 4,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.flip"] = false,
          } },
        { id = "slim_bar", name = "Slim Bar",
          desc = "Low-profile 16px strip with 1px border and no shadow to stay out of the way.",
          bestFor = "Raiding, DPS",
          settings = {
              width = 112, height = 16, slant = false, slantOuter = false, slantUnder = false, slantUnderOuter = false,
              ownAngle = false, lean = 0.21, showPower = false, powerHeight = 4,
              portrait = "none", portraitShape = "round", portraitBox = "square", portraitRingWidth = "normal",
              namePos = "bar", showPercent = false,
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 2, ["shell.shadowPx"] = 0,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.flip"] = false,
          } },
        { id = "crisp_square", name = "Crisp Square",
          desc = "Sharp 90° frame with class icon and 2px border for fast tank target-swap reads.",
          bestFor = "Tanking, PvP",
          settings = {
              width = 124, height = 22, slant = false, slantOuter = false, slantUnder = false, slantUnderOuter = false,
              ownAngle = false, lean = 0.21, showPower = false, powerHeight = 4,
              portrait = "class", portraitShape = "square", portraitBox = "square", portraitRingWidth = "normal",
              namePos = "bar", showPercent = true,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 2,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.flip"] = false,
          } },
        { id = "angled_chip", name = "Angled Chip",
          desc = "Slanted 20px chip with a hairline power strip and % HP to match slanted unit clusters.",
          bestFor = "Dungeons, Melee DPS",
          settings = {
              width = 120, height = 20, slant = true, slantOuter = false, slantUnder = false, slantUnderOuter = false,
              ownAngle = false, lean = 0.21, showPower = true, powerHeight = 3,
              portrait = "none", portraitShape = "round", portraitBox = "square", portraitRingWidth = "normal",
              namePos = "bar", showPercent = true,
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 3, ["shell.shadowPx"] = 2,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.flip"] = false,
          } },
        { id = "mirror_wedge", name = "Mirror Wedge",
          desc = "Opposing-slant 18px wedge with inward-flipped bar fill and hairline accent rim.",
          bestFor = "Melee DPS, Tank Swap Reads",
          settings = {
              width = 118, height = 18, slant = true, slantOuter = true, slantUnder = false, slantUnderOuter = false,
              ownAngle = true, lean = 0.50, showPower = false, powerHeight = 4,
              portrait = "none", portraitShape = "round", portraitBox = "square", portraitRingWidth = "normal",
              namePos = "bar", showPercent = true,
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 2, ["shell.shadowPx"] = 2,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.flip"] = true,
          } },
        { id = "wide_badge", name = "Wide Crest",
          desc = "Compact 22px capsule featuring a wide ringless class card and % HP readout.",
          bestFor = "Tanking, PvP Target-of-Target",
          settings = {
              width = 126, height = 22, slant = false, slantOuter = false, slantUnder = false, slantUnderOuter = false,
              ownAngle = false, lean = 0.21, showPower = false, powerHeight = 4,
              portrait = "class", portraitShape = "square", portraitBox = "wide", portraitRingWidth = "none",
              namePos = "bar", showPercent = true,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 6, ["shell.shadowPx"] = 3,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
              ["barFx.health.flip"] = false,
          } },
    },
    party = {
        { id = "standard", name = "Daylight Standard",
          desc = "Slanted 34px bars with round portraits, role icons, and heals for everyday 5-mans.",
          bestFor = "5-Man Dungeons, Group Questing",
          settings = {
              style = "daylight", width = 196, height = 34, powerHeight = 7, spacing = 10, slant = true,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              portrait = "class", portraitLook = "socket", portraitShape = "round",
              portraitRing = "class", portraitRingWidth = "normal", portraitScale = 0.95,
              nameOnBar = false, namePos = "above", tabHeight = 16, bigNumber = true,
              showPower = true, showPowerText = false, showLevel = false,
              showRole = true, predictHeals = true, predictAbsorbs = true, showThreat = true,
              ["tab.own"] = true, ["tab.width"] = "fit", ["tab.slant"] = "frame", ["tab.cornerPx"] = 4, ["tab.shadowPx"] = 2,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 5, ["shell.shadowPx"] = 4,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "compact", name = "Clean Compact",
          desc = "Portrait-free 24px square bars with zero shadow to free up left-side screen space.",
          bestFor = "DPS, Minimalists",
          settings = {
              style = "ribbon", width = 168, height = 24, powerHeight = 4, ribbonGap = 1, spacing = 5, slant = false,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              portrait = "none", nameOnBar = true, namePos = "bar", bigNumber = false,
              showPower = true, showPowerText = false, showLevel = false,
              showRole = true, predictHeals = true, predictAbsorbs = false, showThreat = true,
              ["tab.slant"] = "off",
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 0,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "healer", name = "Healer Grid",
          desc = "Tall 42px portrait-free bars with incoming heals, absorbs, and threat for fast triage.",
          bestFor = "Healing & Triage, 5-Man Dungeons",
          settings = {
              style = "daylight", width = 184, height = 42, powerHeight = 6, spacing = 6, slant = false,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              portrait = "none", nameOnBar = true, namePos = "bar", bigNumber = false,
              showPower = true, showPowerText = false, showLevel = false,
              showRole = true, predictHeals = true, predictAbsorbs = true, showThreat = true,
              ["tab.slant"] = "off",
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 3, ["shell.shadowPx"] = 2,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "framed", name = "Framed Classic",
          desc = "Thick-bordered slanted bars with square portraits and threat highlights for tanks.",
          bestFor = "Tanking, Classic Feel",
          settings = {
              style = "daylight", width = 204, height = 38, powerHeight = 8, spacing = 12, slant = true,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              portrait = "class", portraitLook = "classic", portraitShape = "square",
              portraitRing = "dark", portraitRingWidth = "thick", portraitScale = 1.0,
              nameOnBar = false, namePos = "above", tabHeight = 17, bigNumber = true,
              showPower = true, showPowerText = false, showLevel = true,
              showRole = true, predictHeals = true, predictAbsorbs = true, showThreat = true,
              ["tab.own"] = true, ["tab.width"] = "full", ["tab.slant"] = "frame", ["tab.cornerPx"] = 3, ["tab.shadowPx"] = 3,
              ["shell.own"] = true, ["shell.borderPx"] = 3, ["shell.cornerPx"] = 4, ["shell.shadowPx"] = 6,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "squad_ribbon", name = "Squad Ribbon",
          desc = "Separated health/power ribbons with round portraits and floating names for airy 5-man groups.",
          bestFor = "5-Man Dungeons, Group Questing",
          settings = {
              style = "ribbon", width = 188, height = 28, powerHeight = 5, ribbonGap = 2, spacing = 8, tabHeight = 15, slant = false,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              portrait = "class", portraitLook = "socket", portraitShape = "round",
              portraitRing = "class", portraitRingWidth = "thin", portraitScale = 0.9,
              nameOnBar = false, namePos = "above", bigNumber = false,
              showPower = true, showPowerText = false, showLevel = false,
              showRole = true, predictHeals = true, predictAbsorbs = true, showThreat = true,
              ["media.health"] = "silk", ["media.power"] = "silk",
              ["tab.own"] = true, ["tab.width"] = "fit", ["tab.slant"] = "off", ["tab.cornerPx"] = 3, ["tab.shadowPx"] = 1,
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 3, ["shell.shadowPx"] = 2,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "ward_stack", name = "Ward Stack",
          desc = "Squared 32px bars with left class icons, % HP, and crisp 2px borders for compact triage.",
          bestFor = "Healing & Triage, PvP",
          settings = {
              style = "daylight", width = 176, height = 32, powerHeight = 5, ribbonGap = 1, spacing = 4, tabHeight = 0, slant = false,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              portrait = "class", portraitLook = "socket", portraitShape = "square",
              portraitRing = "dark", portraitRingWidth = "thin", portraitScale = 0.85,
              nameOnBar = true, namePos = "bar", bigNumber = false, showPercent = true,
              showPower = true, showPowerText = false, showLevel = false,
              showRole = true, predictHeals = true, predictAbsorbs = true, showThreat = true,
              ["media.health"] = "daylight", ["media.power"] = "daylight",
              ["tab.own"] = false, ["tab.slant"] = "off",
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 2,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
    },
    raid = {
        { id = "standard", name = "Daylight Standard",
          desc = "Restores DaylightUI's native 72x28 Raid grid with 3px power strip and global border settings.",
          bestFor = "Daylight Default",
          settings = {
              width = 72, height = 28, spacing = 2, groupSpacing = 4, slant = false,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              showPower = true, powerHeight = 3, namePos = "bar", nameAlign = "center",
              showPercent = false, showRole = true, predictHeals = true, predictAbsorbs = true,
              showThreat = true, showDispel = true, ["media.health"] = "general",
              ["shell.own"] = false, ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "tiles", name = "Daylight Tiles",
          desc = "Balanced rounded tiles with power strips, role icons, and dispels for 20-man raids.",
          bestFor = "20-Man Raiding, All-Rounder",
          settings = {
              width = 76, height = 32, spacing = 3, groupSpacing = 8, slant = false,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              showPower = true, powerHeight = 4, namePos = "bar", nameAlign = "center",
              showPercent = false, showRole = true, predictHeals = true, predictAbsorbs = true,
              showThreat = true, showDispel = true, ["media.health"] = "daylight",
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 5, ["shell.shadowPx"] = 3,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "tight", name = "Tight Raid Grid",
          desc = "Dense 64x24 cells with 1px gaps and no power bars to fit 40-man rosters cleanly.",
          bestFor = "40-Man Raiding, DPS",
          settings = {
              width = 64, height = 24, spacing = 1, groupSpacing = 4, slant = false,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              showPower = false, powerHeight = 0, namePos = "bar", nameAlign = "center",
              showPercent = false, showRole = false, predictHeals = true, predictAbsorbs = false,
              showThreat = true, showDispel = true, ["media.health"] = "daylight",
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 0,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "matte", name = "Vertical Healer",
          desc = "Tall 72x42 silk cells with % HP, absorbs, and dispel alerts built for raid triage.",
          bestFor = "Raid Healing, Dispel Triage",
          settings = {
              width = 72, height = 42, spacing = 2, groupSpacing = 6, slant = false,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              showPower = true, powerHeight = 4, namePos = "bar", nameAlign = "center",
              showPercent = true, showRole = true, predictHeals = true, predictAbsorbs = true,
              showThreat = true, showDispel = true, ["media.health"] = "silk",
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 2, ["shell.shadowPx"] = 2,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "framed", name = "Sculpted Plates",
          desc = "Wide slanted plates with brushed texture and thick borders for high-contrast reads.",
          bestFor = "Tanking, Raid Leaders",
          settings = {
              width = 86, height = 34, spacing = 4, groupSpacing = 10, slant = true,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              showPower = true, powerHeight = 5, namePos = "bar", nameAlign = "left",
              showPercent = true, showRole = true, predictHeals = true, predictAbsorbs = true,
              showThreat = true, showDispel = true, ["media.health"] = "brushed",
              ["shell.own"] = true, ["shell.borderPx"] = 3, ["shell.cornerPx"] = 4, ["shell.shadowPx"] = 5,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "triage_cells", name = "Triage Cells",
          desc = "Compact 72x28 horizontal cells with power strip, % HP, and dispel borders for 20-man triage.",
          bestFor = "20-Man Raiding, Hybrid Healers",
          settings = {
              width = 72, height = 28, spacing = 2, groupSpacing = 6, slant = false, fillVertical = false,
              slantOuter = false, slantUnder = false, slantUnderOuter = false, ownAngle = false, lean = 0.21,
              showPower = true, powerHeight = 3, namePos = "bar", nameAlign = "center",
              showPercent = true, showRole = true, predictHeals = true, predictAbsorbs = true,
              showThreat = true, showDispel = true, ["media.health"] = "silk", ["media.power"] = "silk",
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 2, ["shell.shadowPx"] = 1,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
    },
    castbars = {
        { id = "standard", name = "Daylight Standard",
          desc = "Restores DaylightUI's native 27px slanted Cast Bar with global bar texture and border settings.",
          bestFor = "Daylight Default",
          settings = {
              height = 27, slant = true, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = false, ["media.bar"] = "general",
              ["barFx.style"] = "none", ["barFx.speed"] = 1.0, ["barFx.strength"] = 0.5, ["barFx.colors"] = "bar", ["barFx.flip"] = false,
              ["shell.own"] = false, ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "matte", name = "Clean Matte",
          desc = "Flat 16px iconless bar with zero FX for distraction-free spell timing.",
          bestFor = "Minimalists, Raiding",
          settings = {
              height = 16, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = false, ["media.bar"] = "matte",
              ["barFx.style"] = "none", ["barFx.speed"] = 1.0, ["barFx.strength"] = 0.5, ["barFx.colors"] = "bar", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 0,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "silk", name = "Silk Sheen",
          desc = "Smooth 18px slanted bar with spell icon and rounded ends for clear cast reads.",
          bestFor = "All-Rounder, Healing",
          settings = {
              height = 18, slant = true, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "silk",
              ["barFx.style"] = "none", ["barFx.speed"] = 1.0, ["barFx.strength"] = 0.6, ["barFx.colors"] = "bar", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 8, ["shell.shadowPx"] = 3,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "brushed", name = "Brushed Metal",
          desc = "Tall 26px slanted bar with heavy border and icon so enemy interrupts never blend in.",
          bestFor = "Tanking, Interrupt Tracking",
          settings = {
              height = 26, slant = true, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "brushed",
              ["barFx.style"] = "none", ["barFx.speed"] = 1.0, ["barFx.strength"] = 0.6, ["barFx.colors"] = "bar", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 4, ["shell.cornerPx"] = 2, ["shell.shadowPx"] = 6,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "flow", name = "Living Flow",
          desc = "Slanted 22px tube bar with animated liquid flow to spotlight active channel/cast pace.",
          bestFor = "Casters, Solo & Dungeons",
          settings = {
              height = 22, slant = true, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "tube",
              ["barFx.style"] = "flow", ["barFx.speed"] = 1.0, ["barFx.strength"] = 0.9, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 6, ["shell.shadowPx"] = 4,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "tide", name = "Tidal Glass",
          desc = "Slim 15px iconless glass strip with gentle wave motion for compact cast tracking.",
          bestFor = "DPS, Minimalists",
          settings = {
              height = 15, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = false, ["media.bar"] = "glass",
              ["barFx.style"] = "tide", ["barFx.speed"] = 0.9, ["barFx.strength"] = 0.7, ["barFx.colors"] = "bar", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 4, ["shell.shadowPx"] = 2,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "molten", name = "Molten Ember",
          desc = "Bold 28px slanted bar with rising ember FX and thick rim for high-urgency casts.",
          bestFor = "Interrupt Tracking, PvP & Dungeons",
          settings = {
              height = 28, slant = true, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "grain",
              ["barFx.style"] = "embers", ["barFx.speed"] = 1.15, ["barFx.strength"] = 1.1, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 4, ["shell.cornerPx"] = 4, ["shell.shadowPx"] = 6,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "arcane_comet", name = "Arcane Comet",
          desc = "Rounded 20px glass cast bar with trailing comet FX and spell icon for smooth caster rhythms.",
          bestFor = "Casters, Ranged DPS",
          settings = {
              height = 20, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "glass",
              ["barFx.style"] = "comet", ["barFx.speed"] = 1.1, ["barFx.strength"] = 0.85, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 8, ["shell.shadowPx"] = 3,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "interrupt_flare", name = "Interrupt Flare",
          desc = "Sharp 24px squared bar with crisp pixel-spark leading edge and icon for fast kick reactions.",
          bestFor = "Melee DPS, Tanks, PvP Interrupts",
          settings = {
              height = 24, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "matte",
              ["barFx.style"] = "pixelsparks", ["barFx.speed"] = 1.3, ["barFx.strength"] = 1.0, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 4,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "daybreak_prism", name = "Daybreak Prism",
          desc = "Opposing-slant 22px glass cast bar with radiant daybreak sweep and accent rim.",
          bestFor = "Healers, Casters, Radiant Themes",
          settings = {
              height = 22, slant = true, slantLeft = true, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "glass",
              ["barFx.style"] = "daybreak", ["barFx.speed"] = 1.0, ["barFx.strength"] = 0.9, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 4, ["shell.shadowPx"] = 3,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "pixel_arc", name = "Pixel Arc",
          desc = "Rounded 20px silk cast bar with crisp pixel-arc progress FX.",
          bestFor = "Healing & Triage, Casters",
          settings = {
              height = 20, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "silk",
              ["barFx.style"] = "pixelarc", ["barFx.speed"] = 1.15, ["barFx.strength"] = 0.95, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 8, ["shell.shadowPx"] = 4,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "slosh_vial", name = "Liquid Slosh",
          desc = "Rounded 18px glass cast bar with fluid slosh motion and inward-flipped enemy/focus casts.",
          bestFor = "Alchemy/Nature Themes, Dungeon DPS",
          targetFlip = true,
          settings = {
              height = 18, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "glass",
              ["barFx.style"] = "slosh", ["barFx.speed"] = 1.0, ["barFx.strength"] = 0.85, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 8, ["shell.shadowPx"] = 3,
              ["shell.borderColor"] = "shell", ["shell.shadowColor"] = "black",
          } },
        { id = "exhaust_flare", name = "Exhaust Flare",
          desc = "Slanted 24px bar with accent border, tinted shadow, and pixel-spark exhaust trail.",
          bestFor = "Melee DPS, Tanks, PvP Interrupts",
          settings = {
              height = 24, slant = true, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "matte",
              ["barFx.style"] = "pixelsparks", ["barFx.speed"] = 1.3, ["barFx.strength"] = 1.0, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 4,
              ["shell.borderColor"] = "accent", ["shell.shadowColor"] = "accent",
          } },
        { id = "laser_prism", name = "Laser Prism",
          desc = "Dual-slanted 20px glass bar with electric accent rim, tinted drop shadow, and comet sweep.",
          bestFor = "Casters, Ranged DPS, Retro Themes",
          settings = {
              height = 20, slant = true, slantLeft = true, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "glass",
              ["barFx.style"] = "comet", ["barFx.speed"] = 1.1, ["barFx.strength"] = 0.9, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 4, ["shell.shadowPx"] = 4,
              ["shell.borderColor"] = "accent", ["shell.shadowColor"] = "accent",
          } },
        { id = "acid_slosh", name = "Acid Slosh",
          desc = "Squared 22px glass tube with accent rim, tinted shadow, and liquid slosh wave animation.",
          bestFor = "Dungeons, Melee DPS, All-Rounder",
          settings = {
              height = 22, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "glass",
              ["barFx.style"] = "slosh", ["barFx.speed"] = 1.05, ["barFx.strength"] = 0.9, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 4,
              ["shell.borderColor"] = "accent", ["shell.shadowColor"] = "accent",
          } },
        { id = "torch_arc", name = "Torch Arc",
          desc = "20px squared matte cast bar with pixel-arc effect, accent border, and tinted shadow.",
          bestFor = "Dungeons, Solo Questing, Melee DPS",
          settings = {
              height = 20, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "matte",
              ["barFx.style"] = "pixelarc", ["barFx.speed"] = 1.15, ["barFx.strength"] = 0.95, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 3,
              ["shell.borderColor"] = "accent", ["shell.shadowColor"] = "accent",
          } },
        { id = "coin_beam", name = "Coin Beam",
          desc = "20px dual-slanted glass cast bar (lean 0.21) with comet sweep and neon accent rim.",
          bestFor = "PvP, Arena, Fast-Paced Cleave",
          settings = {
              height = 20, slant = true, slantLeft = true, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "glass",
              ["barFx.style"] = "comet", ["barFx.speed"] = 1.2, ["barFx.strength"] = 0.95, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 2, ["shell.shadowPx"] = 4,
              ["shell.borderColor"] = "accent", ["shell.shadowColor"] = "accent",
          } },
        { id = "flask_slosh", name = "Flask Slosh",
          desc = "20px glass cast bar with slosh bar FX and accent border/shadow.",
          bestFor = "Healing & Triage, Casters, Dungeons",
          settings = {
              height = 20, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "glass",
              ["barFx.style"] = "slosh", ["barFx.speed"] = 1.0, ["barFx.strength"] = 0.88, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 2, ["shell.cornerPx"] = 6, ["shell.shadowPx"] = 3,
              ["shell.borderColor"] = "accent", ["shell.shadowColor"] = "accent",
          } },
        { id = "scanline_bar", name = "Scanline Bar",
          desc = "18px clean matte cast bar with crisp accent border and low-profile shadow.",
          bestFor = "Raiding, Minimalists, Low-Distraction Play",
          settings = {
              height = 18, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false,
              ownAngle = false, lean = 0.21, showIcon = true, ["media.bar"] = "matte",
              ["barFx.style"] = "none", ["barFx.speed"] = 1.0, ["barFx.strength"] = 0.85, ["barFx.colors"] = "accent", ["barFx.flip"] = false,
              ["shell.own"] = true, ["shell.borderPx"] = 1, ["shell.cornerPx"] = 0, ["shell.shadowPx"] = 2,
              ["shell.borderColor"] = "accent", ["shell.shadowColor"] = "accent",
          } },
    },
    actionbars = {
        { id = "standard", name = "Daylight Standard",
          desc = "Restores DaylightUI's native 3px rounded square Action Bar buttons with zero icon crop.",
          bestFor = "Daylight Default",
          settings = {
              ["look.shape"] = "square", ["look.borderStyle"] = "daylight", ["look.border"] = 3,
              ["look.corners"] = "round", ["look.shadow"] = true, ["look.zoom"] = 0,
          } },
        { id = "classic", name = "Daylight Classic",
          desc = "Rounded square buttons with 2px border and soft shadow for clear keybind separation.",
          bestFor = "All-Rounder, Dungeons & Questing",
          settings = {
              ["look.shape"] = "square", ["look.borderStyle"] = "daylight", ["look.border"] = 2,
              ["look.corners"] = "round", ["look.shadow"] = true, ["look.zoom"] = 0.06,
          } },
        { id = "flat", name = "Crisp Flat",
          desc = "Sharp 90° buttons with 1px flat border and zero shadow for tight multi-bar grids.",
          bestFor = "Raiding, Minimalists",
          settings = {
              ["look.shape"] = "square", ["look.borderStyle"] = "flat", ["look.border"] = 1,
              ["look.corners"] = "square", ["look.shadow"] = false, ["look.zoom"] = 0.08,
          } },
        { id = "borderless", name = "Borderless Zoom",
          desc = "Border-free icons cropped tight with drop shadow so spell art reads at small scales.",
          bestFor = "DPS, High-Density Bars",
          settings = {
              ["look.shape"] = "square", ["look.borderStyle"] = "none", ["look.border"] = 1,
              ["look.corners"] = "round", ["look.shadow"] = true, ["look.zoom"] = 0.14,
          } },
        { id = "heavy", name = "Heavy Rim",
          desc = "Chunky 4px square borders with shadow to anchor key cooldowns in peripheral vision.",
          bestFor = "Tanking, Classic Feel",
          settings = {
              ["look.shape"] = "square", ["look.borderStyle"] = "daylight", ["look.border"] = 4,
              ["look.corners"] = "square", ["look.shadow"] = true, ["look.zoom"] = 0.04,
          } },
        { id = "circle", name = "Rounded Medallion",
          desc = "Circular masked buttons with 2px ring to soften bar edges and spotlight proc glows.",
          bestFor = "Healing, Casters",
          settings = {
              ["look.shape"] = "circle", ["look.borderStyle"] = "daylight", ["look.border"] = 2,
              ["look.corners"] = "round", ["look.shadow"] = true, ["look.zoom"] = 0.12,
          } },
        { id = "shield", name = "Shield Crest",
          desc = "Heraldic shield-shaped buttons with 2px rim for bold class-fantasy bar presence.",
          bestFor = "Tanking, Solo & Group Questing",
          settings = {
              ["look.shape"] = "shield", ["look.borderStyle"] = "daylight", ["look.border"] = 2,
              ["look.corners"] = "round", ["look.shadow"] = true, ["look.zoom"] = 0.10,
          } },
        { id = "hex_cell", name = "Hex Cell",
          desc = "Hexagonal masked action buttons with crisp 2px rim for a distinct geometric bar silhouette.",
          bestFor = "Arcane / Tech Themes, All-Rounder",
          settings = {
              ["look.shape"] = "hexagon", ["look.borderStyle"] = "flat", ["look.border"] = 2,
              ["look.corners"] = "square", ["look.shadow"] = true, ["look.zoom"] = 0.12,
          } },
        { id = "chamfer_oct", name = "Chamfered Octagon",
          desc = "Beveled octagonal buttons with 3px Daylight rim for armored, cut-corner keybind framing.",
          bestFor = "Tanking, PvP, Heavy UIs",
          settings = {
              ["look.shape"] = "octagon", ["look.borderStyle"] = "daylight", ["look.border"] = 3,
              ["look.corners"] = "square", ["look.shadow"] = true, ["look.zoom"] = 0.08,
          } },
    },
    nameplates = {
        { id = "standard", name = "Daylight Standard",
          desc = "Balanced 170x16 slanted bar with soft corners and attached spell-icon cast bar for questing and dungeons.",
          bestFor = "All-Rounder, Questing & Dungeons",
          preview = { borderPx = 2, corner = "round", shadow = true },
          settings = {
              width = 170, height = 16, slant = true, slantLeft = false, slantUnder = false, slantUnderLeft = false, slantAngle = 0.60, comboSlant = true,
              backAlpha = 0.80,
              ["media.health"] = "daylight", ["media.cast"] = "daylight", ["barFx.cast.style"] = "none",
              castHeight = 14, castIcon = true, castIconPos = "outleft",
              nameSize = 13, percent = true, healthFormat = "percent", percentSign = true,
              level = true, eliteDragon = true, debuffSwipe = false, ["friendly.levelColor"] = "class",
              targetStyle = "outline", targetAccent = true, targetScale = true, ["target.scale"] = 1.15, targetArrows = "none",
          } },
        { id = "razor", name = "Razor Strip",
          desc = "Ultra-slim 138x8 health strip with minimal chrome and compact 9px cast bar for dense M+ pulls and raids.",
          bestFor = "Mythic+, Dense Pulls, Raiding",
          preview = { borderPx = 1, corner = "square", shadow = false },
          settings = {
              width = 138, height = 8, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false, slantAngle = 0.60, comboSlant = false,
              backAlpha = 0.55,
              ["media.health"] = "daylight", ["media.cast"] = "daylight", ["barFx.cast.style"] = "none",
              castHeight = 9, castIcon = false, castIconPos = "outleft",
              nameSize = 10, percent = false, healthFormat = "percent", percentSign = true,
              level = false, eliteDragon = false, debuffSwipe = false, ["friendly.levelColor"] = "class",
              targetStyle = "outline", targetAccent = true, targetScale = true, ["target.scale"] = 1.08, targetArrows = "none",
          } },
        { id = "sculpted", name = "Sculpted Plate",
          desc = "Heavy 204x24 brushed plate with glowing target frame, side arrows, and 20px cast bar for tanking and kicks.",
          bestFor = "Tanking, Interrupt Tracking",
          preview = { borderPx = 3, corner = "round", shadow = true },
          settings = {
              width = 204, height = 24, slant = true, slantLeft = false, slantUnder = false, slantUnderLeft = false, slantAngle = 0.60, comboSlant = true,
              backAlpha = 0.92,
              ["media.health"] = "brushed", ["media.cast"] = "brushed", ["barFx.cast.style"] = "none",
              castHeight = 20, castIcon = true, castIconPos = "outleft",
              nameSize = 15, percent = true, healthFormat = "percent", percentSign = true,
              level = true, eliteDragon = true, debuffSwipe = false, ["friendly.levelColor"] = "class",
              targetStyle = "glow", targetAccent = true, targetScale = true, ["target.scale"] = 1.25, targetArrows = "sides",
          } },
        { id = "flat", name = "Crisp Flat",
          desc = "Sharp 90° 160x12 bar with glass texture and uncluttered numeric health for high-contrast cleave and PvP.",
          bestFor = "Cleave DPS, PvP, Minimalists",
          preview = { borderPx = 1, corner = "square", shadow = false },
          settings = {
              width = 160, height = 12, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false, slantAngle = 0.60, comboSlant = false,
              backAlpha = 0.95,
              ["media.health"] = "glass", ["media.cast"] = "glass", ["barFx.cast.style"] = "none",
              castHeight = 12, castIcon = true, castIconPos = "outleft",
              nameSize = 12, percent = true, healthFormat = "percent", percentSign = false, healthSize = 0,
              level = false, eliteDragon = false, debuffSwipe = false, ["friendly.levelColor"] = "class",
              targetStyle = "outline", targetAccent = true, targetScale = true, ["target.scale"] = 1.12, targetArrows = "none",
          } },
        { id = "triage", name = "Triage Bar",
          desc = "Tall 178x21 silk bar with clear % health, top target marker, and readable friendly bars for healer triage.",
          bestFor = "Healing, Friendly Plates, Debuff Triage",
          preview = { borderPx = 2, corner = "round", shadow = true },
          settings = {
              width = 178, height = 21, slant = true, slantLeft = false, slantUnder = false, slantUnderLeft = false, slantAngle = 0.60, comboSlant = true,
              backAlpha = 0.85,
              ["media.health"] = "silk", ["media.cast"] = "silk", ["barFx.cast.style"] = "none",
              castHeight = 15, castIcon = true, castIconPos = "outleft",
              nameSize = 13, percent = true, healthFormat = "percent", percentSign = true,
              level = true, eliteDragon = false, debuffSwipe = false, ["friendly.levelColor"] = "class",
              targetStyle = "outline", targetAccent = true, targetScale = true, ["target.scale"] = 1.15, targetArrows = "top",
              ["friendly.height"] = 14, ["friendly.percent"] = true,
          } },
        { id = "angled_blade", name = "Angled Blade",
          desc = "Slanted 152x12 matte combat plate with compact icon cast bar for fast dungeon cleave.",
          bestFor = "Melee DPS, 5-Man Dungeons",
          preview = { borderPx = 2, corner = "round", shadow = true },
          settings = {
              width = 152, height = 12, slant = true, slantLeft = false, slantUnder = false, slantUnderLeft = false, slantAngle = 0.60, comboSlant = true,
              backAlpha = 0.90,
              ["media.health"] = "matte", ["media.cast"] = "matte", ["barFx.cast.style"] = "none",
              castHeight = 11, castIcon = true, castIconPos = "outleft",
              nameSize = 12, percent = true, healthFormat = "percent", percentSign = true,
              level = false, eliteDragon = false, debuffSwipe = false, ["friendly.levelColor"] = "class",
              targetStyle = "outline", targetAccent = true, targetScale = true, ["target.scale"] = 1.15, targetArrows = "none",
          } },
        { id = "split_chevron", name = "Split Chevron",
          desc = "Dual-angled 164x14 plate with opposing slant ends, accent rim, and pixel-blaze cast bar.",
          bestFor = "Cleave DPS, PvP, Fast Target Identification",
          preview = { borderPx = 2, corner = "square", shadow = true, borderAccent = true },
          settings = {
              width = 164, height = 14, slant = true, slantLeft = true, slantUnder = false, slantUnderLeft = false, slantAngle = 0.50, comboSlant = true,
              backAlpha = 0.88,
              ["media.health"] = "daylight", ["media.cast"] = "daylight",
              ["barFx.cast.style"] = "pixelblaze", ["barFx.cast.colors"] = "accent",
              castHeight = 13, castIcon = true, castIconPos = "outleft",
              nameSize = 12, percent = true, healthFormat = "percent", percentSign = true,
              level = true, eliteDragon = false, debuffSwipe = false, ["friendly.levelColor"] = "class",
              targetStyle = "outline", targetAccent = true, targetScale = true, ["target.scale"] = 1.15, targetArrows = "none",
          } },
        { id = "ward_triage", name = "Ward Triage",
          desc = "Rounded 172x18 silk plate with class-colored friendly level text, debuff swipe overlay, and crisp borders.",
          bestFor = "Healers, Dispel & Friendly Nameplate Tracking",
          preview = { borderPx = 2, corner = "round", shadow = true },
          settings = {
              width = 172, height = 18, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false, slantAngle = 0.60, comboSlant = false,
              backAlpha = 0.86,
              ["media.health"] = "silk", ["media.cast"] = "silk", ["barFx.cast.style"] = "none",
              castHeight = 14, castIcon = true, castIconPos = "outleft",
              nameSize = 13, percent = true, healthFormat = "percent", percentSign = true,
              level = true, eliteDragon = false, debuffSwipe = true, ["friendly.levelColor"] = "class",
              targetStyle = "outline", targetAccent = true, targetScale = true, ["target.scale"] = 1.15, targetArrows = "none",
              ["friendly.height"] = 14, ["friendly.percent"] = true,
          } },
        { id = "crypt_plate", name = "Crypt Plate",
          desc = "156x12 unslanted dungeon plate with crisp accent border and shadow.",
          bestFor = "Dungeons, Solo Questing, Melee DPS",
          preview = { borderPx = 2, corner = "square", shadow = true, borderAccent = true },
          settings = {
              width = 156, height = 12, slant = false, slantLeft = false, slantUnder = false, slantUnderLeft = false, slantAngle = 0.60, comboSlant = false,
              backAlpha = 0.90,
              ["media.health"] = "matte", ["media.cast"] = "matte", ["barFx.cast.style"] = "none",
              castHeight = 12, castIcon = true, castIconPos = "outleft",
              nameSize = 12, percent = true, healthFormat = "percent", percentSign = true,
              level = true, eliteDragon = true, debuffSwipe = false, ["friendly.levelColor"] = "class",
              targetStyle = "outline", targetAccent = true, targetScale = true, ["target.scale"] = 1.15, targetArrows = "none",
          } },
    },
}
ns.extraLooks = EXTRA_LOOKS

local GLYPH = { 0.78, 0.72, 0.62, 1 }

local function edge(x, y, w, h)
    return { x, y, w, h, GLYPH[1], GLYPH[2], GLYPH[3], GLYPH[4] }
end

local function addEdge(list, x, y, w, h)
    list[#list + 1] = edge(x, y, w, h)
end

local function addBox(list, x, y, w, h)
    addEdge(list, x, y, w, 1)
    addEdge(list, x, y + h - 1, w, 1)
    addEdge(list, x, y, 1, h)
    addEdge(list, x + w - 1, y, 1, h)
end

local ICONS = {
    flagon = {}, trestle = {}, beam = {}, stream = {}, ledger = {}, crest = {}, slate = {},
    anvil = {}, channel = {}, chevron = {}, monolith = {}, daylight_standard = {},
}

-- Flagon: a small boss at the cup, the name on the lip.
addBox(ICONS.flagon, 1, 6, 7, 7)
addBox(ICONS.flagon, 10, 3, 24, 12)
addEdge(ICONS.flagon, 13, 6, 10, 1)
-- Trestle: a full portrait, a name row, a bar and a hung rail.
addBox(ICONS.trestle, 1, 2, 13, 13)
addEdge(ICONS.trestle, 17, 3, 16, 1)
addBox(ICONS.trestle, 17, 6, 17, 6)
addEdge(ICONS.trestle, 17, 14, 17, 2)
-- Beam: an angled socket and a full-width tab over a sturdy bar.
addBox(ICONS.beam, 1, 4, 10, 10)
addEdge(ICONS.beam, 11, 6, 1, 6)
addBox(ICONS.beam, 13, 2, 21, 4)
addBox(ICONS.beam, 13, 6, 21, 9)
-- Stream: a round portrait, a floating row, a slim bar and an underline.
addBox(ICONS.stream, 1, 3, 11, 11)
addEdge(ICONS.stream, 15, 3, 14, 1)
addBox(ICONS.stream, 15, 6, 19, 6)
addEdge(ICONS.stream, 15, 14, 19, 1)
-- Ledger: no portrait, a name above and a square bar split for health and power.
addEdge(ICONS.ledger, 9, 2, 18, 1)
addBox(ICONS.ledger, 1, 5, 34, 10)
addEdge(ICONS.ledger, 2, 10, 32, 1)
-- Crest: a thick ringed portrait, a fitted tab and a tall bar.
addBox(ICONS.crest, 1, 1, 15, 15)
addBox(ICONS.crest, 3, 3, 11, 11)
addBox(ICONS.crest, 18, 2, 12, 4)
addBox(ICONS.crest, 18, 6, 16, 9)
-- Slate: no portrait, a floating row, a low bar and a thin strip.
addEdge(ICONS.slate, 1, 4, 20, 1)
addBox(ICONS.slate, 1, 6, 34, 5)
addEdge(ICONS.slate, 1, 13, 34, 2)
-- Anvil: thick squared portrait and flat heavy-rimmed bar with name on bar.
addBox(ICONS.anvil, 1, 3, 12, 12)
addBox(ICONS.anvil, 15, 4, 19, 11)
addEdge(ICONS.anvil, 17, 8, 11, 1)
addEdge(ICONS.anvil, 16, 12, 17, 1)
-- Channel: round socket, floating name above, rounded ribbon and separated power rail.
addBox(ICONS.channel, 1, 3, 11, 11)
addEdge(ICONS.channel, 15, 2, 14, 1)
addBox(ICONS.channel, 15, 5, 19, 6)
addEdge(ICONS.channel, 15, 13, 19, 2)
-- Chevron Blade: tall hairline portrait and opposing-slant chevron bar.
addBox(ICONS.chevron, 1, 2, 9, 13)
addEdge(ICONS.chevron, 13, 4, 19, 1)
addEdge(ICONS.chevron, 12, 13, 21, 1)
addEdge(ICONS.chevron, 12, 5, 1, 8)
addEdge(ICONS.chevron, 32, 5, 1, 8)
-- Monolith: wide ringless portrait card beside flat accent-rimmed bar.
addBox(ICONS.monolith, 1, 4, 14, 9)
addBox(ICONS.monolith, 16, 3, 18, 11)
addEdge(ICONS.monolith, 18, 7, 12, 1)
addEdge(ICONS.monolith, 17, 11, 16, 1)
-- Daylight Standard: native round portrait socket, fitted tab, and balanced health/power bar.
addBox(ICONS.daylight_standard, 1, 3, 11, 11)
addBox(ICONS.daylight_standard, 14, 2, 12, 4)
addBox(ICONS.daylight_standard, 14, 6, 20, 9)
addEdge(ICONS.daylight_standard, 15, 12, 18, 1)

ns.frameIcons = ICONS

local ORDER = {}
for i = 1, #FRAMES do
    if not FRAMES[i].isDefault then ORDER[#ORDER + 1] = FRAMES[i] end
end
for i = 1, #THEMES do ORDER[#ORDER + 1] = THEMES[i] end

local view
local refreshers = {}
local looksPending

local THEME_INTRO = "Each preset is a ready-made pairing of a Colours palette with a frame look. Pick one, then change either part on the Colours or Looks tab."
local LOOKS_INTRO = "A Preset on the Presets tab sets both."
local PAGE_NOTE = "Starts off on first login · /looks"
local FRAME_HEAD = "Frame looks"
local THEME_HEAD = "PRESETS"

local CREAM = { 0.95, 0.91, 0.86, 1 }
local DIM = { 0.62, 0.56, 0.48, 1 }
local ON_INK = { 0.93, 0.84, 0.68, 1 }
local CHIP_EDGE = { 0.45, 0.38, 0.30, 1 }
local CHIP_FILL = { 0.16, 0.15, 0.14, 1 }
local BOX_EDGE = { 0.55, 0.50, 0.44, 1 }
local BOX_FILL = { 0.10, 0.10, 0.11, 1 }
local BOX_ON = { 0.62, 0.52, 0.36, 1 }
local ROW_REST = { 0.208, 0.169, 0.141, 1 }
local ROW_HOVER = { 0.243, 0.184, 0.141, 1 }
local ROW_PICK = { 0.357, 0.255, 0.141, 1 }
local HINT_EDGE = { 0.35, 0.32, 0.28, 1 }
local CARD_EDGE = { 0.16, 0.16, 0.19, 1 }
local CARD_FILL = { 0.12, 0.12, 0.14, 1 }

local INTRO_H = 28
local THEME_H = 54
local PRESET_HEAD_H = 18
local PRESET_H = 88
local STYLE_H = 26
local HEAD_H = 18
local HINT_H = 26

local function say(text)
    local frame = DEFAULT_CHAT_FRAME
    if type(frame) == "table" and type(frame.AddMessage) == "function" then
        frame:AddMessage(text)
    elseif type(print) == "function" then
        print(text)
    end
end

local function trim(text)
    if type(text) ~= "string" then return "" end
    return (string.gsub(text, "^%s*(.-)%s*$", "%1"))
end

local function frameById(id)
    for i = 1, #FRAMES do
        if FRAMES[i].id == id then return FRAMES[i] end
    end
end

-- A retired frame id (lintel, sill, stamp, signboard, trough) names its replacement.
local function resolveFrame(id)
    if type(id) ~= "string" then return nil end
    if type(ns.canonicalFrame) == "function" then id = ns.canonicalFrame(id) end
    if frameById(id) then return id end
end

function ns.resolveFrame(id)
    return resolveFrame(id)
end

local function themeById(id)
    for i = 1, #THEMES do
        if THEMES[i].id == id then return THEMES[i] end
    end
end

local function partLabel(kind, id)
    if type(id) ~= "string" or id == "" or id == "none" then return "—" end
    local row
    if kind == "palette" then
        row = type(ns.byId) == "table" and ns.byId[id] or nil
    elseif kind == "frame" then
        row = frameById(id)
    end
    if type(row) == "table" and type(row.name) == "string" and row.name ~= "" then return row.name end
    return "—"
end

local function themePills(theme)
    return partLabel("palette", theme.palette), partLabel("frame", theme.frame)
end

function ns.frameById(id)
    return frameById(id)
end

function ns.themeById(id)
    return themeById(id)
end


local function joinOr(list)
    if #list == 0 then return "" end
    if #list == 1 then return list[1] end
    local head = {}
    for i = 1, #list - 1 do head[i] = list[i] end
    return table.concat(head, ", ") .. ", or " .. list[#list]
end

local function looksId(key)
    local prefix = "Looks:"
    if type(key) ~= "string" or string.sub(key, 1, #prefix) ~= prefix then return nil end
    return string.sub(key, #prefix + 1)
end

local function apiOf()
    local d = DaylightUI
    local api = type(d) == "table" and d.API
    if type(api) == "table" then return api end
end

function ns.looksApiOk()
    local api = apiOf()
    return type(api) == "table" and api.major == 1 and type(api.minor) == "number" and api.minor >= 9
end

local function inCombat()
    return type(InCombatLockdown) == "function" and InCombatLockdown() == true
end

local function looksAddonLoaded()
    if type(C_AddOns) == "table" and type(C_AddOns.IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, "Looks")
        if ok and loaded then return true end
    end
    if type(IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(IsAddOnLoaded, "Looks")
        if ok and loaded then return true end
    end
    return false
end

local function nameplatesModuleLoaded()
    local d = DaylightUI
    if type(d) == "table" and type(d.GetModule) == "function" then
        local ok, mod = pcall(d.GetModule, d, "Nameplates")
        return ok and type(mod) == "table" and mod.enabled ~= false
    end
    if type(C_AddOns) == "table" and type(C_AddOns.IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, "DaylightUI_Nameplates")
        if ok then return loaded == true end
    end
    if type(IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(IsAddOnLoaded, "DaylightUI_Nameplates")
        if ok then return loaded == true end
    end
    if type(d) == "table" and type(d.Get) == "function" then
        local ok, val = pcall(d.Get, d, "Nameplates", "width")
        if ok and val ~= nil then return true end
    end
    return false
end
ns.nameplatesModuleLoaded = nameplatesModuleLoaded

local function copyValues(values)
    if type(values) ~= "table" then return nil end
    local out, any = {}, false
    for key, value in pairs(values) do
        local kind = type(value)
        if type(key) == "string" and (kind == "number" or kind == "string" or kind == "boolean") then
            out[key] = value
            any = true
        end
    end
    if any then return out end
end

-- The restore snapshot: glow, outline, and every frame value Palettes may write.
-- 0.4.2 also saved the frame style string. Nothing writes look.style now, so it is dropped.
local function copyShot(shot)
    if type(shot) ~= "table" then return nil end
    return {
        glow = type(shot.glow) == "string" and shot.glow or nil,
        light = type(shot.light) == "string" and shot.light or nil,
        frameValues = copyValues(shot.frameValues),
        extraUnitValues = copyValues(shot.extraUnitValues),
        actionBarValues = copyValues(shot.actionBarValues),
        nameplateValues = copyValues(shot.nameplateValues),
    }
end
ns.copyLooksShot = copyShot

local function readSnapshot()
    local account = type(ns.accountTable) == "function" and ns.accountTable() or nil
    local char = type(ns.charTable) == "function" and ns.charTable() or nil
    if type(char) == "table" and char.only == true then
        if type(char.looks) == "table" then return char.looks end
        return nil
    end
    if type(account) == "table" and type(account.looks) == "table" then return account.looks end
    return nil
end

local function storeSnapshot(shot)
    local account = type(ns.accountTable) == "function" and ns.accountTable() or nil
    local char = type(ns.charTable) == "function" and ns.charTable() or nil
    local stored = shot == false and false or copyShot(shot)
    if stored == nil then stored = false end
    if type(char) == "table" and char.only == true then
        char.looks = stored
    elseif type(account) == "table" then
        account.looks = stored
        if type(char) == "table" then char.looks = nil end
    end
    local d = DaylightUI
    if type(d) == "table" and type(d.Set) == "function" then
        ns.writingLooks = true
        pcall(d.Set, d, "Palettes", "looks", stored)
        ns.writingLooks = false
    end
end

function ns.takeLooks(account, char, db, hadLook, onlyOn)
    if type(db) ~= "table" then return end
    local function slotShot()
        local src
        if onlyOn and type(char) == "table" then src = char.looks
        elseif type(account) == "table" then src = account.looks end
        if src == false then return false end
        if type(src) == "table" then return copyShot(src) end
        return nil
    end
    local function writeSlot(value)
        if onlyOn and type(char) == "table" then
            char.looks = value
        elseif type(account) == "table" then
            account.looks = value
            if type(char) == "table" then char.looks = nil end
        end
    end
    if not hadLook then
        db.looks = slotShot()
        return
    end
    if type(db.looks) == "table" then
        writeSlot(copyShot(db.looks))
    elseif db.looks == false then
        writeSlot(false)
    end
end

function ns.adoptLooksSetting(value)
    local account = type(ns.accountTable) == "function" and ns.accountTable() or nil
    local char = type(ns.charTable) == "function" and ns.charTable() or nil
    local stored
    if type(value) == "table" then stored = copyShot(value)
    elseif value == false then stored = false
    else return end
    if type(char) == "table" and char.only == true then
        char.looks = stored
    elseif type(account) == "table" then
        account.looks = stored
    end
end

local function readSetting(scope, path)
    local d = DaylightUI
    if type(d) ~= "table" or type(d.Get) ~= "function" then return nil, false end
    local ok, value = pcall(d.Get, d, scope, path)
    if not ok then return nil, false end
    return value, true
end

-- Every frame write goes through DaylightUI.Batch, so the frames repaint once,
-- and suppresses per-key OptionsPanel.Refresh storms fired by SettingChanged.
local function batch(fn)
    local function run()
        local d = DaylightUI
        if type(d) == "table" and type(d.Batch) == "function" then
            return pcall(d.Batch, fn)
        end
        return pcall(fn)
    end
    if type(ns.withSuppressedPanelRefresh) == "function" then
        local ok, res
        ns.withSuppressedPanelRefresh(function()
            ok, res = run()
        end)
        return ok, res
    end
    return run()
end

local function readValues(keys, into)
    for i = 1, #keys do
        local value, ok = readSetting("UnitFrames", keys[i])
        local kind = type(value)
        if ok and (kind == "number" or kind == "string" or kind == "boolean") then
            into[keys[i]] = value
        end
    end
    return into
end

-- The live value of every key Palettes may write: the look keys, both sizes
-- sets and the Flagon extras. Nothing else is read.
local function readFrameValues()
    local d = DaylightUI
    if type(d) ~= "table" or type(d.Get) ~= "function" then return nil end
    local values = readValues(FRAME_KEYS, {})
    readValues(SIZE_KEYS, values)
    readValues(EXTRA_KEYS, values)
    if next(values) == nil then return nil end
    return values
end

local function writePairs(list)
    local d = DaylightUI
    if type(d) ~= "table" or type(d.Set) ~= "function" then return false end
    local failed = false
    local prevWriting = ns.writingLooks
    ns.writingLooks = true
    local ran = batch(function()
        for i = 1, #list do
            local ok, result = pcall(d.Set, d, "UnitFrames", list[i][1], list[i][2])
            if not ok or result == false then failed = true end
        end
    end)
    ns.writingLooks = prevWriting
    return ran and not failed
end

-- Sizes first, then the live keys. A style swap copies sizes.<style> over the
-- live heights, so both sets carry the same numbers.
local function lookPairs(id)
    local values = FRAME_VALUES[id]
    local list = {}
    local sizes = SIZE_BY_LOOK[id]
    for i = 1, #sizes do list[#list + 1] = { sizes[i], values[sizes[i]] } end
    for i = 1, #FRAME_KEYS do list[#list + 1] = { FRAME_KEYS[i], values[FRAME_KEYS[i]] } end
    return list
end

-- Flagon (flow) and Channel (tide) write the extras. Any other look puts back
-- the ones left on the frames, from the saved values. A key the player changed since stays theirs.
local function isBarFxStyleValue(v)
    if v == nil then return false end
    for _, sp in pairs(LOOK_SPECS) do
        if sp.barFxStyle and sp.barFxStyle == v then return true end
    end
    return false
end

local function extraPairs(id, saved)
    local list = {}
    local spec = LOOK_SPECS[id]
    if spec and spec.barFxStyle then
        for i = 1, #EXTRA_KEYS do
            local key = EXTRA_KEYS[i]
            local val = EXTRA_VALUES[key]
            if string.sub(key, -19) == ".barFx.health.style" then
                val = spec.barFxStyle
            elseif key == "player.barFx.health.flip" then
                val = spec.playerBarFxFlip == true
            elseif key == "target.barFx.health.flip" then
                val = spec.targetBarFxFlip == true
            end
            list[#list + 1] = { key, val }
        end
        return list
    end
    if type(saved) ~= "table" then return list end
    for i = 1, #EXTRA_KEYS do
        local key = EXTRA_KEYS[i]
        local was = saved[key]
        local cur = readSetting("UnitFrames", key)
        local isFxStyleKey = (string.sub(key, -19) == ".barFx.health.style")
        local isFxFlipKey = (string.sub(key, -18) == ".barFx.health.flip")
        local matchesWritten = (cur == EXTRA_VALUES[key])
            or (isFxStyleKey and isBarFxStyleValue(cur))
            or (isFxFlipKey and type(cur) == "boolean")
        if was ~= nil and was ~= cur and matchesWritten then
            list[#list + 1] = { key, was }
        end
    end
    return list
end

function ns.lookOverrideMap(id)
    if type(id) ~= "string" or type(FRAME_VALUES[id]) ~= "table" then return nil end
    local map = {}
    local list = lookPairs(id)
    for i = 1, #list do
        map[list[i][1]] = list[i][2]
    end
    if LOOK_SPECS[id] and LOOK_SPECS[id].barFxStyle then
        local extras = extraPairs(id)
        for i = 1, #extras do
            map[extras[i][1]] = extras[i][2]
        end
    end
    return map
end

local function writeFrameValues(values)
    if type(values) ~= "table" then return true end
    local list = {}
    local sets = { SIZE_KEYS, FRAME_KEYS, EXTRA_KEYS }
    for s = 1, #sets do
        for i = 1, #sets[s] do
            local key = sets[s][i]
            if values[key] ~= nil then list[#list + 1] = { key, values[key] } end
        end
    end
    return writePairs(list)
end

local function samePairs(values, keys)
    for i = 1, #keys do
        local value, ok = readSetting("UnitFrames", keys[i])
        if not ok or value ~= values[keys[i]] then return false end
    end
    return true
end

-- The look whose keys are all on the player and target frames, or nothing
-- when any one has been changed.
local function wornFrame()
    local d = DaylightUI
    if type(d) ~= "table" or type(d.Get) ~= "function" then return nil end
    for i = 1, #FRAMES do
        local id = FRAMES[i].id
        local values = FRAME_VALUES[id]
        if samePairs(values, FRAME_KEYS) and samePairs(values, SIZE_BY_LOOK[id]) then
            return id, FRAMES[i].name
        end
    end
end

function ns.frameKeys()
    local out = {}
    for i = 1, #FRAME_KEYS do out[i] = FRAME_KEYS[i] end
    return out
end

function ns.frameValues(id)
    id = resolveFrame(id)
    if not id then return nil end
    local out = {}
    for key, value in pairs(FRAME_VALUES[id]) do out[key] = value end
    return out
end

function ns.frameExtras()
    local out = {}
    for i = 1, #EXTRA_KEYS do out[EXTRA_KEYS[i]] = EXTRA_VALUES[EXTRA_KEYS[i]] end
    return out
end

function ns.frameSizeKeys()
    local out = {}
    for i = 1, #SIZE_KEYS do out[i] = SIZE_KEYS[i] end
    return out
end

local function hintLine(name, omit)
    local names = {}
    for i = 1, #ORDER do
        if not omit[ORDER[i].id] then names[#names + 1] = ORDER[i].id end
    end
    names[#names + 1] = "off"
    if name then
        return "Looks: " .. name .. " is on. Type /looks " .. joinOr(names) .. "."
    end
    return "Looks: off. Type /looks " .. joinOr(names) .. "."
end

local function statusLine()
    local themeId, changed, pending = nil, false, false
    if type(ns.shownTheme) == "function" then
        themeId, changed, pending = ns.shownTheme()
    end
    if pending and themeId then
        local theme = themeById(themeId)
        return "Looks: " .. (theme and theme.name or themeId) .. " queued until combat ends."
    end
    local id, name = wornFrame()
    local omit = {}
    if themeId then
        local theme = themeById(themeId)
        name = theme and theme.name or themeId
        if changed then name = name .. " (changed)" end
        omit[themeId] = true
    end
    if id then omit[id] = true end
    return hintLine(name, omit)
end

local function allowedWrite(scope, path)
    if scope == "general" and path == "buttonGlow" then return true end
    if scope == "Nameplates" and path == "targetLight" then return true end
    return false
end

local function readKnown(scope, path)
    local value, ok = readSetting(scope, path)
    if ok and value ~= nil then return value, true end
    local api = apiOf()
    if api and type(api.GetSetting) == "function" then
        local gotOk, got = pcall(api.GetSetting, scope, path)
        if gotOk and got ~= nil then return got, true end
    end
    return nil, false
end

-- Parts of the restore snapshot Palettes has not saved yet. Saved once, just
-- before the first frame change, so Reset Looks only puts back what Palettes changed.
local function captureMissing(frames)
    local have = readSnapshot()
    if type(have) ~= "table" then have = {} end
    if frames and have.frameValues == nil then
        local values = readFrameValues()
        if values then return { frameValues = values } end
    end
end

local function mergeSnapshot(add)
    local out = copyShot(readSnapshot()) or {}
    if type(add) == "table" then
        if add.glow ~= nil then out.glow = add.glow end
        if add.light ~= nil then out.light = add.light end
        if add.frameValues ~= nil then out.frameValues = add.frameValues end
        if type(add.extraUnitValues) == "table" then
            out.extraUnitValues = out.extraUnitValues or {}
            for k, v in pairs(add.extraUnitValues) do
                if out.extraUnitValues[k] == nil then out.extraUnitValues[k] = v end
            end
        end
        if type(add.actionBarValues) == "table" then
            out.actionBarValues = out.actionBarValues or {}
            for k, v in pairs(add.actionBarValues) do
                if out.actionBarValues[k] == nil then out.actionBarValues[k] = v end
            end
        end
        if type(add.nameplateValues) == "table" then
            out.nameplateValues = out.nameplateValues or {}
            for k, v in pairs(add.nameplateValues) do
                if out.nameplateValues[k] == nil then out.nameplateValues[k] = v end
            end
        end
    end
    storeSnapshot(out)
end

local function extraLookById(catKey, id)
    local list = EXTRA_LOOKS[catKey]
    if type(list) ~= "table" or type(id) ~= "string" then return nil end
    for i = 1, #list do
        if list[i].id == id then return list[i] end
    end
end

function ns.extraLookById(catKey, id)
    return extraLookById(catKey, id)
end

function ns.categoryLookName(catKey, id)
    if catKey == "player_target" then
        local f = frameById(id)
        return f and f.name or (type(id) == "string" and id or "Daylight")
    end
    local opt = extraLookById(catKey, id)
    return opt and opt.name or (type(id) == "string" and id or "Daylight")
end

local function matchFocusSettings(ptId)
    local activeId = resolveFrame(ptId) or (type(ns.appliedFrameId) == "function" and ns.appliedFrameId()) or wornFrame() or "daylight_standard"
    local spec = LOOK_SPECS[activeId] or LOOK_SPECS.daylight_standard
    return {
        style = spec.style,
        width = math.max(150, math.floor(spec.width * 0.85)),
        height = math.max(18, math.floor(spec.height * 0.72)),
        powerHeight = math.max(3, math.floor(spec.powerHeight * 0.65)),
        ribbonGap = spec.ribbonGap,
        tabHeight = math.max(13, spec.tabHeight - 2),
        slant = spec.slant,
        slantOuter = spec.slantOuter == true,
        slantUnder = spec.slantUnder == true,
        slantUnderOuter = spec.slantUnderOuter == true,
        ownAngle = spec.ownAngle == true,
        lean = spec.lean or 0.21,
        portrait = spec.portrait,
        portraitLook = spec.portraitLook,
        portraitShape = spec.portraitShape,
        portraitBox = spec.portraitBox or "square",
        portraitRing = spec.ring,
        portraitRingWidth = spec.ringWidth,
        portraitScale = math.max(0.75, spec.scale * 0.9),
        nameOnBar = spec.nameOnBar,
        namePos = spec.namePos,
        bigNumber = false,
        showPower = true,
        showPowerText = false,
        showLevel = false,
        ["tab.own"] = true,
        ["tab.width"] = spec.tabWidth,
        ["tab.slant"] = spec.tabSlant,
        ["tab.cornerPx"] = spec.tabCorner,
        ["tab.shadowPx"] = spec.tabShadow,
        ["shell.own"] = true,
        ["shell.borderPx"] = math.max(1, math.floor(spec.border * 0.65)),
        ["shell.cornerPx"] = spec.corner,
        ["shell.shadowPx"] = spec.shadow,
        ["shell.borderColor"] = spec.shellBorderColor or "shell",
        ["shell.shadowColor"] = spec.shellShadowColor or "black",
        ["barFx.health.style"] = spec.barFxStyle or "none",
    }
end

local function matchTotSettings(ptId)
    local activeId = resolveFrame(ptId) or (type(ns.appliedFrameId) == "function" and ns.appliedFrameId()) or wornFrame() or "daylight_standard"
    local spec = LOOK_SPECS[activeId] or LOOK_SPECS.daylight_standard
    return {
        width = 116,
        height = 20,
        slant = spec.slant,
        slantOuter = spec.slantOuter == true,
        slantUnder = spec.slantUnder == true,
        slantUnderOuter = spec.slantUnderOuter == true,
        ownAngle = spec.ownAngle == true,
        lean = spec.lean or 0.21,
        showPower = false,
        powerHeight = 4,
        portrait = "none",
        portraitShape = spec.portraitShape or "round",
        portraitBox = spec.portraitBox or "square",
        portraitRingWidth = spec.ringWidth or "normal",
        namePos = "bar",
        showPercent = true,
        ["shell.own"] = true,
        ["shell.borderPx"] = math.max(1, math.floor(spec.border * 0.5)),
        ["shell.cornerPx"] = spec.corner,
        ["shell.shadowPx"] = math.max(0, math.floor(spec.shadow * 0.75)),
        ["shell.borderColor"] = spec.shellBorderColor or "shell",
        ["shell.shadowColor"] = spec.shellShadowColor or "black",
        ["barFx.health.flip"] = false,
    }
end

local SLANT = {
    resUnits = { "swing", "druid" },
    barKeys = { "slant", "slantLeft", "slantUnder", "slantUnderLeft", "ownAngle", "lean" },
    comboKeys = { "slant", "slantOuter", "slantUnder", "slantUnderOuter" },
    powerKeys = { "powerSlant", "powerSlantBoth", "powerSlantUnder", "powerSlantUnderLeft", "powerOwnAngle", "powerLean" },
}

function SLANT.appendCastbarResources(list, settings)
    local slantOn = settings.slant == true
    local leftOn = slantOn and settings.slantLeft == true
    local underRight = slantOn and settings.slantUnder == true
    local underLeft = leftOn and settings.slantUnderLeft == true
    local ownAng = slantOn and settings.ownAngle == true
    local leanVal = ownAng and (settings.lean or 0.21) or 0.21
    for i = 1, #SLANT.resUnits do
        local u = SLANT.resUnits[i]
        list[#list + 1] = { "UnitFrames", u .. ".slant", slantOn }
        list[#list + 1] = { "UnitFrames", u .. ".slantLeft", leftOn }
        list[#list + 1] = { "UnitFrames", u .. ".slantUnder", underRight }
        list[#list + 1] = { "UnitFrames", u .. ".slantUnderLeft", underLeft }
        list[#list + 1] = { "UnitFrames", u .. ".ownAngle", ownAng }
        list[#list + 1] = { "UnitFrames", u .. ".lean", leanVal }
    end
    list[#list + 1] = { "UnitFrames", "combo.slant", slantOn }
    list[#list + 1] = { "UnitFrames", "combo.slantOuter", leftOn }
    list[#list + 1] = { "UnitFrames", "combo.slantUnder", underRight }
    list[#list + 1] = { "UnitFrames", "combo.slantUnderOuter", underLeft }
end

function SLANT.appendFocusPower(list, settings)
    local slantOn = settings.slant == true
    local outerOn = slantOn and settings.slantOuter == true
    local underInner = slantOn and settings.slantUnder == true
    local underOuter = outerOn and settings.slantUnderOuter == true
    local ownAng = slantOn and settings.ownAngle == true
    local leanVal = ownAng and (settings.lean or 0.21) or 0.21
    -- Focus mirrors Target (inner end = left, outer end = right).
    list[#list + 1] = { "UnitFrames", "focus.powerSlant", slantOn }
    list[#list + 1] = { "UnitFrames", "focus.powerSlantBoth", outerOn }
    list[#list + 1] = { "UnitFrames", "focus.powerSlantUnder", underOuter }
    list[#list + 1] = { "UnitFrames", "focus.powerSlantUnderLeft", underInner }
    list[#list + 1] = { "UnitFrames", "focus.powerOwnAngle", ownAng }
    list[#list + 1] = { "UnitFrames", "focus.powerLean", leanVal }
end

local function categoryPairs(catKey, optId, activePT)
    local list = {}
    if catKey == "player_target" then
        local fid = resolveFrame(optId)
        if not fid then return list end
        local pairsList = lookPairs(fid)
        for i = 1, #pairsList do
            list[#list + 1] = { "UnitFrames", pairsList[i][1], pairsList[i][2] }
        end
        return list
    end
    local opt = extraLookById(catKey, optId)
    if not opt then return list end
    local settings = opt.settings
    if opt.isMatch then
        if catKey == "focus" then settings = matchFocusSettings(activePT)
        elseif catKey == "tot" then settings = matchTotSettings(activePT) end
    end
    if type(settings) ~= "table" then return list end
    if catKey == "actionbars" then
        for k, v in pairs(settings) do
            list[#list + 1] = { "ActionBars", k, v }
        end
    elseif catKey == "nameplates" then
        if not nameplatesModuleLoaded() then return list end
        for k, v in pairs(settings) do
            list[#list + 1] = { "Nameplates", k, v }
        end
    elseif catKey == "castbars" then
        for u = 1, #CASTBAR_UNITS do
            local unit = CASTBAR_UNITS[u]
            local isEnemyCast = (unit == "targetCastbar" or unit == "focusCastbar")
            for k, v in pairs(settings) do
                local val = v
                if unit == "partyCastbar" and k == "height" and type(v) == "number" then
                    val = math.min(14, v)
                elseif k == "barFx.flip" and opt.targetFlip == true then
                    val = isEnemyCast
                end
                list[#list + 1] = { "UnitFrames", unit .. "." .. k, val }
            end
        end
        SLANT.appendCastbarResources(list, settings)
    else
        local prefix = catKey == "tot" and "targettarget" or catKey
        for k, v in pairs(settings) do
            list[#list + 1] = { "UnitFrames", prefix .. "." .. k, v }
        end
        if catKey == "focus" then
            SLANT.appendFocusPower(list, settings)
        end
    end
    return list
end

local function writeScopedPairs(list)
    local d = DaylightUI
    if type(d) ~= "table" or type(d.Set) ~= "function" then return false end
    local failed = false
    local prevWriting = ns.writingLooks
    ns.writingLooks = true
    local ran = batch(function()
        for i = 1, #list do
            local ok, res = pcall(d.Set, d, list[i][1], list[i][2], list[i][3])
            if not ok or res == false then failed = true end
        end
    end)
    ns.writingLooks = prevWriting
    return ran and not failed
end

local ALL_LOOK_LAYERS = { "player_target", "focus", "tot", "party", "raid", "castbars", "actionbars", "nameplates" }
local LAYER_DISPLAY_LABELS = {
    colours = "Colours",
    player_target = "Player/Target",
    focus = "Focus",
    tot = "ToT",
    party = "Party",
    raid = "Raid",
    castbars = "Cast Bars",
    actionbars = "Action Bars",
    nameplates = "Nameplates",
}

local function isForbiddenKeyPath(path)
    if type(path) ~= "string" or path == "" then return true end
    local low = string.lower(path)
    if string.find(low, "position", 1, true)
        or string.find(low, "anchor", 1, true)
        or string.find(low, "offsetx", 1, true)
        or string.find(low, "offsety", 1, true)
        or string.find(low, "%.point$")
        or low == "point"
        or string.find(low, "%.x$")
        or string.find(low, "%.y$")
        or string.find(low, "colors%.")
        or string.find(low, "^casts%.")
        or string.find(low, "^targetcasts%.")
        or string.find(low, "powercolor", 1, true)
        or string.find(low, "classcolor", 1, true)
        or string.find(low, "reaction", 1, true)
        or string.find(low, "threat", 1, true)
        or string.find(low, "healthcolor", 1, true)
        or string.find(low, "healthcustom", 1, true)
        or string.find(low, "healthgradient", 1, true)
        or string.find(low, "castcolor", 1, true)
        or string.find(low, "castfill", 1, true)
        or string.find(low, "castgradient", 1, true)
        or string.find(low, "namecolor", 1, true)
        or string.find(low, "bossbar", 1, true)
        or string.find(low, "rarebar", 1, true)
        or string.find(low, "questbar", 1, true)
        or string.find(low, "casterbar", 1, true)
        or string.find(low, "textoutline", 1, true)
        or string.find(low, "textshadow", 1, true) then
        return true
    end
    return false
end

local OWNED_KEYS_BY_LAYER = {}
local function addOwnedKey(layer, scope, path)
    if isForbiddenKeyPath(path) then return end
    OWNED_KEYS_BY_LAYER[layer] = OWNED_KEYS_BY_LAYER[layer] or {}
    OWNED_KEYS_BY_LAYER[layer][scope] = OWNED_KEYS_BY_LAYER[layer][scope] or {}
    OWNED_KEYS_BY_LAYER[layer][scope][path] = true
end

local function buildOwnedKeys()
    addOwnedKey("colours", "general", "borderColor")
    addOwnedKey("colours", "general", "borderCustom")
    addOwnedKey("colours", "general", "shadowColor")
    addOwnedKey("colours", "general", "shadowCustom")
    for i = 1, #FRAME_KEYS do addOwnedKey("player_target", "UnitFrames", FRAME_KEYS[i]) end
    for i = 1, #SIZE_KEYS do addOwnedKey("player_target", "UnitFrames", SIZE_KEYS[i]) end
    for i = 1, #EXTRA_KEYS do addOwnedKey("player_target", "UnitFrames", EXTRA_KEYS[i]) end
    local extraCats = { "focus", "tot", "party", "raid", "castbars", "actionbars", "nameplates" }
    for c = 1, #extraCats do
        local ck = extraCats[c]
        local opts = EXTRA_LOOKS[ck] or {}
        local function addSettings(settings)
            if type(settings) ~= "table" then return end
            if ck == "actionbars" then
                for k in pairs(settings) do addOwnedKey(ck, "ActionBars", k) end
            elseif ck == "nameplates" then
                for k in pairs(settings) do addOwnedKey(ck, "Nameplates", k) end
            elseif ck == "castbars" then
                for u = 1, #CASTBAR_UNITS do
                    for k in pairs(settings) do addOwnedKey(ck, "UnitFrames", CASTBAR_UNITS[u] .. "." .. k) end
                end
                for u = 1, #SLANT.resUnits do
                    for k = 1, #SLANT.barKeys do
                        addOwnedKey(ck, "UnitFrames", SLANT.resUnits[u] .. "." .. SLANT.barKeys[k])
                    end
                end
                for k = 1, #SLANT.comboKeys do
                    addOwnedKey(ck, "UnitFrames", "combo." .. SLANT.comboKeys[k])
                end
            else
                local prefix = ck == "tot" and "targettarget" or ck
                for k in pairs(settings) do addOwnedKey(ck, "UnitFrames", prefix .. "." .. k) end
                if ck == "focus" then
                    for k = 1, #SLANT.powerKeys do
                        addOwnedKey(ck, "UnitFrames", "focus." .. SLANT.powerKeys[k])
                    end
                end
            end
        end
        for i = 1, #opts do addSettings(opts[i].settings) end
        if ck == "focus" then addSettings(matchFocusSettings("beam"))
        elseif ck == "tot" then addSettings(matchTotSettings("beam")) end
    end
end
buildOwnedKeys()

function ns.isOwnedLookKey(layerKey, scope, path)
    if type(scope) ~= "string" or isForbiddenKeyPath(path) then return false end
    if type(layerKey) == "string" then
        local layerTbl = OWNED_KEYS_BY_LAYER[layerKey]
        local scopeTbl = type(layerTbl) == "table" and layerTbl[scope] or nil
        return type(scopeTbl) == "table" and scopeTbl[path] == true
    end
    local checkLayers = { "colours", "player_target", "focus", "tot", "party", "raid", "castbars", "actionbars", "nameplates" }
    for i = 1, #checkLayers do
        local lk = checkLayers[i]
        local layerTbl = OWNED_KEYS_BY_LAYER[lk]
        local scopeTbl = type(layerTbl) == "table" and layerTbl[scope] or nil
        if type(scopeTbl) == "table" and scopeTbl[path] == true then
            return true, lk
        end
    end
    return false
end

local function valuesDiffer(a, b)
    if type(a) == "number" and type(b) == "number" then
        return math.abs(a - b) > 1e-4
    end
    return a ~= b
end

local function copyScopedMap(src)
    if type(src) ~= "table" then return nil end
    local out, any = {}, false
    for scope, paths in pairs(src) do
        if type(scope) == "string" and type(paths) == "table" then
            local sub, anySub = {}, false
            for path, val in pairs(paths) do
                local kind = type(val)
                if type(path) == "string" and (kind == "number" or kind == "string" or kind == "boolean") then
                    sub[path] = val
                    anySub = true
                end
            end
            if anySub then
                out[scope] = sub
                any = true
            end
        end
    end
    if any then return out end
end

local function copyLayerMap(src)
    if type(src) ~= "table" then return nil end
    local out, any = {}, false
    for i = 1, #ALL_LOOK_LAYERS do
        local lk = ALL_LOOK_LAYERS[i]
        local sub = copyScopedMap(src[lk])
        if sub then
            out[lk] = sub
            any = true
        end
    end
    if any then return out end
end

local function captureExtraForPairs(list)
    local have = readSnapshot()
    local haveFrame = type(have) == "table" and type(have.frameValues) == "table" and have.frameValues or nil
    local addUnit, addAB, addNP = {}, {}, {}
    local anyU, anyA, anyN = false, false, false
    for i = 1, #list do
        local scope, path = list[i][1], list[i][2]
        local val, ok = readSetting(scope, path)
        local kind = type(val)
        if ok and (kind == "number" or kind == "string" or kind == "boolean") then
            if scope == "UnitFrames" then
                if not (haveFrame and haveFrame[path] ~= nil) then
                    addUnit[path] = val
                    anyU = true
                end
            elseif scope == "ActionBars" then
                addAB[path] = val
                anyA = true
            elseif scope == "Nameplates" then
                addNP[path] = val
                anyN = true
            end
        end
    end
    if anyU or anyA or anyN then
        mergeSnapshot({
            extraUnitValues = anyU and addUnit or nil,
            actionBarValues = anyA and addAB or nil,
            nameplateValues = anyN and addNP or nil,
        })
    end
end


local function hasWrite()
    local d = DaylightUI
    return type(d) == "table" and type(d.Set) == "function"
end

local function writeSetting(scope, path, value)
    if not allowedWrite(scope, path) then return false end
    local d = DaylightUI
    if type(d) ~= "table" or type(d.Set) ~= "function" then return false end
    local ok, result = pcall(d.Set, d, scope, path, value)
    if not ok or result == false then return false end
    local got, readable = readSetting(scope, path)
    if readable and got ~= value then return false end
    return true
end

local function refreshPage()
    local d = DaylightUI
    local panel = type(d) == "table" and d.OptionsPanel
    if type(panel) ~= "table" or type(panel.Refresh) ~= "function" then return end
    pcall(panel.Refresh, panel)
end

local function refreshLooks()
    for i = 1, #refreshers do pcall(refreshers[i]) end
end
ns.refreshLooks = refreshLooks

local function pointAtGlowValue(value)
    if type(value) ~= "string" or value == "" or value == "none" then
        say("Looks: pick none in the glow menu.")
        return
    end
    local id = looksId(value)
    if id then
        say("Looks: pick " .. id .. " in the glow menu.")
        return
    end
    say("Looks: pick " .. value .. " in the glow menu.")
end

-- Frame look preview. A pick on the Looks tab shows on the player and target
-- frames at once and writes nothing saved. BeginPreview(id) shows a look,
-- RevertPreview() puts the saved values back, and CommitPreview(write) reverts,
-- then runs the real write. Which frames wear it, and how, is the backend's
-- job: apply(id, targets) returns a token, revert(token) undoes it. A new unit
-- frame implementation plugs in through ns.SetPreviewBackend.
local previewTargets = { "player", "target" }
local previewBackend
local previewShown
local previewWant
local previewWarned
local looksOpen = false

-- Override holds a value for a while: never saved, and API.Off puts it back.
local function overrideHost()
    if type(view) == "table" and type(view.Override) == "function" then return view end
    local api = apiOf()
    if api and type(api.For) == "function" then
        local ok, host = pcall(api.For, "Palettes")
        if ok and type(host) == "table" and type(host.Override) == "function" then return host end
    end
end

local function supportsBatchOverride()
    local api = apiOf()
    return type(api) == "table"
        and api.major == 1
        and type(api.minor) == "number"
        and api.minor >= 23
end

-- Only the player and target frames, and only their look keys. look.style and
-- every other frame stay as they are.
local function previewPairs(id, targets)
    local want = {}
    for i = 1, #targets do
        if targets[i] == "player" or targets[i] == "target" then
            want[targets[i] .. "."] = true
            want[targets[i] .. "Text."] = true
        end
    end
    local all = lookPairs(id)
    if LOOK_SPECS[id] and LOOK_SPECS[id].barFxStyle then
        local extras = extraPairs(id)
        for i = 1, #extras do all[#all + 1] = extras[i] end
    end
    local list = {}
    for i = 1, #all do
        local prefix = string.match(all[i][1], "^(%a+%.)")
        if prefix and want[prefix] then list[#list + 1] = all[i] end
    end
    return list
end

local previewBackendDefault = {
    apply = function(id, targets)
        local host = overrideHost()
        if not host then return nil end
        local list = previewPairs(id, targets)
        if #list == 0 then return nil end
        local handles = {}
        if supportsBatchOverride() then
            local map = {}
            for i = 1, #list do map[list[i][1]] = list[i][2] end
            local ok, handle = pcall(host.Override, "UnitFrames", map)
            if ok and type(handle) == "table" then handles[1] = handle end
        else
            batch(function()
                for i = 1, #list do
                    local ok, handle = pcall(host.Override, "UnitFrames", list[i][1], list[i][2])
                    if ok and type(handle) == "table" then handles[#handles + 1] = handle end
                end
            end)
        end
        if #handles > 0 then return handles end
    end,
    revert = function(handles)
        local api = apiOf()
        if not api or type(api.Off) ~= "function" or type(handles) ~= "table" then return end
        batch(function()
            for i = #handles, 1, -1 do pcall(api.Off, handles[i]) end
        end)
    end,
}

-- Protected frames repaint after combat, so a change asked for in combat waits
-- here and runs from ns.finishLooksCombat.
local function previewSync()
    if inCombat() then return end
    local want = previewWant
    if previewShown and previewShown.id ~= want then
        pcall(previewShown.backend.revert, previewShown.token)
        previewShown = nil
    end
    if want and not previewShown then
        local backend = previewBackend or previewBackendDefault
        local ok, token = pcall(backend.apply, want, previewTargets)
        if ok and token then
            previewShown = { id = want, token = token, backend = backend }
        elseif not previewWarned then
            previewWarned = true
            say("Looks: can't preview on the unit frames right now. Apply still works.")
        end
    end
end

function ns.BeginPreview(id)
    if not frameById(id) then return false end
    previewWant = id
    previewSync()
    return true
end

local extraPreviewHandles = nil
local extraPreviewKey = nil

local function revertExtraPreview()
    extraPreviewKey = nil
    if type(extraPreviewHandles) ~= "table" then return end
    local api = apiOf()
    if api and type(api.Off) == "function" then
        batch(function()
            for i = #extraPreviewHandles, 1, -1 do
                pcall(api.Off, extraPreviewHandles[i])
            end
        end)
    end
    extraPreviewHandles = nil
end

local function beginExtraPairs(key, pairsList)
    if key ~= nil and extraPreviewKey == key then return end
    revertExtraPreview()
    if inCombat() or type(pairsList) ~= "table" or #pairsList == 0 then return end
    local host = overrideHost()
    if not host then return end
    local handles = {}
    if supportsBatchOverride() then
        local byScope, scopeOrder = {}, {}
        for i = 1, #pairsList do
            local scope, path, val = pairsList[i][1], pairsList[i][2], pairsList[i][3]
            local cur, okCur = readSetting(scope, path)
            if not okCur or cur ~= val then
                if not byScope[scope] then
                    byScope[scope] = {}
                    scopeOrder[#scopeOrder + 1] = scope
                end
                byScope[scope][path] = val
            end
        end
        batch(function()
            for i = 1, #scopeOrder do
                local scope = scopeOrder[i]
                local ok, handle = pcall(host.Override, scope, byScope[scope])
                if ok and type(handle) == "table" then handles[#handles + 1] = handle end
            end
        end)
    else
        batch(function()
            for i = 1, #pairsList do
                local scope, path, val = pairsList[i][1], pairsList[i][2], pairsList[i][3]
                local cur, okCur = readSetting(scope, path)
                if not okCur or cur ~= val then
                    local ok, handle = pcall(host.Override, scope, path, val)
                    if ok and type(handle) == "table" then handles[#handles + 1] = handle end
                end
            end
        end)
    end
    extraPreviewKey = key
    if #handles > 0 then extraPreviewHandles = handles end
end

local function previewPairsForCategory(catKey, optId, activePT)
    if catKey == "castbars" then
        -- Preview both playerCastbar and targetCastbar plus aligned swing/resource bar slant.
        local opt = extraLookById("castbars", optId)
        local list = {}
        if opt and type(opt.settings) == "table" then
            for _, unit in ipairs({ "playerCastbar", "targetCastbar" }) do
                local isEnemyCast = (unit == "targetCastbar")
                for k, v in pairs(opt.settings) do
                    local val = v
                    if k == "barFx.flip" and opt.targetFlip == true then
                        val = isEnemyCast
                    end
                    list[#list + 1] = { "UnitFrames", unit .. "." .. k, val }
                end
            end
            SLANT.appendCastbarResources(list, opt.settings)
        end
        return list
    end
    return categoryPairs(catKey, optId, activePT)
end

function ns.RevertPreview()
    previewWant = nil
    previewSync()
    revertExtraPreview()
end

function ns.CommitPreview(write)
    previewWant = nil
    previewSync()
    revertExtraPreview()
    if type(write) == "function" then return write() end
end

function ns.SetPreviewBackend(backend, targets)
    ns.RevertPreview()
    if type(backend) == "table" and type(backend.apply) == "function" and type(backend.revert) == "function" then
        previewBackend = backend
    else
        previewBackend = nil
    end
    if type(targets) == "table" then previewTargets = targets end
end

function ns.previewShownId()
    return previewShown and previewShown.id or nil
end

function ns.themePaletteId(id)
    local theme = themeById(id)
    return theme and theme.palette or nil
end

local recordLayerFingerprint
local writeActiveMyPreset

local function overlayLayerOverrides(pairsList, layerOverrides, layerKey)
    if type(layerOverrides) ~= "table" then return pairsList, "" end
    local out = {}
    local idxByKey = {}
    for i = 1, #pairsList do
        local row = { pairsList[i][1], pairsList[i][2], pairsList[i][3] }
        out[#out + 1] = row
        idxByKey[row[1] .. ":" .. row[2]] = #out
    end
    local tagParts = {}
    for scope, paths in pairs(layerOverrides) do
        if type(scope) == "string" and type(paths) == "table" then
            for path, val in pairs(paths) do
                if ns.isOwnedLookKey(layerKey, scope, path) then
                    local key = scope .. ":" .. path
                    if idxByKey[key] then
                        out[idxByKey[key]][3] = val
                    else
                        out[#out + 1] = { scope, path, val }
                        idxByKey[key] = #out
                    end
                    tagParts[#tagParts + 1] = key .. "=" .. tostring(val)
                end
            end
        end
    end
    table.sort(tagParts)
    return out, table.concat(tagParts, "|")
end

-- The staged frame, category look, or preset pick is what shows while Palettes is open.
-- Resolves multi-layer staged drafts (Preset + Colour/Look overrides) for the active Preview Deck mode.
function ns.syncFramePreview()
    local staged = ns.staged
    if looksOpen and type(staged) == "table" then
        local deckMode = type(ns.getPreviewDeckMode) == "function" and ns.getPreviewDeckMode() or "player_target"
        local baseTheme = (staged.baseKind == "theme" or staged.kind == "theme") and themeById(staged.baseId or staged.id) or nil
        local baseRec = (staged.baseKind == "mypreset" or staged.kind == "mypreset") and type(staged.recipe) == "table" and staged.recipe or nil
        local baseOverrides = (staged.baseKind == "mypreset" or staged.kind == "mypreset") and type(staged.overrides) == "table" and staged.overrides or nil

        local effFrame = staged.frame
            or (staged.kind == "frame" and staged.id)
            or (baseTheme and baseTheme.frame)
            or (baseRec and baseRec.frame)

        local effCastbar = (type(staged.looks) == "table" and staged.looks.castbars)
            or (staged.kind == "look" and staged.catKey == "castbars" and staged.id)
            or (baseTheme and baseTheme.castbars)
            or (baseRec and baseRec.castbars)

        if deckMode == "player_target" then
            local ptOverrides = (staged.frame == nil and type(baseOverrides) == "table") and baseOverrides.player_target or nil
            local cbOverrides = (not (type(staged.looks) == "table" and staged.looks.castbars ~= nil) and type(baseOverrides) == "table")
                and baseOverrides.castbars or nil
            local cbPairs, cbTag
            if type(effCastbar) == "string" then
                cbPairs = previewPairsForCategory("castbars", effCastbar, effFrame)
                cbPairs, cbTag = overlayLayerOverrides(cbPairs, cbOverrides, "castbars")
            end
            if effFrame and frameById(effFrame) then
                if type(ptOverrides) == "table" and next(ptOverrides) ~= nil then
                    previewWant = nil
                    previewSync()
                    local rawPairs = previewPairs(effFrame, previewTargets)
                    local scoped = {}
                    for i = 1, #rawPairs do
                        scoped[#scoped + 1] = { "UnitFrames", rawPairs[i][1], rawPairs[i][2] }
                    end
                    local merged, tag = overlayLayerOverrides(scoped, ptOverrides, "player_target")
                    if type(cbPairs) == "table" then
                        for i = 1, #cbPairs do merged[#merged + 1] = cbPairs[i] end
                        tag = tag .. "|cb:" .. tostring(effCastbar) .. ":" .. tostring(cbTag or "")
                    end
                    beginExtraPairs("player_target:" .. effFrame .. ":" .. tag, merged)
                    return
                end
                ns.BeginPreview(effFrame)
                if type(cbPairs) == "table" and #cbPairs > 0 then
                    beginExtraPairs("pt_castbars:" .. effCastbar .. ":" .. tostring(cbTag or ""), cbPairs)
                else
                    revertExtraPreview()
                end
                return
            end
            previewWant = nil
            previewSync()
            if type(cbPairs) == "table" and #cbPairs > 0 then
                beginExtraPairs("pt_castbars:" .. effCastbar .. ":" .. tostring(cbTag or ""), cbPairs)
            else
                revertExtraPreview()
            end
            return
        end

        local effExtra = (type(staged.looks) == "table" and staged.looks[deckMode])
            or (staged.kind == "look" and staged.catKey == deckMode and staged.id)
            or (baseTheme and baseTheme[deckMode])
            or (baseRec and baseRec[deckMode])

        if type(effExtra) == "string" then
            previewWant = nil
            previewSync()
            local pairsList = previewPairsForCategory(deckMode, effExtra, effFrame)
            local catOverrides = (not (type(staged.looks) == "table" and staged.looks[deckMode] ~= nil) and type(baseOverrides) == "table")
                and baseOverrides[deckMode] or nil
            local merged, tag = overlayLayerOverrides(pairsList, catOverrides, deckMode)
            local pKey = deckMode .. ":" .. effExtra .. ":" .. tostring(effFrame or wornFrame() or "") .. ":" .. tag
            beginExtraPairs(pKey, merged)
            return
        end
    end
    ns.RevertPreview()
end

-- Drops an unapplied frame/look/preset pick and its preview. Anything that writes a look
-- from somewhere else calls this first, so it reads the saved style.
function ns.dropFramePreview()
    local staged = ns.staged
    if type(staged) == "table" and (staged.kind == "frame" or staged.kind == "theme" or staged.kind == "look" or staged.kind == "mypreset" or staged.kind == "multi") then
        ns.staged = nil
        refreshLooks()
    end
    ns.RevertPreview()
end

-- Leaving the tab, the page or the window drops the pick.
function ns.setLooksOpen(open)
    open = open == true
    if open == looksOpen then return end
    looksOpen = open
    if open then
        refreshLooks()
    else
        ns.dropFramePreview()
    end
end

local function queueLook(kind, id, name, extra)
    if type(looksPending) == "table" and looksPending.kind == kind and looksPending.id == id then
        looksPending = nil
        refreshLooks()
        return
    end
    looksPending = { kind = kind, id = id }
    if type(extra) == "table" then
        for k, v in pairs(extra) do looksPending[k] = v end
    end
    if kind == "theme" or kind == "mypreset" then
        say("Palettes: " .. name .. " queued until combat ends.")
    else
        say("Looks: " .. name .. " queued until combat ends.")
    end
    refreshLooks()
end

local function failFrame(id)
    local found = frameById(id)
    say("Looks: couldn't change the player and target frames to " .. (found and found.name or id) .. ".")
end

local function applyFrame(id, quiet)
    id = resolveFrame(id)
    if not id then return false end
    if inCombat() then
        queueLook("frame", id, frameById(id).name)
        return false
    end
    local undoShot = (not ns.applyingTheme and type(ns.captureUndo) == "function") and ns.captureUndo("frame") or nil
    local function finish(ok)
        if ok then
            if undoShot and type(ns.pushUndo) == "function" then ns.pushUndo(undoShot) end
            if type(ns.storeLookPart) == "function" then ns.storeLookPart("frame", id) end
            if not ns.applyingTheme and type(writeActiveMyPreset) == "function" then writeActiveMyPreset(nil) end
            if not ns.applyingTheme and type(ns.notePalette) == "function" then ns.notePalette(ns.screenPalette()) end
        end
        return ok
    end
    if not hasWrite() then
        if not quiet then failFrame(id) end
        return finish(false)
    end
    local snapshot = readSnapshot()
    local shot = captureMissing(true)
    local list = lookPairs(id)
    local extras = extraPairs(id, type(snapshot) == "table" and snapshot.frameValues or nil)
    for i = 1, #extras do list[#list + 1] = extras[i] end
    local ok = writePairs(list)
    if ok and type(recordLayerFingerprint) == "function" then
        local scoped = {}
        for i = 1, #list do scoped[i] = { "UnitFrames", list[i][1], list[i][2] } end
        recordLayerFingerprint("player_target", scoped, false)
    end
    if shot then mergeSnapshot(shot) end
    refreshPage()
    refreshLooks()
    if not ok and not quiet then failFrame(id) end
    return finish(ok)
end

-- Puts back the frame values saved before Palettes first changed them. With
-- nothing saved there is nothing to put back.
local function restoreSavedFrames()
    local saved = readSnapshot()
    if type(saved) ~= "table" or type(saved.frameValues) ~= "table" then return true end
    return writeFrameValues(saved.frameValues)
end

-- Restores pre-Palettes glow values from a legacy snapshot created before glow removal.
local function writeGlowValue(buttonValue, lightValue)
    local buttons = buttonValue == nil or writeSetting("general", "buttonGlow", buttonValue)
    local light = lightValue == nil or writeSetting("Nameplates", "targetLight", lightValue)
    return buttons and light
end


local function activeSlot()
    local account = type(ns.accountTable) == "function" and ns.accountTable() or nil
    local char = type(ns.charTable) == "function" and ns.charTable() or nil
    if type(char) == "table" and char.only == true then return char, account, true end
    return account, account, false
end

local function writeThemeSlot(id, changed)
    local slot, account, onlyOn = activeSlot()
    local storedId = false
    local storedChanged = false
    if type(id) == "string" and themeById(id) then
        storedId = id
        storedChanged = changed == true
    end
    if onlyOn and type(slot) == "table" then
        slot.theme = storedId
        slot.themeChanged = storedChanged
    elseif type(account) == "table" then
        account.theme = storedId
        account.themeChanged = storedChanged
        local char = type(ns.charTable) == "function" and ns.charTable() or nil
        if type(char) == "table" then
            char.theme = nil
            char.themeChanged = nil
        end
    end
    local d = DaylightUI
    if type(d) == "table" and type(d.Set) == "function" then
        ns.writingLooks = true
        pcall(d.Set, d, "Palettes", "theme", storedId)
        pcall(d.Set, d, "Palettes", "themeChanged", storedChanged)
        ns.writingLooks = false
    end
end

function ns.readTheme()
    local slot = activeSlot()
    if type(slot) ~= "table" or type(slot.theme) ~= "string" then return nil, false end
    if not themeById(slot.theme) then return nil, false end
    return slot.theme, slot.themeChanged == true
end

function ns.clearTheme()
    writeThemeSlot(nil, false)
    refreshLooks()
end

function ns.storeLookPart(key, value)
    local slot, account, onlyOn = activeSlot()
    local stored = type(value) == "string" and value or false
    if onlyOn and type(slot) == "table" then
        slot[key] = stored
    elseif type(account) == "table" then
        account[key] = stored
        local char = type(ns.charTable) == "function" and ns.charTable() or nil
        if type(char) == "table" then char[key] = nil end
    end
    local d = DaylightUI
    if type(d) == "table" and type(d.Set) == "function" then
        ns.writingLooks = true
        pcall(d.Set, d, "Palettes", key, stored)
        ns.writingLooks = false
    end
end

function ns.screenPalette()
    local d = DaylightUI
    if type(d) == "table" and type(d.Get) == "function" then
        local id = d:Get("Palettes", "palette")
        if type(id) == "string" and id ~= "" then return id end
    end
    local slot = activeSlot()
    if type(slot) == "table" and type(slot.palette) == "string" then return slot.palette end
    return "off"
end

local EXTRA_CAT_KEYS = { "focus", "tot", "party", "raid", "castbars", "actionbars", "nameplates" }

local function targetSlot()
    local slot, account, onlyOn = activeSlot()
    if onlyOn and type(slot) == "table" then return slot, account, true end
    return account, account, false
end

local function readFingerprint()
    local slot = activeSlot()
    if type(slot) == "table" and type(slot.appliedFingerprint) == "table" then
        return slot.appliedFingerprint
    end
    return nil
end

local function writeFingerprint(fp)
    local slot, account, onlyOn = activeSlot()
    local stored = copyLayerMap(fp)
    if onlyOn and type(slot) == "table" then
        slot.appliedFingerprint = stored
    elseif type(account) == "table" then
        account.appliedFingerprint = stored
        local char = type(ns.charTable) == "function" and ns.charTable() or nil
        if type(char) == "table" then char.appliedFingerprint = nil end
    end
end

recordLayerFingerprint = function(layerKey, pairsList, mergeOnly)
    if type(layerKey) ~= "string" or type(pairsList) ~= "table" then return end
    local fp = copyLayerMap(readFingerprint()) or {}
    local layerMap = (mergeOnly and type(fp[layerKey]) == "table") and fp[layerKey] or {}
    for i = 1, #pairsList do
        local scope, path, val = pairsList[i][1], pairsList[i][2], pairsList[i][3]
        local kind = type(val)
        if ns.isOwnedLookKey(layerKey, scope, path) and (kind == "number" or kind == "string" or kind == "boolean") then
            layerMap[scope] = layerMap[scope] or {}
            layerMap[scope][path] = val
        end
    end
    if next(layerMap) ~= nil then
        fp[layerKey] = layerMap
    else
        fp[layerKey] = nil
    end
    writeFingerprint(fp)
end

function ns.readAppliedFingerprint()
    return copyLayerMap(readFingerprint())
end

local function appliedFrameId()
    local w = wornFrame()
    if w then return w end
    local slot = activeSlot()
    if type(slot) == "table" and type(slot.frame) == "string" then
        local resolved = resolveFrame(slot.frame)
        if resolved then return resolved end
    end
    local stored = select(1, readSetting("Palettes", "frame"))
    if type(stored) == "string" then
        local resolved = resolveFrame(stored)
        if resolved then return resolved end
    end
    return nil
end
ns.appliedFrameId = appliedFrameId

function ns.detectCustomizedLayers()
    local customized, ordered, diffs = {}, {}, {}
    local d = DaylightUI
    if type(d) ~= "table" or type(d.Get) ~= "function" then return customized, ordered, diffs end
    local fp = readFingerprint()
    local hasFp = type(fp) == "table"
    for i = 1, #ALL_LOOK_LAYERS do
        local lk = ALL_LOOK_LAYERS[i]
        if lk ~= "nameplates" or nameplatesModuleLoaded() then
            local layerFp = hasFp and fp[lk] or nil
            if type(layerFp) == "table" then
                local layerDiffs = nil
                for scope, paths in pairs(layerFp) do
                    if type(scope) == "string" and type(paths) == "table" then
                        for path, expected in pairs(paths) do
                            if ns.isOwnedLookKey(lk, scope, path) then
                                local liveVal, ok = readSetting(scope, path)
                                if ok and valuesDiffer(liveVal, expected) then
                                    customized[lk] = true
                                    layerDiffs = layerDiffs or {}
                                    layerDiffs[scope] = layerDiffs[scope] or {}
                                    layerDiffs[scope][path] = liveVal
                                end
                            end
                        end
                    end
                end
                if customized[lk] then
                    ordered[#ordered + 1] = lk
                    diffs[lk] = layerDiffs
                end
            elseif lk == "player_target" then
                local baseFrame = appliedFrameId()
                if baseFrame and wornFrame() ~= baseFrame then
                    local basePairs = categoryPairs("player_target", baseFrame)
                    local layerDiffs = nil
                    for p = 1, #basePairs do
                        local scope, path, expected = basePairs[p][1], basePairs[p][2], basePairs[p][3]
                        if ns.isOwnedLookKey("player_target", scope, path) then
                            local liveVal, ok = readSetting(scope, path)
                            if ok and valuesDiffer(liveVal, expected) then
                                customized.player_target = true
                                layerDiffs = layerDiffs or {}
                                layerDiffs[scope] = layerDiffs[scope] or {}
                                layerDiffs[scope][path] = liveVal
                            end
                        end
                    end
                    if customized.player_target then
                        ordered[#ordered + 1] = "player_target"
                        diffs.player_target = layerDiffs
                    end
                end
            end
        end
    end
    local activePal = type(ns.screenPalette) == "function" and ns.screenPalette() or nil
    if type(activePal) == "string" and activePal ~= "" and activePal ~= "off" then
        local ab, ts = false, false
        if type(ns.activeChromeToggles) == "function" then
            ab, ts = ns.activeChromeToggles()
        end
        local expectedBorder = ab and "accent" or "shell"
        local expectedShadow = ts and "accent" or "black"
        local liveBorder, okB = readSetting("general", "borderColor")
        local liveShadow, okS = readSetting("general", "shadowColor")
        local colDiffs = nil
        if okB and type(liveBorder) == "string" and liveBorder ~= expectedBorder then
            customized.colours = true
            colDiffs = colDiffs or { general = {} }
            colDiffs.general.borderColor = liveBorder
        end
        if okS and type(liveShadow) == "string" and liveShadow ~= expectedShadow then
            customized.colours = true
            colDiffs = colDiffs or { general = {} }
            colDiffs.general.shadowColor = liveShadow
        end
        if customized.colours then
            ordered[#ordered + 1] = "colours"
            diffs.colours = colDiffs
        end
    end
    return customized, ordered, diffs
end

function ns.isLayerCustomized(layerKey)
    local customized = ns.detectCustomizedLayers()
    return customized[layerKey] == true
end

function ns.onExternalSettingChanged(scope, path)
    if ns.applyingTheme or ns.writingLooks then return end
    if ns.isOwnedLookKey(nil, scope, path) then
        refreshLooks()
    end
end

local function readLookPicks()
    local slot = activeSlot()
    if type(slot) == "table" and type(slot.lookPicks) == "table" then
        return slot.lookPicks
    end
    return {}
end

local function writeLookPick(catKey, optId)
    local target = targetSlot()
    if type(target) ~= "table" then return end
    if type(target.lookPicks) ~= "table" then target.lookPicks = {} end
    target.lookPicks[catKey] = optId
end

function ns.readLookPick(catKey)
    if catKey == "player_target" then return appliedFrameId() end
    local picks = readLookPicks()
    return picks[catKey]
end

local function copyLookPicks()
    local src = readLookPicks()
    local out = {}
    for i = 1, #EXTRA_CAT_KEYS do
        local k = EXTRA_CAT_KEYS[i]
        if type(src[k]) == "string" then out[k] = src[k] end
    end
    return out
end

local function readCurrentExtraValues()
    local unitVals, abVals, npVals = {}, {}, {}
    local anyU, anyA, anyN = false, false, false
    local function collectScope(scope, paths, into)
        if type(paths) ~= "table" then return false end
        local any = false
        for k in pairs(paths) do
            if into[k] == nil then
                local v, ok = readSetting(scope, k)
                if ok and v ~= nil then
                    into[k] = v
                    any = true
                end
            end
        end
        return any
    end
    for i = 1, #EXTRA_CAT_KEYS do
        local layerTbl = OWNED_KEYS_BY_LAYER[EXTRA_CAT_KEYS[i]]
        if type(layerTbl) == "table" then
            if collectScope("UnitFrames", layerTbl.UnitFrames, unitVals) then anyU = true end
            if collectScope("ActionBars", layerTbl.ActionBars, abVals) then anyA = true end
            if nameplatesModuleLoaded() and collectScope("Nameplates", layerTbl.Nameplates, npVals) then anyN = true end
        end
    end
    local saved = readSnapshot()
    if type(saved) == "table" then
        if collectScope("UnitFrames", saved.extraUnitValues, unitVals) then anyU = true end
        if collectScope("ActionBars", saved.actionBarValues, abVals) then anyA = true end
        if nameplatesModuleLoaded() and collectScope("Nameplates", saved.nameplateValues, npVals) then anyN = true end
    end
    return anyU and unitVals or nil, anyA and abVals or nil, anyN and npVals or nil
end

local function restoreExtraValues(unitVals, abVals, npVals)
    local list = {}
    local function queueDiff(scope, vals)
        if type(vals) ~= "table" then return end
        for k, v in pairs(vals) do
            local cur, okCur = readSetting(scope, k)
            if not okCur or valuesDiffer(cur, v) then
                list[#list + 1] = { scope, k, v }
            end
        end
    end
    queueDiff("UnitFrames", unitVals)
    queueDiff("ActionBars", abVals)
    if nameplatesModuleLoaded() then queueDiff("Nameplates", npVals) end
    if #list == 0 then return true end
    return writeScopedPairs(list)
end

function ns.applyCategoryLook(catKey, optId, quiet)
    if catKey == "player_target" then return applyFrame(optId, quiet) end
    local opt = extraLookById(catKey, optId)
    if not opt then return false end
    if catKey == "nameplates" and not nameplatesModuleLoaded() then
        if not quiet and not ns.applyingTheme then
            say("Looks: DaylightUI Nameplates module isn't loaded, so nameplate changes were skipped.")
        end
        return false
    end
    if inCombat() then
        queueLook("look", catKey .. ":" .. optId, opt.name)
        return false
    end
    if not hasWrite() then return false end
    local list = categoryPairs(catKey, optId)
    if #list == 0 then return false end
    captureExtraForPairs(list)
    local undoShot = (not ns.applyingTheme and type(ns.captureUndo) == "function") and ns.captureUndo("look") or nil
    local ok = writeScopedPairs(list)
    if ok then
        writeLookPick(catKey, optId)
        recordLayerFingerprint(catKey, list, false)
        if undoShot and type(ns.pushUndo) == "function" then ns.pushUndo(undoShot) end
        if not ns.applyingTheme then
            writeActiveMyPreset(nil)
            local themeId = ns.readTheme()
            if themeId then
                local theme = themeById(themeId)
                if theme and theme[catKey] ~= optId then
                    writeThemeSlot(themeId, true)
                end
            end
        end
    end
    refreshPage()
    refreshLooks()
    return ok
end

-- My Presets (4 slots, Issue #41 / #56). Stored on the active account/character slot.
local MY_PRESET_SLOTS = 4

function ns.readMyPresets()
    local slot = activeSlot()
    if type(slot) == "table" and type(slot.myPresets) == "table" then
        return slot.myPresets
    end
    return {}
end

writeActiveMyPreset = function(slotIdx)
    local slot, account, onlyOn = activeSlot()
    local stored = (type(slotIdx) == "number" and slotIdx >= 1 and slotIdx <= MY_PRESET_SLOTS) and slotIdx or nil
    if onlyOn and type(slot) == "table" then
        slot.activeMyPreset = stored
    elseif type(account) == "table" then
        account.activeMyPreset = stored
        local char = type(ns.charTable) == "function" and ns.charTable() or nil
        if type(char) == "table" then char.activeMyPreset = nil end
    end
end

function ns.readActiveMyPreset()
    local slot = activeSlot()
    if type(slot) ~= "table" or type(slot.activeMyPreset) ~= "number" then return nil, nil end
    local idx = slot.activeMyPreset
    local list = ns.readMyPresets()
    if type(list[idx]) ~= "table" then return nil, nil end
    return idx, list[idx]
end

function ns.smartMyPresetName(slotIdx)
    local themeId = ns.readTheme()
    local t = themeId and themeById(themeId) or nil
    local base = (t and t.name) or "Custom"
    local existing = ns.readMyPresets()
    local taken = {}
    for s = 1, MY_PRESET_SLOTS do
        if type(existing[s]) == "table" and type(existing[s].name) == "string" then
            taken[string.lower(trim(existing[s].name))] = true
        end
    end
    for n = 1, MY_PRESET_SLOTS + 4 do
        local candidate = base .. " " .. tostring(n)
        if not taken[string.lower(candidate)] then
            return candidate
        end
    end
    return base .. " " .. tostring(slotIdx or 1)
end

local function layerHasOverrides(entry, layerKey)
    if type(entry) ~= "table" or type(entry.overrides) ~= "table" then return false end
    local layer = entry.overrides[layerKey]
    if type(layer) ~= "table" then return false end
    for _, paths in pairs(layer) do
        if type(paths) == "table" and next(paths) ~= nil then return true end
    end
    return false
end

function ns.describeRecipe(rec, overrides)
    if type(rec) ~= "table" then return THEME_INTRO end
    local parts = {}
    if type(rec.palette) == "string" then
        parts[#parts + 1] = partLabel("palette", rec.palette)
    end
    if type(rec.frame) == "string" then
        parts[#parts + 1] = partLabel("frame", rec.frame)
    end
    if type(rec.castbars) == "string" then
        parts[#parts + 1] = ns.categoryLookName("castbars", rec.castbars) .. " casts"
    end
    if type(rec.actionbars) == "string" then
        parts[#parts + 1] = ns.categoryLookName("actionbars", rec.actionbars) .. " bars"
    end
    if type(rec.nameplates) == "string" then
        parts[#parts + 1] = ns.categoryLookName("nameplates", rec.nameplates) .. " plates"
    end
    local summary = table.concat(parts, " · ")
    if type(overrides) == "table" then
        local customLabels = {}
        for i = 1, #ALL_LOOK_LAYERS do
            local lk = ALL_LOOK_LAYERS[i]
            if layerHasOverrides({ overrides = overrides }, lk) then
                customLabels[#customLabels + 1] = LAYER_DISPLAY_LABELS[lk] or lk
            end
        end
        if #customLabels > 0 then
            summary = summary .. " (custom: " .. table.concat(customLabels, ", ") .. ")"
        end
    end
    return summary ~= "" and summary or THEME_INTRO
end

function ns.currentRecipe()
    local picks = readLookPicks()
    local themeId = ns.readTheme()
    local theme = themeId and themeById(themeId) or nil
    local _, activeMy = ns.readActiveMyPreset()
    local myRec = type(activeMy) == "table" and type(activeMy.recipe) == "table" and activeMy.recipe or nil
    return {
        palette = ns.screenPalette() or "off",
        frame = appliedFrameId() or (myRec and myRec.frame) or (theme and theme.frame) or "daylight_standard",
        focus = picks.focus or (myRec and myRec.focus) or (theme and theme.focus) or "match",
        tot = picks.tot or (myRec and myRec.tot) or (theme and theme.tot) or "match",
        party = picks.party or (myRec and myRec.party) or (theme and theme.party) or "standard",
        raid = picks.raid or (myRec and myRec.raid) or (theme and theme.raid) or "tiles",
        castbars = picks.castbars or (myRec and myRec.castbars) or (theme and theme.castbars) or "silk",
        actionbars = picks.actionbars or (myRec and myRec.actionbars) or (theme and theme.actionbars) or "classic",
        nameplates = picks.nameplates or (myRec and myRec.nameplates) or (theme and theme.nameplates) or "standard",
    }
end

function ns.captureCustomOverrides(rec)
    local d = DaylightUI
    if type(d) ~= "table" or type(d.Get) ~= "function" then return nil end
    rec = type(rec) == "table" and rec or ns.currentRecipe()
    local snapshot = readSnapshot()
    local overrides = {}
    local anyLayer = false
    for i = 1, #ALL_LOOK_LAYERS do
        local lk = ALL_LOOK_LAYERS[i]
        if lk ~= "nameplates" or nameplatesModuleLoaded() then
            local basePairs
            if lk == "player_target" then
                basePairs = categoryPairs("player_target", rec.frame)
                local extras = extraPairs(rec.frame, type(snapshot) == "table" and snapshot.frameValues or nil)
                for e = 1, #extras do
                    basePairs[#basePairs + 1] = { "UnitFrames", extras[e][1], extras[e][2] }
                end
            else
                basePairs = categoryPairs(lk, rec[lk], rec.frame)
            end
            local layerOver = nil
            for p = 1, #basePairs do
                local scope, path, baseVal = basePairs[p][1], basePairs[p][2], basePairs[p][3]
                if ns.isOwnedLookKey(lk, scope, path) then
                    local liveVal, ok = readSetting(scope, path)
                    local kind = type(liveVal)
                    if ok and (kind == "number" or kind == "string" or kind == "boolean") and valuesDiffer(liveVal, baseVal) then
                        layerOver = layerOver or {}
                        layerOver[scope] = layerOver[scope] or {}
                        layerOver[scope][path] = liveVal
                    end
                end
            end
            if layerOver then
                overrides[lk] = layerOver
                anyLayer = true
            end
        end
    end
    if anyLayer then return overrides end
    return nil
end

function ns.saveMyPreset(slotIdx, name)
    if type(slotIdx) ~= "number" or slotIdx < 1 or slotIdx > MY_PRESET_SLOTS then return false end
    local target = targetSlot()
    if type(target) ~= "table" then return false end
    if type(target.myPresets) ~= "table" then target.myPresets = {} end
    local cleanName = trim(name or "")
    if cleanName == "" then cleanName = ns.smartMyPresetName(slotIdx) end
    local rec = ns.currentRecipe()
    local overrides = ns.captureCustomOverrides(rec)
    target.myPresets[slotIdx] = {
        name = cleanName,
        recipe = rec,
        overrides = overrides,
    }
    refreshLooks()
    return true
end

function ns.renameMyPreset(slotIdx, newName)
    if type(slotIdx) ~= "number" or slotIdx < 1 or slotIdx > MY_PRESET_SLOTS then return false end
    local target = targetSlot()
    if type(target) ~= "table" or type(target.myPresets) ~= "table" then return false end
    local entry = target.myPresets[slotIdx]
    if type(entry) ~= "table" then return false end
    local cleanName = trim(newName or "")
    if cleanName == "" then return false end
    entry.name = cleanName
    if type(ns.staged) == "table" and (ns.staged.baseKind == "mypreset" or ns.staged.kind == "mypreset")
        and (ns.staged.baseId == ("slot-" .. slotIdx) or ns.staged.id == ("slot-" .. slotIdx)) then
        ns.staged.baseLabel = cleanName
        if ns.staged.count == 1 then ns.staged.label = cleanName end
    end
    refreshLooks()
    return true
end

function ns.deleteMyPreset(slotIdx)
    if type(slotIdx) ~= "number" or slotIdx < 1 or slotIdx > MY_PRESET_SLOTS then return false end
    local target = targetSlot()
    if type(target) ~= "table" or type(target.myPresets) ~= "table" then return false end
    target.myPresets[slotIdx] = nil
    if target.activeMyPreset == slotIdx then
        writeActiveMyPreset(nil)
    end
    refreshLooks()
    return true
end

function ns.applyMyPreset(entry, slotIdx)
    if type(entry) ~= "table" or type(entry.recipe) ~= "table" then return false end
    local rec = entry.recipe
    if inCombat() then
        queueLook("mypreset", slotIdx and ("slot-" .. slotIdx) or "custom", entry.name or "My Preset", {
            entry = entry,
            slotIdx = slotIdx,
        })
        return false
    end
    if type(ns.captureUndo) == "function" then
        ns.undoHold = ns.captureUndo("theme")
    end
    ns.applyingTheme = true
    ns.quietPalette = true
    local d = DaylightUI
    if type(d) == "table" and type(d.Set) == "function" and type(rec.palette) == "string" then
        d:Set("Palettes", "palette", rec.palette)
    end
    batch(function()
        if type(rec.frame) == "string" and resolveFrame(rec.frame) then
            applyFrame(rec.frame, true)
        end
        for i = 1, #EXTRA_CAT_KEYS do
            local ck = EXTRA_CAT_KEYS[i]
            if type(rec[ck]) == "string" then
                pcall(ns.applyCategoryLook, ck, rec[ck], true)
            end
        end
        if type(entry.overrides) == "table" then
            local allOver = {}
            local byLayer = {}
            for i = 1, #ALL_LOOK_LAYERS do
                local lk = ALL_LOOK_LAYERS[i]
                if lk ~= "nameplates" or nameplatesModuleLoaded() then
                    local layerOver = entry.overrides[lk]
                    if type(layerOver) == "table" then
                        for scope, paths in pairs(layerOver) do
                            if type(scope) == "string" and type(paths) == "table" then
                                for path, val in pairs(paths) do
                                    local kind = type(val)
                                    if ns.isOwnedLookKey(lk, scope, path) and (kind == "number" or kind == "string" or kind == "boolean") then
                                        local pair = { scope, path, val }
                                        allOver[#allOver + 1] = pair
                                        byLayer[lk] = byLayer[lk] or {}
                                        byLayer[lk][#byLayer[lk] + 1] = pair
                                    end
                                end
                            end
                        end
                    end
                end
            end
            if #allOver > 0 then
                captureExtraForPairs(allOver)
                if writeScopedPairs(allOver) then
                    for lk, lPairs in pairs(byLayer) do
                        recordLayerFingerprint(lk, lPairs, true)
                    end
                end
            end
        end
    end)
    writeThemeSlot(nil, false)
    writeActiveMyPreset(slotIdx)
    ns.applyingTheme = false
    ns.quietPalette = false
    ns.undoHold = nil
    say("Palettes: " .. (entry.name or "My Preset") .. " is on. Your layout is unchanged.")
    refreshLooks()
    return true
end

function ns.exactTheme(palette, frameId)
    if type(palette) ~= "string" then return nil end
    local picks = readLookPicks()
    for i = 1, #THEMES do
        local theme = THEMES[i]
        if theme.palette == palette and theme.frame == frameId then
            local extraMatch = true
            for c = 1, #EXTRA_CAT_KEYS do
                local ck = EXTRA_CAT_KEYS[c]
                if picks[ck] ~= nil and theme[ck] ~= nil and picks[ck] ~= theme[ck] then
                    extraMatch = false
                    break
                end
            end
            if extraMatch then return theme end
        end
    end
end

function ns.notePalette(id)
    if ns.applyingTheme or ns.clearingTheme then return end
    local exact = ns.exactTheme(id, wornFrame())
    if exact then
        writeThemeSlot(exact.id, false)
        writeActiveMyPreset(nil)
        refreshLooks()
        return
    end
    local activeMyIdx, activeMyEntry = ns.readActiveMyPreset()
    if activeMyIdx and type(activeMyEntry) == "table" and type(activeMyEntry.recipe) == "table" then
        if activeMyEntry.recipe.palette ~= id then
            writeActiveMyPreset(nil)
        end
    end
    local themeId = ns.readTheme()
    if themeId then writeThemeSlot(themeId, true) end
    refreshLooks()
end

function ns.shownTheme()
    if type(looksPending) == "table" and looksPending.kind == "theme" then
        return looksPending.id, false, true
    end
    local exact = ns.exactTheme(ns.screenPalette(), wornFrame())
    if exact then return exact.id, false, false end
    local id = ns.readTheme()
    if id then return id, true, false end
    return nil, false, false
end

function ns.captureUndo(kind)
    local themeId, changed = ns.readTheme()
    local activeMyIdx = select(1, ns.readActiveMyPreset())
    local extraU, extraAB, extraNP
    if kind ~= "frame" then
        extraU, extraAB, extraNP = readCurrentExtraValues()
    end
    return {
        kind = kind,
        frameValues = readFrameValues(),
        extraUnitValues = extraU,
        actionBarValues = extraAB,
        nameplateValues = extraNP,
        lookPicks = copyLookPicks(),
        appliedFingerprint = copyLayerMap(readFingerprint()),
        activeMyPreset = activeMyIdx,
        theme = themeId or false,
        themeChanged = changed == true,
    }
end

function ns.applyUndoShot(shot)
    if type(shot) ~= "table" then return end
    if shot.kind == "theme" or shot.kind == "frame" or shot.kind == "look" or shot.kind == "looks" or shot.kind == "full" then
        if type(shot.frameValues) == "table" then writeFrameValues(shot.frameValues) end
        restoreExtraValues(shot.extraUnitValues, shot.actionBarValues, shot.nameplateValues)
        if type(shot.lookPicks) == "table" then
            local target = targetSlot()
            if type(target) == "table" then target.lookPicks = shot.lookPicks end
        end
        writeFingerprint(shot.appliedFingerprint)
        writeActiveMyPreset(shot.activeMyPreset)
    end
    if shot.theme == false or type(shot.theme) == "string" then
        writeThemeSlot(shot.theme, shot.themeChanged == true)
    end
    local exact = ns.exactTheme(ns.screenPalette(), wornFrame())
    if exact then writeThemeSlot(exact.id, false) end
    refreshLooks()
end

function ns.applyShareLook(look)
    if type(look) ~= "table" then return end
    if type(look.frame) == "string" then
        if look.frame == "daylight" then restoreSavedFrames()
        elseif resolveFrame(look.frame) then applyFrame(look.frame, true) end
    end
    if not ns.applyingTheme then ns.notePalette(ns.screenPalette()) end
end

function ns.currentPal2()
    local palette = ns.screenPalette()
    local themeId = select(1, ns.shownTheme())
    local frameId = wornFrame() or "daylight"
    if palette == "custom" and type(ns.readCustom) == "function" and type(ns.shareCode) == "function" then
        local spec = ns.readCustom(type(ns.accountTable) == "function" and ns.accountTable() or {}, type(ns.charTable) == "function" and ns.charTable() or {})
        local code = ns.shareCode(spec)
        local base, accent = string.match(code or "", "^PAL1%-(%x%x%x%x%x%x)%-(%x%x%x%x%x%x)$")
        return ns.pal2Code({ theme = themeId, custom = true, base = base, accent = accent, frame = frameId })
    end
    return ns.pal2Code({ theme = themeId, palette = palette, frame = frameId })
end

local function themeKeys(db)
    return type(db) == "table" and (db.theme ~= nil or db.themeChanged ~= nil or db.frame ~= nil)
end

function ns.takeTheme(account, char, db, onlyOn)
    if type(account) == "table" then account.glow = nil end
    if type(char) == "table" then char.glow = nil end
    if type(db) == "table" then db.glow = nil end
    if not themeKeys(db) then return false end
    local function write(key, value)
        if onlyOn and type(char) == "table" then
            char[key] = value
        elseif type(account) == "table" then
            account[key] = value
            if type(char) == "table" then char[key] = nil end
        end
    end
    if db.theme ~= nil then write("theme", db.theme) end
    if db.themeChanged ~= nil then write("themeChanged", db.themeChanged == true) end
    if db.frame ~= nil then write("frame", resolveFrame(db.frame) or db.frame) end
    return true
end

function ns.looksWaiting()
    return type(looksPending) == "table"
end

function ns.cancelStylePending()
    if type(looksPending) ~= "table" then return false end
    looksPending = nil
    refreshLooks()
    return true
end

local function applyTheme(theme)
    if inCombat() then
        queueLook("theme", theme.id, theme.name)
        return
    end
    if type(ns.captureUndo) == "function" then
        ns.undoHold = ns.captureUndo("theme")
    end
    ns.applyingTheme = true
    ns.quietPalette = true
    local d = DaylightUI
    if type(d) == "table" and type(d.Set) == "function" then
        local wantAb, wantTs
        if type(ns.themeChromeSpec) == "function" then
            wantAb, wantTs = ns.themeChromeSpec(theme)
        else
            wantAb = (type(theme.accentBorders) == "boolean") and theme.accentBorders or (theme.borderColor == "accent")
            wantTs = (type(theme.tintedShadows) == "boolean") and theme.tintedShadows or (theme.shadowColor == "accent")
        end
        d:Set("Palettes", "accentBorders", wantAb)
        d:Set("Palettes", "tintedShadows", wantTs)
        d:Set("Palettes", "palette", theme.palette)
    end
    local frameOk = true
    batch(function()
        frameOk = applyFrame(theme.frame, true)
        for i = 1, #EXTRA_CAT_KEYS do
            local ck = EXTRA_CAT_KEYS[i]
            if type(theme[ck]) == "string" then
                pcall(ns.applyCategoryLook, ck, theme[ck], true)
            end
        end
    end)
    writeThemeSlot(theme.id, false)
    writeActiveMyPreset(nil)
    ns.applyingTheme = false
    ns.quietPalette = false
    ns.undoHold = nil
    say("Palettes: " .. theme.name .. " is on. Your layout is unchanged.")
    if not frameOk then failFrame(theme.frame) end
    refreshLooks()
end

function ns.restoreColoursOnly()
    ns.coloursOnlyRestore = true
    local d = DaylightUI
    if type(d) == "table" and type(d.Set) == "function" then
        d:Set("Palettes", "palette", "off")
    end
end

-- Puts back only what Palettes saved: frame values, extra category values, plus any pre-update glow snapshot.
local function restoreSaved(saved)
    local frameOk, glowOk = true, true
    local hadFrames = type(saved.frameValues) == "table"
    local hadGlow = saved.glow ~= nil or saved.light ~= nil
    if hadFrames then frameOk = writeFrameValues(saved.frameValues) end
    if type(saved.extraUnitValues) == "table" or type(saved.actionBarValues) == "table" or type(saved.nameplateValues) == "table" then
        restoreExtraValues(saved.extraUnitValues, saved.actionBarValues, saved.nameplateValues)
    end
    if hadGlow then glowOk = writeGlowValue(saved.glow, saved.light) end
    local target = targetSlot()
    if type(target) == "table" then
        target.lookPicks = nil
    end
    writeFingerprint(nil)
    writeActiveMyPreset(nil)
    return frameOk, glowOk, hadFrames, hadGlow
end

function ns.restoreLooksOnly()
    if not ns.looksApiOk() then return false end
    local saved = readSnapshot()
    -- No snapshot means Palettes never changed the look, so Daylight's own
    -- frame and glow stay as they are. Same as a full restore with nothing saved.
    if type(saved) ~= "table" then
        refreshLooks()
        return false
    end
    local undoShot = type(ns.captureUndo) == "function" and ns.captureUndo("looks") or nil
    ns.RevertPreview()
    local frameOk, glowOk, hadFrames = restoreSaved(saved)
    if frameOk or glowOk then refreshPage() end
    if frameOk and glowOk then storeSnapshot(false) end
    if undoShot and (frameOk or glowOk) and type(ns.pushUndo) == "function" then ns.pushUndo(undoShot) end
    if hadFrames then ns.storeLookPart("frame", wornFrame() or "daylight") end
    ns.notePalette(ns.screenPalette())
    refreshLooks()
    return frameOk and glowOk
end

function ns.restoreDaylightFull()
    if type(ns.armLooksRestore) == "function" then ns.armLooksRestore() end
    local d = DaylightUI
    if type(d) == "table" and type(d.Set) == "function" then
        d:Set("Palettes", "palette", "off")
    end
end

-- One labelled reset per tab. The options page draws the button in the tab row.
ns.tabReset = {
    { tab = "Presets", label = "Restore Daylight", run = ns.restoreDaylightFull },
    { tab = "Colours", label = "Reset Colours", run = ns.restoreColoursOnly },
    { tab = "Looks", label = "Reset Looks", run = ns.restoreLooksOnly },
}

function ns.applyLiveShare(parsed)
    if type(parsed) ~= "table" or parsed.kind ~= "pal2" or parsed.custom == true then return false end
    local theme = parsed.theme and themeById(parsed.theme) or nil
    if parsed.theme and not theme then return false end
    if parsed.palette and parsed.palette ~= "none" and parsed.palette ~= "custom" then
        if parsed.palette ~= "off" and type(ns.byId) == "table" and ns.byId[parsed.palette] == nil then
            return false
        end
    end
    if type(ns.captureUndo) == "function" then
        local shot = ns.captureUndo("theme")
        ns.undoHold = shot
    end
    ns.applyingTheme = true
    ns.quietPalette = theme ~= nil
    local d = DaylightUI
    if parsed.palette and parsed.palette ~= "none" and type(d) == "table" and type(d.Set) == "function" then
        d:Set("Palettes", "palette", parsed.palette)
    end
    if parsed.frame and parsed.frame ~= "none" then
        if parsed.frame == "daylight" then restoreSavedFrames()
        elseif resolveFrame(parsed.frame) then applyFrame(parsed.frame, true) end
    end
    if theme then
        local exact = ns.exactTheme(ns.screenPalette(), wornFrame())
        if exact and exact.id == theme.id then
            writeThemeSlot(theme.id, false)
            say("Palettes: " .. theme.name .. " is on. Your layout is unchanged.")
        else
            writeThemeSlot(theme.id, true)
            say("Palettes: " .. theme.name .. " (changed) is on. Your layout is unchanged.")
        end
    else
        writeThemeSlot(nil, false)
        ns.notePalette(ns.screenPalette())
    end
    ns.applyingTheme = false
    ns.quietPalette = false
    ns.undoHold = nil
    refreshLooks()
    return true
end

function ns.armLooksRestore()
    ns.restoreLooksToo = true
end

function ns.cancelLooksOff()
    if type(looksPending) == "table" and looksPending.kind == "off" then
        looksPending = nil
        refreshLooks()
    end
    ns.restoreLooksToo = nil
end

function ns.queueLooksOff()
    if not readSnapshot() then return end
    looksPending = { kind = "off" }
    refreshLooks()
end

function ns.restoreLooks(quiet)
    looksPending = nil
    if not ns.looksApiOk() then
        refreshLooks()
        return false
    end
    local saved = readSnapshot()
    if type(saved) ~= "table" then
        refreshLooks()
        return false
    end
    if inCombat() then
        looksPending = { kind = "off", quiet = quiet == true }
        refreshLooks()
        return false
    end
    ns.RevertPreview()
    local frameOk, glowOk = restoreSaved(saved)
    if frameOk or glowOk then refreshPage() end
    if frameOk and glowOk then storeSnapshot(false) end
    if not frameOk and not quiet then say("Looks: couldn't put your player and target frames back.") end
    if not glowOk and not quiet then pointAtGlowValue(saved.glow) end
    refreshLooks()
    return frameOk and glowOk
end

function ns.finishLooksCombat()
    if not inCombat() then ns.syncFramePreview() end
    local pending = looksPending
    if type(pending) ~= "table" then return end
    if inCombat() then return end
    looksPending = nil
    if pending.kind == "off" then
        ns.restoreLooks(pending.quiet)
        return
    end
    if pending.kind == "frame" then
        applyFrame(pending.id, false)
    elseif pending.kind == "theme" then
        local theme = themeById(pending.id)
        if theme then applyTheme(theme) end
    elseif pending.kind == "mypreset" and type(pending.entry) == "table" then
        ns.applyMyPreset(pending.entry, pending.slotIdx)
    elseif pending.kind == "look" and type(pending.id) == "string" then
        local catKey, optId = string.match(pending.id, "^([^:]+):(.+)$")
        if catKey and optId then
            ns.applyCategoryLook(catKey, optId, false)
        end
    end
    refreshLooks()
end

local function guardLine()
    if ns.looksGuard then return ns.looksGuard end
    if not ns.looksApiOk() then return NEED_STYLES end
end

function ns.lookMark()
    local frame = wornFrame() or "daylight"
    local pending = ""
    if type(looksPending) == "table" then
        pending = tostring(looksPending.kind) .. ":" .. tostring(looksPending.id)
    end
    return frame .. "/" .. pending
end

local EXTRA_SLASH_CATS = {
    { key = "nameplates", label = "Nameplates" },
    { key = "focus", label = "Focus" },
    { key = "tot", label = "Target of Target" },
    { key = "party", label = "Party" },
    { key = "raid", label = "Raid" },
    { key = "castbars", label = "Cast Bars" },
    { key = "actionbars", label = "Action Bars" },
}

local function normSlash(s)
    if type(s) ~= "string" then return "" end
    local t = string.lower(trim(s))
    return (string.gsub(t, "[%s_%-]+", " "))
end

local function resolveFrameSlash(raw)
    local id = resolveFrame(raw)
    if id then return id end
    local want = normSlash(raw)
    if want == "" then return nil end
    for i = 1, #FRAMES do
        local f = FRAMES[i]
        if not f.isDefault and normSlash(f.name) == want then
            return f.id
        end
    end
end

local function resolveThemeSlash(raw)
    local t = themeById(raw)
    if t then return t end
    local want = normSlash(raw)
    if want == "" then return nil end
    for i = 1, #THEMES do
        if normSlash(THEMES[i].name) == want then
            return THEMES[i]
        end
    end
end

local function resolveExtraSlash(raw)
    local want = normSlash(raw)
    if want == "" or want == "standard" or want == "match" then return nil end
    for c = 1, #EXTRA_SLASH_CATS do
        local cat = EXTRA_SLASH_CATS[c]
        local list = EXTRA_LOOKS[cat.key]
        if type(list) == "table" then
            for i = 1, #list do
                local opt = list[i]
                if opt.id ~= "standard" and not opt.isMatch then
                    if opt.id == raw or normSlash(opt.id) == want or normSlash(opt.name) == want then
                        return cat.key, cat.label, opt
                    end
                end
            end
        end
    end
end

local looksSlashRun

function ns.looksSlash(msg)
    ns.dropFramePreview()
    local function run()
        looksSlashRun(msg)
    end
    if type(ns.withReloadAction) ~= "function" then
        run()
        return
    end
    local beforeLook = ns.lookMark()
    local beforePal = type(ns.screenPalette) == "function" and ns.screenPalette() or nil
    -- A frame or extra category look repaints live. A Preset or off changes colours.
    local arg = string.lower(trim(msg or ""))
    local extraCat = select(1, resolveExtraSlash(arg))
    local looksOnly = resolveFrameSlash(arg) ~= nil or extraCat ~= nil
    ns.withReloadAction(function()
        run()
        local afterPal = type(ns.screenPalette) == "function" and ns.screenPalette() or nil
        if not looksOnly and (ns.lookMark() ~= beforeLook or afterPal ~= beforePal) then
            if type(ns.requestReload) == "function" then ns.requestReload() end
        end
    end)
end

function looksSlashRun(msg)
    local blocked = guardLine()
    if blocked then
        say(blocked)
        return
    end
    if not ns.looksReady then
        say(NEED_STYLES)
        return
    end
    local arg = string.lower(trim(msg or ""))
    if arg == "" then
        say(statusLine())
        return
    end
    if arg == "off" then
        if type(ns.armLooksRestore) == "function" then ns.armLooksRestore() end
        local d = DaylightUI
        if type(d) == "table" and type(d.Set) == "function" then
            if d:Set("Palettes", "palette", "off") == false then
                if type(ns.cancelLooksOff) == "function" then ns.cancelLooksOff() end
                say("Palettes: Daylight UI isn't ready, so no palette was changed.")
            end
        else
            say("Palettes: Daylight UI isn't ready, so no palette was changed.")
        end
        return
    end
    local frameId = resolveFrameSlash(arg)
    if frameId then
        applyFrame(frameId)
        return
    end
    local theme = resolveThemeSlash(arg)
    if theme then
        applyTheme(theme)
        return
    end
    local catKey, catLabel, extraOpt = resolveExtraSlash(arg)
    if extraOpt then
        if ns.applyCategoryLook(catKey, extraOpt.id, false) then
            say("Looks: " .. catLabel .. " set to " .. extraOpt.name .. ".")
        end
        return
    end
    say(statusLine())
end

local function rowPending(kind, id, catKey)
    local pending = looksPending
    if type(pending) ~= "table" or pending.kind == "off" then return false end
    if pending.kind == kind and pending.id == id then return true end
    if kind == "look" and pending.kind == "look" and type(catKey) == "string" and pending.id == (catKey .. ":" .. id) then
        return true
    end
    if pending.kind == "theme" then
        local theme = themeById(pending.id)
        if theme and ((kind == "frame" and theme.frame == id) or (kind == "theme" and theme.id == id)) then
            return true
        end
    end
    return false
end

local function uiFont(parent, size, color)
    local d = DaylightUI
    local widgets = type(d) == "table" and d.Widgets
    if type(widgets) == "table" and type(widgets.Font) == "function" and type(widgets.BODY) == "string" then
        return widgets.Font(parent, widgets.BODY, size, color, "LEFT")
    end
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    if color and type(fs.SetTextColor) == "function" then
        fs:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    end
    if type(fs.SetJustifyH) == "function" then fs:SetJustifyH("LEFT") end
    return fs
end

local function flat(parent, layer, color)
    local t = parent:CreateTexture(nil, layer or "BACKGROUND")
    if type(t.SetColorTexture) == "function" then
        t:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
    end
    t:SetAllPoints()
    return t
end

local function paintChip(tex, color)
    if type(tex) ~= "table" or type(color) ~= "table" or type(tex.SetColorTexture) ~= "function" then return end
    if type(color[1]) ~= "number" or type(color[2]) ~= "number" or type(color[3]) ~= "number" then return end
    tex:SetColorTexture(color[1], color[2], color[3], 1)
end

-- Same three blocks as a Colours row: background, band, accent, on the palette border.
local function paletteSwatches(parent, paletteId)
    local hold = CreateFrame("Frame", nil, parent)
    hold:SetSize(44, 16)
    local edge = hold:CreateTexture(nil, "BORDER")
    edge:SetAllPoints()
    local bg = hold:CreateTexture(nil, "ARTWORK")
    bg:SetSize(12, 14)
    bg:SetPoint("LEFT", hold, "LEFT", 1, 0)
    local band = hold:CreateTexture(nil, "ARTWORK")
    band:SetSize(12, 14)
    band:SetPoint("LEFT", bg, "RIGHT", 1, 0)
    local accent = hold:CreateTexture(nil, "ARTWORK")
    accent:SetSize(16, 14)
    accent:SetPoint("LEFT", band, "RIGHT", 1, 0)
    local palette = type(ns.byId) == "table" and ns.byId[paletteId] or nil
    local preview
    if type(palette) == "table" then
        paintChip(edge, palette.border or { 0.05, 0.05, 0.05 })
        paintChip(bg, palette.background)
        paintChip(band, palette.band)
        paintChip(accent, palette.c2)
        preview = { palette.background, palette.band, palette.c2 }
    end
    return hold, preview
end

local function drawIcon(parent, parts)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(36, 18)
    for i = 1, #parts do
        local part = parts[i]
        local t = f:CreateTexture(nil, "ARTWORK")
        if type(t.SetColorTexture) == "function" then
            t:SetColorTexture(part[5], part[6], part[7], part[8] or 1)
        end
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", f, "TOPLEFT", part[1], -part[2])
        t:SetSize(math.max(1, part[3]), math.max(1, part[4]))
    end
    return f
end

local function hookSize(row, place)
    if type(row.GetScript) ~= "function" or type(row.SetScript) ~= "function" then
        place()
        return
    end
    local prev = row:GetScript("OnSizeChanged")
    row:SetScript("OnSizeChanged", function(f)
        if type(prev) == "function" then prev(f) end
        place()
    end)
    place()
end

-- warcraft.wiki.gg: CheckButton:SetCheckedTexture, Forever and Vanilla.
-- The stock art is Interface\Buttons\UI-CheckBox-Check. A font glyph is not
-- in every game font, so the row uses this texture.
local CHECK_PATH = "Interface\\Buttons\\UI-CheckBox-Check"

local function drawCheck(parent)
    local tex = parent:CreateTexture(nil, "OVERLAY")
    tex:SetSize(16, 16)
    if type(tex.SetTexture) == "function" then
        tex:SetTexture(CHECK_PATH)
    end
    if tex.Hide then tex:Hide() end
    return tex
end

local function makePill(parent, label)
    local hold = CreateFrame("Frame", nil, parent)
    hold:SetHeight(16)
    local pillCard = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(hold) or nil
    if pillCard then
        pillCard.paint({ 0.14, 0.16, 0.14 }, 0.85, { 0.32, 0.38, 0.32 }, 0.70)
    else
        local edge = hold:CreateTexture(nil, "BACKGROUND")
        if type(edge.SetColorTexture) == "function" then edge:SetColorTexture(0.32, 0.38, 0.32, 0.8) end
        if edge.SetAllPoints then edge:SetAllPoints() end
        local fill = hold:CreateTexture(nil, "BORDER")
        if type(fill.SetColorTexture) == "function" then fill:SetColorTexture(0.14, 0.16, 0.14, 0.9) end
        if fill.SetPoint then
            fill:SetPoint("TOPLEFT", hold, "TOPLEFT", 1, -1)
            fill:SetPoint("BOTTOMRIGHT", hold, "BOTTOMRIGHT", -1, 1)
        end
    end
    local fs = uiFont(hold, 10, CREAM)
    fs:SetText(label)
    local width = 10 + string.len(label) * 5
    if type(fs.GetStringWidth) == "function" then
        local sw = fs:GetStringWidth()
        if type(sw) == "number" and sw > 8 then width = sw + 10 end
    end
    hold:SetWidth(width)
    fs:ClearAllPoints()
    fs:SetPoint("CENTER", hold, "CENTER", 0, 0)
    return hold, fs
end

local CARD_GAP_X = 8
local CARD_GAP_Y = 6
local PRESET_CARD_H = 50
local LOOK_CARD_H = 58

local function styleRows(row, entries)
    row.lines = row.lines or {}
    local built = {}
    for i = 1, #entries do
        local entry = entries[i]
        local isPreset = entry.paletteName ~= nil
        local cardH = isPreset and PRESET_CARD_H or LOOK_CARD_H
        local hold = CreateFrame("Button", nil, row)
        hold:SetHeight(cardH)
        local card = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(hold) or nil
        local hi = card and card.fill or hold:CreateTexture(nil, "BACKGROUND")
        if not card then
            if type(hi.SetColorTexture) == "function" then
                hi:SetColorTexture(ROW_REST[1], ROW_REST[2], ROW_REST[3], ROW_REST[4])
            end
            hi:SetAllPoints()
            hi:Hide()
        end
        local icon = drawIcon(hold, entry.icon or {})
        local name = uiFont(hold, 12, CREAM)
        name:SetText(entry.name)
        if type(name.SetWordWrap) == "function" then name:SetWordWrap(false) end
        local desc = uiFont(hold, 11, DIM)
        desc:SetText(entry.desc)
        if type(desc.SetWordWrap) == "function" then desc:SetWordWrap(not isPreset) end
        local pillA, pillAText, pillB, pillBText
        if entry.paletteName then
            pillA, pillAText = makePill(hold, entry.paletteName)
            pillB, pillBText = makePill(hold, entry.lookName)
        end
        local swatch, preview
        if entry.palette then
            swatch, preview = paletteSwatches(hold, entry.palette)
        end
        local key = uiFont(hold, 11, DIM)
        key:SetText(entry.key)
        if key.Hide then key:Hide() end
        local cue = hold:CreateTexture(nil, "OVERLAY")
        cue:SetWidth(3)
        cue:SetPoint("TOPLEFT", hold, "TOPLEFT", 0, 0)
        cue:SetPoint("BOTTOMLEFT", hold, "BOTTOMLEFT", 0, 0)
        if cue.Hide then cue:Hide() end
        local check = drawCheck(hold)
        local onText = uiFont(hold, 11, ON_INK)
        onText:SetText("")
        onText:Hide()
        local line = {
            id = entry.id, kind = entry.kind, name = name, baseName = entry.name,
            mood = entry.desc, preview = preview, rowH = cardH,
            button = hold, paletteId = entry.palette,
            palettePill = pillAText, lookPill = pillBText,
        }
        line.key = key
        line.desc = desc
        line.onText = onText
        line.check = check
        line.cue = cue
        local function tint(fs, color)
            if type(fs) == "table" and type(fs.SetTextColor) == "function" and type(color) == "table" then
                fs:SetTextColor(color[1], color[2], color[3], color[4] or 1)
            end
        end
        local function paletteOf(id)
            if type(id) ~= "string" or type(ns.byId) ~= "table" then return nil end
            local palette = ns.byId[id]
            if type(palette) ~= "table" then return nil end
            return palette
        end
        local function paintRow()
            local own = paletteOf(line.paletteId)
            local screenId = type(ns.screenPalette) == "function" and ns.screenPalette() or nil
            local screen = paletteOf(screenId)
            local surface = screen or own
            local win = (surface and (surface.window or surface.background)) or { 0.08, 0.10, 0.08 }
            local bnd = (surface and surface.band) or { 0.14, 0.18, 0.14 }
            local brd = (surface and surface.border) or { 0.22, 0.28, 0.22 }
            local blend = type(ns.blendColor) == "function" and ns.blendColor or function(a) return a end
            local rest = blend(win, bnd, 0.26)
            local hover = blend(win, bnd, 0.55)
            local color = rest
            local lineColor = brd
            local fillAlpha = 0.86
            local lineAlpha = 0.55
            local light
            local edge
            if line.markOn or line.markPending then
                local source = own or screen
                local accent = (source and source.c2) or { 0.91, 0.63, 0.29 }
                local window = (source and (source.window or source.background)) or ROW_REST
                local inks = {}
                if source and source.title then inks[#inks + 1] = source.title end
                if source and source.text then inks[#inks + 1] = source.text end
                inks[#inks + 1] = CREAM
                if source then
                    color, light = ns.accentWash(accent, window, inks)
                else
                    color, light = ROW_PICK, CREAM
                end
                lineColor = accent
                fillAlpha = 1
                lineAlpha = 0.95
                edge = accent
            elseif line.hover then
                local source = own or screen
                local accent = (source and source.c2) or { 0.91, 0.63, 0.29 }
                color = hover
                lineColor = blend(brd, accent, 0.50)
                fillAlpha = 0.94
                lineAlpha = 0.85
            end
            line.washColor = color
            line.ink = light
            if card then
                card.paint(color, fillAlpha, lineColor, lineAlpha)
            elseif type(hi.SetColorTexture) == "function" then
                hi:SetColorTexture(color[1], color[2], color[3], fillAlpha)
                if hi.Show then hi:Show() end
            end
            if key.Hide then key:Hide() end
            if check.Hide then check:Hide() end
            if cue.Hide then cue:Hide() end
            if light then
                tint(name, light)
                tint(desc, light)
                tint(onText, light)
                if type(check.SetVertexColor) == "function" then
                    check:SetVertexColor(light[1], light[2], light[3], 1)
                end
                if type(cue.SetColorTexture) == "function" then
                    cue:SetColorTexture(edge[1], edge[2], edge[3], 1)
                end
                if cue.Show then cue:Show() end
            else
                tint(name, (surface and surface.text) or CREAM)
                tint(desc, (surface and surface.label) or DIM)
            end
            if line.markPending then
                onText:SetText("PENDING")
                onText:Show()
            elseif line.markOn then
                if onText.Hide then onText:Hide() end
                if check.Show then check:Show() end
            else
                if onText.Hide then onText:Hide() end
            end
        end
        function line.SetOn(on, pending)
            line.markOn = on and true or false
            line.markPending = pending and true or false
            paintRow()
        end
        function line.SetHover(on)
            line.hover = on and true or false
            paintRow()
        end
        local function pick() entry.select() end
        hold:SetScript("OnClick", pick)
        hold:SetScript("OnEnter", function() line.SetHover(true) end)
        hold:SetScript("OnLeave", function() line.SetHover(false) end)
        row.lines[#row.lines + 1] = line
        built[#built + 1] = {
            hold = hold, icon = icon, name = name, desc = desc,
            pillA = pillA, pillB = pillB, swatch = swatch, key = key,
            onText = onText, check = check, line = line,
        }
    end
    return built
end

local function placeStyles(row, intro, heads, rows, hintText, combatNote, introH)
    local w = row:GetWidth()
    if type(w) ~= "number" or w < 120 then w = 760 end
    intro:ClearAllPoints()
    intro:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -2)
    intro:SetWidth(w - 8)
    local y = (introH or 22) + 4
    local cols = w >= 520 and 2 or 1
    local cardW = math.floor((w - 8 - (cols - 1) * CARD_GAP_X) / cols)

    local function placeHead(fs)
        if fs.Hide then fs:Hide() end
    end
    local function placeList(list)
        if #list == 0 then return end
        local cardH = list[1].line.rowH or LOOK_CARD_H
        for i = 1, #list do
            local s = list[i]
            local idx = i - 1
            local r = math.floor(idx / cols)
            local c = idx - r * cols
            local x = 4 + c * (cardW + CARD_GAP_X)
            local cy = y + r * (cardH + CARD_GAP_Y)
            s.hold:ClearAllPoints()
            s.hold:SetPoint("TOPLEFT", row, "TOPLEFT", x, -cy)
            s.hold:SetWidth(cardW)
            s.icon:ClearAllPoints()
            s.name:ClearAllPoints()
            s.desc:ClearAllPoints()
            if s.pillA then
                s.icon:SetPoint("TOPLEFT", s.hold, "TOPLEFT", 8, -8)
                local textX = 48
                if s.swatch then
                    s.swatch:ClearAllPoints()
                    s.swatch:SetPoint("TOPRIGHT", s.hold, "TOPRIGHT", -26, -8)
                end
                s.name:SetPoint("TOPLEFT", s.hold, "TOPLEFT", textX, -7)
                local nameW = 80
                if type(s.name.GetStringWidth) == "function" then
                    local sw = s.name:GetStringWidth()
                    if type(sw) == "number" and sw > 20 then nameW = sw + 4 end
                end
                s.name:SetWidth(nameW)
                s.pillA:ClearAllPoints()
                s.pillA:SetPoint("LEFT", s.name, "RIGHT", 6, 0)
                s.pillB:ClearAllPoints()
                s.pillB:SetPoint("LEFT", s.pillA, "RIGHT", 4, 0)
                s.desc:SetPoint("TOPLEFT", s.hold, "TOPLEFT", textX, -27)
                s.desc:SetWidth(math.max(80, cardW - textX - 24))
            else
                s.icon:SetPoint("TOPLEFT", s.hold, "TOPLEFT", 10, -8)
                s.name:SetPoint("LEFT", s.icon, "RIGHT", 8, 0)
                s.name:SetWidth(math.max(80, cardW - 86))
                s.desc:SetPoint("TOPLEFT", s.hold, "TOPLEFT", 10, -28)
                s.desc:SetWidth(math.max(80, cardW - 28))
            end
            s.key:ClearAllPoints()
            s.onText:ClearAllPoints()
            if s.key.Hide then s.key:Hide() end
            s.onText:SetPoint("TOPRIGHT", s.hold, "TOPRIGHT", -8, -8)
            if s.check then
                s.check:ClearAllPoints()
                s.check:SetPoint("TOPRIGHT", s.hold, "TOPRIGHT", -6, -7)
            end
        end
        local rowCount = math.ceil(#list / cols)
        y = y + rowCount * (cardH + CARD_GAP_Y)
    end
    for i = 1, #heads do
        placeHead(heads[i])
        placeList(rows[i])
    end
    if hintText then
        hintText.hold:ClearAllPoints()
        hintText.hold:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -(y + 6))
        hintText.hold:SetWidth(w - 8)
    end
    if combatNote then
        combatNote:ClearAllPoints()
        combatNote:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -(y + (hintText and (HINT_H + 8) or 4)))
    end
end

local function buildListPage(row, spec)
    if row.made or type(CreateFrame) ~= "function" then return end
    row.made = true
    row.lines = {}
    local intro = uiFont(row, 11, DIM)
    intro:SetText(spec.intro)
    intro:SetWordWrap(true)
    local heads, groups = {}, {}
    for i = 1, #spec.sections do
        local section = spec.sections[i]
        local head = uiFont(row, 11, DIM)
        head:SetText(section.head)
        heads[#heads + 1] = head
        groups[#groups + 1] = styleRows(row, section.rows)
    end
    local hint
    if spec.hint then
        local hold = CreateFrame("Frame", nil, row)
        hold:SetHeight(HINT_H)
        flat(hold, "BACKGROUND", HINT_EDGE)
        local hintFill = hold:CreateTexture(nil, "BORDER")
        if type(hintFill.SetColorTexture) == "function" then
            hintFill:SetColorTexture(0.12, 0.12, 0.13, 1)
        end
        hintFill:SetPoint("TOPLEFT", hold, "TOPLEFT", 1, -1)
        hintFill:SetPoint("BOTTOMRIGHT", hold, "BOTTOMRIGHT", -1, 1)
        local text = uiFont(hold, 11, DIM)
        text:SetText(spec.hint)
        text:SetWordWrap(true)
        text:SetPoint("LEFT", hold, "LEFT", 8, 0)
        text:SetPoint("RIGHT", hold, "RIGHT", -8, 0)
        hint = { hold = hold, text = text }
    end
    local combatNote = uiFont(row, 12, ON_INK)
    combatNote:SetText("Applies when combat ends.")
    if combatNote.Hide then combatNote:Hide() end
    function row.UpdateLooks()
        local waiting = type(looksPending) == "table"
        if combatNote.SetShown then combatNote:SetShown(waiting) end
        local shownId, changed, pendingTheme = ns.shownTheme()
        local function stagedOn(kind, id, real)
            local staged = ns.staged
            if type(staged) == "table" and staged.kind == kind then
                return staged.id == id
            end
            return real and true or false
        end
        for i = 1, #row.lines do
            local line = row.lines[i]
            local pending = rowPending(line.kind, line.id)
            local on = false
            if line.kind == "theme" then
                on = stagedOn("theme", line.id, shownId == line.id and not pendingTheme)
                if line.name and line.name.SetText then
                    if shownId == line.id and changed then
                        line.name:SetText(line.baseName .. " (changed)")
                    else
                        line.name:SetText(line.baseName)
                    end
                end
            elseif line.kind == "frame" then
                on = stagedOn("frame", line.id, spec.frameOn(line.id))
            end
            line.SetOn(on and true or false, pending)
        end
        placeStyles(row, intro, heads, groups, hint, combatNote, spec.introH)
    end
    hookSize(row, function()
        if type(row.UpdateLooks) == "function" then row.UpdateLooks() end
    end)
    row.UpdateLooks()
    refreshers[#refreshers + 1] = function()
        if type(row.UpdateLooks) == "function" then row.UpdateLooks() end
    end
end

local function listHeight(sections, withHint, introH)
    local rowsH = 0
    for i = 1, #sections do
        local section = sections[i]
        local isPreset = section.rows[1] and section.rows[1].paletteName ~= nil
        local cardH = isPreset and PRESET_CARD_H or LOOK_CARD_H
        local gridRows = math.ceil(#section.rows / 2)
        rowsH = rowsH + gridRows * (cardH + CARD_GAP_Y)
    end
    return (introH or 22) + rowsH + (withHint and (HINT_H + 8) or 8) + 8
end

local function hiddenStyles()
    return ns.looksApiOk() ~= true
end

local AMBER_BG = { 0.85, 0.47, 0.02, 1 }
local AMBER_INK = { 0.07, 0.05, 0.02, 1 }

local function activeSurface()
    local screenId = type(ns.screenPalette) == "function" and ns.screenPalette() or nil
    local p = type(screenId) == "string" and type(ns.byId) == "table" and ns.byId[screenId] or nil
    local win = (p and (p.window or p.background)) or { 0.08, 0.10, 0.08 }
    local bg = (p and p.background) or win
    local bnd = (p and p.band) or { 0.14, 0.18, 0.14 }
    local bndLit = (p and p.bandLit) or bnd
    local brd = (p and p.border) or { 0.22, 0.28, 0.22 }
    local acc = (p and p.c2) or { 0.91, 0.63, 0.29 }
    local txt = (p and p.text) or CREAM
    local lbl = (p and p.label) or DIM
    return win, bg, bnd, bndLit, brd, acc, txt, lbl
end

local function tintText(fs, color)
    if type(fs) == "table" and type(fs.SetTextColor) == "function" and type(color) == "table" then
        fs:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    end
end

local function setShownSafe(frame, shown)
    if type(frame) ~= "table" then return end
    if shown then
        if type(frame.Show) == "function" then frame:Show()
        elseif type(frame.SetShown) == "function" then frame:SetShown(true) end
    else
        if type(frame.Hide) == "function" then frame:Hide()
        elseif type(frame.SetShown) == "function" then frame:SetShown(false) end
    end
end

local function showTooltip(owner, text)
    if type(GameTooltip) ~= "table" or type(GameTooltip.SetOwner) ~= "function" then return end
    pcall(function()
        GameTooltip:SetOwner(owner, "ANCHOR_TOP")
        GameTooltip:SetText(text, 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
end

local function hideTooltip()
    if type(GameTooltip) == "table" and type(GameTooltip.Hide) == "function" then
        pcall(GameTooltip.Hide, GameTooltip)
    end
end

-- Active Looks sub-tab (Issue #42): bidirectionally synced with Preview Deck.
local activeLooksSubTab = "player_target"
local looksSubTabRefresh = nil

function ns.getLooksSubTab()
    return activeLooksSubTab
end

function ns.setLooksSubTab(catKey, fromDeck)
    local valid = false
    for i = 1, #LOOK_CATEGORIES do
        if LOOK_CATEGORIES[i].key == catKey then valid = true; break end
    end
    if not valid then return end
    activeLooksSubTab = catKey
    if not fromDeck and type(ns.setPreviewDeckMode) == "function" then
        pcall(ns.setPreviewDeckMode, catKey, true)
    end
    if type(looksSubTabRefresh) == "function" then pcall(looksSubTabRefresh) end
end

function ns.jumpToTab(tabName, subTabKey)
    if type(subTabKey) == "string" and subTabKey ~= "" then
        ns.setLooksSubTab(subTabKey, false)
    end
    local d = DaylightUI
    local panel = type(d) == "table" and d.OptionsPanel
    if type(panel) == "table" and type(panel.PageFrame) == "function" then
        local pf = panel.PageFrame("Palettes.main")
        if type(pf) == "table" then
            if type(pf.SetTab) == "function" then
                pcall(pf.SetTab, tabName)
            else
                pf.tab = tabName
            end
        end
        if type(panel.Refresh) == "function" then pcall(panel.Refresh) end
    end
    refreshLooks()
end

-- Issue #41 / #53 / #66: Presets Tab — Core (6x2) & Novelty (2x2) sub-tabs + split Recipe / My Presets footer.
local PRESET_SUBTAB_H = 24
local PRESET_GRID_CARD_H = 82
local PRESET_FOOTER_H = 186
local activePresetsSubTab = "core"
local presetsSubTabRefresh = nil

function ns.getPresetsSubTab()
    return activePresetsSubTab
end

function ns.setPresetsSubTab(catKey)
    if catKey ~= "core" and catKey ~= "novelty" then return end
    if activePresetsSubTab == catKey then return end
    activePresetsSubTab = catKey
    if type(presetsSubTabRefresh) == "function" then pcall(presetsSubTabRefresh) end
end

local function buildPresetsPage(row)
    if row.made or type(CreateFrame) ~= "function" then return end
    row.made = true
    row.lines = {}
    local blend = type(ns.blendColor) == "function" and ns.blendColor or function(a) return a end

    local presetSubButtons = {}
    for i = 1, #PRESET_CATEGORIES do
        local cat = PRESET_CATEGORIES[i]
        local b = CreateFrame("Button", nil, row)
        b:SetHeight(PRESET_SUBTAB_H)
        local c = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(b) or nil
        local fs = uiFont(b, 11, CREAM)
        fs:SetPoint("CENTER", b, "CENTER", 0, 0)
        fs:SetText(cat.label)
        b:SetScript("OnClick", function()
            ns.setPresetsSubTab(cat.key)
        end)
        if cat.tooltip then
            b:SetScript("OnEnter", function() showTooltip(b, cat.tooltip) end)
            b:SetScript("OnLeave", hideTooltip)
        end
        presetSubButtons[#presetSubButtons + 1] = { cat = cat, btn = b, card = c, fs = fs }
    end
    row.subTabs = presetSubButtons

    local cards = {}
    for i = 1, #THEMES do
        local theme = THEMES[i]
        local paletteName, lookName = themePills(theme)
        local hold = CreateFrame("Button", nil, row)
        hold:SetHeight(PRESET_GRID_CARD_H)
        local card = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(hold) or nil

        -- Top row: Preset Name + status badge (Applied / Preview)
        local nameFs = uiFont(hold, 11, CREAM)
        nameFs:SetText(theme.name)
        if type(nameFs.SetWordWrap) == "function" then nameFs:SetWordWrap(false) end

        local badge = CreateFrame("Frame", nil, hold)
        badge:SetHeight(15)
        local badgeCard = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(badge) or nil
        local badgeFs = uiFont(badge, 8, AMBER_INK)
        badgeFs:SetText("")
        badgeFs:SetPoint("CENTER", badge, "CENTER", 0, 0)
        setShownSafe(badge, false)

        local check = drawCheck(hold)
        local onText = uiFont(hold, 9, ON_INK)
        onText:SetText("")
        setShownSafe(onText, false)

        -- Middle row: 3-stop swatch bar + 2 hero layer tags
        local swatch, preview = paletteSwatches(hold, theme.palette)
        local tagText = (type(theme.tags) == "table" and table.concat(theme.tags, " · ")) or (paletteName .. " · " .. lookName)
        local tagsFs = uiFont(hold, 9, DIM)
        tagsFs:SetText(tagText)
        if type(tagsFs.SetWordWrap) == "function" then tagsFs:SetWordWrap(false) end

        -- Bottom row: 1-line mood phrase
        local moodFs = uiFont(hold, 9, DIM)
        moodFs:SetText(theme.mood)
        if type(moodFs.SetWordWrap) == "function" then moodFs:SetWordWrap(false) end

        local pillAFs = uiFont(hold, 9, DIM)
        pillAFs:SetText(paletteName)
        setShownSafe(pillAFs, false)
        local pillBFs = uiFont(hold, 9, DIM)
        pillBFs:SetText(lookName)
        setShownSafe(pillBFs, false)

        local cue = hold:CreateTexture(nil, "OVERLAY")
        cue:SetWidth(3)
        cue:SetPoint("TOPLEFT", hold, "TOPLEFT", 0, 0)
        cue:SetPoint("BOTTOMLEFT", hold, "BOTTOMLEFT", 0, 0)
        setShownSafe(cue, false)

        local line = {
            id = theme.id, kind = "theme", category = theme.category or "core",
            name = nameFs, baseName = theme.name,
            mood = theme.mood, preview = preview, rowH = PRESET_GRID_CARD_H,
            button = hold, paletteId = theme.palette,
            palettePill = pillAFs, lookPill = pillBFs, cue = cue,
            onText = onText, check = check, badge = badge, badgeCard = badgeCard, badgeFs = badgeFs,
            swatch = swatch, tagsFs = tagsFs, desc = moodFs, card = card,
        }

        local function paintCard()
            local win, _, bnd, _, brd, acc, txt, lbl = activeSurface()
            local own = type(ns.byId) == "table" and ns.byId[theme.palette] or nil
            local cueCol = (own and own.c2) or acc
            local rest = blend(win, bnd, 0.28)
            local hover = blend(win, bnd, 0.52)
            local fill, edge, fa, ea = rest, brd, 0.90, 0.55
            local light = nil
            if line.markStaged or line.markOn or line.markPending then
                local source = own
                local window = (source and (source.window or source.background)) or win
                local inks = {}
                if source and source.title then inks[#inks + 1] = source.title end
                if source and source.text then inks[#inks + 1] = source.text end
                inks[#inks + 1] = CREAM
                if source and type(ns.accentWash) == "function" then
                    fill, light = ns.accentWash(cueCol, window, inks)
                else
                    fill, light = ROW_PICK, CREAM
                end
                edge = cueCol
                fa, ea = 1, line.markStaged and 1.0 or 0.95
            elseif line.hover then
                fill = hover
                edge = blend(brd, cueCol, 0.55)
                fa, ea = 0.94, 0.85
            end
            line.washColor = fill
            line.ink = light
            if card then card.paint(fill, fa, edge, ea) end
            setShownSafe(cue, false)
            if light then
                tintText(nameFs, light)
                tintText(tagsFs, light)
                tintText(moodFs, light)
                if type(cue.SetColorTexture) == "function" then
                    cue:SetColorTexture(cueCol[1], cueCol[2], cueCol[3], 1)
                end
                setShownSafe(cue, true)
            else
                tintText(nameFs, txt)
                tintText(tagsFs, lbl)
                tintText(moodFs, lbl)
            end
            setShownSafe(check, false)
            setShownSafe(onText, false)
            setShownSafe(badge, false)
            if line.markPending then
                onText:SetText("PENDING")
                tintText(onText, light or cueCol)
                setShownSafe(onText, true)
            elseif line.markStaged then
                badgeFs:SetText("PREVIEW")
                badge:SetWidth(52)
                if badgeCard then badgeCard.paint(AMBER_BG, 1, AMBER_BG, 1) end
                tintText(badgeFs, AMBER_INK)
                setShownSafe(badge, true)
            elseif line.markOn then
                badgeFs:SetText("APPLIED")
                badge:SetWidth(50)
                if badgeCard then badgeCard.paint(cueCol, 1, cueCol, 1) end
                tintText(badgeFs, AMBER_INK)
                setShownSafe(badge, true)
                local ck = light or cueCol
                if type(check.SetVertexColor) == "function" then
                    check:SetVertexColor(ck[1], ck[2], ck[3], 1)
                end
                setShownSafe(check, true)
            end
        end

        function line.SetOn(on, pending, staged)
            line.markOn = on and true or false
            line.markPending = pending and true or false
            line.markStaged = staged and true or false
            paintCard()
        end
        function line.SetHover(on)
            line.hover = on and true or false
            paintCard()
        end

        hold:SetScript("OnClick", function()
            local id, changed, pending = ns.shownTheme()
            local live = id == theme.id and not changed and not pending
            ns.setLooksOpen(true)
            if type(ns.stagePick) == "function" then
                ns.stagePick("theme", theme.id, function() applyTheme(theme) end, live, theme.name)
            else
                applyTheme(theme)
            end
            refreshLooks()
        end)
        hold:SetScript("OnEnter", function() line.SetHover(true) end)
        hold:SetScript("OnLeave", function() line.SetHover(false) end)

        row.lines[#row.lines + 1] = line
        cards[#cards + 1] = line
    end

    -- Two-Column Footer Split: Left = Preset Recipe Card, Right = My Presets (2x2)
    local recipeBox = CreateFrame("Frame", nil, row)
    recipeBox:SetHeight(PRESET_FOOTER_H)
    local recipeCard = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(recipeBox) or nil
    local recipeTitle = uiFont(recipeBox, 12, CREAM)
    if type(recipeTitle.SetWordWrap) == "function" then recipeTitle:SetWordWrap(false) end
    row.recipeTitle = recipeTitle

    local openSlotEditor
    local recipeQuickSave = CreateFrame("Button", nil, recipeBox)
    recipeQuickSave:SetSize(116, 18)
    local quickSaveCard = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(recipeQuickSave) or nil
    local quickSaveFs = uiFont(recipeQuickSave, 10, CREAM)
    quickSaveFs:SetPoint("CENTER", recipeQuickSave, "CENTER", 0, 0)
    quickSaveFs:SetText("Save to My Presets")
    recipeQuickSave:SetScript("OnClick", function()
        local existing = ns.readMyPresets()
        for s = 1, MY_PRESET_SLOTS do
            if existing[s] == nil then
                if type(openSlotEditor) == "function" then
                    openSlotEditor(s, "save", ns.smartMyPresetName(s))
                else
                    ns.saveMyPreset(s, ns.smartMyPresetName(s))
                end
                return
            end
        end
        say("Palettes: all 4 My Presets slots are full. Delete a slot to save a new one.")
    end)

    local reapplyAction = nil
    local recipeReapply = CreateFrame("Button", nil, recipeBox)
    recipeReapply:SetSize(128, 18)
    local reapplyCard = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(recipeReapply) or nil
    local reapplyFs = uiFont(recipeReapply, 10, CREAM)
    reapplyFs:SetPoint("CENTER", recipeReapply, "CENTER", 0, 0)
    reapplyFs:SetText("")
    setShownSafe(recipeReapply, false)
    recipeReapply:SetScript("OnClick", function()
        if type(reapplyAction) == "function" then reapplyAction() end
    end)
    recipeReapply:SetScript("OnEnter", function()
        showTooltip(recipeReapply, "Reset modified DaylightUI settings back to this preset's clean values")
    end)
    recipeReapply:SetScript("OnLeave", hideTooltip)
    row.recipeReapply = recipeReapply
    row.recipeReapplyFs = reapplyFs

    local recipeDesc = uiFont(recipeBox, 10, DIM)
    if type(recipeDesc.SetWordWrap) == "function" then recipeDesc:SetWordWrap(true) end
    row.recipeDesc = recipeDesc

    local LAYER_DEFS = {
        { key = "palette", label = "Colour", tab = "Colours" },
        { key = "frame", layer = "player_target", label = "Player/Tgt", tab = "Looks", sub = "player_target" },
        { key = "focus", layer = "focus", label = "Focus", tab = "Looks", sub = "focus" },
        { key = "tot", layer = "tot", label = "ToT", tab = "Looks", sub = "tot" },
        { key = "party", layer = "party", label = "Party", tab = "Looks", sub = "party" },
        { key = "raid", layer = "raid", label = "Raid", tab = "Looks", sub = "raid" },
        { key = "castbars", layer = "castbars", label = "Cast Bars", tab = "Looks", sub = "castbars" },
        { key = "actionbars", layer = "actionbars", label = "Action Bars", tab = "Looks", sub = "actionbars" },
        { key = "nameplates", layer = "nameplates", label = "Nameplates", tab = "Looks", sub = "nameplates" },
    }
    local layerButtons = {}
    for i = 1, #LAYER_DEFS do
        local def = LAYER_DEFS[i]
        local b = CreateFrame("Button", nil, recipeBox)
        b:SetHeight(28)
        local c = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(b) or nil
        local topFs = uiFont(b, 9, DIM)
        topFs:SetPoint("TOPLEFT", b, "TOPLEFT", 6, -3)
        topFs:SetText(def.label)
        local valFs = uiFont(b, 10, CREAM)
        valFs:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 6, 3)
        valFs:SetPoint("RIGHT", b, "RIGHT", -4, 0)
        if type(valFs.SetWordWrap) == "function" then valFs:SetWordWrap(false) end
        b:SetScript("OnClick", function()
            ns.jumpToTab(def.tab, def.sub)
        end)
        b:SetScript("OnEnter", function()
            showTooltip(b, "Click to edit " .. def.label .. " on the " .. def.tab .. " tab")
        end)
        b:SetScript("OnLeave", hideTooltip)
        layerButtons[#layerButtons + 1] = { def = def, btn = b, card = c, topFs = topFs, valFs = valFs }
    end
    row.layerButtons = layerButtons

    -- Right Column: My Presets (2x2 grid, 4 slots)
    local myBox = CreateFrame("Frame", nil, row)
    myBox:SetHeight(PRESET_FOOTER_H)
    local myCard = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(myBox) or nil
    local myTitle = uiFont(myBox, 12, CREAM)
    myTitle:SetText("My Presets")
    local myCount = uiFont(myBox, 10, DIM)

    local mySlots = {}
    local editingSlot = nil

    local function cancelSlotEditor()
        if not editingSlot then return end
        local sl = mySlots[editingSlot.slot]
        editingSlot = nil
        if sl and sl.editBox then
            if type(sl.editBox.ClearFocus) == "function" then pcall(sl.editBox.ClearFocus, sl.editBox) end
            setShownSafe(sl.editBox, false)
        end
        if type(row.UpdateLooks) == "function" then row.UpdateLooks() end
    end

    local function commitSlotEditor()
        if not editingSlot then return end
        local state = editingSlot
        local sl = mySlots[state.slot]
        editingSlot = nil
        local raw = ""
        if sl and sl.editBox then
            if type(sl.editBox.GetText) == "function" then
                local ok, txt = pcall(sl.editBox.GetText, sl.editBox)
                if ok and type(txt) == "string" then raw = txt end
            end
            if type(sl.editBox.ClearFocus) == "function" then pcall(sl.editBox.ClearFocus, sl.editBox) end
            setShownSafe(sl.editBox, false)
        end
        local clean = trim(raw)
        if state.mode == "save" then
            ns.saveMyPreset(state.slot, clean ~= "" and clean or ns.smartMyPresetName(state.slot))
        elseif state.mode == "rename" then
            if clean ~= "" then
                ns.renameMyPreset(state.slot, clean)
            elseif type(row.UpdateLooks) == "function" then
                row.UpdateLooks()
            end
        end
    end

    openSlotEditor = function(slotIdx, mode, initialText)
        if editingSlot then cancelSlotEditor() end
        local sl = mySlots[slotIdx]
        if not sl or not sl.editBox then
            if mode == "save" then ns.saveMyPreset(slotIdx, initialText) end
            return
        end
        editingSlot = { slot = slotIdx, mode = mode }
        if type(row.UpdateLooks) == "function" then row.UpdateLooks() end
        if type(sl.editBox.SetText) == "function" then pcall(sl.editBox.SetText, sl.editBox, initialText or "") end
        setShownSafe(sl.editBox, true)
        if type(sl.editBox.SetFocus) == "function" then pcall(sl.editBox.SetFocus, sl.editBox) end
        if type(sl.editBox.HighlightText) == "function" then pcall(sl.editBox.HighlightText, sl.editBox) end
    end
    row.openSlotEditor = openSlotEditor
    row.commitSlotEditor = commitSlotEditor
    row.cancelSlotEditor = cancelSlotEditor

    for s = 1, MY_PRESET_SLOTS do
        local slotBtn = CreateFrame("Button", nil, myBox)
        slotBtn:SetHeight(52)
        local sCard = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(slotBtn) or nil
        local sName = uiFont(slotBtn, 11, CREAM)
        if type(sName.SetWordWrap) == "function" then sName:SetWordWrap(false) end
        local sSub = uiFont(slotBtn, 10, DIM)
        if type(sSub.SetWordWrap) == "function" then sSub:SetWordWrap(false) end

        local swEdge = slotBtn:CreateTexture(nil, "BORDER")
        swEdge:SetSize(38, 12)
        local swBg = slotBtn:CreateTexture(nil, "ARTWORK")
        swBg:SetSize(10, 10)
        swBg:SetPoint("LEFT", swEdge, "LEFT", 1, 0)
        local swBand = slotBtn:CreateTexture(nil, "ARTWORK")
        swBand:SetSize(10, 10)
        swBand:SetPoint("LEFT", swBg, "RIGHT", 1, 0)
        local swAcc = slotBtn:CreateTexture(nil, "ARTWORK")
        swAcc:SetSize(14, 10)
        swAcc:SetPoint("LEFT", swBand, "RIGHT", 1, 0)

        local delBtn = CreateFrame("Button", nil, slotBtn)
        delBtn:SetSize(20, 20)
        delBtn:SetPoint("TOPRIGHT", slotBtn, "TOPRIGHT", -2, -2)
        if type(delBtn.SetFrameLevel) == "function" and type(slotBtn.GetFrameLevel) == "function" then
            delBtn:SetFrameLevel(slotBtn:GetFrameLevel() + 2)
        end
        if type(delBtn.RegisterForClicks) == "function" then
            delBtn:RegisterForClicks("LeftButtonUp")
        end
        local delFs = uiFont(delBtn, 11, DIM)
        delFs:SetPoint("CENTER", delBtn, "CENTER", 0, 0)
        delFs:SetText("x")
        setShownSafe(delBtn, false)

        delBtn:SetScript("OnClick", function()
            hideTooltip()
            if editingSlot and editingSlot.slot == s then cancelSlotEditor() end
            if type(ns.staged) == "table" and (ns.staged.kind == "mypreset" or ns.staged.baseKind == "mypreset")
                and (ns.staged.id == ("slot-" .. s) or ns.staged.baseId == ("slot-" .. s)) then
                ns.RevertPreview()
                ns.staged = nil
            end
            ns.deleteMyPreset(s)
        end)
        delBtn:SetScript("OnEnter", function()
            tintText(delFs, CREAM)
            showTooltip(delBtn, "Delete saved preset")
        end)
        delBtn:SetScript("OnLeave", function()
            tintText(delFs, DIM)
            hideTooltip()
        end)

        local renBtn = CreateFrame("Button", nil, slotBtn)
        renBtn:SetSize(20, 20)
        renBtn:SetPoint("RIGHT", delBtn, "LEFT", -1, 0)
        if type(renBtn.SetFrameLevel) == "function" and type(slotBtn.GetFrameLevel) == "function" then
            renBtn:SetFrameLevel(slotBtn:GetFrameLevel() + 2)
        end
        if type(renBtn.RegisterForClicks) == "function" then
            renBtn:RegisterForClicks("LeftButtonUp")
        end
        local renFs = uiFont(renBtn, 9, DIM)
        renFs:SetPoint("CENTER", renBtn, "CENTER", 0, 0)
        renFs:SetText("Aa")
        setShownSafe(renBtn, false)

        renBtn:SetScript("OnClick", function()
            hideTooltip()
            local saved = ns.readMyPresets()[s]
            if type(saved) == "table" then
                openSlotEditor(s, "rename", saved.name or ("Preset " .. s))
            end
        end)
        renBtn:SetScript("OnEnter", function()
            tintText(renFs, CREAM)
            showTooltip(renBtn, "Rename saved preset")
        end)
        renBtn:SetScript("OnLeave", function()
            tintText(renFs, DIM)
            hideTooltip()
        end)

        local editBox = CreateFrame("EditBox", nil, slotBtn)
        editBox:SetHeight(24)
        editBox:SetPoint("LEFT", slotBtn, "LEFT", 6, 0)
        editBox:SetPoint("RIGHT", slotBtn, "RIGHT", -6, 0)
        if type(editBox.SetFrameLevel) == "function" and type(slotBtn.GetFrameLevel) == "function" then
            editBox:SetFrameLevel(slotBtn:GetFrameLevel() + 3)
        end
        if type(editBox.SetAutoFocus) == "function" then pcall(editBox.SetAutoFocus, editBox, false) end
        if type(editBox.SetMaxLetters) == "function" then pcall(editBox.SetMaxLetters, editBox, 28) end
        if type(editBox.SetTextInsets) == "function" then pcall(editBox.SetTextInsets, editBox, 5, 5, 0, 0) end
        if type(editBox.SetFont) == "function" then
            local face = type(ns.uiFontFace) == "function" and ns.uiFontFace() or "Fonts\\FRIZQT__.TTF"
            pcall(editBox.SetFont, editBox, face, 11, "")
        end
        if type(editBox.SetTextColor) == "function" then
            pcall(editBox.SetTextColor, editBox, CREAM[1], CREAM[2], CREAM[3], 1)
        end
        local editCard = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(editBox) or nil
        setShownSafe(editBox, false)
        editBox:SetScript("OnEnterPressed", function() commitSlotEditor() end)
        editBox:SetScript("OnEscapePressed", function() cancelSlotEditor() end)
        editBox:SetScript("OnEditFocusLost", function()
            if editingSlot and editingSlot.slot == s then cancelSlotEditor() end
        end)

        slotBtn:SetScript("OnClick", function()
            if editingSlot and editingSlot.slot == s then return end
            local saved = ns.readMyPresets()[s]
            if type(saved) ~= "table" then
                openSlotEditor(s, "save", ns.smartMyPresetName(s))
                return
            end
            ns.RevertPreview()
            ns.setLooksOpen(true)
            if type(ns.stagePick) == "function" then
                ns.stagePick("mypreset", "slot-" .. s, function() ns.applyMyPreset(saved, s) end, false, saved.name, saved.recipe, nil, saved.overrides)
            else
                ns.applyMyPreset(saved, s)
            end
            refreshLooks()
        end)
        slotBtn:SetScript("OnDoubleClick", function()
            local saved = ns.readMyPresets()[s]
            if type(saved) == "table" then
                openSlotEditor(s, "rename", saved.name or ("Preset " .. s))
            end
        end)

        mySlots[s] = {
            btn = slotBtn, card = sCard, name = sName, sub = sSub,
            swEdge = swEdge, swBg = swBg, swBand = swBand, swAcc = swAcc,
            delBtn = delBtn, renBtn = renBtn, editBox = editBox, editCard = editCard,
        }
    end
    row.mySlots = mySlots

    local combatNote = uiFont(row, 11, ON_INK)
    combatNote:SetText("Applies when combat ends.")
    setShownSafe(combatNote, false)

    local function layout()
        local w = type(row.GetWidth) == "function" and row:GetWidth() or 0
        if type(w) ~= "number" or w < 240 then w = 760 end

        -- Single-row Core / Novelty sub-tabs matching Looks sub-tab style
        local subGap = 6
        local subW = 110
        local sx = 4
        for i = 1, #presetSubButtons do
            local sb = presetSubButtons[i]
            sb.btn:ClearAllPoints()
            sb.btn:SetPoint("TOPLEFT", row, "TOPLEFT", sx, -4)
            sb.btn:SetWidth(subW)
            sx = sx + subW + subGap
        end

        local topY = PRESET_SUBTAB_H + 12
        local isNovelty = (activePresetsSubTab == "novelty")
        local cols = isNovelty and (w >= 600 and 4 or (w >= 400 and 2 or 1)) or (w >= 600 and 6 or (w >= 400 and 3 or 2))
        local gapX = cols >= 5 and 6 or CARD_GAP_X
        local cardW = math.floor((w - 8 - (cols - 1) * gapX) / cols)
        local shownCount = 0
        for i = 1, #cards do
            local s = cards[i]
            local vis = ((s.category or "core") == activePresetsSubTab)
            setShownSafe(s.button, vis)
            if vis then
                local idx = shownCount
                shownCount = shownCount + 1
                local r = math.floor(idx / cols)
                local c = idx - r * cols
                local x = 4 + c * (cardW + gapX)
                local y = topY + r * (PRESET_GRID_CARD_H + CARD_GAP_Y)
                s.button:ClearAllPoints()
                s.button:SetPoint("TOPLEFT", row, "TOPLEFT", x, -y)
                s.button:SetWidth(cardW)
                s.name:ClearAllPoints()
                s.name:SetPoint("TOPLEFT", s.button, "TOPLEFT", 8, -7)
                s.name:SetWidth(math.max(52, cardW - 50))
                s.badge:ClearAllPoints()
                s.badge:SetPoint("TOPRIGHT", s.button, "TOPRIGHT", -6, -6)
                s.check:ClearAllPoints()
                s.check:SetPoint("RIGHT", s.badge, "LEFT", -2, 0)
                s.onText:ClearAllPoints()
                s.onText:SetPoint("TOPRIGHT", s.button, "TOPRIGHT", -6, -7)
                s.swatch:ClearAllPoints()
                s.swatch:SetPoint("TOPLEFT", s.button, "TOPLEFT", 8, -28)
                s.tagsFs:ClearAllPoints()
                s.tagsFs:SetPoint("LEFT", s.swatch, "RIGHT", 6, 0)
                s.tagsFs:SetPoint("RIGHT", s.button, "RIGHT", -6, 0)
                s.desc:ClearAllPoints()
                s.desc:SetPoint("BOTTOMLEFT", s.button, "BOTTOMLEFT", 8, 7)
                s.desc:SetPoint("RIGHT", s.button, "RIGHT", -8, 0)
            end
        end

        local gridRows = math.max(1, math.ceil(shownCount / cols))
        local footerY = topY + gridRows * (PRESET_GRID_CARD_H + CARD_GAP_Y) + 8
        local halfW = math.floor((w - 8 - CARD_GAP_X) / 2)

        recipeBox:ClearAllPoints()
        recipeBox:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -footerY)
        recipeBox:SetWidth(halfW)
        recipeTitle:ClearAllPoints()
        recipeTitle:SetPoint("TOPLEFT", recipeBox, "TOPLEFT", 10, -8)
        recipeQuickSave:ClearAllPoints()
        recipeQuickSave:SetPoint("TOPRIGHT", recipeBox, "TOPRIGHT", -8, -6)
        recipeReapply:ClearAllPoints()
        recipeReapply:SetPoint("TOPRIGHT", recipeBox, "TOPRIGHT", -8, -6)
        recipeDesc:ClearAllPoints()
        recipeDesc:SetPoint("TOPLEFT", recipeBox, "TOPLEFT", 10, -26)
        recipeDesc:SetWidth(math.max(120, halfW - 20))

        local pillW = math.floor((halfW - 20 - 2 * 5) / 3)
        for i = 1, #layerButtons do
            local lb = layerButtons[i]
            local idx = i - 1
            local lr = math.floor(idx / 3)
            local lc = idx - lr * 3
            local lx = 10 + lc * (pillW + 5)
            local ly = 84 + lr * 32
            lb.btn:ClearAllPoints()
            lb.btn:SetPoint("TOPLEFT", recipeBox, "TOPLEFT", lx, -ly)
            lb.btn:SetWidth(pillW)
        end

        myBox:ClearAllPoints()
        myBox:SetPoint("TOPLEFT", row, "TOPLEFT", 4 + halfW + CARD_GAP_X, -footerY)
        myBox:SetWidth(halfW)
        myTitle:ClearAllPoints()
        myTitle:SetPoint("TOPLEFT", myBox, "TOPLEFT", 10, -8)
        myCount:ClearAllPoints()
        myCount:SetPoint("TOPRIGHT", myBox, "TOPRIGHT", -10, -9)

        local slotW = math.floor((halfW - 20 - 6) / 2)
        for s = 1, MY_PRESET_SLOTS do
            local sl = mySlots[s]
            local idx = s - 1
            local sr = math.floor(idx / 2)
            local sc = idx - sr * 2
            local sx = 10 + sc * (slotW + 6)
            local sy = 32 + sr * 58
            sl.btn:ClearAllPoints()
            sl.btn:SetPoint("TOPLEFT", myBox, "TOPLEFT", sx, -sy)
            sl.btn:SetWidth(slotW)
        end

        combatNote:ClearAllPoints()
        combatNote:SetPoint("TOPLEFT", row, "TOPLEFT", 6, -(footerY + PRESET_FOOTER_H + 6))
    end

    function row.UpdateLooks()
        local win, bg, bnd, _, brd, acc, txt, lbl = activeSurface()
        local waiting = type(looksPending) == "table"
        setShownSafe(combatNote, waiting)

        local screenId = type(ns.screenPalette) == "function" and ns.screenPalette() or nil
        local screen = type(screenId) == "string" and type(ns.byId) == "table" and ns.byId[screenId] or nil
        local restSub = blend(win, bnd, 0.30)
        for i = 1, #presetSubButtons do
            local sb = presetSubButtons[i]
            local active = (sb.cat.key == activePresetsSubTab)
            if active then
                local fill, ink = ROW_PICK, CREAM
                if screen and type(ns.accentWash) == "function" then
                    fill, ink = ns.accentWash(acc, screen.window or screen.background or win, { screen.title, screen.text, CREAM })
                end
                if sb.card then sb.card.paint(fill, 1, acc, 0.95) end
                tintText(sb.fs, ink or txt)
            else
                if sb.card then sb.card.paint(restSub, 0.90, brd, 0.60) end
                tintText(sb.fs, lbl)
            end
        end

        local customizedLayers, customizedOrder = ns.detectCustomizedLayers()
        local anyExternalCustom = #customizedOrder > 0
        local modLabels = {}
        for i = 1, #customizedOrder do
            modLabels[#modLabels + 1] = LAYER_DISPLAY_LABELS[customizedOrder[i]] or customizedOrder[i]
        end

        local shownId, changed, pendingTheme = ns.shownTheme()
        local exactWithApplied = ns.exactTheme(ns.screenPalette(), appliedFrameId())
        local externalOnlyTheme = (shownId ~= nil and anyExternalCustom and exactWithApplied ~= nil and exactWithApplied.id == shownId)
        local effectiveChanged = changed and not externalOnlyTheme

        local staged = ns.staged
        local stagedThemeId = (type(staged) == "table" and (staged.baseKind == "theme" or staged.kind == "theme"))
            and (staged.baseId or staged.id) or nil
        local isStagedMy = (type(staged) == "table" and (staged.baseKind == "mypreset" or staged.kind == "mypreset"))
        local stagedMyId = isStagedMy and (staged.baseId or staged.id) or nil
        local stagedMySlot = type(stagedMyId) == "string" and tonumber(string.match(stagedMyId, "^slot%-(%d+)$")) or nil

        local savedList = ns.readMyPresets()
        local stagedMyEntry = nil
        if isStagedMy then
            if stagedMySlot and type(savedList[stagedMySlot]) == "table" then
                stagedMyEntry = savedList[stagedMySlot]
            elseif type(staged.recipe) == "table" then
                stagedMyEntry = {
                    name = staged.baseLabel or staged.label or "My Preset",
                    recipe = staged.recipe,
                    overrides = staged.overrides,
                }
            end
        end
        local activeMyIdx, activeMyEntry = ns.readActiveMyPreset()

        for i = 1, #cards do
            local line = cards[i]
            local pending = rowPending("theme", line.id)
            local on = (shownId == line.id and not effectiveChanged and not pendingTheme and activeMyEntry == nil)
            local isStaged = (stagedThemeId == line.id)
            if on and externalOnlyTheme then
                line.name:SetText(line.baseName .. " (customized)")
            else
                line.name:SetText(line.baseName)
            end
            line.SetOn(on, pending, isStaged)
        end

        -- Update Preset Recipe card
        if recipeCard then recipeCard.paint(bg, 0.92, brd, 0.70) end
        reapplyAction = nil
        setShownSafe(recipeReapply, false)
        setShownSafe(recipeQuickSave, false)

        local focusTheme = (stagedThemeId and themeById(stagedThemeId))
            or (shownId and themeById(shownId))
            or THEMES[1]
        local hasStagedTweaks = type(staged) == "table" and (staged.palette ~= nil or staged.frame ~= nil or (type(staged.looks) == "table" and next(staged.looks) ~= nil))

        local activeEntryForRecipe = nil
        local showLiveCustomBadges = false
        local baseRec

        if stagedMyEntry then
            activeEntryForRecipe = stagedMyEntry
            baseRec = stagedMyEntry.recipe or ns.currentRecipe()
            local slotName = stagedMyEntry.name or "My Preset"
            if hasStagedTweaks then
                recipeTitle:SetText("Custom (based on " .. slotName .. ")")
                recipeDesc:SetText("Modified from " .. slotName .. ". Click any layer below to tweak or save to My Presets.")
                setShownSafe(recipeQuickSave, true)
                if quickSaveCard then quickSaveCard.paint(bnd, 0.95, acc, 0.85) end
                tintText(quickSaveFs, acc)
            else
                recipeTitle:SetText(slotName .. " Recipe")
                recipeDesc:SetText(ns.describeRecipe(baseRec, stagedMyEntry.overrides))
            end
        elseif stagedThemeId then
            baseRec = focusTheme or ns.currentRecipe()
            if hasStagedTweaks then
                recipeTitle:SetText("Custom (based on " .. (focusTheme and focusTheme.name or "Preset") .. ")")
                recipeDesc:SetText("Modified from " .. (focusTheme and focusTheme.name or "Preset") .. ". Click any layer below to tweak or save to My Presets.")
                setShownSafe(recipeQuickSave, true)
                if quickSaveCard then quickSaveCard.paint(bnd, 0.95, acc, 0.85) end
                tintText(quickSaveFs, acc)
            else
                recipeTitle:SetText((focusTheme and focusTheme.name or "Preset") .. " Recipe")
                recipeDesc:SetText(focusTheme and focusTheme.rationale or THEME_INTRO)
            end
        elseif activeMyEntry then
            activeEntryForRecipe = activeMyEntry
            showLiveCustomBadges = true
            baseRec = activeMyEntry.recipe or ns.currentRecipe()
            local slotName = activeMyEntry.name or "My Preset"
            if anyExternalCustom then
                recipeTitle:SetText(slotName .. " (customized)")
                recipeDesc:SetText("Modified in DaylightUI: " .. table.concat(modLabels, ", ") .. ".")
                local reapplyLabel = "Re-apply " .. slotName
                reapplyFs:SetText(reapplyLabel)
                recipeReapply:SetWidth(math.min(160, math.max(96, #reapplyLabel * 6 + 18)))
                if reapplyCard then reapplyCard.paint(bnd, 0.95, acc, 0.85) end
                tintText(reapplyFs, acc)
                reapplyAction = function()
                    ns.applyMyPreset(activeMyEntry, activeMyIdx)
                end
                setShownSafe(recipeReapply, true)
            else
                recipeTitle:SetText(slotName .. " Recipe")
                recipeDesc:SetText(ns.describeRecipe(baseRec, activeMyEntry.overrides))
            end
        else
            showLiveCustomBadges = true
            local isModified = (shownId ~= nil and effectiveChanged == true)
            if isModified then
                baseRec = ns.currentRecipe()
                recipeTitle:SetText("Custom (based on " .. (focusTheme and focusTheme.name or "Preset") .. ")")
                if anyExternalCustom then
                    recipeDesc:SetText("Modified in DaylightUI: " .. table.concat(modLabels, ", ") .. ".")
                else
                    recipeDesc:SetText("Modified from " .. (focusTheme and focusTheme.name or "Preset") .. ". Click any layer below to tweak or save to My Presets.")
                end
                setShownSafe(recipeQuickSave, true)
                if quickSaveCard then quickSaveCard.paint(bnd, 0.95, acc, 0.85) end
                tintText(quickSaveFs, acc)
            elseif anyExternalCustom and shownId and focusTheme then
                baseRec = focusTheme
                recipeTitle:SetText(focusTheme.name .. " (customized)")
                recipeDesc:SetText("Modified in DaylightUI: " .. table.concat(modLabels, ", ") .. ".")
                local reapplyLabel = "Re-apply " .. focusTheme.name
                reapplyFs:SetText(reapplyLabel)
                recipeReapply:SetWidth(math.min(160, math.max(96, #reapplyLabel * 6 + 18)))
                if reapplyCard then reapplyCard.paint(bnd, 0.95, acc, 0.85) end
                tintText(reapplyFs, acc)
                reapplyAction = function()
                    applyTheme(focusTheme)
                end
                setShownSafe(recipeReapply, true)
            else
                baseRec = focusTheme or ns.currentRecipe()
                recipeTitle:SetText((focusTheme and focusTheme.name or "Preset") .. " Recipe")
                recipeDesc:SetText(focusTheme and focusTheme.rationale or THEME_INTRO)
            end
        end
        tintText(recipeTitle, txt)
        tintText(recipeDesc, lbl)

        local rec = {
            palette = (type(staged) == "table" and staged.palette) or baseRec.palette,
            frame = (type(staged) == "table" and staged.frame) or baseRec.frame,
            focus = (type(staged) == "table" and type(staged.looks) == "table" and staged.looks.focus) or baseRec.focus,
            tot = (type(staged) == "table" and type(staged.looks) == "table" and staged.looks.tot) or baseRec.tot,
            party = (type(staged) == "table" and type(staged.looks) == "table" and staged.looks.party) or baseRec.party,
            raid = (type(staged) == "table" and type(staged.looks) == "table" and staged.looks.raid) or baseRec.raid,
            castbars = (type(staged) == "table" and type(staged.looks) == "table" and staged.looks.castbars) or baseRec.castbars,
            actionbars = (type(staged) == "table" and type(staged.looks) == "table" and staged.looks.actionbars) or baseRec.actionbars,
            nameplates = (type(staged) == "table" and type(staged.looks) == "table" and staged.looks.nameplates) or baseRec.nameplates,
        }
        for i = 1, #layerButtons do
            local lb = layerButtons[i]
            if lb.card then lb.card.paint(blend(win, bnd, 0.45), 0.90, brd, 0.65) end
            tintText(lb.topFs, lbl)
            tintText(lb.valFs, txt)
            local key = lb.def.key
            local layerKey = lb.def.layer
            local valText = "—"
            if key == "palette" then
                valText = partLabel("palette", rec.palette)
            elseif key == "frame" then
                valText = partLabel("frame", rec.frame)
            else
                valText = ns.categoryLookName(key, rec[key])
            end
            if layerKey then
                local isOverridden = (activeEntryForRecipe ~= nil and layerHasOverrides(activeEntryForRecipe, layerKey))
                    or (showLiveCustomBadges and customizedLayers[layerKey] == true)
                if isOverridden then
                    valText = valText .. " (customized)"
                end
            end
            lb.valFs:SetText(valText)
        end

        -- Update My Presets 2x2 slots
        if myCard then myCard.paint(bg, 0.92, brd, 0.70) end
        tintText(myTitle, txt)
        tintText(myCount, lbl)
        local used = 0
        for s = 1, MY_PRESET_SLOTS do
            local sl = mySlots[s]
            local entry = savedList[s]
            local isEditing = (editingSlot ~= nil and editingSlot.slot == s)
            local isStagedSlot = (isStagedMy and stagedMySlot == s)
            local isActiveSlot = (activeMyIdx == s and not isStagedMy and stagedThemeId == nil)
            local isPendingSlot = rowPending("mypreset", "slot-" .. s)
            if type(entry) == "table" then used = used + 1 end
            if isEditing then
                if sl.card then sl.card.paint(blend(win, acc, 0.14), 0.96, acc, 0.95) end
                if sl.editCard then sl.editCard.paint(bg, 0.98, acc, 0.90) end
                setShownSafe(sl.editBox, true)
                setShownSafe(sl.name, false)
                setShownSafe(sl.sub, false)
                setShownSafe(sl.swEdge, false)
                setShownSafe(sl.swBg, false)
                setShownSafe(sl.swBand, false)
                setShownSafe(sl.swAcc, false)
                setShownSafe(sl.delBtn, false)
                setShownSafe(sl.renBtn, false)
            elseif type(entry) == "table" then
                setShownSafe(sl.editBox, false)
                setShownSafe(sl.name, true)
                if sl.card then
                    local lit = isStagedSlot or isActiveSlot or isPendingSlot
                    sl.card.paint(
                        lit and blend(win, acc, 0.18) or blend(win, bnd, 0.35),
                        0.94,
                        lit and acc or brd,
                        lit and 0.95 or 0.65
                    )
                end
                sl.name:ClearAllPoints()
                sl.name:SetPoint("TOPLEFT", sl.btn, "TOPLEFT", 8, -7)
                sl.name:SetPoint("RIGHT", sl.btn, "RIGHT", -44, 0)
                local displayName = entry.name or ("Preset " .. s)
                if isActiveSlot and anyExternalCustom then
                    displayName = displayName .. " (customized)"
                end
                sl.name:SetText(displayName)
                tintText(sl.name, txt)

                sl.swEdge:ClearAllPoints()
                sl.swEdge:SetPoint("BOTTOMLEFT", sl.btn, "BOTTOMLEFT", 8, 8)
                local pal = type(entry.recipe) == "table" and type(ns.byId) == "table" and ns.byId[entry.recipe.palette] or nil
                paintChip(sl.swEdge, (pal and pal.border) or { 0.05, 0.05, 0.05 })
                paintChip(sl.swBg, (pal and pal.background) or bg)
                paintChip(sl.swBand, (pal and pal.band) or bnd)
                paintChip(sl.swAcc, (pal and pal.c2) or acc)
                setShownSafe(sl.swEdge, true)
                setShownSafe(sl.swBg, true)
                setShownSafe(sl.swBand, true)
                setShownSafe(sl.swAcc, true)

                sl.sub:ClearAllPoints()
                sl.sub:SetPoint("LEFT", sl.swEdge, "RIGHT", 6, 0)
                sl.sub:SetPoint("RIGHT", sl.btn, "RIGHT", -6, 0)
                local subText = isPendingSlot and "Pending..."
                    or partLabel("frame", type(entry.recipe) == "table" and entry.recipe.frame or nil)
                sl.sub:SetText(subText)
                tintText(sl.sub, lbl)
                setShownSafe(sl.sub, true)
                setShownSafe(sl.delBtn, true)
                setShownSafe(sl.renBtn, true)
            else
                setShownSafe(sl.editBox, false)
                setShownSafe(sl.name, true)
                if sl.card then sl.card.paint(blend(win, bnd, 0.16), 0.72, brd, 0.50) end
                sl.name:ClearAllPoints()
                sl.name:SetPoint("CENTER", sl.btn, "CENTER", 0, 0)
                sl.name:SetText("+ Save Current")
                tintText(sl.name, lbl)
                setShownSafe(sl.sub, false)
                setShownSafe(sl.swEdge, false)
                setShownSafe(sl.swBg, false)
                setShownSafe(sl.swBand, false)
                setShownSafe(sl.swAcc, false)
                setShownSafe(sl.delBtn, false)
                setShownSafe(sl.renBtn, false)
            end
        end
        myCount:SetText(tostring(used) .. " / " .. tostring(MY_PRESET_SLOTS) .. " slots")

        layout()
    end

    hookSize(row, function()
        if type(row.UpdateLooks) == "function" then row.UpdateLooks() end
    end)
    row.UpdateLooks()
    presetsSubTabRefresh = function()
        if type(row.UpdateLooks) == "function" then row.UpdateLooks() end
    end
    refreshers[#refreshers + 1] = function()
        if type(row.UpdateLooks) == "function" then row.UpdateLooks() end
    end
end

function ns.themesPage()
    return {
        id = "themes",
        label = "Presets",
        desc = THEME_INTRO,
        groups = {
            {
                tab = "Presets",
                label = "Presets",
                wide = true,
                items = {
                    {
                        type = "custom",
                        label = "Presets",
                        hidden = hiddenStyles,
                        build = buildPresetsPage,
                        update = function(row)
                            if type(row.UpdateLooks) == "function" then row.UpdateLooks() end
                        end,
                        height = function()
                            local count = 0
                            for i = 1, #THEMES do
                                if (THEMES[i].category or "core") == activePresetsSubTab then count = count + 1 end
                            end
                            local cols = activePresetsSubTab == "novelty" and 4 or 6
                            local rows = math.max(2, math.ceil(count / cols))
                            return PRESET_SUBTAB_H + 12 + rows * (PRESET_GRID_CARD_H + CARD_GAP_Y) + 8 + PRESET_FOOTER_H + 16
                        end,
                    },
                },
            },
        },
    }
end

-- Issue #42: Looks Tab — Single-row 7 sub-tabs + bidirectional Preview Deck sync + dynamic Match labels.
local SUBTAB_H = 24
local LOOK_OPTION_H = 62

local function buildLooksTabPage(row)
    if row.made or type(CreateFrame) ~= "function" then return end
    row.made = true
    row.lines = {}
    local blend = type(ns.blendColor) == "function" and ns.blendColor or function(a) return a end

    -- Single-row 7 sub-tabs
    local subButtons = {}
    for i = 1, #LOOK_CATEGORIES do
        local cat = LOOK_CATEGORIES[i]
        local b = CreateFrame("Button", nil, row)
        b:SetHeight(SUBTAB_H)
        local c = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(b) or nil
        local fs = uiFont(b, 11, CREAM)
        fs:SetPoint("CENTER", b, "CENTER", 0, 0)
        fs:SetText(cat.short)
        b:SetScript("OnClick", function()
            ns.setLooksSubTab(cat.key, false)
        end)
        if cat.tooltip then
            b:SetScript("OnEnter", function() showTooltip(b, cat.tooltip) end)
            b:SetScript("OnLeave", hideTooltip)
        end
        subButtons[#subButtons + 1] = { cat = cat, btn = b, card = c, fs = fs }
    end

    -- Build option cards for all 7 categories
    local catCards = {}
    local function addOptionCard(catKey, opt)
        local hold = CreateFrame("Button", nil, row)
        hold:SetHeight(LOOK_OPTION_H)
        local card = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(hold) or nil
        local icon = (catKey == "player_target" and ICONS[opt.id]) and drawIcon(hold, ICONS[opt.id]) or nil
        local nameFs = uiFont(hold, 12, CREAM)
        nameFs:SetText(opt.name)
        if type(nameFs.SetWordWrap) == "function" then nameFs:SetWordWrap(false) end

        local matchFs = uiFont(hold, 10, ON_INK)
        matchFs:SetText("")
        setShownSafe(matchFs, false)

        local descFs = uiFont(hold, 10, DIM)
        descFs:SetText(opt.desc or "")
        if type(descFs.SetWordWrap) == "function" then descFs:SetWordWrap(true) end

        local badge = CreateFrame("Frame", nil, hold)
        badge:SetHeight(16)
        local badgeCard = type(ns.makeRoundCard) == "function" and ns.makeRoundCard(badge) or nil
        local badgeFs = uiFont(badge, 9, AMBER_INK)
        badgeFs:SetPoint("CENTER", badge, "CENTER", 0, 0)
        setShownSafe(badge, false)
        local check = drawCheck(hold)

        local onText = uiFont(hold, 10, ON_INK)
        onText:SetText("")
        setShownSafe(onText, false)
        local keyFs = uiFont(hold, 10, DIM)
        keyFs:SetText(opt.id)
        setShownSafe(keyFs, false)

        local line = {
            id = opt.id, kind = (catKey == "player_target") and "frame" or "look",
            catKey = catKey, isMatch = opt.isMatch == true,
            name = nameFs, baseName = opt.name, desc = descFs, matchFs = matchFs,
            button = hold, card = card, icon = icon, key = keyFs, onText = onText,
            badge = badge, badgeCard = badgeCard, badgeFs = badgeFs, check = check,
            rowH = LOOK_OPTION_H,
        }

        local function paint()
            local win, _, bnd, _, brd, acc, txt, lbl = activeSurface()
            local screenId = type(ns.screenPalette) == "function" and ns.screenPalette() or nil
            local screen = type(screenId) == "string" and type(ns.byId) == "table" and ns.byId[screenId] or nil
            local rest = blend(win, bnd, 0.28)
            local hover = blend(win, bnd, 0.52)
            local fill, edge, fa, ea = rest, brd, 0.90, 0.55
            local light = nil
            if line.markStaged or line.markOn or line.markPending then
                local inks = {}
                if screen and screen.title then inks[#inks + 1] = screen.title end
                if screen and screen.text then inks[#inks + 1] = screen.text end
                inks[#inks + 1] = CREAM
                if screen and type(ns.accentWash) == "function" then
                    fill, light = ns.accentWash(acc, screen.window or screen.background or win, inks)
                else
                    fill, light = ROW_PICK, CREAM
                end
                edge = acc
                fa, ea = 1, line.markStaged and 1.0 or 0.95
            elseif line.hover then
                fill, edge, fa, ea = hover, blend(brd, acc, 0.55), 0.94, 0.85
            end
            line.washColor = fill
            line.ink = light
            if card then card.paint(fill, fa, edge, ea) end
            tintText(nameFs, light or txt)
            tintText(descFs, light or lbl)
            tintText(matchFs, light or acc)
            setShownSafe(badge, false)
            setShownSafe(check, false)
            setShownSafe(onText, false)
            if line.markPending then
                onText:SetText("PENDING")
                tintText(onText, light or acc)
                setShownSafe(onText, true)
            elseif line.markStaged then
                badgeFs:SetText("PREVIEW")
                badge:SetWidth(52)
                if badgeCard then badgeCard.paint(AMBER_BG, 1, AMBER_BG, 1) end
                tintText(badgeFs, AMBER_INK)
                setShownSafe(badge, true)
            elseif line.markOn then
                badgeFs:SetText("APPLIED")
                badge:SetWidth(50)
                if badgeCard then badgeCard.paint(acc, 1, acc, 1) end
                tintText(badgeFs, AMBER_INK)
                setShownSafe(badge, true)
                local ck = light or acc
                if type(check.SetVertexColor) == "function" then
                    check:SetVertexColor(ck[1], ck[2], ck[3], 1)
                end
                setShownSafe(check, true)
            end
        end

        function line.SetOn(on, pending, staged)
            line.markOn = on and true or false
            line.markPending = pending and true or false
            line.markStaged = staged and true or false
            paint()
        end
        function line.SetHover(on)
            line.hover = on and true or false
            paint()
        end

        hold:SetScript("OnClick", function()
            ns.setLooksOpen(true)
            if catKey == "player_target" then
                local live = wornFrame() == opt.id
                if type(ns.stagePick) == "function" then
                    ns.stagePick("frame", opt.id, function() applyFrame(opt.id) end, live, opt.name)
                else
                    applyFrame(opt.id)
                end
            else
                local live = ns.readLookPick(catKey) == opt.id
                if type(ns.stagePick) == "function" then
                    ns.stagePick("look", opt.id, function() ns.applyCategoryLook(catKey, opt.id) end, live, opt.name, nil, catKey)
                else
                    ns.applyCategoryLook(catKey, opt.id)
                end
            end
            refreshLooks()
        end)
        hold:SetScript("OnEnter", function() line.SetHover(true) end)
        hold:SetScript("OnLeave", function() line.SetHover(false) end)

        row.lines[#row.lines + 1] = line
        catCards[catKey] = catCards[catKey] or {}
        catCards[catKey][#catCards[catKey] + 1] = line
    end

    for i = 1, #FRAMES do addOptionCard("player_target", FRAMES[i]) end
    for i = 2, #LOOK_CATEGORIES do
        local ck = LOOK_CATEGORIES[i].key
        local opts = EXTRA_LOOKS[ck] or {}
        for j = 1, #opts do addOptionCard(ck, opts[j]) end
    end

    local combatNote = uiFont(row, 11, ON_INK)
    combatNote:SetText("Applies when combat ends.")
    setShownSafe(combatNote, false)

    local npModuleNote = uiFont(row, 10, DIM)
    npModuleNote:SetText("DaylightUI Nameplates module is not loaded or enabled — nameplate writes are skipped safely.")
    if type(npModuleNote.SetWordWrap) == "function" then npModuleNote:SetWordWrap(true) end
    setShownSafe(npModuleNote, false)
    row.npModuleNote = npModuleNote

    local function layout()
        local w = type(row.GetWidth) == "function" and row:GetWidth() or 0
        if type(w) ~= "number" or w < 240 then w = 760 end
        -- Single-row 8 sub-tabs fit comfortably across ~760px
        local gap = 4
        local totalGap = gap * (#subButtons - 1)
        local avail = w - 8 - totalGap
        local weights = { 1.38, 0.80, 0.62, 0.78, 0.72, 1.05, 1.15, 1.18 }
        local sumW = 0
        for i = 1, #weights do sumW = sumW + weights[i] end
        local sx = 4
        for i = 1, #subButtons do
            local sb = subButtons[i]
            local bw = math.floor(avail * ((weights[i] or 1) / sumW))
            sb.btn:ClearAllPoints()
            sb.btn:SetPoint("TOPLEFT", row, "TOPLEFT", sx, -4)
            sb.btn:SetWidth(bw)
            sx = sx + bw + gap
        end

        local showNpNote = (activeLooksSubTab == "nameplates" and not nameplatesModuleLoaded())
        setShownSafe(npModuleNote, showNpNote)
        local topY = SUBTAB_H + 14
        if showNpNote then
            npModuleNote:ClearAllPoints()
            npModuleNote:SetPoint("TOPLEFT", row, "TOPLEFT", 6, -(SUBTAB_H + 10))
            npModuleNote:SetWidth(math.max(200, w - 12))
            topY = SUBTAB_H + 30
        end

        local activeList = catCards[activeLooksSubTab] or {}
        local use3Cols = (#activeList >= 9)
        local cols = (use3Cols and w >= 600) and 3 or (w >= 520 and 2 or 1)
        local cardW = math.floor((w - 8 - (cols - 1) * CARD_GAP_X) / cols)
        local shownCount = 0
        for ck, list in pairs(catCards) do
            local vis = (ck == activeLooksSubTab)
            for i = 1, #list do
                local s = list[i]
                setShownSafe(s.button, vis)
                if vis then
                    local idx = i - 1
                    local r = math.floor(idx / cols)
                    local c = idx - r * cols
                    local x = 4 + c * (cardW + CARD_GAP_X)
                    local y = topY + r * (LOOK_OPTION_H + CARD_GAP_Y)
                    s.button:ClearAllPoints()
                    s.button:SetPoint("TOPLEFT", row, "TOPLEFT", x, -y)
                    s.button:SetWidth(cardW)
                    if s.icon then
                        s.icon:ClearAllPoints()
                        s.icon:SetPoint("TOPLEFT", s.button, "TOPLEFT", 10, -8)
                        s.name:ClearAllPoints()
                        s.name:SetPoint("LEFT", s.icon, "RIGHT", 8, 0)
                    else
                        s.name:ClearAllPoints()
                        s.name:SetPoint("TOPLEFT", s.button, "TOPLEFT", 10, -8)
                    end
                    s.matchFs:ClearAllPoints()
                    s.matchFs:SetPoint("LEFT", s.name, "RIGHT", 8, 0)
                    s.badge:ClearAllPoints()
                    s.badge:SetPoint("TOPRIGHT", s.button, "TOPRIGHT", -8, -7)
                    s.check:ClearAllPoints()
                    s.check:SetPoint("RIGHT", s.badge, "LEFT", -3, 0)
                    s.desc:ClearAllPoints()
                    s.desc:SetPoint("TOPLEFT", s.button, "TOPLEFT", 10, -28)
                    s.desc:SetWidth(math.max(100, cardW - 20))
                    shownCount = shownCount + 1
                end
            end
        end
        local rows = math.max(1, math.ceil(shownCount / cols))
        combatNote:ClearAllPoints()
        combatNote:SetPoint("TOPLEFT", row, "TOPLEFT", 6, -(topY + rows * (LOOK_OPTION_H + CARD_GAP_Y) + 4))
    end

    function row.UpdateLooks()
        local win, _, bnd, _, brd, acc, txt, lbl = activeSurface()
        setShownSafe(combatNote, type(looksPending) == "table")
        tintText(npModuleNote, lbl)
        for i = 1, #subButtons do
            local sb = subButtons[i]
            local active = sb.cat.key == activeLooksSubTab
            if sb.card then
                sb.card.paint(
                    active and blend(win, acc, 0.18) or blend(win, bnd, 0.24),
                    0.92,
                    active and acc or brd,
                    active and 0.95 or 0.55
                )
            end
            tintText(sb.fs, active and acc or txt)
        end

        local customizedLayers = ns.detectCustomizedLayers()
        local staged = ns.staged
        local stagedTheme = (type(staged) == "table" and (staged.baseKind == "theme" or staged.kind == "theme"))
            and themeById(staged.baseId or staged.id) or nil
        local stagedRec = (type(staged) == "table" and (staged.baseKind == "mypreset" or staged.kind == "mypreset") and type(staged.recipe) == "table")
            and staged.recipe or nil
        local stagedPT = (type(staged) == "table" and staged.frame)
            or (type(staged) == "table" and staged.kind == "frame" and staged.id)
            or (stagedTheme and stagedTheme.frame)
            or (stagedRec and stagedRec.frame)
        local activePT = stagedPT or appliedFrameId() or "daylight_standard"
        local activePTName = partLabel("frame", activePT)

        for ck, list in pairs(catCards) do
            local activeId = (ck == "player_target") and appliedFrameId() or ns.readLookPick(ck)
            local stagedForCat = nil
            if ck == "player_target" then
                stagedForCat = stagedPT
            elseif type(staged) == "table" then
                stagedForCat = (type(staged.looks) == "table" and staged.looks[ck])
                    or (staged.kind == "look" and staged.catKey == ck and staged.id)
                    or (stagedTheme and stagedTheme[ck])
                    or (stagedRec and stagedRec[ck])
            end
            for i = 1, #list do
                local line = list[i]
                local isStaged = (stagedForCat ~= nil and stagedForCat == line.id)
                local isOn = (activeId == line.id)
                if isOn and customizedLayers[ck] == true then
                    line.name:SetText(line.baseName .. " (customized)")
                else
                    line.name:SetText(line.baseName)
                end
                if line.isMatch then
                    line.matchFs:SetText("Currently: " .. activePTName)
                    setShownSafe(line.matchFs, true)
                else
                    setShownSafe(line.matchFs, false)
                end
                line.SetOn(isOn, rowPending(line.kind, line.id, line.catKey), isStaged)
            end
        end
        layout()
    end

    looksSubTabRefresh = function()
        if type(row.UpdateLooks) == "function" then row.UpdateLooks() end
    end
    hookSize(row, looksSubTabRefresh)
    row.UpdateLooks()
    refreshers[#refreshers + 1] = looksSubTabRefresh
end

function ns.looksPage()
    return {
        id = "looks",
        label = "Looks",
        desc = LOOKS_INTRO,
        groups = {
            {
                tab = "Looks",
                label = "Looks",
                wide = true,
                items = {
                    {
                        type = "custom",
                        label = "Looks",
                        hidden = hiddenStyles,
                        build = buildLooksTabPage,
                        update = function(row)
                            if type(row.UpdateLooks) == "function" then row.UpdateLooks() end
                        end,
                        height = function()
                            local maxRows = 1
                            local function countRows(n)
                                local cols = (n >= 9) and 3 or 2
                                local r = math.ceil(n / cols)
                                if r > maxRows then maxRows = r end
                            end
                            countRows(#FRAMES)
                            for _, list in pairs(EXTRA_LOOKS) do
                                countRows(#list)
                            end
                            return SUBTAB_H + 14 + maxRows * (LOOK_OPTION_H + CARD_GAP_Y) + 20
                        end,
                    },
                },
            },
        },
    }
end

-- 0.4.2 and earlier wrote look.style = "Looks:<frame>". Once, a leftover one
-- goes back to daylight, and a saved frame name that was retired takes the
-- look that replaced it. The standalone Looks add-on owns its own Looks:
-- styles, so with it loaded the style is left alone. When Daylight can't be
-- read yet, nothing is marked done and the next login tries again.
function ns.migrateFrames()
    local account = type(ns.accountTable) == "function" and ns.accountTable() or nil
    local char = type(ns.charTable) == "function" and ns.charTable() or nil
    local slots = { account, char }
    for i = 1, 2 do
        local slot = slots[i]
        if type(slot) == "table" then
            if type(slot.frame) == "string" then slot.frame = resolveFrame(slot.frame) or slot.frame end
            slot.glow = nil
            if type(slot.looks) == "table" then slot.looks.frame = nil end
        end
    end
    local d = DaylightUI
    if type(d) == "table" and type(d.Get) == "function" and type(d.Set) == "function" then
        local stored = select(1, readSetting("Palettes", "frame"))
        local fixed = type(stored) == "string" and resolveFrame(stored) or nil
        if fixed and fixed ~= stored then
            ns.writingLooks = true
            pcall(d.Set, d, "Palettes", "frame", fixed)
            ns.writingLooks = false
        end
    end
    if type(account) ~= "table" or account.framesMigrated == true then return end
    if looksAddonLoaded() then return end
    local style, readable = readSetting("UnitFrames", "look.style")
    if not readable or style == nil then return end
    local prefix = "Looks:"
    if type(style) == "string" and string.sub(style, 1, #prefix) == prefix then
        if not pcall(d.Set, d, "UnitFrames", "look.style", "daylight") then return end
    end
    account.framesMigrated = true
end

function ns.noteLooksAddon()
    if ns.looksBothSaid or not looksAddonLoaded() then return end
    ns.looksBothSaid = true
    ns.looksShared = true
    say(BOTH)
end

function ns.bootLooks()
    local api = apiOf()
    if type(api) ~= "table" or api.major ~= 1 or type(api.minor) ~= "number" or api.minor < 7 then
        return
    end
    if api.minor < 9 then
        ns.looksReady = false
        ns.looksGuard = NEED_STYLES
        say(NEED_STYLES)
        return
    end
    ns.looksGuard = nil
    view = type(api.For) == "function" and api.For("Looks") or nil
    if looksAddonLoaded() then
        ns.looksReady = true
        ns.noteLooksAddon()
        return
    end
    ns.looksReady = true
end

if type(SlashCmdList) == "table" then
    SLASH_LOOKS1 = "/looks"
    SlashCmdList.LOOKS = function(msg)
        if not pcall(ns.looksSlash, msg) then
            say("Looks: something went wrong, and no style was changed.")
        end
    end
end
