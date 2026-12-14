local addonName, ns = ...

local DEFAULTS = {
    iconSize = 48
}

function ns.CreateCdWidget(spellId, iconSize)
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

    -- cooldown frame
    local cdFrame = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
    cdFrame:SetAllPoints(frame)
    cdFrame:SetDrawEdge(false)

    local obj = {}

    --
    -- "Methods" below
    --
    function obj:RunCooldown(cd)
        cdFrame:SetCooldown(GetTime(), cd)
    end

    return obj
end
