local addonName, ns = ...

-- Table of ordered lists of spells we want to track

ns.SPELL_TRACK_PROFILES = {
    {
        name = "Shadow",
        condition = function() return C_SpellBook.IsSpellInSpellBook(18807) end,  -- has Mind Flay
        mainGroup = {
            --  [1]spellId  [2]showThreshold    [3]trackType            [4]cd/duration  [5]group
            {   10894,      3.2,                ns.TRACK_TYPE.DEBUFF,   24,             "main" },   -- Priest SWP
            {   10952,      30,                 ns.TRACK_TYPE.BUFF,     60 * 10,        "buffs" },  -- Priest Inner Fire
            -- {   27683,      30,                 ns.TRACK_TYPE.BUFF,     60 * 30,        "buffs" },  -- Priest shadow resistance
            -- {   10901,      15,                 ns.TRACK_TYPE.BUFF,     30 },  -- Priest Shield
            {   10947,      3.2,                ns.TRACK_TYPE.SPELL,    6 },                        -- Priest Mind Blast
            {   19280,      3.2,                ns.TRACK_TYPE.SPELL,    24 },                       -- Priest Plague
            {   1309636,    3.2,                ns.TRACK_TYPE.SPELL,    18 },                       -- Priest SWD
        }
    },
    {
        name = "Warrior",
        condition = function()
            local _, classFile, _ = UnitClass("player")
            return classFile == "WARRIOR"
        end,
        mainGroup = {
            --  [1]spellId  [2]showAfter    [3]trackType
            {   6343,       3,              ns.TRACK_TYPE.SPELL }, -- удар грома
            {   72,         3,              ns.TRACK_TYPE.SPELL }, -- удар щитом
        }
    },
    {
        name = "Paladin",
        condition = function()
            local _, classFile, _ = UnitClass("player")
            return classFile == "PALADIN"
        end,
        mainGroup = {
            --  [1]spellId  [2]showThreshold    [3]trackType            [4]cd/duration  [5]group
            {   20271,      3,                  ns.TRACK_TYPE.SPELL,    10,             "main" }, -- Judgement
            {   678,        3,                  ns.TRACK_TYPE.SPELL,    10,             "main" }, -- Священный удар
        }
    }
}
