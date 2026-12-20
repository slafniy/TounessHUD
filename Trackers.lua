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
    local debuffsCount = 0

    local function HasValidTarget()
        if UnitExists("target") and not UnitIsDead("target") and UnitCanAttack("player", "target") then
            return true
        end
        return false
    end

    local function PollSomeTime()
        local function Suicide()
            poller:Cancel()
            poller = nil
            pollEnd = nil
            -- print("Poller killed itself, time: ", GetTime())
        end
        
        if poller ~= nil then
            Suicide()
            pollEnd = GetTime() + 0.51
        end
        
        -- print("new poller, time: ", GetTime())
        poller = C_Timer.NewTicker(0.1, function()
            if pollEnd ~= nil and GetTime() > pollEnd then
                Suicide()
                return
            end
            
            local prevState = cdWidget.isVisible
            local hasDebuff = ns.IsCdmDebuffActive(spellId)

            if not HasValidTarget() or hasDebuff then
                cdWidget:Hide()
            else
                cdWidget:Show()
            end

            if hasDebuff and prevState ~= cdWidget.isVisible then
                debuffsCount = debuffsCount + 1
                -- print("Debuffs count: ", debuffsCount)
                C_Timer.After(durationSec, function()
                    debuffsCount = debuffsCount - 1
                    -- print("Debuffs count: ", debuffsCount)
                end)
            end

            if prevState ~= cdWidget.isVisible then
                Suicide()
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
            PollSomeTime()
        end
    end

    cdWidget:SetEventsHandler(OnEvent, { "SPELL_UPDATE_COOLDOWN", "PLAYER_TARGET_CHANGED" })
end
