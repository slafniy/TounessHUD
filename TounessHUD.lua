local addonName, ns = ...

print("Hello from Touness HUD!")

ns.Test()

local spellId = 10890 -- Priest Fear
local spellActualCd = nil

local frame = CreateFrame("Frame", "TounessHUD", UIParent)
frame:SetSize(48, 48)
frame:SetPoint("CENTER", 0, 0)

local texture = frame:CreateTexture(nil, "ARTWORK")
texture:SetAllPoints(frame)

local iconID = C_Spell.GetSpellTexture(spellId)
if iconID then
    texture:SetTexture(iconID)
else
    print("Wrong icon id!")
end

-- local cdInfo = C_Spell.GetSpellCooldown(swdId)
-- print(string.format("Duration: %.2f seconds", cdInfo.duration))
-- print(string.format("StartTime: %.2f seconds", cdInfo.startTime))

frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
frame:SetScript("OnEvent", function(self, event, unitTarget, castGUID, spellID, castBarID)
    if unitTarget == "player" then
        print("Player cast successful, spell: ", spellID)

        C_Timer.After(0.5, function()
            print("0.5 sec after cast!")
        end)
    end
end)
