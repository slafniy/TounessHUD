local addonName, ns = ...

print("Hello from Touness HUD!")

-- ordered list of spells we want to track
-- {spellId, showThreshold} - showThreshold for spells is "after N sec" and for buffs/debuffs is "when left less than"
local SPELL_PARAMS = {
    { 10894,   4, ns.TRACK_TYPE.DEBUFF }, -- Priest SWP
    -- { 589, nil, ns.TRACK_TYPE.DEBUFF }, -- Priest SWP 1st level
    -- { 10890, nil, ns.TRACK_TYPE.SPELL },  -- Priest Fear
    -- { 10942, nil, ns.TRACK_TYPE.SPELL },  -- Priest anti-aggro
    { 10947,   3,   ns.TRACK_TYPE.SPELL }, -- Priest Mind Blast
    { 19280,   18,  ns.TRACK_TYPE.SPELL }, -- Priest Plague
    { 1309636, 13,  ns.TRACK_TYPE.SPELL }  -- Priest SWD
}

local mainGroup = ns.CreateDynamicGroup()

for i, spellParams in ipairs(SPELL_PARAMS) do
    local w = ns.CreateCdWidget(spellParams[1], mainGroup.frame)
    -- frames[i]:SetPosition(i * (ns.DEFAULTS.iconSize + ns.DEFAULTS.iconSpacing) -
    --     (#SPELL_PARAMS * (ns.DEFAULTS.iconSize + ns.DEFAULTS.iconSpacing) / 2 + ns.DEFAULTS.iconSize / 2), -98)
    
    if spellParams[3] == ns.TRACK_TYPE.SPELL then
        ns.AddSpellTracker(w, spellParams[1], spellParams[2])
    end

    if spellParams[3] == ns.TRACK_TYPE.DEBUFF then
        ns.AddDebuffTracker(w, spellParams[1], spellParams[2])
    end

    mainGroup:AddCdWidget(w)
end



-- hide CDM
hooksecurefunc(EssentialCooldownViewer, "SetAlpha", function(self, alpha)
    if alpha ~= 0 then
        self:SetAlpha(0)
    end
end)

EssentialCooldownViewer:SetAlpha(0)



-- C_Timer.After(1, function()
--     frame2:RunCooldown(10)
-- end)
-- C_Timer.After(4, function()
--     frame2:CancelCooldown()
-- end)


-- -- to be able to move by mouse
-- frame:SetMovable(true)
-- frame:EnableMouse(true)
-- frame:RegisterForDrag("LeftButton")
-- frame:SetScript("OnDragStart", function(self, button)
--     self:StartMoving()
--     print("OnDragStart", button)
-- end)
-- frame:SetScript("OnDragStop", function(self)
--     self:StopMovingOrSizing()
--     print("OnDragStop")
-- end)

-- local cdInfo = C_Spell.GetSpellCooldown(swdId)
-- print(string.format("Duration: %.2f seconds", cdInfo.duration))
-- print(string.format("StartTime: %.2f seconds", cdInfo.startTime))
