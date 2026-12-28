local _, CVARs = ...
CVARs:SetAddonOutput()
local cvars_settings = nil
local DEFAULT_WIDTH = 700
local DEFAULT_HEIGHT = 560
local CATEGORY_ORDER = {GAME = 1, GRAPHICS = 2, CVARS = 3}
local CATEGORY_META = {
    ["GAME"] = {
        ["icon"] = "Interface\\Icons\\INV_Misc_Gear_01",
        ["section"] = "LID_NAV_SYSTEM"
    },
    ["GRAPHICS"] = {
        ["icon"] = "Interface\\Icons\\INV_Misc_Gem_Diamond_02",
        ["section"] = "LID_NAV_DISPLAY"
    },
    ["CVARS"] = {
        ["icon"] = "Interface\\Icons\\INV_Misc_Wrench_01",
        ["section"] = "LID_NAV_SYSTEM"
    }
}
local ADDED = "2026-12-02"

local function CleanLabel(text)
    if text == nil then return "" end
    text = gsub(text, "%%[%-%+ #0-9%.]*[sdfxXeEgGiu]", "")
    text = gsub(text, "%s+", " ")
    text = strtrim(text)
    text = gsub(text, ":$", "")

    return strtrim(text)
end

local function CVarLabel(name)
    local key = "LID_" .. name
    local text = CVARs:Trans(key)
    if text == key then return name end

    return CleanLabel(text)
end

local function CVarTitle(name)
    local label = CVarLabel(name)
    if label == name then return name end

    return format("%s (%s)", label, name)
end

local function ValueText(checked)
    if checked then return CVARs:Trans("LID_TRUE") end

    return CVARs:Trans("LID_FALSE")
end

local function BuildSliderLabel(name)
    local label = CVARs:Trans("LID_SETVALUETO")
    local default = CVTAB and CVTAB["Default"] and CVTAB["Default"]["DEFAULTVALUE"] and CVTAB["Default"]["DEFAULTVALUE"][name]
    if default ~= nil then label = format("%s (%s: %s)", label, CVARs:Trans("LID_DEFAULT"), tostring(default)) end
    return label
end

local function Msg(name, set, value)
    if set == 1 then
        CVARs:MSG("|cff00ff00" .. CVARs:Trans("LID_MSGCVARSET", nil, CVarTitle(name), value))
    else
        CVARs:MSG("|cffff0000" .. CVARs:Trans("LID_MSGCVARUNSET", nil, CVarTitle(name)))
    end
end

function CVARs:CVARMsg(name)
    local set = CVTAB["Default"]["SETCVARS"][name]
    local val = CVTAB["Default"]["CVARSDB"][name]
    CVARs:SetCVarValue(name, val)
    Msg(name, set, ValueText(val == 1))
end

function CVARs:CVARMsgSlider(name)
    local set = CVTAB["Default"]["SETCVARSSLIDER"][name]
    local val = CVTAB["Default"]["CVARSDBSLIDER"][name]
    SetCVar(name, val)
    Msg(name, set, tostring(val))
end

local function GetCollapsed(key)
    if key == nil then return nil end
    if type(CVTAB) ~= "table" then return nil end
    if type(CVTAB["COLLAPSED"]) ~= "table" then return nil end

    return CVTAB["COLLAPSED"][key]
end

local function SetCollapsed(key, collapsed)
    if key == nil then return end
    if type(CVTAB) ~= "table" then return end
    if type(CVTAB["COLLAPSED"]) ~= "table" then CVTAB["COLLAPSED"] = {} end
    if collapsed then
        CVTAB["COLLAPSED"][key] = true
    else
        CVTAB["COLLAPSED"][key] = nil
    end
end

local function AddCVarCategory(name, level)
    local header = cvars_settings:AddCategory({
        ["label"] = CVarLabel(name),
        ["key"] = name,
        ["search"] = name,
        ["added"] = CVARs.CVarAdded[name],
        ["level"] = level or 2,
        ["hideInNav"] = true
    })

    function header:UpdateLabel()
        local text = CVarLabel(name)
        self.Label:SetText(text)
        CVARs.UI:SetLabel(self.element, text)
    end
end

local function GetVirtualParent(name)
    for parent, members in pairs(CVARs.VirtualCVars) do
        for index, member in ipairs(members) do
            if member == name then return parent, index end
        end
    end
