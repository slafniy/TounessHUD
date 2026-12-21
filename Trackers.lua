local addonName, ns = ...

local TRACK_TYPE = {
    SPELL = 0,
    BUFF = 1,
    DEBUFF = 2
}

ns.TRACK_TYPE = TRACK_TYPE

function ns.AddSpellTracker(cdWidget, spellId, showAfter)
    local baseCd, _ = GetSpellBaseCooldown(spellId)
    local showAfter = showAfter or (1 - ns.DEFAULTS.durationShowThreshold) * baseCd / 1000

    local function EventsHandler(self, event, ...)
        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            local unitTarget, _, spellID, _ = ...
            if unitTarget == "player" and spellID == spellId then
                cdWidget:Hide()
                C_Timer.After(showAfter, function()
                    cdWidget:Show()
                end)
            end
        end

        if event == "PLAYER_ENTERING_WORLD" then
            local durationObj = C_Spell.GetSpellCooldownDuration(spellId, true)
            cdWidget:SetCooldownFromDurationObject(durationObj)
        end

        if event == "SPELL_UPDATE_COOLDOWN" then
            local spellID, _, _, _, _ = ...
            if spellID == spellId then
                local durationObj = C_Spell.GetSpellCooldownDuration(spellId, true)
                cdWidget:SetCooldownFromDurationObject(durationObj)
            end
        end
    end

    cdWidget:SetEventsHandler(EventsHandler, { "SPELL_UPDATE_COOLDOWN", "PLAYER_ENTERING_WORLD", "UNIT_SPELLCAST_SUCCEEDED" })
end

function ns.AddDebuffTracker(cdWidget, spellId, showThreshold)
    cdWidget:Hide()
    local durationSec = 24 -- TODO: adjust for each spell

    local poller = nil
    local pollEnd = nil
    local lastTargetChangeTime = nil
    local lastSpellcastTime = nil

    local function HasValidTarget()
        if UnitExists("target") and not UnitIsDead("target") and UnitCanAttack("player", "target") then
            return true
        end
        return false
    end

    local function KillPoller()
        if poller ~= nil then
            poller:Cancel()
        end
        poller = nil
        pollEnd = nil
        print("Poller killed, time: ", GetTime())
    end

    local function PollSomeTime()
        KillPoller()
        pollEnd = GetTime() + 0.2
        
        print("new poller, time: ", GetTime())
        poller = C_Timer.NewTicker(0.1, function()
            local currentTime = GetTime()
            if pollEnd ~= nil and currentTime > pollEnd then
                KillPoller()
                return
            end
            
            local prevState = cdWidget.isVisible
            local hasDebuff = ns.IsCdmDebuffActive(spellId)
            local hasValidTarget = HasValidTarget()
            local fadesSoon = lastSpellcastTime ~= nil and lastTargetChangeTime ~= nil and
                lastSpellcastTime > lastTargetChangeTime and hasDebuff and lastSpellcastTime + durationSec - currentTime <= showThreshold
            
            if fadesSoon then
                print(currentTime, " - FADES SOON!")
            end
            
            if fadesSoon or (hasValidTarget and not hasDebuff) then
                cdWidget:Show()
            else
                cdWidget:Hide()
            end

            -- if not hasValidTarget or hasDebuff then
            --     cdWidget:Hide()
            -- else
            --     cdWidget:Show()
            -- end

            if prevState ~= cdWidget.isVisible then
                KillPoller()
            end
        end)
    end

    local function OnEvent(self, event, ...)
        if event == "SPELL_UPDATE_COOLDOWN" then
            local spellID, _, _, _, _ = ...
            if spellID ~= spellId then
                return
            end
            PollSomeTime()
            C_Timer.After(durationSec, PollSomeTime)
        end

        if event == "PLAYER_TARGET_CHANGED" then
            KillPoller()
            cdWidget:Hide()
            cdWidget:StopCooldown()
            lastTargetChangeTime = GetTime()
            lastSpellcastTime = nil
            PollSomeTime()
        end

        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            local unitTarget, _, spellID, _ = ...
            if unitTarget ~= "player" or spellID ~= spellId then
                return
            end
            lastSpellcastTime = GetTime()
            cdWidget:SetCooldown(lastSpellcastTime, durationSec)
            local pollTime = durationSec - showThreshold
            print("Poller sheduled in ", pollTime, " sec")
            C_Timer.After(pollTime, PollSomeTime)
        end

        if event == "PLAYER_ENTERING_WORLD" then
            PollSomeTime()
        end

    end

    cdWidget:SetEventsHandler(OnEvent, { "SPELL_UPDATE_COOLDOWN", "PLAYER_TARGET_CHANGED", "UNIT_SPELLCAST_SUCCEEDED", "PLAYER_ENTERING_WORLD" })
end
