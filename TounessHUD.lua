local addonName, ns = ...

print("Hello from Touness HUD!")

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

C_Timer.After(3, ReloadProfile)