end

local function AddSetCVarCheckbox(name, db, value, onToggle)
    return cvars_settings:AddCheckbox({
        ["label"] = "LID_SETCONSOLEVARIABLE",
        ["search"] = name,
        ["added"] = CVARs.CVarAdded[name],
        ["value"] = value == 1,
        ["func"] = function(checked)
            if checked then
                CVTAB["Default"][db][name] = 1
            else
                CVTAB["Default"][db][name] = 0
            end

            if onToggle then onToggle(checked) end
            if db == "SETCVARS" then
                CVARs:CVARMsg(name)
            else
                CVARs:CVARMsgSlider(name)
            end
        end
    })
end

function CVARs:InitSettings()
    CVTAB = CVTAB or {}
    CVTAB["Default"] = CVTAB["Default"] or {}
    CVTAB["Default"]["SETCVARS"] = CVTAB["Default"]["SETCVARS"] or {}
    CVTAB["Default"]["CVARSDB"] = CVTAB["Default"]["CVARSDB"] or {}
    CVTAB["Default"]["SETCVARSSLIDER"] = CVTAB["Default"]["SETCVARSSLIDER"] or {}
    CVTAB["Default"]["CVARSDBSLIDER"] = CVTAB["Default"]["CVARSDBSLIDER"] or {}
    CVTAB["Default"]["VMIN"] = CVTAB["Default"]["VMIN"] or {}
    CVTAB["Default"]["VMAX"] = CVTAB["Default"]["VMAX"] or {}
    CVTAB["Default"]["VDEC"] = CVTAB["Default"]["VDEC"] or {}
    CVTAB["Default"]["VSTE"] = CVTAB["Default"]["VSTE"] or {}
    CVTAB["Default"]["DEFAULTVALUE"] = CVTAB["Default"]["DEFAULTVALUE"] or {}
    if CVTAB["MMBTN"] == nil then CVTAB["MMBTN"] = CVARs:GetWoWBuild() ~= "RETAIL" end
    CVARs:InitLanguage({
        ["getDB"] = function() return CVTAB end,
        ["key"] = "LANGUAGE"
    })
    CVARs:InitAddonDesign({
        ["getDB"] = function() return CVTAB end,
        ["key"] = "DESIGN",
        ["default"] = "modern"
    })
    CVTAB["WHATSNEW"] = CVTAB["WHATSNEW"] or {}
    CVARs.WhatsNew = CVARs:CreateUIWhatsNew({
        ["name"] = "CVARsWhatsNew",
        ["title"] = format("|T%s:16:16:0:0|t CVARs v%s", CVARs:GetAddonIcon(), CVARs:GetVersion()),
        ["db"] = CVTAB["WHATSNEW"],
        ["since"] = ADDED,
        ["getSettings"] = function() return cvars_settings end
    })
    local savedWidth = CVARs:GV(CVTAB, "WINDOWWIDTH", DEFAULT_WIDTH)
    if savedWidth < 580 then savedWidth = DEFAULT_WIDTH end
    cvars_settings = CVARs:CreateUIWindow({
        ["name"] = "CVARsSettings",
        ["pTab"] = {"CENTER"},
        ["width"] = savedWidth,
        ["height"] = CVARs:GV(CVTAB, "WINDOWHEIGHT", DEFAULT_HEIGHT),
        ["minWidth"] = 580,
        ["minHeight"] = 300,
        ["navigation"] = "pages",
        ["navWidth"] = 192,
        ["design"] = CVARs:GetDesign(),
        ["onResize"] = function(width, height)
            CVARs:SV(CVTAB, "WINDOWWIDTH", width)
            CVARs:SV(CVTAB, "WINDOWHEIGHT", height)
        end,
        ["getCollapsed"] = function(key) return GetCollapsed(key) end,
        ["setCollapsed"] = function(key, collapsed) SetCollapsed(key, collapsed) end,
        ["title"] = format("|T%s:16:16:0:0|t CVARs v%s", CVARs:GetAddonIcon(), CVARs:GetVersion())
    })

    cvars_settings:SuspendLayout()
    cvars_settings:AddSearch()

    local cvarsSorted = {}
    for name in pairs(CVTAB["Default"]["SETCVARS"]) do
        local group = CVARs.CVarGroups[name]
        if CVARs:IsCVarAvailable(name) then
            tinsert(cvarsSorted, {name = name, slider = false, category = CVARs.CVarCategories[name] or "CVARS", group = group})
        end
    end

    for name in pairs(CVTAB["Default"]["SETCVARSSLIDER"]) do
        local group = CVARs.CVarGroups[name]
        if CVARs:IsCVarAvailable(name) then
            tinsert(cvarsSorted, {name = name, slider = true, category = CVARs.CVarCategories[name] or "CVARS", group = group})
        end
    end

    for _, entry in ipairs(cvarsSorted) do
        local parent, index = GetVirtualParent(entry.name)
        entry.parent = parent
        entry.sortName = parent and format("%s\001%02d", strlower(parent), index) or strlower(entry.name)
    end

    table.sort(
        cvarsSorted,
        function(a, b)
            local categoryA = CATEGORY_ORDER[a.category] or 99
            local categoryB = CATEGORY_ORDER[b.category] or 99
            if categoryA ~= categoryB then return categoryA < categoryB end
            local groupA = a.group or ""
            local groupB = b.group or ""
            if groupA ~= groupB then return groupA < groupB end

            return a.sortName < b.sortName
        end
    )

    local currentCategory = nil
    local currentGroup = nil
    for _, entry in ipairs(cvarsSorted) do
        local name = entry.name
        if currentCategory ~= entry.category then
            currentCategory = entry.category
            currentGroup = nil
            local meta = CATEGORY_META[currentCategory] or CATEGORY_META["CVARS"]
            cvars_settings:AddCategory({
                ["label"] = currentCategory == "CVARS" and "LID_CVARs" or "LID_" .. currentCategory,
                ["key"] = currentCategory,
                ["search"] = currentCategory,
                ["level"] = 1,
                ["navIcon"] = meta.icon,
                ["navSection"] = meta.section
            })
        end
        if entry.group and currentGroup ~= entry.group then
            currentGroup = entry.group
            cvars_settings:AddCategory({
                ["label"] = "LID_" .. currentGroup,
                ["key"] = currentCategory .. "_" .. currentGroup,
                ["search"] = currentGroup,
                ["level"] = 2
            })
        end

        if not entry.slider then
            local set = CVTAB["Default"]["SETCVARS"][name]
            AddCVarCategory(name, (entry.group and 3 or 2) + (entry.parent and 1 or 0))
            local setCb = AddSetCVarCheckbox(name, "SETCVARS", set, function() cvars_settings:UpdateDependencies() end)
            local valueBox = cvars_settings:AddCheckbox({
                ["search"] = name,
                ["added"] = CVARs.CVarAdded[name],
                ["value"] = CVTAB["Default"]["CVARSDB"][name] == 1,
                ["textFunc"] = function(cb) return CVARs:Trans("LID_SETVALUETO", nil, ValueText(cb:GetChecked())) end,
                ["func"] = function(checked)
                    if checked then
                        CVTAB["Default"]["CVARSDB"][name] = 1
                    else
                        CVTAB["Default"]["CVARSDB"][name] = 0
                    end

                    CVARs:CVARMsg(name)
                end
            })

            cvars_settings:AddDependency(valueBox, function() return CVTAB["Default"]["SETCVARS"][name] == 1 end, 1)
            cvars_settings:AddRequirement(valueBox, setCb)
        else
            local set = CVTAB["Default"]["SETCVARSSLIDER"][name]
            local value = CVTAB["Default"]["CVARSDBSLIDER"][name]
            if set == nil then set = 1 end
            if value == nil then value = 1 end
            AddCVarCategory(name, (entry.group and 3 or 2) + (entry.parent and 1 or 0))
            local setCb = AddSetCVarCheckbox(name, "SETCVARSSLIDER", set, function() cvars_settings:UpdateDependencies() end)
            local sliderTab = {
                ["label"] = BuildSliderLabel(name),
                ["search"] = name,
                ["value"] = value,
                ["min"] = CVTAB["Default"]["VMIN"][name] or 0,
                ["max"] = CVTAB["Default"]["VMAX"][name] or 9,
                ["step"] = CVTAB["Default"]["VSTE"][name] or 1,
                ["decimals"] = CVTAB["Default"]["VDEC"][name] or 0,
                ["func"] = function(newValue)
                    if newValue and CVTAB["Default"]["CVARSDBSLIDER"][name] ~= newValue then
                        CVTAB["Default"]["CVARSDBSLIDER"][name] = newValue
                        CVARs:CVARMsgSlider(name)
                    end
                end
            }
            local valueSlider = cvars_settings:AddSlider(sliderTab)
            local origUpdateLabel = valueSlider.UpdateLabel
            function valueSlider:UpdateLabel()
                sliderTab.label = BuildSliderLabel(name)
                if origUpdateLabel then origUpdateLabel(self) end
            end

            cvars_settings:AddDependency(valueSlider, function() return CVTAB["Default"]["SETCVARSSLIDER"][name] == 1 end, 1)
            cvars_settings:AddRequirement(valueSlider, setCb)
        end
    end

    cvars_settings:AddCategory({
        ["label"] = "LID_GENERAL",
        ["key"] = "GENERAL",
        ["search"] = "GENERAL",
        ["level"] = 1,
        ["navIcon"] = "Interface\\Icons\\Trade_Engineering",
        ["navSection"] = "LID_NAV_ADDON"
    })

    cvars_settings:AddAddonGeneralSettings({
        ["getDB"] = function() return CVTAB end,
        ["mmBtnName"] = "CVARs",
        ["mmBtnKey"] = "MMBTN",
        ["mmBtnDefault"] = CVARs:GetWoWBuild() ~= "RETAIL",
        ["compKey"] = "ADDONCOMPARTMENT",
        ["designAdded"] = "2026-12-28",
        ["compAdded"] = "2026-12-28",
        ["whatsNew"] = CVARs.WhatsNew,
        ["whatsNewAdded"] = ADDED
    })

    if CVARs:IsQuestSparkleSupported() then
        cvars_settings:AddCheckbox({
            ["label"] = "LID_QUESTSPARKLE",
            ["search"] = "QUESTSPARKLE",
            ["value"] = CVTAB["QUESTSPARKLE"] == true,
            ["func"] = function(value) CVARs:SetQuestSparkle(value) end
        })
    end

    cvars_settings:UpdateDependencies()
    cvars_settings:ResumeLayout()
    if C_Timer and C_Timer.After then
        C_Timer.After(2, function()
            if not InCombatLockdown() and CVARs.WhatsNew then CVARs.WhatsNew:ShowIfNew() end
        end)
    elseif not InCombatLockdown() and CVARs.WhatsNew then
        CVARs.WhatsNew:ShowIfNew()
    end
