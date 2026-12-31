-- What each class and spec WANTS. A want is a `gives` key from Data/Items.lua with a weight:
--   1 = core (CORE tag; counts for one-at-a-time slots like Well Fed and flasks)
--   2 = optional (shown, no tag)
-- Roles are templates shared by specs; `extra` adds class-only wants on top (Thistle Tea's energy), and a spec's own
-- `extra` adds wants only that tree has (a school of magic: Fire Power for Demonology and Destruction).
-- Adding a class: one CLASSES entry, a role if none fits, and any items it needs.
local _, SR = ...

-- Every class and spec gets these, before its role. Swiftness Potion and the water draughts (David, 2026-12-31):
-- optional; a CORE `speed` would let the zone run speed foods take the Well Fed slot.
SR.EVERYONE = { speed = 2, waterWalk = 2, waterBreath = 2 }

SR.ROLES = {
    meleeAgi = {
        agi = 1, ap = 1, crit = 1, hit = 1, expertise = 1, dmg = 1, heal = 1,
        hp = 2, sta = 2, haste = 2, freedom = 2,
    },
    -- Strength melee (Arms, Fury). Agility is optional: elixirs show, Agi food does not take the Well Fed slot.
    meleeStr = {
        str = 1, ap = 1, crit = 1, hit = 1, expertise = 1, dmg = 1, heal = 1,
        agi = 2, hp = 2, sta = 2, haste = 2, freedom = 2,
    },
    -- Physical tank (Prot warrior, Bear): survival first, Strength/AP/weapon damage for threat. The Wowhead Forever prot
    -- guide (2026-12-18 raid tables, same as the bear guide's) marks Agility (Mongoose), Natural Precision (`expertise`)
    -- and Gift of Arthas (`arthas`) highly important; Minor Force (`force`) and Troll's Blood are minor optimizations.
    -- Both tank roles (David, 2026-12-21): Magic Resistance Potion (`resist`, optional so the Chromatic flask stays out),
    -- Dragonbreath Chili and Dragonfire Potion (`breath`, not `proc` or `combat`: those bring proc oils and more).
    tank = {
        sta = 1, staFood = 1, hp = 1, armor = 1, heal = 1, str = 1, ap = 1, dmg = 1, agi = 1, expertise = 1, arthas = 1,
        breath = 1, hit = 2, crit = 2, regen = 2, freedom = 2, force = 2, resist = 2,
    },
    -- Spell caster (warlocks first; meant for mages too). Core is what the Wowhead Forever warlock guides put in their
    -- "Quick Picks by Level": spell power potions, elixirs, oils and food, Mageblood, healing potions. Their prose
    -- ranks Intellect (food and elixirs) and mana potions below that ("Life Tap covers most of your mana"), so those
    -- are optional and Intellect food never takes the Well Fed slot. Schools (shadow, fire...) come from class/spec extras.
    caster = {
        sp = 1, mp5 = 1, heal = 1,
        int = 2, mana = 2, hp = 2, spellCrit = 2, freedom = 2,
    },
    -- Spell-power tank (Protection paladin). The Wowhead Forever prot guide's "Best Options by Level" is spell power
    -- (potions, Arcane elixirs, wizard oil, food), Mageblood, Greater Fortitude and healing potions; its prose ranks
    -- Strength and Agility elixirs as "offensive utility" after spell power, so those are optional (their food never
    -- takes Well Fed). Int elixirs, mana potions and the Rough Sharpening Stone (before wizard oil, below 20) are optional.
    -- Stamina food is CORE (David, 2026-12-20: tanks eat Sta food first) through its `staFood` give, so other Stamina items
    -- and rum stay out.
    spellTank = {
        sp = 1, mp5 = 1, heal = 1, hp = 1, staFood = 1, breath = 1,
        str = 2, agi = 2, int = 2, mana = 2, dmg = 2, freedom = 2, resist = 2,
    },
    -- Healer (Holy paladin first, then priests; meant for shamans and druids too). Core is everything the Wowhead
    -- Forever holy guides name: mana and healing potions, mana oils, Cleric's Elixirs and teas (`healing`), Intellect
    -- food, the Distilled Wisdom flask (`maxMana`). Mageblood rides on mp5. Mender's Potions (`mender`) are the priest
    -- guides' "Alternative" to Major Mana: optional.
    healer = {
        mana = 1, heal = 1, healing = 1, mp5 = 1, int = 1, maxMana = 1,
        hp = 2, mender = 2, freedom = 2,
    },
    -- Caster without Life Tap (Shadow priests, mages, Elemental shamans, Balance druids): `caster`, but every Forever
    -- 60 guide for these puts Major Mana in its table, so mana potions are core. Schools come from spec extras.
    manaCaster = {
        sp = 1, mp5 = 1, heal = 1, mana = 1,
        int = 2, hp = 2, spellCrit = 2, freedom = 2,
    },
    -- Hunter (all three guides share one table): Agi (Mongoose, Swiftstrike Steak), AP (Major Frenzy; firewater for the
    -- BOP Juju Might), crit/hit (Natural Aggression flask), Mageblood, Major Mana and Lesser Mana Oil (`manaOil`, not
    -- `healing`: no Cleric's or teas). Greater Fortitude, Int ("when missing class buffs") optional. No `proc`: the
    -- guides' Dragonbreath Chili and the proc oils work on melee hits (Survival only).
    hunter = {
        agi = 1, ap = 1, crit = 1, hit = 1, mp5 = 1, mana = 1, heal = 1, manaOil = 1,
        hp = 2, sta = 2, int = 2, haste = 2, freedom = 2,
    },
}

-- specs: talent trees in the game's order (Forever has one spec ID per class; the "spec" is the tree with the most
-- points). `name` must match the tree's displayName; position is the fallback when it does not.
SR.CLASSES = {
    ROGUE = {
        id = 4,
        specs = {
            { key = "assassination", name = "Assassination", role = "meleeAgi" },
            { key = "combat", name = "Combat", role = "meleeAgi" },
            { key = "subtlety", name = "Subtlety", role = "meleeAgi" },
        },
        extra = { energy = 1 },
        weapons = true, -- blade/blunt matters (sharpening stones vs weightstones)
    },
    WARRIOR = {
        id = 1,
        specs = {
            { key = "arms", name = "Arms", role = "meleeStr" },
            { key = "fury", name = "Fury", role = "meleeStr" },
            { key = "protection", name = "Protection", role = "tank" },
        },
        extra = { rage = 1 },
        weapons = true,
    },
    WARLOCK = {
        id = 9,
        specs = {
            { key = "affliction", name = "Affliction", role = "caster" },
            { key = "demonology", name = "Demonology", role = "caster", extra = { fire = 2 } },
            { key = "destruction", name = "Destruction", role = "caster", extra = { fire = 2 } },
        },
        extra = { shadow = 1 },
        weapons = false, -- wizard oils go on any weapon: no Weapons picker
    },
    PALADIN = {
        id = 2,
        specs = {
            -- Holy buys mana oils only (any weapon): no Weapons picker for this tree.
            { key = "holy", name = "Holy", role = "healer", weapons = false },
            { key = "protection", name = "Protection", role = "spellTank" },
            -- Retribution is Strength melee plus spell damage (Wowhead Forever ret guide: Spellblasting over Frenzy,
            -- Greater Arcane, Supreme Power, wizard/proc oils, spell power food, "Running out of Mana is a death
            -- sentence"). `proc`: Shadow/Frost Oil and Dragonbreath Chili; `rune`: Dark Rune, endgame, optional.
            { key = "retribution", name = "Retribution", role = "meleeStr",
              extra = { sp = 1, mana = 1, holy = 1, proc = 1, rune = 2 } },
        },
        weapons = true, -- Protection and Retribution: stones by weapon type (a spec can say `weapons = false`)
    },
    -- Wowhead Forever priest guides are level-60 only; the leveling list comes from the lines (_dev/research/priest-guides.md).
    PRIEST = {
        id = 5,
        specs = {
            -- Discipline and Holy guides name the same items: Spirit (Whale, smoothies) is core, and the Holy guide's
            -- leveling table adds spell damage "for questing" (optional: never takes Well Fed or the flask).
            { key = "discipline", name = "Discipline", role = "healer", extra = { spirit = 1, sp = 2 } },
            { key = "holy", name = "Holy", role = "healer", extra = { spirit = 1, sp = 2 } },
            -- Shadow: Owl is in the guide's "Best" elixirs ("any Elixir which provides 2% Critical Strike"): spellCrit core.
            { key = "shadow", name = "Shadow", role = "manaCaster", extra = { shadow = 1, spellCrit = 1 } },
        },
        extra = { rune = 2 }, -- Dark Rune: in all three tables, but an endgame drop (optional, as for Ret)
        weapons = false, -- oils go on any weapon
    },
    -- Wowhead Forever mage guides: one level-60 raid table copied three times (_dev/research/mage-guides.md).
    MAGE = {
        id = 8,
        specs = {
            -- "Pick the cheapest" 2% crit elixir: Owl is the one that is Int (spellCrit core). Fire Power is in every
            -- table but only Fire casts fire (optional elsewhere). Arcane and Frost imbue Precision, Fire imbues Flame.
            { key = "arcane", name = "Arcane", role = "manaCaster", extra = { spellCrit = 1, imbueCrit = 1, fire = 2 } },
            { key = "fire", name = "Fire", role = "manaCaster", extra = { spellCrit = 1, fire = 1 } },
            -- No frost item in the Frost guide: Elixir of Frost Power optional, Frost imbues catalog only.
            { key = "frost", name = "Frost", role = "manaCaster", extra = { spellCrit = 1, imbueCrit = 1, fire = 2, frost = 2 } },
        },
        extra = { familiar = 1, rune = 2 }, -- Cat Familiar is in every table; Dark Rune as for priests
        weapons = false,
    },
    -- Wowhead Forever shaman guides, level 60 only (_dev/research/shaman-guides.md). Alliance has shamans in Forever.
    SHAMAN = {
        id = 7,
        specs = {
            -- Nature and Fire Power elixirs, a cheapest-crit elixir (Owl), Int and Spirit elixirs (optional: their
            -- food would split the Well Fed Want with the guide's Salmon/Lobster Stew).
            { key = "elemental", name = "Elemental", role = "manaCaster", weapons = false,
              extra = { nature = 1, fire = 1, spellCrit = 1, spirit = 2 } },
            -- Ret-like hybrid: Supreme Power, Greater Arcane, Mageblood, Mongoose, Greater Strength, firewater, Bat Hachee
            -- (+20 Int food), Shadow Oil and Dragonbreath Chili, Major Mana. No stones in the guide (optional).
            { key = "enhancement", name = "Enhancement", role = "meleeStr",
              extra = { sp = 1, mana = 1, mp5 = 1, agi = 1, int = 1, proc = 1, nature = 1, fire = 2, shadow = 2, dmg = 2 } },
            -- Resto guide = the priest healers' list (Cleric's, Whale/Sages, Sage's Tea or Wicked Smoothie, Distilled
            -- Wisdom, Lesser Mana Oil over Wizard Oil), plus Troll's Blood ("very minor") as optional.
            { key = "restoration", name = "Restoration", role = "healer", weapons = false,
              extra = { spirit = 1, sp = 2, regen = 2 } },
        },
        extra = { rune = 2 },
        weapons = true, -- Enhancement: stones by weapon type (optional)
    },
    -- Wowhead Forever druid guides (_dev/research/druid-guides.md). Feral is one talent tree with two guides: two specs
    -- share it (`tree`), Cat is the auto pick and Bear a saved override (David, 2026-12-16).
    DRUID = {
        id = 11,
        specs = {
            -- Balance guide covers leveling (Spellblasting, mana potions, Arcane and Mageblood lines, wizard oil, spell
            -- damage food): Nature Power and Owl core; Int elixirs and food, Spirit (Sages/Whale) optional.
            { key = "balance", name = "Balance", role = "manaCaster", weapons = false,
              extra = { nature = 1, spellCrit = 1, spirit = 2 } },
            -- Cat: Mighty Rage or Major Mana, Thistle Tea, Mongoose, Greater Strength, firewater, Mageblood, stones (Forever
            -- applies weapon damage in forms), Agi food with Str food as the alternative; Frost Oil and chili optional.
            { key = "cat", name = "Cat", tree = "Feral", role = "meleeAgi",
              extra = { energy = 1, rage = 1, mana = 1, mp5 = 1, str = 1, proc = 2 } },
            -- Bear: Sta/Str food, Titans flask, Str/Agi elixirs, firewater, Phalanx/Fortitude/Defense, stones, Greater
            -- Stoneshield, rage and healing potions; Mageblood and proc oils optional.
            { key = "bear", name = "Bear", tree = "Feral", role = "tank",
              extra = { agi = 1, rage = 1, mp5 = 2, proc = 2 } },
            -- Resto guide = the Resto shaman checklist (same author layout): the priest healer setup + Troll's Blood.
            { key = "restoration", name = "Restoration", role = "healer", weapons = false,
              extra = { spirit = 1, sp = 2, regen = 2 } },
        },
        extra = { rune = 2 },
        weapons = true, -- Feral: stones by weapon type (staff/mace weightstone, polearm sharpening stone)
    },
    -- Wowhead Forever hunter guides: one level-60 table for all three, Survival adds melee (_dev/research/hunter-guides.md).
    -- No ammo (David: vendor stuff, like reagents).
    HUNTER = {
        id = 3,
        specs = {
            { key = "beastmastery", name = "Beast Mastery", role = "hunter", weapons = false },
            { key = "marksmanship", name = "Marksmanship", role = "hunter", weapons = false },
            -- Melee weaver: Dense Sharpening Stones in both hands, Greater Strength, the Natural Precision flask "(Melee)".
            -- Mana oil only from the guide's comments ("shockingly strong" leveling): optional.
            { key = "survival", name = "Survival", role = "hunter",
              extra = { dmg = 1, expertise = 1, str = 2, manaOil = 2, proc = 2 } },
        },
        extra = { rune = 2 },
        weapons = true, -- Survival: stones by weapon type
    },
}

-- Classes Snackrun covers so far (David adds them one at a time).
SR.CLASS_ORDER = { "ROGUE", "WARRIOR", "WARLOCK", "PALADIN", "PRIEST", "MAGE", "SHAMAN", "DRUID", "HUNTER" }
