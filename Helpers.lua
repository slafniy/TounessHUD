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
            -- local instanceID = child.auraInstanceID
            -- local unit = child.auraDataUnit  -- e.g. "target", not sure if I can use it
            local cdId = child.cooldownID ---@diagnostic disable-line: undefined-field
            if cdId then
                local info = C_CooldownViewer.GetCooldownViewerCooldownInfo(cdId)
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

    -- return object that wraps all local context via closure
    local obj = {
        isHidden = false
    }

    function obj:SetPosition(x, y)
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", frame:GetParent(), "CENTER", x, y)
    end

    function obj:Hide()
        frame:Hide()
        cdFrame:Hide()
        obj.isHidden = true
    end

    function obj:Show(desaturated)
        desaturated = desaturated or false
        texture:SetDesaturated(desaturated)
        frame:Show()
        cdFrame:Show()
        obj.isHidden = false
    end

    local debuffsTable = {} -- save when debuf ends

    -- returns target GUID if target exists, not dead, can be attacked and the GUID is not secret, otherwise returns nil
    local function GetCurrentTargetGuidOrNil()
        if not UnitExists("target") or UnitIsDead("target") or not UnitCanAttack("player", "target") then
            return nil
        end

        local targetGUID = UnitGUID("target")
        if not canaccessvalue(targetGUID) then
            return nil
        end

        return targetGUID
    end

    local function UpdateDebuffCooldownVisualState()
        local showThreshold = 18 -- TODO: adjust for each spell
        cdFrame:Clear()

        local targetGuid = GetCurrentTargetGuidOrNil()
        if targetGuid == nil then -- we have no valid target
            obj:Hide()
            return
        end

        local debuffParams = debuffsTable[targetGuid]
        if debuffParams == nil then -- debuff is expired or never existed on this target
            obj:Show()
            return
        end

        -- debuff exists and not expired
        local endTime = debuffParams[1]
        local durationLeft = endTime - GetTime()
        if durationLeft < showThreshold then  -- debuff fades soon enough, should show frame and cd
            cdFrame:SetCooldown(GetTime(), durationLeft)
            obj:Show(true)
            return
        end
        
        obj:Hide() -- debuff exists but is not going to fade soon
    end

    local function UpdateDebuffsTable(targetGUID)
        local durationSec = 24 -- TODO: adjust for each spell

        -- cancel previous cb
        if debuffsTable[targetGUID] ~= nil then
            debuffsTable[targetGUID][2]:Cancel()
        end

        -- callback to remove the debuff from the table if it faded
        local cb = C_Timer.NewTimer(durationSec, function()
            debuffsTable[targetGUID] = nil
            UpdateDebuffCooldownVisualState()
        end)

        debuffsTable[targetGUID] = { GetTime() + durationSec, cb }
        print("Debuff ", spellId, " duration on target ", targetGUID, " is ", durationSec, " sec")

        -- to show the debuff when needed
        C_Timer.After(durationSec - spellParams[2], UpdateDebuffCooldownVisualState)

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
        obj:Hide()

        local function OnEvent(self, event, ...)
            if event == "SPELL_UPDATE_COOLDOWN" then
                local spellID, baseSpellID, category, startRecoveryCategory, itemID = ...

                if spellID ~= spellId then
                    return
                end

                local targetGUID = GetCurrentTargetGuidOrNil()
                local isActive = IsCdmDebuffActive(spellId)
                if isActive and targetGUID ~= nil then
                    UpdateDebuffsTable(targetGUID)
                    obj:Hide()
                end
            end

            if event == "PLAYER_TARGET_CHANGED" then
                print("target changed handler")
                UpdateDebuffCooldownVisualState()
            end
        end

        -- frame:RegisterEvent("UNIT_AURA")
        frame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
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
