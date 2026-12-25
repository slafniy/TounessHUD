local addonName, ns = ...

ns.TRACK_TYPE = {
    SPELL = 0,
    BUFF = 1,
    DEBUFF = 2
}

function ns.AddSpellTracker(cdWidget, spellId, showThreshold, cooldown)
    local showAfter = cooldown - showThreshold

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

function ns.AddDebuffTracker(cdWidget, spellId, showThreshold, durationSec)
    cdWidget:Hide()

    local updateDelaySec = 0.1
    local delayedUpdater = nil
    local lastTargetChangeTime = nil
    local lastSpellcastTime = nil

    local function HasValidTarget()
        if UnitExists("target") and not UnitIsDead("target") and UnitCanAttack("player", "target") then
            return true
        end
        return false
    end

    local function KillUpdater()
        if delayedUpdater ~= nil then
            delayedUpdater:Cancel()
            delayedUpdater = nil
            -- print("Updater killed, time: ", GetTime())
        end
    end

    local function UpdateAfterDelay()
        KillUpdater()
        
        -- print("new updater sheduled, time: ", GetTime())
        delayedUpdater = C_Timer.NewTimer(updateDelaySec, function()
            local currentTime = GetTime()

            local hasDebuff = ns.IsCdmAuraActive(spellId, EssentialCooldownViewer)
            local hasValidTarget = HasValidTarget()
            local fadesSoon = lastSpellcastTime ~= nil and lastTargetChangeTime ~= nil and
                lastSpellcastTime > lastTargetChangeTime and hasDebuff and (lastSpellcastTime + durationSec - showThreshold <= currentTime)
            
            if fadesSoon or (hasValidTarget and not hasDebuff) then
                cdWidget:Show()
            else
                cdWidget:Hide()
            end
            -- print("updater finished, time: ", GetTime())
        end)
    end

    local function OnEvent(self, event, ...)
        if event == "SPELL_UPDATE_COOLDOWN" then
            local spellID, _, _, _, _ = ...
            if spellID ~= spellId then
                return
            end
            UpdateAfterDelay()
            C_Timer.After(durationSec, UpdateAfterDelay)
        end

        if event == "PLAYER_TARGET_CHANGED" then
            KillUpdater()
            cdWidget:Hide()
            cdWidget:StopCooldown()
            lastTargetChangeTime = GetTime()
            lastSpellcastTime = nil
            UpdateAfterDelay()
        end

        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            local unitTarget, _, spellID, _ = ...
            if unitTarget ~= "player" or spellID ~= spellId then
                return
            end
            lastSpellcastTime = GetTime()
            C_Timer.After(updateDelaySec + 0.05, function()  -- to avoid seeing desaturated icon for a while
                if lastSpellcastTime ~= nil then
                    cdWidget:SetCooldown(lastSpellcastTime, durationSec)
                end
            end)
            local updateTime = durationSec - showThreshold
            -- print("Updater sheduled in ", updateTime, " sec")
            C_Timer.After(updateTime, UpdateAfterDelay)
        end

        if event == "PLAYER_ENTERING_WORLD" then
            UpdateAfterDelay()
        end

    end

    cdWidget:SetEventsHandler(OnEvent, { "SPELL_UPDATE_COOLDOWN", "PLAYER_TARGET_CHANGED", "UNIT_SPELLCAST_SUCCEEDED", "PLAYER_ENTERING_WORLD" })
end

function ns.AddBuffTracker(cdWidget, spellId, showThreshold, durationSec)
    cdWidget:Hide()

    local updateDelaySec = 0.1
    local delayedUpdater = nil
    local lastSpellcastTime = nil

    local function KillUpdater()
        if delayedUpdater ~= nil then
            delayedUpdater:Cancel()
            delayedUpdater = nil
            -- print("Updater killed, time: ", GetTime())
        end
    end

    local function UpdateAfterDelay()
        KillUpdater()
        
        -- print("new updater sheduled, time: ", GetTime())
        delayedUpdater = C_Timer.NewTimer(updateDelaySec, function()
            local currentTime = GetTime()

            local hasBuff = ns.IsCdmAuraActive(spellId, BuffIconCooldownViewer)

            if not hasBuff then
                cdWidget:StopCooldown()
                cdWidget:Show()
                -- print("spellid ", spellId, " shown")
            else  -- has buff
                local fadesSoon = lastSpellcastTime ~= nil and hasBuff and lastSpellcastTime + durationSec - showThreshold <= currentTime
                if fadesSoon then
                    cdWidget:Show()
                    -- print("spellid ", spellId, " desaturated")
                else
                    cdWidget:Hide()
                    -- print("spellid ", spellId, " hidden")
                end
            end
        end)
    end

    local function OnEvent(self, event, ...)
        if event == "SPELL_UPDATE_COOLDOWN" then
            local spellID, _, _, _, _ = ...
            if spellID ~= spellId then
                return
            end
            UpdateAfterDelay()
            C_Timer.After(durationSec, UpdateAfterDelay)
        end

        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            local unitTarget, _, spellID, _ = ...
            if unitTarget ~= "player" or spellID ~= spellId then
                return
            end
            lastSpellcastTime = GetTime()
            C_Timer.After(updateDelaySec + 0.05, function()  -- to avoid seeing desaturated icon for a while
                if lastSpellcastTime ~= nil then
                    cdWidget:SetCooldown(lastSpellcastTime, durationSec)
                end
            end)
            local updateTime = durationSec - showThreshold
            C_Timer.After(updateTime, UpdateAfterDelay)
        end

        if event == "PLAYER_ENTERING_WORLD" then
            UpdateAfterDelay()
        end

        if event == "UNIT_AURA" then
            local unitTarget, _ = ...
            if unitTarget ~= "player" then
                return
            end
            UpdateAfterDelay()
        end

    end

    cdWidget:SetEventsHandler(OnEvent, { "SPELL_UPDATE_COOLDOWN", "UNIT_SPELLCAST_SUCCEEDED", "PLAYER_ENTERING_WORLD", "UNIT_AURA" })
end
