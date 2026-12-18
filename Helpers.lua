local addonName, ns = ...

local DEFAULTS = {
    iconSize = 48,
    iconSpacing = 1
}

ns.DEFAULTS = DEFAULTS

function ns.CreateCdWidget(spellId, parent, iconSize)
    iconSize = iconSize or DEFAULTS.iconSize

    if parent == nil then
        error("CdWidget parent cannot be nil!")
    end

    if spellId == nil then
        error("spellId cannot be nil!")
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


    local obj = {
        baseCd = nil,
        actualCd = nil
    }

    -- Get base cd as a fail-safe option
    obj.baseCd = GetSpellBaseCooldown(spellId) / 1000
    print(string.format("Base %s cd = %s sec", spellId, obj.baseCd))

    --
    -- "Methods" below
    --
    function obj:RunCooldown(cd)
        if cd == nil or cd < 0 then
            error(string.format("Unexpected cd value: %s", cd))
        end
        texture:SetDesaturated(true)

        cdFrame:SetCooldown(GetTime(), cd)
        
        C_Timer.After(cd, function()
            texture:SetDesaturated(false)
        end)
    end

    function obj:CancelCooldown()
        cdFrame:Clear()
        texture:SetDesaturated(false);
    end

    function obj:SetPosition(x, y)
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", frame:GetParent(), "CENTER", x, y)
    end

    return obj
end

function ns.CreateDynamicGroup(parent)
    parent = parent or UIParent
    local frame = CreateFrame("Frame", nil, parent)

    local obj = {}

    function obj:AddCdWidget(icon)

    end

    return obj
end
