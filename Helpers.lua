local addonName, ns = ...

local DEFAULTS = {
    iconSize = 48,
    iconSpacing = 1,
    durationShowThreshold = 0.33
}

ns.DEFAULTS = DEFAULTS

function ns.CreateCdWidget(spellParams, parent, iconSize)
    iconSize = iconSize or DEFAULTS.iconSize

    if parent == nil then
        error("CdWidget parent cannot be nil!")
    end

    local spellId = spellParams[1]
    if spellId == nil then
        error("spellId cannot be nil!")
    end

    local iconId = C_Spell.GetSpellTexture(spellId)
    if iconId == nil then
        error(string.format("Cannot get icon for spellId=%s", tostring(spellId)))
    end

    local frame = CreateFrame("Frame", nil, UIParent)
    frame:SetSize(iconSize, iconSize)
    frame:SetPoint("CENTER", frame:GetParent(), "CENTER", 0, 0)

    local texture = frame:CreateTexture(nil, "ARTWORK")
    texture:SetAllPoints(frame)
    texture:SetTexture(iconId)

    -- cooldown frame
    local cdFrame = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
    cdFrame:SetAllPoints(frame)
    cdFrame:SetDrawEdge(false)
    cdFrame:SetDrawBling(false)
    


    local obj = {}



    function obj:SetPosition(x, y)
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", frame:GetParent(), "CENTER", x, y)
    end

    cdFrame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
    cdFrame:RegisterEvent("SPELL_UPDATE_CHARGES")
    cdFrame:RegisterEvent("PLAYER_ENTERING_WORLD")

    cdFrame:SetScript("OnEvent", function(_, event)
        local durationObj = C_Spell.GetSpellCooldownDuration(spellId, true)
        cdFrame:SetCooldownFromDurationObject(durationObj, true)
    end)

    cdFrame:HookScript("OnShow", function()
        texture:SetDesaturated(true)
    end)
    cdFrame:HookScript("OnHide", function()
        texture:SetDesaturated(false)
    end)

    local baseCd, _ = GetSpellBaseCooldown(spellId)
    local showAfter = spellParams[2] or (1 - DEFAULTS.durationShowThreshold) * baseCd / 1000

    frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
    frame:SetScript("OnEvent", function(self, event, unitTarget, castGUID, spellID, castBarID)
        if unitTarget == "player" and spellID == spellId then
            print("Player cast successful, spell: ", spellID)
            cdFrame:Hide()
            frame:Hide()
            C_Timer.After(showAfter, function()
                cdFrame:Show()
                frame:Show()
            end)
            print(string.format("Callback to show %s after %s sec is set", spellId, showAfter))
        end
    end)


    return obj
end

function ns.CreateDynamicGroup(parent)
    parent = parent or UIParent
    local frame = CreateFrame("Frame", nil, parent)

    local obj = {}

    function obj:AddCdWidget(icon)

    end

    return obj
end
