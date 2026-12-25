local addonName, ns = ...

-- this is the "hack" which allows us to check if the target has our debuff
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
