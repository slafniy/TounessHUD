local addonName, ns = ...

local DEFAULTS = {
    iconSize = 48,
    iconSpacing = 1,
    durationShowThreshold = 0.33
}

ns.DEFAULTS = DEFAULTS

local TRACK_TYPE = {
    SPELL = 0,
    BUFF = 1,
    DEBUFF = 2
}

ns.TRACK_TYPE = TRACK_TYPE

local function IsCdmDebuffActive(spellId)
    for _, child in ipairs({ EssentialCooldownViewer:GetChildren() }) do
        if child and child.auraInstanceID then
            local instanceID = child.auraInstanceID
            local unit = child.auraDataUnit
            local cdID = child.cooldownID
            if cdID then
                local info = C_CooldownViewer.GetCooldownViewerCooldownInfo(cdID)
                if info.spellID == spellId then
                    print("spellID ", info.spellID, "is active in CDM, auraInstanceID: ", child.auraInstanceID)
                    return true
                end
            end
        end
    end
    return false
end

function ns.CreateCdWidget(spellParams, parent, iconSize)
    iconSize = iconSize or DEFAULTS.iconSize

    if parent == nil then
        error("CdWidget parent cannot be nil!")
    end

    local spellId = spellParams[1]
    if spellId == nil then
        error("spellId cannot be nil!")
    end

    local trackType = spellParams[3]
    if trackType == nil then
        error(string.format("Track type doesn't set for spellId %s", spellId))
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

    local obj = {} -- return object that wraps all local context via closure

    function obj:SetPosition(x, y)
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", frame:GetParent(), "CENTER", x, y)
    end

    if trackType == TRACK_TYPE.SPELL then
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

        cdFrame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
        cdFrame:RegisterEvent("SPELL_UPDATE_CHARGES")
        cdFrame:RegisterEvent("PLAYER_ENTERING_WORLD")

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
    end

    if trackType == TRACK_TYPE.DEBUFF then
        local debuffsTable = {}
        -- frame:Hide()
        -- cdFrame:Hide()

        local function OnEvent(self, event, ...)
            if event == "UNIT_AURA" then
                if UnitExists("target") then
                    local targetGUID = UnitGUID("target")
                    local isActive = IsCdmDebuffActive(spellId)
                    if isActive and canaccessvalue(targetGUID) and debuffsTable[targetGUID] == nil then
                        debuffsTable[targetGUID] = true
                        print("Added spell ", spellId, " on target ", targetGUID)
                    end
                end
                
            end

            if event == "UNIT_AURA_BLOCKED" then
                print("Unit aura blocked!")
            end

            if event == "PLAYER_TARGET_CHANGED" then
                print("target changed handler")

                -- local cdIds = EssentialCooldownViewer:GetCooldownIDs()
                -- EssentialCooldownViewer.

                -- for i, cdId in ipairs(cdIds) do
                --     local cooldownInfo = C_CooldownViewer.GetCooldownViewerCooldownInfo(cdId)
                --     print("cdId:", cdId, " spellId: ", cooldownInfo.spellID)
                -- end

                -- if UnitExists("target") then
                --     local aura = C_UnitAuras.GetCooldownAuraBySpellID(10894)
                --     if aura then
                --         print("InstanceID: ", aura.auraInstanceID)
                --     end
                -- end


                -- local cdIds = C_CooldownViewer.GetCooldownViewerCategorySet(Enum.CooldownViewerCategory.Essential)
                -- for i, cdId in ipairs(cdIds) do
                --     local cooldownInfo = C_CooldownViewer.GetCooldownViewerCooldownInfo(cdId)
                --     print(cooldownInfo.spellID)
                -- end
                -- if not UnitExists("target") then
                --     return
                -- end

                -- local aura = C_UnitAuras.GetUnitAuraBySpellID("target", spellId)
                -- if aura == nil then
                --     print("paint not found")
                --     return
                -- end

                -- print("painf found, instance id is ", aura.auraInstanceID)
            end
        end

        frame:RegisterEvent("UNIT_AURA")
        frame:RegisterEvent("PLAYER_TARGET_CHANGED")
        frame:SetScript("OnEvent", OnEvent)
    end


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
