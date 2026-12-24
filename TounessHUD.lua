local addonName, ns = ...

print("Hello from Touness HUD!")

-- local mainFrame = CreateFrame("Frame")

local function ReloadProfile()
    local mainGroup = ns.CreateDynamicGroup(nil, nil, nil, "HC")
    mainGroup:SetPosition(0, -95)
    local buffsGroup = ns.CreateDynamicGroup(nil, 65, nil, "HL")
    buffsGroup:SetPosition(-450, -220)

    for _, spellTrackProfile in ipairs(ns.SPELL_TRACK_PROFILES) do
        if spellTrackProfile.condition() then
            print("Loading profile '", spellTrackProfile.name, "'")
            for _, spellParams in ipairs(spellTrackProfile.mainGroup) do
                if spellParams[5] == "main" or spellParams[5] == nil then
                    mainGroup:AddCdWidget(spellParams) 
                end
                if spellParams[5] == "buffs" then
                    buffsGroup:AddCdWidget(spellParams)
                end
            end
        end
    end
end

local function HideCDM()
    for _, viewer in ipairs({ EssentialCooldownViewer, BuffIconCooldownViewer }) do

        hooksecurefunc(viewer, "SetAlpha", function(self, alpha)
            if alpha ~= 0 then
                self:SetAlpha(0)
            end
        end)

        viewer:SetAlpha(0)
    end
end

HideCDM()
ReloadProfile()

-- TODO: conditional load without /reload
-- mainFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
-- mainFrame:RegisterEvent("ACTIVE_COMBAT_CONFIG_CHANGED")
-- mainFrame:SetScript("OnEvent", function()
--     ReloadProfile()
-- end)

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
