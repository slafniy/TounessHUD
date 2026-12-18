local addonName, ns = ...

print("Hello from Touness HUD!")

local spellId1 = 10890 -- Priest Fear
local spellId2 = 10942 -- Priest anti-aggro

local frame = ns.CreateCdWidget(spellId1, UIParent)
local frame2 = ns.CreateCdWidget(spellId2, UIParent)
frame2:SetPosition(0, 49)


C_Timer.After(1, function()
    frame2:RunCooldown(10)
end)
C_Timer.After(4, function()
    frame2:CancelCooldown()
end)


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

-- frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
-- frame:SetScript("OnEvent", function(self, event, unitTarget, castGUID, spellID, castBarID)
--     if unitTarget == "player" then
--         print("Player cast successful, spell: ", spellID)

--         C_Timer.After(0.5, function()
--             print("0.5 sec after cast!")
--         end)
--     end
-- end)
