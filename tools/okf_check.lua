-- CSDM + OKF v0.3 knowledge bundle validator for odd-brew/daylight-palettes.
-- Runs under plain Lua 5.1 (matching .github/workflows/checks.yml).
-- Verifies:
--   1. Every Markdown file under knowledge/ has valid OKF YAML frontmatter (type, title).
--   2. Every CSDM relationship path (x-depends-on-tech-services, x-supports-offerings,
--      x-governed-by, x-realizes-capabilities, x-delivered-by-app-service) resolves
--      to an existing file under knowledge/.
--   3. No broken internal relative Markdown links or [[wikilinks]].
--   4. Numeric threshold parity between knowledge/foundation/colour-contract.md
--      and active assertions in tools/palettes_check.lua.
--   5. CI inventory parity between knowledge/foundation/ and PalettesColors.lua /
--      PalettesLooks.lua (palette counts, 8 Looks categories, Core/Novelty presets).
--   6. Root AGENTS.md presence and routing links to knowledge/index.md and
--      knowledge/foundation/boundaries.md.

local failures = {}

local function fail(msg)
    failures[#failures + 1] = msg
end

local function readAll(path)
    local f = io.open(path, "r")
    if not f then return nil end
    local text = f:read("*a")
    f:close()
    return text
end

local function fileExists(path)
    local f = io.open(path, "r")
    if f then
        f:close()
        return true
    end
    return false
end

local function trim(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function unquote(s)
    s = trim(s)
    local q = s:sub(1, 1)
    if (q == '"' or q == "'") and s:sub(-1) == q and #s >= 2 then
        return s:sub(2, -2)
    end
    return s
end

local function parseValue(raw)
    raw = trim(raw)
    if raw:sub(1, 1) == "[" and raw:sub(-1) == "]" then
        local inner = trim(raw:sub(2, -2))
        local list = {}
        if inner ~= "" then
            for item in (inner .. ","):gmatch("([^,]+),") do
                item = unquote(item)
                if item ~= "" then
                    list[#list + 1] = item
                end
            end
        end
        return list
    end
    return unquote(raw)
end

local function dirname(path)
    return path:match("^(.*)/[^/]+$") or "."
end

local function normalizePath(path)
    local parts = {}
    for seg in path:gmatch("[^/]+") do
        if seg == ".." then
            if #parts > 0 then
                table.remove(parts)
            end
        elseif seg ~= "." and seg ~= "" then
            parts[#parts + 1] = seg
        end
    end
    return table.concat(parts, "/")
end

local function resolveRelative(baseFile, target)
    if target:sub(1, 1) == "/" then
        return normalizePath(target:sub(2))
    end
    return normalizePath(dirname(baseFile) .. "/" .. target)
end

local function parseFrontmatter(text)
    if not text or not text:match("^%-%-%-\r?\n") then
        return nil, "missing opening --- frontmatter delimiter"
    end
    local fmBlock, rest = text:match("^%-%-%-\r?\n(.-)\r?\n%-%-%-\r?\n?(.*)$")
    if not fmBlock then
        return nil, "missing closing --- frontmatter delimiter"
    end

    local meta = {}
    local nestedKey = nil
    for line in (fmBlock .. "\n"):gmatch("(.-)\r?\n") do
        if not line:match("^%s*$") and not line:match("^%s*#") then
            local indent, k, v = line:match("^(%s*)([%w_%-]+)%s*:%s*(.*)$")
            if not k then
                return nil, "invalid YAML line in frontmatter: " .. line
            end
            if #indent == 0 then
                v = trim(v)
                if v == "" then
                    meta[k] = {}
                    nestedKey = k
                else
                    meta[k] = parseValue(v)
                    nestedKey = nil
                end
            else
                if not nestedKey or type(meta[nestedKey]) ~= "table" then
                    return nil, "unexpected indented YAML key: " .. k
                end
                meta[nestedKey][k] = parseValue(v)
            end
        end
    end

    return meta, nil, rest
end

local function stripCode(body)
    local out = {}
    local inFence = false
    for line in (body .. "\n"):gmatch("(.-)\r?\n") do
        if line:match("^%s*```") then
            inFence = not inFence
        elseif not inFence then
            out[#out + 1] = line:gsub("`[^`]*`", "")
        end
    end
    return table.concat(out, "\n")
end

-- 1. Discover all Markdown files under knowledge/
local files = {}
local pipe = io.popen("find knowledge -type f -name '*.md' | sort")
if not pipe then
    fail("could not list knowledge/**/*.md files")
else
    for line in pipe:lines() do
        line = trim(line)
        if line ~= "" then
            files[#files + 1] = line
        end
    end
    pipe:close()
end

if #files == 0 then
    fail("no Markdown files found under knowledge/")
end

local requiredFiles = {
    "knowledge/index.md",
    "knowledge/log.md",
    "knowledge/WIKI_WORKFLOW.md",
    "knowledge/foundation/boundaries.md",
    "knowledge/foundation/colour-contract.md",
    "knowledge/foundation/looks-and-presets-contract.md",
    "knowledge/design/capabilities.md",
    "knowledge/services/palettes-business-service.md",
    "knowledge/services/palettes-app-service.md",
    "knowledge/services/daylightui-tech-service.md",
    "knowledge/catalog/ci-inventory.md",
}

for _, req in ipairs(requiredFiles) do
    if not fileExists(req) then
        fail("missing required CSDM/OKF file: " .. req)
    end
end

-- 2. Validate frontmatter, CSDM relationship links, and internal links
local csdmRefFields = {
    "x-depends-on-tech-services",
    "x-supports-offerings",
    "x-governed-by",
    "x-realizes-capabilities",
    "x-delivered-by-app-service",
}

local metas = {}
local bodies = {}
local linkCount = 0
local csdmLinkCount = 0

for _, path in ipairs(files) do
    local text = readAll(path)
    if not text then
        fail("could not read " .. path)
    else
        local meta, err, body = parseFrontmatter(text)
        if not meta then
            fail(path .. ": " .. tostring(err))
        else
            metas[path] = meta
            bodies[path] = body or ""
            if type(meta.type) ~= "string" or meta.type == "" then
                fail(path .. ": frontmatter missing required 'type' field")
            end
            if type(meta.title) ~= "string" or meta.title == "" then
                fail(path .. ": frontmatter missing required 'title' field")
            end

            -- Validate CSDM relationship references resolve to files under knowledge/
            for _, field in ipairs(csdmRefFields) do
                local val = meta[field]
                if val ~= nil then
                    local refs = (type(val) == "table") and val or { val }
                    for _, ref in ipairs(refs) do
                        if type(ref) ~= "string" or ref == "" then
                            fail(path .. ": invalid empty CSDM reference in '" .. field .. "'")
                        else
                            csdmLinkCount = csdmLinkCount + 1
                            local resolved = normalizePath("knowledge/" .. ref)
                            if not fileExists(resolved) then
                                fail(path .. ": broken CSDM reference '" .. field .. ": " .. ref .. "' (expected '" .. resolved .. "')")
                            end
                        end
                    end
                end
            end

            local cleanBody = stripCode(body or "")

            -- Check standard Markdown relative links: [label](target)
            for target in cleanBody:gmatch("%[[^%]]-%]%(([^%)]+)%)") do
                target = trim(target)
                local bare = target:match("^([^#%s]+)")
                if bare
                    and not bare:match("^https?://")
                    and not bare:match("^mailto:")
                    and bare ~= ""
                then
                    linkCount = linkCount + 1
                    local resolved = resolveRelative(path, bare)
                    if not fileExists(resolved) then
                        fail(path .. ": broken relative link '" .. target .. "' (resolved to '" .. resolved .. "')")
                    end
                end
            end

            -- Check [[wikilinks]]
            for raw in cleanBody:gmatch("%[%[([^%]]+)%]%]") do
                local target = trim(raw:match("^([^|#]+)") or "")
                if target ~= "" then
                    linkCount = linkCount + 1
                    local candidates = {
                        resolveRelative(path, target),
                        resolveRelative(path, target .. ".md"),
                        normalizePath("knowledge/" .. target),
                        normalizePath("knowledge/" .. target .. ".md"),
                    }
                    local found = false
                    for _, cand in ipairs(candidates) do
                        if fileExists(cand) then
                            found = true
                            break
                        end
                    end
                    if not found then
                        fail(path .. ": broken wikilink '[[" .. raw .. "]]'")
                    end
                end
            end
        end
    end
end

-- 3. Verify numeric threshold parity between colour-contract.md and tools/palettes_check.lua
local colourPath = "knowledge/foundation/colour-contract.md"
local colourMeta = metas[colourPath]
local checkLua = readAll("tools/palettes_check.lua")

if not checkLua then
    fail("missing tools/palettes_check.lua for threshold parity check")
elseif type(colourMeta) ~= "table" or type(colourMeta["x-constraints"]) ~= "table" then
    fail(colourPath .. ": missing x-constraints frontmatter block")
else
    local c = colourMeta["x-constraints"]

    local function numConstraint(key)
        local n = tonumber(c[key])
        if not n then
            fail(colourPath .. ": x-constraints." .. key .. " must be a number")
        end
        return n
    end

    local maxL = numConstraint("max_lightness_lstar")
    local minTextBg = numConstraint("min_contrast_text_bg")
    local minSurface = numConstraint("min_contrast_surface_text")
    local minAccent = numConstraint("min_contrast_accent_off")

    local luaMaxL = tonumber(checkLua:match("lightSpec%.l%s*~=%s*(%d+%.?%d*)"))
    local luaTextBg = tonumber(checkLua:match("ns%.ratio%(p%.text,%s*p%.background%)%s*<%s*(%d+%.?%d*)"))
    local luaSurface = tonumber(checkLua:match("ipairs%(%{%s*p%.title,%s*p%.text,%s*p%.label%s*%}%)%s*do%s*if%s*ns%.ratio%(ink,%s*p%.background%)%s*<%s*(%d+%.?%d*)"))
    local luaAccent = tonumber(checkLua:match("ipairs%(%{%s*p%.c2,%s*p%.off%s*%}%)%s*do%s*if%s*ns%.ratio%(ink,%s*p%.background%)%s*<%s*(%d+%.?%d*)"))

    if maxL and luaMaxL ~= maxL then
        fail("threshold drift: max_lightness_lstar is " .. tostring(maxL) .. " in colour-contract.md vs " .. tostring(luaMaxL) .. " in tools/palettes_check.lua")
    end
    if minTextBg and luaTextBg ~= minTextBg then
        fail("threshold drift: min_contrast_text_bg is " .. tostring(minTextBg) .. " in colour-contract.md vs " .. tostring(luaTextBg) .. " in tools/palettes_check.lua")
    end
    if minSurface and luaSurface ~= minSurface then
        fail("threshold drift: min_contrast_surface_text is " .. tostring(minSurface) .. " in colour-contract.md vs " .. tostring(luaSurface) .. " in tools/palettes_check.lua")
    end
    if minAccent and luaAccent ~= minAccent then
        fail("threshold drift: min_contrast_accent_off is " .. tostring(minAccent) .. " in colour-contract.md vs " .. tostring(luaAccent) .. " in tools/palettes_check.lua")
    end
end

-- 4. Verify CI inventory parity against PalettesColors.lua and PalettesLooks.lua
local colorsChunk, colorsErr = loadfile("Palettes/PalettesColors.lua")
local paletteCount = 0
if not colorsChunk then
    fail("could not load Palettes/PalettesColors.lua: " .. tostring(colorsErr))
else
    local ns = {}
    setfenv(colorsChunk, {
        math = math, string = string, table = table,
        pairs = pairs, ipairs = ipairs, type = type, tonumber = tonumber,
    })
    local ok, runErr = pcall(colorsChunk, "Palettes", ns)
    if not ok then
        fail("error running Palettes/PalettesColors.lua: " .. tostring(runErr))
    else
        local darkN = ns.groups and ns.groups[1] and #ns.groups[1].ids or 0
        local classN = ns.groups and ns.groups[2] and #ns.groups[2].ids or 0
        local realmN = ns.groups and ns.groups[3] and #ns.groups[3].ids or 0
        paletteCount = darkN + classN + realmN

        local cb = bodies[colourPath] or ""
        local docTotal = tonumber(cb:match("%*%*(%d+) dark palettes%*%*"))
        local docDark = tonumber(cb:match("`dark` %(`Dark`%): (%d+) palettes"))
        local docClass = tonumber(cb:match("`class` %(`Class themes`%): (%d+) palettes"))
        local docRealm = tonumber(cb:match("`realm` %(`Realm themes`%): (%d+) palettes"))

        if docTotal ~= paletteCount then
            fail("inventory drift: colour-contract.md states " .. tostring(docTotal) .. " dark palettes vs " .. tostring(paletteCount) .. " in PalettesColors.lua")
        end
        if docDark ~= darkN then
            fail("inventory drift: colour-contract.md dark count is " .. tostring(docDark) .. " vs " .. tostring(darkN) .. " in PalettesColors.lua")
        end
        if docClass ~= classN then
            fail("inventory drift: colour-contract.md class count is " .. tostring(docClass) .. " vs " .. tostring(classN) .. " in PalettesColors.lua")
        end
        if docRealm ~= realmN then
            fail("inventory drift: colour-contract.md realm count is " .. tostring(docRealm) .. " vs " .. tostring(realmN) .. " in PalettesColors.lua")
        end
    end
end

local looksPath = "knowledge/foundation/looks-and-presets-contract.md"
local looksLua = readAll("Palettes/PalettesLooks.lua")
local presetCount = 0
if not looksLua then
    fail("missing Palettes/PalettesLooks.lua for inventory parity check")
else
    local lb = bodies[looksPath] or ""
    local expectedCategories = {
        "player_target", "focus", "tot", "party", "raid", "castbars", "actionbars", "nameplates",
    }
    for _, cat in ipairs(expectedCategories) do
        if not looksLua:find('{ key = "' .. cat .. '"', 1, true) then
            fail("inventory drift: Looks category '" .. cat .. "' missing from PalettesLooks.lua")
        end
        if not lb:find("`" .. cat .. "`", 1, true) then
            fail("inventory drift: Looks category '" .. cat .. "' missing from " .. looksPath)
        end
    end

    local _, totalPresets = looksLua:gsub("rationale%s*=", "")
    local _, noveltyPresets = looksLua:gsub('category%s*=%s*"novelty"', "")
    local corePresets = totalPresets - noveltyPresets
    presetCount = totalPresets

    local docTotalPresets = tonumber(lb:match("(%d+) total presets"))
    local docCorePresets = tonumber(lb:match("`\"core\"`, (%d+) presets"))
    local docNoveltyPresets = tonumber(lb:match("`category = \"novelty\"`, (%d+) presets"))

    if docTotalPresets ~= totalPresets then
        fail("inventory drift: looks-and-presets-contract.md states " .. tostring(docTotalPresets) .. " total presets vs " .. tostring(totalPresets) .. " in PalettesLooks.lua")
    end
    if docCorePresets ~= corePresets then
        fail("inventory drift: looks-and-presets-contract.md Core count is " .. tostring(docCorePresets) .. " vs " .. tostring(corePresets) .. " in PalettesLooks.lua")
    end
    if docNoveltyPresets ~= noveltyPresets then
        fail("inventory drift: looks-and-presets-contract.md Novelty count is " .. tostring(docNoveltyPresets) .. " vs " .. tostring(noveltyPresets) .. " in PalettesLooks.lua")
    end
end

-- 5. Verify root AGENTS.md presence and routing links
local agentsText = readAll("AGENTS.md")
if not agentsText then
    fail("missing root AGENTS.md pointer")
else
    if not agentsText:find("knowledge/index.md", 1, true) then
        fail("AGENTS.md missing routing link to knowledge/index.md")
    end
    if not agentsText:find("knowledge/foundation/boundaries.md", 1, true) then
        fail("AGENTS.md missing routing link to knowledge/foundation/boundaries.md")
    end
end

if #failures > 0 then
    for i = 1, #failures do
        io.stderr:write("FAIL: " .. failures[i] .. "\n")
    end
    os.exit(1)
end

print(string.format(
    "CSDM + OKF check passed: %d knowledge files, %d CSDM refs, %d internal links, 4/4 colour thresholds, %d palettes, 8 Looks categories, %d presets, and AGENTS.md verified.",
    #files, csdmLinkCount, linkCount, paletteCount, presetCount
))
