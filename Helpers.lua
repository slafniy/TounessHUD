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
                    -- print("Has debuff!")
                    return true
                end
            end
        end
    end
    -- print("No debuff!")
    return false
end

function ns.IsCdmAuraActive(spellId, viewer)
    for _, child in ipairs({ viewer:GetChildren() }) do
        if child and child.auraInstanceID then
            local cdId = child.cooldownID ---@diagnostic disable-line: undefined-field
            if cdId then
                local info = C_CooldownViewer.GetCooldownViewerCooldownInfo(cdId)
                if info.spellID == spellId then
                    return true
                end
            end
        end
    end
    return false
end
