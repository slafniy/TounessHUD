local addonName, ns = ...

function ns.CreateDynamicGroup(parent, iconSize, iconSpacing)
    local parent = parent or UIParent
    local iconSize = iconSize or ns.DEFAULTS.iconSize
    local iconSpacing = iconSpacing or ns.DEFAULTS.iconSpacing
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetPoint("CENTER", parent, "CENTER", 0, -95)
    frame:SetHeight(iconSize)  -- TODO: set dynamic?
    local widgets = {}

    local obj = {}

    local function UpdatePositions()
        local visibleWidgets = {}
        for _, w in ipairs(widgets) do
            if w.isVisible then
                visibleWidgets[#visibleWidgets + 1] = w
            end
        end
        local startXOffset = (#visibleWidgets * iconSize + (#visibleWidgets - 1) * iconSpacing) / -2 + iconSize / 2
        for i = 0, #visibleWidgets - 1 do
            local currentXOffset = startXOffset + iconSize * i + iconSpacing * i
            visibleWidgets[i + 1]:SetPosition(currentXOffset, 0)
        end
        frame:SetWidth(#visibleWidgets * iconSize + (#visibleWidgets - 1) * iconSpacing)
    end

    function obj:AddCdWidget(spellParams)
        local spellId, showThreshold, trackType, cdOrDuration = unpack(spellParams)

        local w = ns.CreateCdWidget(spellId, frame, iconSize)
        widgets[#widgets + 1] = w
        w:SetVisibilityChangedCallback(UpdatePositions)

        if trackType == ns.TRACK_TYPE.SPELL then
            ns.AddSpellTracker(w, spellId, showThreshold, cdOrDuration)
        end

        if trackType == ns.TRACK_TYPE.DEBUFF then
            ns.AddDebuffTracker(w, spellId, showThreshold, cdOrDuration)
        end

        if trackType == ns.TRACK_TYPE.BUFF then
            ns.AddBuffTracker(w, spellId, showThreshold, cdOrDuration)
        end

        UpdatePositions()
    end

    return obj
end