end

function CVARs:ToggleSettings()
    if cvars_settings == nil then return end
    cvars_settings:Toggle()
end

function CVARs:InitMinimapButton()
    CVTAB["MMBTNTAB"] = CVTAB["MMBTNTAB"] or {}
    if CVTAB["MMBTN"] == nil then CVTAB["MMBTN"] = CVARs:GetWoWBuild() ~= "RETAIL" end
    CVARs:CreateMinimapButton({
        ["name"] = "CVARs",
        ["icon"] = CVARs:GetAddonIcon(),
        ["dbtab"] = CVTAB,
        ["addoncompEnabled"] = CVTAB["ADDONCOMPARTMENT"] ~= false,
        ["vTT"] = {{format("|T%s:16:16:0:0|t CVARs", CVARs:GetAddonIcon()), "v" .. CVARs:GetVersion()}, {CVARs:Trans("LID_LEFTCLICK"), CVARs:Trans("LID_OPENSETTINGS")}, {CVARs:Trans("LID_RIGHTCLICK"), CVARs:Trans("LID_OPENSETTINGS")}, {CVARs:Trans("LID_SHIFTRIGHTCLICK"), CVARs:Trans("LID_HIDEMINIMAPBUTTON")}},
        ["funcL"] = function() CVARs:ToggleSettings() end,
        ["funcR"] = function() CVARs:ToggleSettings() end,
        ["funcSR"] = function()
            CVTAB["MMBTN"] = false
            CVARs:HideMMBtn("CVARs")
            if cvars_settings then cvars_settings:SyncMMBtn("CVARs", false) end
        end,
        ["dbkey"] = "MMBTN"
    })

    CVARs:AddSlash("cvars", CVARs.ToggleSettings)
end
