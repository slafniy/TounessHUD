local addonName, ns = ...

print("Hello from Touness HUD!")

-- ordered list of spells we want to track
local SPELL_PARAMS = {
    { 10890, nil }, -- Priest Fear
    { 10942, nil }, -- Priest anti-aggro
    { 10947, nil } -- Priest Mind Blast
}

local frames = {}
for i, spellParams in ipairs(SPELL_PARAMS) do
    frames[i] = ns.CreateCdWidget(spellParams, UIParent)
    frames[i]:SetPosition(0, i * (ns.DEFAULTS.iconSize + ns.DEFAULTS.iconSpacing))
end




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
