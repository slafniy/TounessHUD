local addonName, ns = ...

print("Hello from Touness HUD!")

local spellId1 = 10890 -- Priest Fear
local spellId2 = 10942 -- Priest anti-aggro

-- local frame = ns.CreateIconFrame(spellId1)
local frame = ns.CreateIconFrame(spellId2)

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
