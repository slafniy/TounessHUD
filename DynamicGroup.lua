local addonName, ns = ...

function ns.CreateDynamicGroup(parent)
    parent = parent or UIParent
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetPoint("CENTER", parent, "CENTER", 0, -95)
    frame:SetHeight(300)  -- TODO: set dynamic?
    frame:SetWidth(300)
    local widgets = {}

    local obj = {
        frame = frame
    }

    local function UpdatePositions()
        print("UpdatePositions called!")
    end

    function obj:AddCdWidget(cdWidget)
        widgets[#widgets + 1] = cdWidget
        cdWidget:SetVisibilityChangedCallback(UpdatePositions)
        UpdatePositions()
    end

    return obj
end
