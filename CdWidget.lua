local addonName, ns = ...

local DEFAULTS = {
    iconSize = 45,
    iconSpacing = 1,
    durationShowThreshold = 0.33
}

ns.DEFAULTS = DEFAULTS

function ns.CreateCdWidget(spellId, parent, iconSize)
    iconSize = iconSize or DEFAULTS.iconSize

    local visibilityChangedCallback = nil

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

    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(iconSize, iconSize)
    frame:SetPoint("CENTER", parent, "CENTER", 0, 0)

    local texture = frame:CreateTexture(nil, "ARTWORK")
    texture:SetAllPoints(frame)
    texture:SetTexture(iconId)

    -- cooldown frame
    local cdFrame = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
    cdFrame:SetAllPoints(frame)
    cdFrame:SetDrawEdge(false)
    cdFrame:SetDrawBling(false)


    cdFrame:HookScript("OnShow", function()
        texture:SetDesaturated(true)
    end)
    
    cdFrame:HookScript("OnHide", function()
        texture:SetDesaturated(false)
    end)

    -- return object that wraps all local context via closure
    local cdWidget = {
        isVisible = true
    }

    function cdWidget:SetPosition(x, y)
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", parent, "CENTER", x, y)
    end

    function cdWidget:Hide()
        frame:Hide()
        cdFrame:Hide()
        cdWidget.isVisible = false
        if visibilityChangedCallback ~= nil then
            visibilityChangedCallback()
        end
    end

    function cdWidget:Show()
        frame:Show()
        cdFrame:Show()
        cdWidget.isVisible = true
        if visibilityChangedCallback ~= nil then
            visibilityChangedCallback()
        end
    end

    function cdWidget:SetEventsHandler(func, events)
        for _, event in ipairs(events) do
            frame:RegisterEvent(event)
        end
        frame:SetScript("OnEvent", func)
    end

    function cdWidget:SetCooldownFromDurationObject(durationObj)
        cdFrame:SetCooldownFromDurationObject(durationObj, true)
    end

    function cdWidget:SetCooldown(start, duration)
        cdFrame:SetCooldown(start, duration)
    end

    function cdWidget:StopCooldown()
        cdFrame:Clear()    
    end

    function cdWidget:SetVisibilityChangedCallback(func)
        visibilityChangedCallback = func
    end

    return cdWidget
end

-- function ns.CreateDynamicGroup(parent)
--     parent = parent or UIParent
--     local frame = CreateFrame("Frame", nil, parent)

--     local obj = {}

--     function obj:AddCdWidget(icon)

--     end

--     return obj
-- end
