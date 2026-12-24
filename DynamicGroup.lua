local addonName, ns = ...

function ns.CreateDynamicGroup(parent, iconSize, iconSpacing, growDirection)
    local parent = parent or UIParent
    local iconSize = iconSize or ns.DEFAULTS.iconSize
    local iconSpacing = iconSpacing or ns.DEFAULTS.iconSpacing
    local growDirection = growDirection or "HC"
    local frame = CreateFrame("Frame", nil, parent)
    
    frame:SetHeight(iconSize)  -- TODO: set dynamic?
    local widgets = {}

    local obj = {}

    local function GetVisibleWidgets()
        local visibleWidgets = {}
        for _, w in ipairs(widgets) do
            if w.isVisible then
                visibleWidgets[#visibleWidgets + 1] = w
            end
        end
        return visibleWidgets
    end

    local function UpdatePositionsHL()
        local visibleWidgets = GetVisibleWidgets()
        for i = 0, #visibleWidgets - 1 do
            local currentXOffset = (iconSize / -2) - iconSize * i - iconSpacing * i
            visibleWidgets[i + 1]:SetPosition(currentXOffset, 0)
        end
        frame:SetWidth(#visibleWidgets * iconSize + (#visibleWidgets - 1) * iconSpacing)
    end

    local function UpdatePositionsHC()
        local visibleWidgets = GetVisibleWidgets()
        local startXOffset = (#visibleWidgets * iconSize + (#visibleWidgets - 1) * iconSpacing) / -2 + iconSize / 2
        for i = 0, #visibleWidgets - 1 do
            local currentXOffset = startXOffset + iconSize * i + iconSpacing * i
            visibleWidgets[i + 1]:SetPosition(currentXOffset, 0)
        end
        frame:SetWidth(#visibleWidgets * iconSize + (#visibleWidgets - 1) * iconSpacing)
    end

    local updatePositionsFunc = ({
        HC = UpdatePositionsHC,
        HL = UpdatePositionsHL
    })[growDirection]

    function obj:SetPosition(x, y)
        frame:SetPoint("CENTER", parent, "CENTER", x, y)
    end

    function obj:AddCdWidget(spellParams)
        local spellId, showThreshold, trackType, cdOrDuration = unpack(spellParams)

        local w = ns.CreateCdWidget(spellId, frame, iconSize)
        widgets[#widgets + 1] = w
        w:SetVisibilityChangedCallback(updatePositionsFunc)

        if trackType == ns.TRACK_TYPE.SPELL then
            ns.AddSpellTracker(w, spellId, showThreshold, cdOrDuration)
        end

        if trackType == ns.TRACK_TYPE.DEBUFF then
            ns.AddDebuffTracker(w, spellId, showThreshold, cdOrDuration)
        end

        if trackType == ns.TRACK_TYPE.BUFF then
            ns.AddBuffTracker(w, spellId, showThreshold, cdOrDuration)
        end

        updatePositionsFunc()
    end

    return obj
end
