local addonName, ns = ...

-- Table of ordered lists of spells we want to track

ns.SPELL_TRACK_PROFILES = {
    {
        name = "Shadow",
        condition = function() return C_SpellBook.IsSpellInSpellBook(18807) end,  -- has Mind Flay
        mainGroup = {
            --  [1]spellId  [2]showAfter    [3]trackType
            {   10894,      3.6,            ns.TRACK_TYPE.DEBUFF }, -- Priest SWP
            {   10952,      3.6,            ns.TRACK_TYPE.BUFF },   -- Priest Inner Fire
            {   10947,      2.5,            ns.TRACK_TYPE.SPELL },  -- Priest Mind Blast
            {   19280,      20.5,           ns.TRACK_TYPE.SPELL },  -- Priest Plague
            {   1309636,    13,             ns.TRACK_TYPE.SPELL },  -- Priest SWD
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
    }
}
