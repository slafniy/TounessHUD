local addonName, ns = ...

local DEFAULTS = {
    iconSize = 48,
    iconSpacing = 1,
    durationShowThreshold = 0.33
}

ns.DEFAULTS = DEFAULTS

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
    local cdWidget = {
        isHidden = false,
        frame = frame,
        cdFrame = cdFrame,
        texture = texture
    }

    function cdWidget:SetPosition(x, y)
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", frame:GetParent(), "CENTER", x, y)
    end

    function cdWidget:Hide()
        frame:Hide()
        cdFrame:Hide()
        cdWidget.isHidden = true
    end

    function cdWidget:Show(desaturated)
        desaturated = desaturated or false
        texture:SetDesaturated(desaturated)
        frame:Show()
        cdFrame:Show()
        cdWidget.isHidden = false
    end

    return cdWidget
end

function ns.CreateDynamicGroup(parent)
    parent = parent or UIParent
    local frame = CreateFrame("Frame", nil, parent)

    local obj = {}

    function obj:AddCdWidget(icon)

    end

    return obj
end
