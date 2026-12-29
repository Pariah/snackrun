-- Snackrun's look: the Ledger theme from Xlibris in its own accent, poison green #9EDB52 (set in the TOC), used only on
-- the logo, section numbers, focus, active and changed values. Here: money, item quality and "2m ago".
-- Media/ holds Tabler outline icons (MIT) rasterised to white TGAs and the vial logo.
local ADDON, SR = ...

local T = Xlibris.Theme(ADDON)
SR.Theme = T
T.VIAL, T.VIAL_BIG = T.LOGO, T.LOGO_BIG

local C = T.C
C.menu = C.sidebar
C.amber, C.amberLine = T.Hex("E8B86A"), T.Hex("E8B86A", 0.40)
C.gold, C.silver, C.copper = T.Hex("E8C35A"), T.Hex("BFC3CC"), T.Hex("D08A52")

--------------------------------------------------------------------------------
-- Money: "14g 20s 5c" in gold / silver / copper, zero parts left out. nil -> nil.
--------------------------------------------------------------------------------
function T.Money(copper)
    if not copper then return nil end
    copper = math.floor(copper + 0.5)
    local g, s, c = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
    local out = {}
    if g > 0 then out[#out + 1] = T.Code(T.C.gold) .. g .. "g|r" end
    if s > 0 then out[#out + 1] = T.Code(T.C.silver) .. s .. "s|r" end
    if c > 0 or #out == 0 then out[#out + 1] = T.Code(T.C.copper) .. c .. "c|r" end
    -- Big sums drop the copper, it is noise next to gold.
    if g >= 10 and #out == 3 then out[3] = nil end
    return table.concat(out, " ")
end

-- 1234 -> "1.2k"
function T.Short(n)
    if n >= 10000 then return ("%dk"):format(math.floor(n / 1000)) end
    if n >= 1000 then return ("%.1fk"):format(n / 1000) end
    return tostring(n)
end

-- "2m ago", "3h ago", "4d ago"
function T.Ago(t)
    local d = math.max(0, time() - t)
    if d < 60 then return "just now" end
    if d < 3600 then return math.floor(d / 60) .. "m ago" end
    if d < 86400 then return math.floor(d / 3600) .. "h ago" end
    return math.floor(d / 86400) .. "d ago"
end

-- Item quality colours (common white, uncommon green, rare blue...).
function T.Quality(q)
    local c = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q or 1]
    if c and c.r then return c.r, c.g, c.b end
    return 0.9, 0.9, 0.9
end
