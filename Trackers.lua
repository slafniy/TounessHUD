local addonName, ns = ...

local TRACK_TYPE = {
    SPELL = 0,
    BUFF = 1,
    DEBUFF = 2
}

ns.TRACK_TYPE = TRACK_TYPE

function ns.AddSpellTracker(cdWidget, spellId, showAfter)
    local frame = cdWidget:frame
    local cdFrame = cdWidget.cdFrame
    local texture = cdWidget.texture
    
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
    local showAfter = showAfter or (1 - ns.DEFAULTS.durationShowThreshold) * baseCd / 1000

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

function ns.AddDebuffTracker(cdWidget, spellId, showThreshold)
    cdWidget:Hide()
    cdWidget.debuffsTable = {} -- to save time when debuf ends
    local debuffsTable = cdWidget.debuffsTable
    local durationSec = 24 -- TODO: adjust for each spell

    local function UpdateDebuffCooldownVisualState()
        local showThreshold = 18 -- TODO: adjust for each spell
        cdWidget.cdFrame:Clear()

        local targetGuid = ns.GetCurrentTargetGuidOrNil()
        if targetGuid == nil then -- we have no valid target
            cdWidget:Hide()
            return
        end

        local debuffParams = debuffsTable[targetGuid]
        if debuffParams == nil then -- debuff is expired or never existed on this target
            cdWidget:Show()
            return
        end

        -- debuff exists and not expired
        local endTime = debuffParams[1]
        local durationLeft = endTime - GetTime()
        if durationLeft < showThreshold then  -- debuff fades soon enough, should show frame and cd
            cdWidget.cdFrame:SetCooldown(GetTime(), durationLeft)
            cdWidget:Show(true)
            return
        end
        
        cdWidget:Hide() -- debuff exists but is not going to fade soon
    end

    local function UpdateDebuffsTable(targetGUID)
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
        C_Timer.After(durationSec - showThreshold, UpdateDebuffCooldownVisualState)

    end

    local function OnEvent(self, event, ...)
        if event == "SPELL_UPDATE_COOLDOWN" then
            local spellID, baseSpellID, category, startRecoveryCategory, itemID = ...

            if spellID ~= spellId then
                return
            end

            local targetGUID = ns.GetCurrentTargetGuidOrNil()
            local isActive = ns.IsCdmDebuffActive(spellId)
            if isActive and targetGUID ~= nil then
                UpdateDebuffsTable(targetGUID)
                cdWidget:Hide()
            end
        end

        if event == "PLAYER_TARGET_CHANGED" then
            print("target changed handler")
            UpdateDebuffCooldownVisualState()
        end
    end

    -- frame:RegisterEvent("UNIT_AURA")
    cdWidget.frame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
    cdWidget.frame:RegisterEvent("PLAYER_TARGET_CHANGED")
    cdWidget.frame:SetScript("OnEvent", OnEvent)
end