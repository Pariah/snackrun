-- Snackrun's consumable catalog. Items say what they GIVE; classes and specs (Data/Specs.lua) say what they WANT;
-- the list is the overlap. Nothing here is rated per spec, so a new class is new spec lines plus any new items.
--
-- Fields
--   sec    section key (SR.SECTIONS)
--   lvl    required level
--   gives  what the item gives; the FIRST entry is its main effect
--   line   items in one line replace each other; higher `tier` wins once its level is reached
--   tier   rank inside the line (equal tiers are alternatives, both stay)
--   slot   one-at-a-time buff (Well Fed, flask, ...): such items only show when their main give is a CORE want
--   class  only these classes can use it        weapon "blade" | "blunt" | "melee" (any; specs with a Weapons picker)
--   want   default Want (else the section's)    fx     the short effect line under the name
--   kind   where it sorts (SR.ORDER), when its slot or main give is not enough (zone flasks after the others)
--   tops   another line this item also outclasses (Elemental Sharpening Stone tops the weightstones too)
--   notFor roles that never get it in Auto (Ferocity: the tank guides want Str and Agi elixirs instead)
-- IDs at 200000 and up are new in Forever (the NEW tag). Sources: _dev/research/*.json, Forever tooltips.
-- Only items you can buy on the AH belong here: nothing that binds when picked up (checked against every Forever
-- tooltip 2026-11-24; Jujus, Blasted Lands buffs, Zanzas and Tessa's Tonic are out for that reason). No reagents or
-- bandages either (David: "not stuff to get off the AH").
local _, SR = ...

SR.SECTIONS = {
    { key = "elixir", name = "Elixirs & Flasks", want = 10 },
    { key = "potion", name = "Potions", want = 10 },
    { key = "food", name = "Food", want = 40 },
    { key = "weapon", name = "Weapon", want = 10 },
    { key = "buff", name = "Scrolls & Buffs", want = 10 },
    { key = "boom", name = "Explosives", want = 40 },
}

-- Order inside a section: like near like (David, 2026-12-20). A row's kind is its `kind`, else its `slot`, else its
-- main give; kinds sort in this order, then by main give (so Str food sits by Sta food inside Well Fed), then CORE
-- first, then higher level. A kind missing here sorts last (the harness checks that none is missing).
SR.ORDER = {
    "flask", "zoneFlask", "fed", "heal", "mana", "rage", "rune", "mender", "energy",
    "str", "agi", "ap", "crit", "hit", "expertise", "haste", "dmg", "hp", "sta", "drunk", "armor", "arthas", "regen",
    "force", "proc", "sp", "shadow", "fire", "frost", "nature", "holy", "spellCrit", "imbue", "imbueCrit", "int",
    "familiar", "mp5", "spirit", "healing", "maxMana", "manaOil", "freedom", "immune", "speed", "invis", "cleanse",
    "detect", "resist", "absorb", "slaying", "combat", "eat", "boom",
}

local ROGUE_DRUID = { ROGUE = true, DRUID = true }
local ROGUE = { ROGUE = true }
local WARRIOR_DRUID = { WARRIOR = true, DRUID = true }
local MAGE = { MAGE = true }

SR.ITEMS = {
    ----------------------------------------------------------------------------------------------- Elixirs & flasks
    [2457] = { sec = "elixir", lvl = 2, gives = { "agi" }, line = "agiElixir", tier = 1, fx = "+4 Agi · 1 hr" },
    [3390] = { sec = "elixir", lvl = 18, gives = { "agi" }, line = "agiElixir", tier = 2, fx = "+8 Agi · 1 hr" },
    [8949] = { sec = "elixir", lvl = 27, gives = { "agi" }, line = "agiElixir", tier = 3, fx = "+15 Agi · 1 hr" },
    [9187] = { sec = "elixir", lvl = 38, gives = { "agi" }, line = "agiElixir", tier = 4, fx = "+25 Agi · 1 hr" },
    [250328] = { sec = "elixir", lvl = 55, gives = { "agi", "int" }, line = "agiElixir", tier = 4, fx = "+25 Agi, +25 Int · 30 min" },
    [13452] = { sec = "elixir", lvl = 46, gives = { "agi", "crit" }, line = "agiElixir", tier = 5, fx = "+25 Agi, +2% crit · 30 min" },
    [250350] = { sec = "elixir", lvl = 55, gives = { "agi", "str" }, line = "ferocity", tier = 1, notFor = { tank = true }, fx = "+18 Str & Agi · 30 min" },
    [2454] = { sec = "elixir", lvl = 1, gives = { "str" }, line = "strElixir", tier = 1, fx = "+4 Str · 1 hr" },
    [6662] = { sec = "elixir", lvl = 8, gives = { "str" }, line = "strElixir", tier = 1, fx = "+8 Str · 2 min" },
    [3391] = { sec = "elixir", lvl = 20, gives = { "str" }, line = "strElixir", tier = 2, fx = "+8 Str · 1 hr" },
    [250349] = { sec = "elixir", lvl = 45, gives = { "str" }, line = "strElixir", tier = 2, fx = "+10 Str · 30 min" },
    [9206] = { sec = "elixir", lvl = 48, gives = { "str" }, line = "strElixir", tier = 3, fx = "+25 Str · 1 hr" },
    [13453] = { sec = "elixir", lvl = 45, gives = { "str", "sta" }, line = "bruteForce", tier = 1, fx = "+18 Str & Sta · 1 hr" },
    [2458] = { sec = "elixir", lvl = 2, gives = { "hp" }, line = "hpElixir", tier = 1, fx = "+27 health · 1 hr" },
    [3825] = { sec = "elixir", lvl = 25, gives = { "hp" }, line = "hpElixir", tier = 2, fx = "+120 health · 1 hr" },
    [250334] = { sec = "elixir", lvl = 45, gives = { "hp" }, line = "hpElixir", tier = 3, fx = "+200 health · 30 min" },
    [250335] = { sec = "elixir", lvl = 55, gives = { "hp" }, line = "hpElixir", tier = 4, fx = "+400 health · 30 min" },
    -- Phalanx is Greater Fortitude plus armor (one Health buff, the prot guide): it outclasses it at 55.
    [250329] = { sec = "elixir", lvl = 55, gives = { "hp", "armor" }, line = "hpElixir", tier = 5, fx = "+400 health, +500 armor · 30 min" },
    [5997] = { sec = "elixir", lvl = 1, gives = { "armor" }, line = "armorElixir", tier = 1, fx = "+50 armor · 1 hr" },
    [3389] = { sec = "elixir", lvl = 16, gives = { "armor" }, line = "armorElixir", tier = 2, fx = "+150 armor · 1 hr" },
    [8951] = { sec = "elixir", lvl = 29, gives = { "armor" }, line = "armorElixir", tier = 3, fx = "+250 armor · 1 hr" },
    [13445] = { sec = "elixir", lvl = 43, gives = { "armor" }, line = "armorElixir", tier = 4, fx = "+450 armor · 1 hr" },
    [3382] = { sec = "elixir", lvl = 1, gives = { "regen" }, line = "trollsBlood", tier = 1, fx = "2 health / 5 sec · 1 hr" },
    [3388] = { sec = "elixir", lvl = 15, gives = { "regen" }, line = "trollsBlood", tier = 2, fx = "6 health / 5 sec · 1 hr" },
    [3826] = { sec = "elixir", lvl = 26, gives = { "regen" }, line = "trollsBlood", tier = 3, fx = "12 health / 5 sec · 1 hr" },
    [20004] = { sec = "elixir", lvl = 53, gives = { "regen" }, line = "trollsBlood", tier = 4, fx = "20 health / 5 sec · 1 hr" },
    -- Tanks (Wowhead Forever prot warrior and bear guides): attackers may catch a disease that adds 8 damage taken.
    [9088] = { sec = "elixir", lvl = 38, gives = { "arthas" }, fx = "+10 shadow res; attackers take +8 damage · 1 hr" },
    -- Same buff; the elixir lasts an hour, the root ten minutes.
    [247755] = { sec = "elixir", lvl = 1, gives = { "force" }, line = "force", tier = 2, fx = "+1 physical damage · 1 hr" },
    [5206] = { sec = "elixir", lvl = 1, gives = { "force" }, line = "force", tier = 1, fx = "+1 physical damage · 10 min" },
    [13510] = { sec = "elixir", lvl = 50, gives = { "hp" }, slot = "flask", want = 5, fx = "+1200 health · 2 hr, through death" },
    -- Raid-situational (the prot guide: minor optimization). Catalog only: nothing in Auto wants "resist".
    [13513] = { sec = "elixir", lvl = 50, gives = { "resist" }, slot = "flask", want = 5, fx = "+25 all resistances · 2 hr, through death" },
    -- Zone flasks (Hyjal, Barrow Deeps...), in Forever from 2026-12-09.
    [274274] = { sec = "elixir", lvl = 55, gives = { "crit", "sta" }, slot = "flask", kind = "zoneFlask", want = 5, fx = "+30 Sta; +2% crit in Hyjal zones" },
    [274273] = { sec = "elixir", lvl = 55, gives = { "hit", "sta" }, slot = "flask", kind = "zoneFlask", want = 5, fx = "+30 Sta; +2% hit in Hyjal zones" },
    [274275] = { sec = "elixir", lvl = 55, gives = { "expertise", "sta" }, slot = "flask", kind = "zoneFlask", want = 5, fx = "+30 Sta; -2% dodged/parried in Hyjal zones" },
    [274276] = { sec = "elixir", lvl = 55, gives = { "haste", "sta" }, slot = "flask", kind = "zoneFlask", want = 5, fx = "+30 Sta; +2% haste in Hyjal zones" },
    -- Casters (Wowhead Forever warlock guides). Every elixir stacks with every other in Forever.
    [247754] = { sec = "elixir", lvl = 1, gives = { "sp" }, line = "arcaneElixir", tier = 1, fx = "+5 spell damage · 30 min" },
    [250342] = { sec = "elixir", lvl = 25, gives = { "sp" }, line = "arcaneElixir", tier = 2, fx = "+15 spell damage · 30 min" },
    [9155] = { sec = "elixir", lvl = 37, gives = { "sp" }, line = "arcaneElixir", tier = 3, fx = "+20 spell damage · 30 min" },
    [13454] = { sec = "elixir", lvl = 47, gives = { "sp" }, line = "arcaneElixir", tier = 4, fx = "+35 spell damage · 1 hr" },
    [9264] = { sec = "elixir", lvl = 40, gives = { "shadow" }, fx = "+40 shadow spell damage · 30 min" },
    [6373] = { sec = "elixir", lvl = 18, gives = { "fire" }, fx = "+10 fire spell damage · 30 min" },
    [17708] = { sec = "elixir", lvl = 28, gives = { "frost" }, fx = "+15 frost spell damage · 1 hr" },
    [250343] = { sec = "elixir", lvl = 55, gives = { "nature" }, fx = "+40 nature spell damage · 1 hr" },
    -- Tiered by strength, not level: Elixir of Intellect (45, +10) is weaker than Greater (37, +25).
    [250353] = { sec = "elixir", lvl = 25, gives = { "int" }, line = "intElixir", tier = 1, fx = "+6 Int · 30 min" },
    [250354] = { sec = "elixir", lvl = 45, gives = { "int" }, line = "intElixir", tier = 2, fx = "+10 Int · 30 min" },
    [9179] = { sec = "elixir", lvl = 37, gives = { "int" }, line = "intElixir", tier = 3, fx = "+25 Int · 1 hr" },
    [250339] = { sec = "elixir", lvl = 5, gives = { "mp5" }, line = "mageblood", tier = 1, fx = "3 mana / 5 sec · 30 min" },
    [250340] = { sec = "elixir", lvl = 25, gives = { "mp5" }, line = "mageblood", tier = 2, fx = "6 mana / 5 sec · 30 min" },
    [20007] = { sec = "elixir", lvl = 40, gives = { "mp5" }, line = "mageblood", tier = 3, fx = "12 mana / 5 sec · 1 hr" },
    [250341] = { sec = "elixir", lvl = 55, gives = { "mp5" }, line = "mageblood", tier = 4, fx = "20 mana / 5 sec · 30 min" },
    [250336] = { sec = "elixir", lvl = 55, gives = { "mp5", "regen" }, fx = "10 mana + 9 health / 5 sec · 30 min" },
    -- Paladins (Wowhead Forever paladin guides).
    [13512] = { sec = "elixir", lvl = 50, gives = { "sp" }, slot = "flask", want = 5, fx = "+150 spell damage · 2 hr, through death" },
    [21546] = { sec = "elixir", lvl = 40, gives = { "holy" }, fx = "+40 Holy spell damage · 30 min" },
    [250351] = { sec = "elixir", lvl = 55, gives = { "str", "crit" }, line = "grizzly", tier = 1, fx = "+25 Str, +2% crit · 30 min" },
    -- Priests (Wowhead Forever priest guides). Owl tops the Int line; its crit does not stack with Whale's or Sages'.
    [250337] = { sec = "elixir", lvl = 55, gives = { "int", "spellCrit" }, line = "intElixir", tier = 4, fx = "+25 Int, +2% crit · 1 hr" },
    [250330] = { sec = "elixir", lvl = 5, gives = { "healing" }, line = "cleric", tier = 1, fx = "+10 healing · 1 hr" },
    [250331] = { sec = "elixir", lvl = 25, gives = { "healing" }, line = "cleric", tier = 2, fx = "+20 healing · 1 hr" },
    [250332] = { sec = "elixir", lvl = 45, gives = { "healing" }, line = "cleric", tier = 3, fx = "+30 healing · 1 hr" },
    [250333] = { sec = "elixir", lvl = 55, gives = { "healing" }, line = "cleric", tier = 4, fx = "+40 healing · 1 hr" },
    [250344] = { sec = "elixir", lvl = 5, gives = { "spirit" }, line = "spiritElixir", tier = 1, fx = "+3 Spirit · 1 hr" },
    [250345] = { sec = "elixir", lvl = 25, gives = { "spirit" }, line = "spiritElixir", tier = 2, fx = "+6 Spirit · 1 hr" },
    [250346] = { sec = "elixir", lvl = 45, gives = { "spirit" }, line = "spiritElixir", tier = 3, fx = "+10 Spirit · 1 hr" },
    [250347] = { sec = "elixir", lvl = 55, gives = { "spirit" }, line = "spiritElixir", tier = 4, fx = "+18 Spirit · 1 hr" },
    [250348] = { sec = "elixir", lvl = 55, gives = { "spirit" }, line = "spiritElixir", tier = 5, fx = "+25 Spirit, +2% crit · 1 hr" },
    [250338] = { sec = "elixir", lvl = 55, gives = { "spirit" }, line = "spiritElixir", tier = 5, fx = "+25 Spirit, +2% crit · 1 hr" },
    [13511] = { sec = "elixir", lvl = 50, gives = { "maxMana" }, slot = "flask", want = 5, fx = "+2000 max mana · 2 hr, through death" },

    ------------------------------------------------------------------------------------------------------- Potions
    [118] = { sec = "potion", lvl = 1, gives = { "heal" }, line = "healPot", tier = 1, fx = "70–90 health" },
    [858] = { sec = "potion", lvl = 3, gives = { "heal" }, line = "healPot", tier = 2, fx = "140–180 health" },
    [929] = { sec = "potion", lvl = 12, gives = { "heal" }, line = "healPot", tier = 3, fx = "280–360 health" },
    [1710] = { sec = "potion", lvl = 21, gives = { "heal" }, line = "healPot", tier = 4, fx = "455–585 health" },
    [3928] = { sec = "potion", lvl = 35, gives = { "heal" }, line = "healPot", tier = 5, fx = "700–900 health" },
    [13446] = { sec = "potion", lvl = 45, gives = { "heal" }, line = "healPot", tier = 6, fx = "1050–1750 health" },
    [2455] = { sec = "potion", lvl = 5, gives = { "mana" }, line = "manaPot", tier = 1, fx = "140–180 mana" },
    [3385] = { sec = "potion", lvl = 14, gives = { "mana" }, line = "manaPot", tier = 2, fx = "280–360 mana" },
    [3827] = { sec = "potion", lvl = 22, gives = { "mana" }, line = "manaPot", tier = 3, fx = "455–585 mana" },
    [6149] = { sec = "potion", lvl = 31, gives = { "mana" }, line = "manaPot", tier = 4, fx = "700–900 mana" },
    [13443] = { sec = "potion", lvl = 41, gives = { "mana" }, line = "manaPot", tier = 5, fx = "900–1500 mana" },
    [13444] = { sec = "potion", lvl = 49, gives = { "mana" }, line = "manaPot", tier = 6, fx = "1350–2250 mana" },
    [250932] = { sec = "potion", lvl = 5, gives = { "sp" }, line = "spellblast", tier = 1, fx = "+7 spell damage · 30 sec" },
    [250933] = { sec = "potion", lvl = 15, gives = { "sp" }, line = "spellblast", tier = 2, fx = "+11 spell damage · 30 sec" },
    [250934] = { sec = "potion", lvl = 25, gives = { "sp" }, line = "spellblast", tier = 3, fx = "+16 spell damage · 30 sec" },
    [250935] = { sec = "potion", lvl = 35, gives = { "sp" }, line = "spellblast", tier = 4, fx = "+23 spell damage · 30 sec" },
    [250936] = { sec = "potion", lvl = 45, gives = { "sp" }, line = "spellblast", tier = 5, fx = "+33 spell damage · 30 sec" },
    [250937] = { sec = "potion", lvl = 55, gives = { "sp" }, line = "spellblast", tier = 6, fx = "+47 spell damage · 30 sec" },
    -- Healers' burst potion; the priest guides rank it below Major Mana ("Alternative"), so `mender` is optional.
    [250944] = { sec = "potion", lvl = 5, gives = { "mender" }, line = "mender", tier = 1, fx = "+13 healing · 30 sec" },
    [250945] = { sec = "potion", lvl = 15, gives = { "mender" }, line = "mender", tier = 2, fx = "+20 healing · 30 sec" },
    [250946] = { sec = "potion", lvl = 25, gives = { "mender" }, line = "mender", tier = 3, fx = "+31 healing · 30 sec" },
    [250947] = { sec = "potion", lvl = 35, gives = { "mender" }, line = "mender", tier = 4, fx = "+44 healing · 30 sec" },
    [250948] = { sec = "potion", lvl = 45, gives = { "mender" }, line = "mender", tier = 5, fx = "+62 healing · 30 sec" },
    [250949] = { sec = "potion", lvl = 55, gives = { "mender" }, line = "mender", tier = 6, fx = "+88 healing · 30 sec" },
    [5631] = { sec = "potion", lvl = 4, gives = { "rage" }, line = "ragePot", tier = 1, class = WARRIOR_DRUID, fx = "20–40 rage · 2 min cooldown" },
    [5633] = { sec = "potion", lvl = 25, gives = { "rage" }, line = "ragePot", tier = 2, class = WARRIOR_DRUID, fx = "30–60 rage · 2 min cooldown" },
    [13442] = { sec = "potion", lvl = 46, gives = { "rage", "str" }, line = "ragePot", tier = 3, class = WARRIOR_DRUID, fx = "45–75 rage, +60 Str · 20 sec" },
    [250938] = { sec = "potion", lvl = 5, gives = { "ap" }, line = "frenzy", tier = 1, fx = "+12 AP · 30 sec" },
    [250939] = { sec = "potion", lvl = 15, gives = { "ap" }, line = "frenzy", tier = 2, fx = "+18 AP · 30 sec" },
    [250940] = { sec = "potion", lvl = 25, gives = { "ap" }, line = "frenzy", tier = 3, fx = "+28 AP · 30 sec" },
    [250941] = { sec = "potion", lvl = 35, gives = { "ap" }, line = "frenzy", tier = 4, fx = "+40 AP · 30 sec" },
    [250942] = { sec = "potion", lvl = 45, gives = { "ap" }, line = "frenzy", tier = 5, fx = "+56 AP · 30 sec" },
    [250943] = { sec = "potion", lvl = 55, gives = { "ap" }, line = "frenzy", tier = 6, fx = "+80 AP · 30 sec" },
    [5634] = { sec = "potion", lvl = 20, gives = { "freedom" }, line = "freeAction", tier = 1, fx = "Stun and snare immune · 30 sec" },
    [20008] = { sec = "potion", lvl = 47, gives = { "freedom" }, line = "livingAction", tier = 1, fx = "Breaks stuns and snares · 5 sec" },
    [3387] = { sec = "potion", lvl = 45, gives = { "immune" }, fx = "Immune to physical · 6 sec" },
    [2459] = { sec = "potion", lvl = 5, gives = { "speed" }, fx = "+50% run speed · 15 sec" },
    [3823] = { sec = "potion", lvl = 23, gives = { "invis" }, line = "invis", tier = 1, fx = "Lesser invisibility · 15 sec" },
    [9172] = { sec = "potion", lvl = 37, gives = { "invis" }, line = "invis", tier = 2, fx = "Invisibility · 18 sec" },
    [9030] = { sec = "potion", lvl = 32, gives = { "cleanse" }, fx = "Removes a magic, curse, poison or disease effect / 5 sec" },
    [3386] = { sec = "potion", lvl = 14, gives = { "cleanse" }, fx = "Cures up to four poisons" },
    [4623] = { sec = "potion", lvl = 33, gives = { "armor" }, line = "stoneshield", tier = 1, fx = "+1000 armor · 90 sec" },
    [13455] = { sec = "potion", lvl = 46, gives = { "armor" }, line = "stoneshield", tier = 2, fx = "+2000 armor · 2 min" },
    [3384] = { sec = "potion", lvl = 12, gives = { "resist" }, line = "magicRes", tier = 1, fx = "+25 all resistances · 3 min" },
    [9036] = { sec = "potion", lvl = 32, gives = { "resist" }, line = "magicRes", tier = 2, fx = "+50 all resistances · 3 min" },
    [6048] = { sec = "potion", lvl = 17, gives = { "absorb" }, line = "shadowProt", tier = 1, fx = "Absorbs 675–1125 shadow" },
    [13459] = { sec = "potion", lvl = 48, gives = { "absorb" }, line = "shadowProt", tier = 2, fx = "Absorbs 1950–3250 shadow" },
    [6049] = { sec = "potion", lvl = 23, gives = { "absorb" }, line = "fireProt", tier = 1, fx = "Absorbs 975–1625 fire" },
    [13457] = { sec = "potion", lvl = 48, gives = { "absorb" }, line = "fireProt", tier = 2, fx = "Absorbs 1950–3250 fire" },
    [6050] = { sec = "potion", lvl = 28, gives = { "absorb" }, line = "frostProt", tier = 1, fx = "Absorbs 1350–2250 frost" },
    [13456] = { sec = "potion", lvl = 48, gives = { "absorb" }, line = "frostProt", tier = 2, fx = "Absorbs 1950–3250 frost" },
    [6052] = { sec = "potion", lvl = 28, gives = { "absorb" }, line = "natureProt", tier = 1, fx = "Absorbs 1350–2250 nature" },
    [13458] = { sec = "potion", lvl = 48, gives = { "absorb" }, line = "natureProt", tier = 2, fx = "Absorbs 1950–3250 nature" },
    [13461] = { sec = "potion", lvl = 48, gives = { "absorb" }, fx = "Absorbs 1950–3250 arcane" },
    [13460] = { sec = "potion", lvl = 48, gives = { "absorb" }, fx = "Absorbs 1950–3250 holy" },
    -- Forever combat potions (prot warrior and bear guides, no importance given): situational, catalog only.
    [250950] = { sec = "potion", lvl = 30, gives = { "combat" }, fx = "Your bleeds spread to a nearby enemy · 20 sec" },
    [250953] = { sec = "potion", lvl = 35, gives = { "combat" }, fx = "280 fire in a cone, then burning" },
    [250951] = { sec = "potion", lvl = 45, gives = { "combat" }, fx = "Thrown cloud of Caustic Smog · 12 sec" },
    -- Twice a Major Healing Potion up front, 75% of it back as damage over time.
    [241650] = { sec = "potion", lvl = 60, gives = { "combat" }, fx = "3281–3719 health, 75% of it lost over time" },
    [9224] = { sec = "potion", lvl = 40, gives = { "slaying" }, fx = "+180 AP vs demons · 5 min" },
    [250955] = { sec = "potion", lvl = 40, gives = { "slaying" }, fx = "+180 AP vs beasts · 5 min" },
    -- Elementals only (Molten Core...): the mage guides' pre-pot trick. Situational, catalog only.
    [250954] = { sec = "potion", lvl = 40, gives = { "slaying" }, fx = "+105 spell damage vs elementals · 5 min" },
    -- Own cooldown (shared with healthstones), costs health. No required level, but an endgame drop: optional, Ret only.
    [20520] = { sec = "potion", lvl = 1, gives = { "rune" }, want = 40, fx = "900–1500 mana for 600–1000 health" },
    [250327] = { sec = "potion", lvl = 45, gives = { "detect" }, fx = "Better stealth detection" },

    ---------------------------------------------------------------------------------------------------------- Food
    [2680] = { sec = "food", lvl = 1, gives = { "agi" }, line = "agiFood", tier = 1, slot = "fed", fx = "+1 Agi · Well Fed" },
    [2684] = { sec = "food", lvl = 5, gives = { "agi" }, line = "agiFood", tier = 2, slot = "fed", fx = "+3 Agi · Well Fed" },
    [12209] = { sec = "food", lvl = 15, gives = { "agi" }, line = "agiFood", tier = 3, slot = "fed", fx = "+5 Agi · Well Fed" },
    [13851] = { sec = "food", lvl = 25, gives = { "agi" }, line = "agiFood", tier = 4, slot = "fed", fx = "+10 Agi · Well Fed" },
    [18045] = { sec = "food", lvl = 35, gives = { "agi" }, line = "agiFood", tier = 5, slot = "fed", fx = "+15 Agi · Well Fed" },
    [250072] = { sec = "food", lvl = 45, gives = { "agi" }, line = "agiFood", tier = 6, slot = "fed", fx = "+20 Agi · Well Fed" },
    [250069] = { sec = "food", lvl = 45, gives = { "agi" }, line = "agiFood", tier = 6, slot = "fed", fx = "+20 Agi · Well Fed" },
    [4592] = { sec = "food", lvl = 5, gives = { "ap" }, line = "apFood", tier = 1, slot = "fed", fx = "+10 AP · Well Fed" },
    [8364] = { sec = "food", lvl = 25, gives = { "ap" }, line = "apFood", tier = 2, slot = "fed", fx = "+20 AP · Well Fed" },
    [13927] = { sec = "food", lvl = 35, gives = { "ap" }, line = "apFood", tier = 3, slot = "fed", fx = "+30 AP · Well Fed" },
    [13932] = { sec = "food", lvl = 35, gives = { "ap" }, line = "apFood", tier = 4, slot = "fed", fx = "+40 AP · Well Fed" },
    [13934] = { sec = "food", lvl = 45, gives = { "ap" }, line = "apFood", tier = 4, slot = "fed", fx = "+40 AP · Well Fed" },
    [13928] = { sec = "food", lvl = 35, gives = { "crit" }, line = "critFood", tier = 1, slot = "fed", fx = "+1% crit · Well Fed" },
    [13929] = { sec = "food", lvl = 35, gives = { "crit" }, line = "critFood", tier = 1, slot = "fed", fx = "+1% crit · Well Fed" },
    [2681] = { sec = "food", lvl = 1, gives = { "str" }, line = "strFood", tier = 1, slot = "fed", fx = "+1 Str · Well Fed" },
    [2888] = { sec = "food", lvl = 1, gives = { "str" }, line = "strFood", tier = 1, slot = "fed", fx = "+1 Str · Well Fed" },
    [724] = { sec = "food", lvl = 5, gives = { "str" }, line = "strFood", tier = 2, slot = "fed", fx = "+3 Str · Well Fed" },
    [5480] = { sec = "food", lvl = 15, gives = { "str" }, line = "strFood", tier = 3, slot = "fed", fx = "+5 Str · Well Fed" },
    [2685] = { sec = "food", lvl = 15, gives = { "str" }, line = "strFood", tier = 3, slot = "fed", fx = "+5 Str · Well Fed" },
    [250074] = { sec = "food", lvl = 25, gives = { "str" }, line = "strFood", tier = 4, slot = "fed", fx = "+10 Str · Well Fed" },
    [274976] = { sec = "food", lvl = 25, gives = { "str" }, line = "strFood", tier = 4, slot = "fed", fx = "+10 Str · Well Fed" },
    [250065] = { sec = "food", lvl = 35, gives = { "str" }, line = "strFood", tier = 5, slot = "fed", fx = "+15 Str · Well Fed" },
    [20452] = { sec = "food", lvl = 45, gives = { "str" }, line = "strFood", tier = 6, slot = "fed", fx = "+20 Str · Well Fed" },
    [250071] = { sec = "food", lvl = 45, gives = { "str" }, line = "strFood", tier = 6, slot = "fed", fx = "+20 Str · Well Fed" },
    [250070] = { sec = "food", lvl = 45, gives = { "str" }, line = "strFood", tier = 6, slot = "fed", fx = "+20 Str · Well Fed" },
    [6888] = { sec = "food", lvl = 1, gives = { "sta" }, line = "staFood", tier = 1, slot = "fed", fx = "+1 Sta · Well Fed" },
    [3665] = { sec = "food", lvl = 15, gives = { "sta" }, line = "staFood", tier = 2, slot = "fed", fx = "+5 Sta · Well Fed" },
    [12215] = { sec = "food", lvl = 25, gives = { "sta" }, line = "staFood", tier = 3, slot = "fed", fx = "+10 Sta · Well Fed" },
    [17222] = { sec = "food", lvl = 35, gives = { "sta" }, line = "staFood", tier = 4, slot = "fed", fx = "+15 Sta · Well Fed" },
    [12218] = { sec = "food", lvl = 35, gives = { "sta" }, line = "staFood", tier = 4, slot = "fed", fx = "+15 Sta · Well Fed" },
    [16766] = { sec = "food", lvl = 35, gives = { "sta" }, line = "staFood", tier = 4, slot = "fed", fx = "+15 Sta · Well Fed" },
    -- Top of the line. Dirge's Kickin' Chimaerok Chops (21023, +25) is out: never listed on David's AH, and the prot
    -- guide dropped it 2026-12-18 ("doesn't exist in WoW Forever").
    [250068] = { sec = "food", lvl = 45, gives = { "sta" }, line = "staFood", tier = 5, slot = "fed", fx = "+20 Sta · Well Fed" },
    [250081] = { sec = "food", lvl = 45, gives = { "sta" }, line = "staFood", tier = 5, slot = "fed", fx = "+20 Sta · Well Fed" },
    [5095] = { sec = "food", lvl = 5, gives = { "sp" }, line = "spFood", tier = 1, slot = "fed", fx = "+1 spell damage · Well Fed" },
    [21072] = { sec = "food", lvl = 10, gives = { "sp" }, line = "spFood", tier = 2, slot = "fed", fx = "+4 spell damage · Well Fed" },
    [274971] = { sec = "food", lvl = 25, gives = { "sp" }, line = "spFood", tier = 3, slot = "fed", fx = "+14 spell damage · Well Fed" },
    [13931] = { sec = "food", lvl = 35, gives = { "sp" }, line = "spFood", tier = 4, slot = "fed", fx = "+22 spell damage · Well Fed" },
    [6887] = { sec = "food", lvl = 35, gives = { "sp" }, line = "spFood", tier = 4, slot = "fed", fx = "+22 spell damage · Well Fed" },
    [13935] = { sec = "food", lvl = 45, gives = { "sp" }, line = "spFood", tier = 5, slot = "fed", fx = "+28 spell damage · Well Fed" },
    [13933] = { sec = "food", lvl = 45, gives = { "sp" }, line = "spFood", tier = 5, slot = "fed", fx = "+28 spell damage · Well Fed" },
    [250079] = { sec = "food", lvl = 1, gives = { "int" }, line = "intFood", tier = 1, slot = "fed", fx = "+1 Int · Well Fed" },
    [12224] = { sec = "food", lvl = 1, gives = { "int" }, line = "intFood", tier = 1, slot = "fed", fx = "+1 Int · Well Fed" },
    [250077] = { sec = "food", lvl = 5, gives = { "int" }, line = "intFood", tier = 2, slot = "fed", fx = "+3 Int · Well Fed" },
    [12210] = { sec = "food", lvl = 15, gives = { "int" }, line = "intFood", tier = 3, slot = "fed", fx = "+5 Int · Well Fed" },
    [12216] = { sec = "food", lvl = 25, gives = { "int" }, line = "intFood", tier = 4, slot = "fed", fx = "+10 Int · Well Fed" },
    [250073] = { sec = "food", lvl = 25, gives = { "int" }, line = "intFood", tier = 4, slot = "fed", fx = "+10 Int · Well Fed" },
    [4457] = { sec = "food", lvl = 25, gives = { "int" }, line = "intFood", tier = 4, slot = "fed", fx = "+10 Int · Well Fed" },
    [250076] = { sec = "food", lvl = 35, gives = { "int" }, line = "intFood", tier = 5, slot = "fed", fx = "+15 Int · Well Fed" },
    [250066] = { sec = "food", lvl = 45, gives = { "int" }, line = "intFood", tier = 6, slot = "fed", fx = "+20 Int · Well Fed" },
    [250067] = { sec = "food", lvl = 45, gives = { "int" }, line = "intFood", tier = 6, slot = "fed", fx = "+20 Int · Well Fed" },
    -- Cooked drinks (Forever): mana like water, plus Well Fed healing (teas) or Spirit (smoothies). Priest guides.
    [249865] = { sec = "food", lvl = 1, gives = { "healing" }, line = "tea", tier = 1, slot = "fed", fx = "191 mana, +2 healing · Well Fed" },
    [249866] = { sec = "food", lvl = 5, gives = { "healing" }, line = "tea", tier = 2, slot = "fed", fx = "546 mana, +7 healing · Well Fed" },
    [249867] = { sec = "food", lvl = 15, gives = { "healing" }, line = "tea", tier = 3, slot = "fed", fx = "1046 mana, +11 healing · Well Fed" },
    [249868] = { sec = "food", lvl = 25, gives = { "healing" }, line = "tea", tier = 4, slot = "fed", fx = "1679 mana, +22 healing · Well Fed" },
    [249869] = { sec = "food", lvl = 35, gives = { "healing" }, line = "tea", tier = 5, slot = "fed", fx = "2394 mana, +33 healing · Well Fed" },
    [249870] = { sec = "food", lvl = 45, gives = { "healing" }, line = "tea", tier = 6, slot = "fed", fx = "3525 mana, +44 healing · Well Fed" },
    [249871] = { sec = "food", lvl = 1, gives = { "spirit" }, line = "smoothie", tier = 1, slot = "fed", fx = "191 mana, +1 Spirit · Well Fed" },
    [249872] = { sec = "food", lvl = 5, gives = { "spirit" }, line = "smoothie", tier = 2, slot = "fed", fx = "546 mana, +3 Spirit · Well Fed" },
    [249873] = { sec = "food", lvl = 15, gives = { "spirit" }, line = "smoothie", tier = 3, slot = "fed", fx = "1046 mana, +5 Spirit · Well Fed" },
    [249874] = { sec = "food", lvl = 25, gives = { "spirit" }, line = "smoothie", tier = 4, slot = "fed", fx = "1679 mana, +10 Spirit · Well Fed" },
    [249875] = { sec = "food", lvl = 35, gives = { "spirit" }, line = "smoothie", tier = 5, slot = "fed", fx = "2394 mana, +15 Spirit · Well Fed" },
    [249876] = { sec = "food", lvl = 45, gives = { "spirit" }, line = "smoothie", tier = 6, slot = "fed", fx = "3525 mana, +20 Spirit · Well Fed" },
    -- Zone run speed only: catalog items (nothing in Auto wants "speed", and they would take the Well Fed slot).
    [733] = { sec = "food", lvl = 5, gives = { "speed" }, slot = "fed", fx = "+15% run speed in Westfall · Well Fed" },
    [267341] = { sec = "food", lvl = 55, gives = { "speed" }, slot = "fed", fx = "+15% run speed in Hyjal · Well Fed" },
    [7676] = { sec = "food", lvl = 5, gives = { "energy" }, class = ROGUE_DRUID, fx = "100 energy · 5 min cooldown" },
    -- Not Well Fed: stacks with it.
    [12217] = { sec = "food", lvl = 25, gives = { "proc" }, fx = "Melee hits may breathe fire · 10 min, stacks with Well Fed" },
    [4540] = { sec = "food", lvl = 1, gives = { "eat" }, line = "bread", tier = 1, fx = "59 health over 18 sec" },
    [4541] = { sec = "food", lvl = 5, gives = { "eat" }, line = "bread", tier = 2, fx = "234 health over 21 sec" },
    [4542] = { sec = "food", lvl = 15, gives = { "eat" }, line = "bread", tier = 3, fx = "531 health over 24 sec" },
    [4544] = { sec = "food", lvl = 25, gives = { "eat" }, line = "bread", tier = 4, fx = "841 health over 27 sec" },
    [4601] = { sec = "food", lvl = 35, gives = { "eat" }, line = "bread", tier = 5, fx = "1338 health over 30 sec" },
    [8950] = { sec = "food", lvl = 45, gives = { "eat" }, line = "bread", tier = 6, fx = "2065 health over 30 sec" },

    -------------------------------------------------------------------------------------------------------- Weapon
    [2862] = { sec = "weapon", lvl = 1, gives = { "dmg" }, line = "sharpen", tier = 1, weapon = "blade", fx = "+2 damage · 30 min · blades" },
    [2863] = { sec = "weapon", lvl = 5, gives = { "dmg" }, line = "sharpen", tier = 2, weapon = "blade", fx = "+3 damage · 30 min · blades" },
    [2871] = { sec = "weapon", lvl = 15, gives = { "dmg" }, line = "sharpen", tier = 3, weapon = "blade", fx = "+4 damage · 30 min · blades" },
    [7964] = { sec = "weapon", lvl = 25, gives = { "dmg" }, line = "sharpen", tier = 4, weapon = "blade", fx = "+6 damage · 30 min · blades" },
    [12404] = { sec = "weapon", lvl = 35, gives = { "dmg" }, line = "sharpen", tier = 5, weapon = "blade", fx = "+8 damage · 30 min · blades" },
    -- Elemental goes on any melee weapon (Forever tooltip; the Wowhead ret guide: "works on any weapon type").
    [18262] = { sec = "weapon", lvl = 50, gives = { "crit" }, line = "sharpen", tier = 6, tops = "weight", weapon = "melee", fx = "+2% crit · 30 min · any melee weapon" },
    [3239] = { sec = "weapon", lvl = 1, gives = { "dmg" }, line = "weight", tier = 1, weapon = "blunt", fx = "+2 damage · 30 min · blunt" },
    [3240] = { sec = "weapon", lvl = 5, gives = { "dmg" }, line = "weight", tier = 2, weapon = "blunt", fx = "+3 damage · 30 min · blunt" },
    [3241] = { sec = "weapon", lvl = 15, gives = { "dmg" }, line = "weight", tier = 3, weapon = "blunt", fx = "+4 damage · 30 min · blunt" },
    [7965] = { sec = "weapon", lvl = 25, gives = { "dmg" }, line = "weight", tier = 4, weapon = "blunt", fx = "+6 damage · 30 min · blunt" },
    [12643] = { sec = "weapon", lvl = 35, gives = { "dmg" }, line = "weight", tier = 5, weapon = "blunt", fx = "+8 damage · 30 min · blunt" },
    -- Wizard oils go on any weapon (no `weapon` field).
    [20744] = { sec = "weapon", lvl = 5, gives = { "sp" }, line = "wizardOil", tier = 1, want = 2, fx = "+8 spell damage · 30 min" },
    [20746] = { sec = "weapon", lvl = 30, gives = { "sp" }, line = "wizardOil", tier = 2, want = 2, fx = "+16 spell damage · 30 min" },
    [20750] = { sec = "weapon", lvl = 40, gives = { "sp" }, line = "wizardOil", tier = 3, want = 2, fx = "+24 spell damage · 30 min" },
    [20749] = { sec = "weapon", lvl = 45, gives = { "sp", "spellCrit" }, line = "wizardOil", tier = 4, want = 2, fx = "+36 spell damage, +1% spell crit · 30 min" },
    -- Mana oils: `healing` only, so casters who want mp5 (warlocks) keep wizard oil as their one weapon buff.
    [20745] = { sec = "weapon", lvl = 20, gives = { "manaOil", "healing" }, line = "manaOil", tier = 1, want = 2, fx = "5 mana / 5 sec, +10 healing · 30 min" },
    [20747] = { sec = "weapon", lvl = 40, gives = { "manaOil", "healing" }, line = "manaOil", tier = 2, want = 2, fx = "10 mana / 5 sec, +20 healing · 30 min" },
    [20748] = { sec = "weapon", lvl = 45, gives = { "manaOil", "healing" }, line = "manaOil", tier = 3, want = 2, fx = "15 mana / 5 sec, +30 healing · 30 min" },
    -- Proc oils (any melee weapon): equal tiers, so the cheaper one gets the Want. The ret guide ranks Shadow Oil first.
    [3824] = { sec = "weapon", lvl = 24, gives = { "proc" }, line = "procOil", tier = 1, fx = "15% on hit: Shadow Bolt · 30 min" },
    [3829] = { sec = "weapon", lvl = 30, gives = { "proc" }, line = "procOil", tier = 1, fx = "10% on hit: Frostbolt · 30 min" },

    ----------------------------------------------------------------------------------------------- Scrolls & buffs
    [3012] = { sec = "buff", lvl = 10, gives = { "agi" }, line = "scrollAgi", tier = 1, fx = "+5 Agi · 30 min" },
    [1477] = { sec = "buff", lvl = 25, gives = { "agi" }, line = "scrollAgi", tier = 2, fx = "+9 Agi · 30 min" },
    [4425] = { sec = "buff", lvl = 40, gives = { "agi" }, line = "scrollAgi", tier = 3, fx = "+13 Agi · 30 min" },
    [10309] = { sec = "buff", lvl = 55, gives = { "agi" }, line = "scrollAgi", tier = 4, fx = "+17 Agi · 30 min" },
    [954] = { sec = "buff", lvl = 10, gives = { "str" }, line = "scrollStr", tier = 1, fx = "+5 Str · 30 min" },
    [2289] = { sec = "buff", lvl = 25, gives = { "str" }, line = "scrollStr", tier = 2, fx = "+9 Str · 30 min" },
    [4426] = { sec = "buff", lvl = 40, gives = { "str" }, line = "scrollStr", tier = 3, fx = "+13 Str · 30 min" },
    [10310] = { sec = "buff", lvl = 55, gives = { "str" }, line = "scrollStr", tier = 4, fx = "+17 Str · 30 min" },
    [3013] = { sec = "buff", lvl = 1, gives = { "armor" }, line = "scrollArmor", tier = 1, fx = "+60 armor · 30 min" },
    [1478] = { sec = "buff", lvl = 15, gives = { "armor" }, line = "scrollArmor", tier = 2, fx = "+120 armor · 30 min" },
    [4421] = { sec = "buff", lvl = 30, gives = { "armor" }, line = "scrollArmor", tier = 3, fx = "+180 armor · 30 min" },
    [10305] = { sec = "buff", lvl = 45, gives = { "armor" }, line = "scrollArmor", tier = 4, fx = "+240 armor · 30 min" },
    [1180] = { sec = "buff", lvl = 5, gives = { "sta" }, line = "scrollSta", tier = 1, fx = "+4 Sta · 30 min" },
    [1711] = { sec = "buff", lvl = 20, gives = { "sta" }, line = "scrollSta", tier = 2, fx = "+8 Sta · 30 min" },
    [4422] = { sec = "buff", lvl = 35, gives = { "sta" }, line = "scrollSta", tier = 3, fx = "+12 Sta · 30 min" },
    [10307] = { sec = "buff", lvl = 50, gives = { "sta" }, line = "scrollSta", tier = 4, fx = "+16 Sta · 30 min" },
    [12820] = { sec = "buff", lvl = 45, gives = { "ap" }, line = "firewater", tier = 1, want = 20, fx = "+35 AP · 20 min · same buff as Juju Might" },
    [246948] = { sec = "buff", lvl = 45, gives = { "ap" }, line = "firewater", tier = 1, fx = "+35 AP · 20 min · same buff as Winterfall" },
    [21151] = { sec = "buff", lvl = 1, gives = { "sta" }, line = "rum", tier = 2, slot = "drunk", fx = "+15 Sta · 15 min · drunk" },
    [21114] = { sec = "buff", lvl = 1, gives = { "sta" }, line = "rum", tier = 1, slot = "drunk", fx = "+10 Sta · 15 min · drunk" },
    -- Mage scrolls (Forever, mage-only, not bound). Familiars stack with everything; the staff imbues are one at a
    -- time (`slot`) but stack with wizard oil (mage guides). Frost imbues: no guide names them, so catalog only.
    [277483] = { sec = "buff", lvl = 16, gives = { "familiar" }, line = "familiar", tier = 1, class = MAGE, fx = "+6 Int · 1 hr · familiar" },
    [277493] = { sec = "buff", lvl = 25, gives = { "familiar" }, line = "familiar", tier = 2, class = MAGE, fx = "+12 Int · 1 hr · familiar" },
    [277497] = { sec = "buff", lvl = 25, gives = { "fire" }, line = "imbueFlame", tier = 1, slot = "imbue", class = MAGE, fx = "+12 fire spell damage · 1 hr · staff" },
    [277500] = { sec = "buff", lvl = 46, gives = { "fire" }, line = "imbueFlame", tier = 2, slot = "imbue", class = MAGE, fx = "+20 fire spell damage · 1 hr · staff" },
    [277502] = { sec = "buff", lvl = 46, gives = { "imbueCrit" }, slot = "imbue", class = MAGE, fx = "+1% spell crit · 1 hr · staff" },
    [277485] = { sec = "buff", lvl = 16, gives = { "frost" }, line = "imbueFrost", tier = 1, slot = "imbue", class = MAGE, fx = "+8 frost spell damage · 1 hr · staff" },
    [277501] = { sec = "buff", lvl = 46, gives = { "frost" }, line = "imbueFrost", tier = 2, slot = "imbue", class = MAGE, fx = "+20 frost spell damage · 1 hr · staff" },

    ---------------------------------------------------------------------------------------------------- Explosives
    -- Engineers only, except Ez-Thro. Catalog items: nothing in Auto wants "boom".
    [6714] = { sec = "boom", lvl = 10, gives = { "boom" }, line = "ezThro", tier = 1, fx = "51–69 fire · anyone can throw it" },
    [18588] = { sec = "boom", lvl = 30, gives = { "boom" }, line = "ezThro", tier = 2, fx = "213–287 fire · anyone can throw it" },
    [4358] = { sec = "boom", lvl = 10, gives = { "boom" }, line = "dynamite", tier = 1, fx = "26–34 fire · engineers" },
    [4365] = { sec = "boom", lvl = 20, gives = { "boom" }, line = "dynamite", tier = 2, fx = "51–69 fire · engineers" },
    [4378] = { sec = "boom", lvl = 30, gives = { "boom" }, line = "dynamite", tier = 3, fx = "128–172 fire · engineers" },
    [10507] = { sec = "boom", lvl = 35, gives = { "boom" }, line = "dynamite", tier = 4, fx = "213–287 fire · engineers" },
    [18641] = { sec = "boom", lvl = 45, gives = { "boom" }, line = "dynamite", tier = 5, fx = "340–460 fire · engineers" },
    [277499] = { sec = "boom", lvl = 46, gives = { "boom" }, class = MAGE, fx = "448–568 frost in 5 yd · mages" },
    [4390] = { sec = "boom", lvl = 35, gives = { "boom" }, line = "grenade", tier = 1, fx = "132–218 fire, 3 sec stun · engineers" },
    [15993] = { sec = "boom", lvl = 52, gives = { "boom" }, line = "grenade", tier = 2, fx = "300–500 fire, 3 sec stun · engineers" },
    [10562] = { sec = "boom", lvl = 47, gives = { "boom" }, fx = "255–345 fire, 3 sec stun · engineers" },
    [10646] = { sec = "boom", lvl = 41, gives = { "boom" }, fx = "450–750 fire AoE, hurts you too · engineers" },
    -- Prot warrior and feral guides (2026-12). No level to use them: `lvl` is the item level, as for the grenades.
    -- The Forever EZ-Thro / SAF-T versions have no Engineering requirement.
    [260816] = { sec = "boom", lvl = 57, gives = { "boom" }, line = "ezThro", tier = 3, fx = "300–500 fire, 3 sec stun · anyone can throw it" },
    [260814] = { sec = "boom", lvl = 50, gives = { "boom" }, fx = "340–460 fire in 5 yd · anyone can throw it" },
    [16005] = { sec = "boom", lvl = 57, gives = { "boom" }, fx = "225–675 fire, 4 sec stun · engineers" },
    [260817] = { sec = "boom", lvl = 60, gives = { "boom" }, fx = "225–675 fire, 4 sec stun · anyone can throw it" },
    [16040] = { sec = "boom", lvl = 60, gives = { "boom" }, fx = "Burns 675–1125 mana, 5 sec silence · engineers" },
    [260818] = { sec = "boom", lvl = 60, gives = { "boom" }, fx = "Burns 675–1125 mana, 5 sec silence · anyone can throw it" },
}
