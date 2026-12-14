local addonName, ns = ...

local DEFAULTS = {
    iconSize = 48
}

function ns.CreateIconFrame(spellId, iconSize)
    iconSize = iconSize or DEFAULTS.iconSize

    if spellId == nil then
        error("spellId cannot be nil!")
        return
    end

    local iconId = C_Spell.GetSpellTexture(spellId)
    if iconId == nil then
        error(format("Cannot get icon for spellId=%s", tostring(spellId)))
        return
    end

    local frame = CreateFrame("Frame", "nil", UIParent)
    frame:SetSize(48, 48)
    frame:SetPoint("CENTER", 0, 0)

    local texture = frame:CreateTexture(nil, "ARTWORK")
    texture:SetAllPoints(frame)
    texture:SetTexture(iconId)

    return frame
end
