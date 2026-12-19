local addonName, ns = ...

-- this is the "hack" which allows us to check if the target has our debuff
function ns.IsCdmDebuffActive(spellId)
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

-- returns target GUID if target exists, not dead, can be attacked and the GUID is not secret, otherwise returns nil
function ns.GetCurrentTargetGuidOrNil()
    if not UnitExists("target") or UnitIsDead("target") or not UnitCanAttack("player", "target") then
        return nil
    end

    local targetGUID = UnitGUID("target")
    if not canaccessvalue(targetGUID) then
        return nil
    end

    return targetGUID
end
