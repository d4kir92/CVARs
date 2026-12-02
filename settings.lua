local _, CVARs = ...
-- https://wowpedia.fandom.com/wiki/Console_variables
CVARs:SetAddonOutput()
local cvars_settings = nil
local DEFAULT_WIDTH = 520
local DEFAULT_HEIGHT = 520
local DISCORD = "discord.gg/bhMKRMCa8d"
local CATEGORY_ORDER = {GAME = 1, GRAPHICS = 2, CVARS = 3}
local ADDED = "2026-12-02"
local LANGUAGES = {{"English", "enUS"}, {"Deutsch", "deDE"}, {"Español (España)", "esES"}, {"Español (México)", "esMX"}, {"Français", "frFR"}, {"Italiano", "itIT"}, {"한국어", "koKR"}, {"Português (Brasil)", "ptBR"}, {"Русский", "ruRU"}, {"简体中文", "zhCN"}, {"繁體中文", "zhTW"}}
local languageNames = {}
for _, info in ipairs(LANGUAGES) do
    languageNames[info[2]] = info[1]
end

local dynamicLabels = {}
function CVARs:GetLanguage()
    local lang = type(CVTAB) == "table" and CVTAB["LANGUAGE"] or nil
    if lang ~= nil and languageNames[lang] ~= nil then return lang end
    if languageNames[GetLocale()] ~= nil then return GetLocale() end

    return "enUS"
end

CVARs.LibTrans = CVARs.Trans
function CVARs:Trans(key, lang, ...)
    return CVARs.LibTrans(self, key, lang or CVARs:GetLanguage(), ...)
end

function CVARs:SetLanguage(lang)
    if languageNames[lang] == nil or lang == CVARs:GetLanguage() then return end
    CVTAB = CVTAB or {}
    if lang == GetLocale() then
        CVTAB["LANGUAGE"] = nil
    else
        CVTAB["LANGUAGE"] = lang
    end

    CVARs:RefreshLanguage()
end

function CVARs:RefreshLanguage()
    if cvars_settings ~= nil then
        for _, entry in ipairs(dynamicLabels) do
            entry.tab.label = entry.func()
        end

        if cvars_settings.Footer then cvars_settings.Footer.Label:SetText(CVARs:Trans("LID_needmorecvars")) end
        cvars_settings:RefreshLanguage()
        if cvars_settings.cvarsRefreshLanguageButton then cvars_settings.cvarsRefreshLanguageButton() end
    end

    if CVARs.WhatsNew then CVARs.WhatsNew:RefreshLanguage() end
end

local function LanguageMenu(_, root)
    root:CreateTitle(CVARs:Trans("LID_LANGUAGE"))
    for _, info in ipairs(LANGUAGES) do
        local lang = info[2]
        root:CreateRadio(format("%s (%s)", info[1], lang), function() return CVARs:GetLanguage() == lang end, function() CVARs:SetLanguage(lang) end)
    end
end

function CVARs:AddLanguageButton(win)
    local parent = win.titleBar or win
    local button
    if CVARs:GetWoWBuild() == "RETAIL" and CVARs:CheckTemplates("WowStyle1DropdownTemplate") then
        button = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
        button:SetScale(0.8)
        button:SetSize(162.5, 25)
        button:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, -1.25)
        button:SetSelectionText(function() return languageNames[CVARs:GetLanguage()] end)
        button:SetTooltip(function(tooltip) tooltip:SetText(CVARs:Trans("LID_LANGUAGE")) end)
        button:SetupMenu(LanguageMenu)
    else
        button = CVARs:CreateButton(nil, parent)
        button:SetSize(130, 20)
        button:SetPoint("TOPLEFT", parent, "TOPLEFT", 7, -2)
        button.Arrow = button:CreateTexture(nil, "OVERLAY")
        button.Arrow:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
        button.Arrow:SetSize(16, 16)
        button.Arrow:SetPoint("RIGHT", button, "RIGHT", -2, 0)
        button:SetScript(
            "OnClick",
            function(sel)
                if MenuUtil and MenuUtil.CreateContextMenu then
                    MenuUtil.CreateContextMenu(sel, LanguageMenu)
                else
                    local current = 1
                    for index, info in ipairs(LANGUAGES) do
                        if info[2] == CVARs:GetLanguage() then current = index end
                    end

                    CVARs:SetLanguage(LANGUAGES[current % #LANGUAGES + 1][2])
                end
            end
        )

        button:SetScript(
            "OnEnter",
            function(sel)
                GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                GameTooltip:SetText(CVARs:Trans("LID_LANGUAGE"))
                GameTooltip:Show()
            end
        )

        button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end

    local function RefreshButton()
        button:SetText(languageNames[CVARs:GetLanguage()])
    end

    RefreshButton()
    win.Language = button

    return RefreshButton
end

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

local function AddDynamicLabel(tab, func)
    tab.label = func()
    tinsert(dynamicLabels, {tab = tab, func = func})

    return tab
end

local function AddCVarCategory(name, level)
    cvars_settings:AddCategory(AddDynamicLabel({
        ["key"] = name,
        ["search"] = name,
        ["added"] = CVARs.CVarAdded[name],
        ["level"] = level or 2
    }, function() return CVarLabel(name) end))
end

local function GetVirtualParent(name)
    for parent, members in pairs(CVARs.VirtualCVars) do
        for index, member in ipairs(members) do
            if member == name then return parent, index end
        end
    end
end

local function IndentOne(frame)
    if frame == nil then return end
    if frame.uiElement == nil then return end
    frame.uiElement.depth = frame.uiElement.depth + 1
end

local function SetCheckboxEnabled(cb, enabled)
    if cb == nil then return end
    cb:SetEnabled(enabled)
    if enabled then
        cb:SetAlpha(1)
    else
        cb:SetAlpha(0.5)
    end
end

local function SetSliderEnabled(holder, enabled)
    if holder == nil then return end
    if enabled then
        holder.slider:Enable()
        holder:SetAlpha(1)
    else
        holder.slider:Disable()
        holder:SetAlpha(0.5)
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

local function AddFooter()
    local footer = cvars_settings:AddFooter({["height"] = 24})
    footer.Label = footer:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    footer.Label:SetPoint("LEFT", footer, "LEFT", 4, 0)
    footer.Label:SetJustifyH("LEFT")
    footer.Label:SetText(CVARs:Trans("LID_needmorecvars"))
    local discord = CreateFrame("EditBox", "CVARsSettingsDiscord", footer, "InputBoxTemplate")
    discord:SetPoint("RIGHT", footer, "RIGHT", 0, 0)
    discord:SetSize(160, 22)
    discord:SetAutoFocus(false)
    discord:SetText(DISCORD)
    discord:SetScript(
        "OnTextChanged",
        function(sel)
            if sel:GetText() ~= DISCORD then sel:SetText(DISCORD) end
        end
    )

    discord:SetScript("OnEditFocusGained", function(sel) sel:HighlightText() end)
    discord:SetScript("OnEscapePressed", function(sel) sel:ClearFocus() end)
    discord:SetScript("OnEnterPressed", function(sel) sel:ClearFocus() end)
    footer.Label:SetPoint("RIGHT", discord, "LEFT", -8, 0)
    footer.Discord = discord
    cvars_settings.Footer = footer

    return footer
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
    CVTAB["WHATSNEW"] = CVTAB["WHATSNEW"] or {}
    CVARs.WhatsNew = CVARs:CreateUIWhatsNew({
        ["name"] = "CVARsWhatsNew",
        ["title"] = format("|T%s:16:16:0:0|t CVARs v%s", CVARs:GetAddonIcon(), CVARs:GetVersion()),
        ["db"] = CVTAB["WHATSNEW"],
        ["since"] = ADDED,
        ["getSettings"] = function() return cvars_settings end,
        ["addLanguageButton"] = function(win) return CVARs:AddLanguageButton(win) end
    })
    cvars_settings = CVARs:CreateUIWindow({
        ["name"] = "CVARsSettings",
        ["pTab"] = {"CENTER"},
        ["width"] = CVARs:GV(CVTAB, "WINDOWWIDTH", DEFAULT_WIDTH),
        ["height"] = CVARs:GV(CVTAB, "WINDOWHEIGHT", DEFAULT_HEIGHT),
        ["minWidth"] = 520,
        ["navigation"] = true,
        ["minHeight"] = 240,
        ["onResize"] = function(width, height)
            CVARs:SV(CVTAB, "WINDOWWIDTH", width)
            CVARs:SV(CVTAB, "WINDOWHEIGHT", height)
        end,
        ["getCollapsed"] = function(key) return GetCollapsed(key) end,
        ["setCollapsed"] = function(key, collapsed) SetCollapsed(key, collapsed) end,
        ["title"] = format("|T%s:16:16:0:0|t CVARs v%s", CVARs:GetAddonIcon(), CVARs:GetVersion())
    })

    cvars_settings.cvarsRefreshLanguageButton = CVARs:AddLanguageButton(cvars_settings)
    AddFooter()
    cvars_settings:SuspendLayout()
    cvars_settings:AddSearch()
    cvars_settings:AddCategory({
        ["label"] = "LID_GENERAL",
        ["key"] = "GENERAL",
        ["search"] = "GENERAL"
    })

    cvars_settings:AddCheckbox({
        ["label"] = "LID_MMBTN",
        ["search"] = "MMBTN",
        ["value"] = CVTAB["MMBTN"],
        ["func"] = function(value)
            CVTAB["MMBTN"] = value
            if CVTAB["MMBTN"] then
                CVARs:ShowMMBtn("CVARs")
            else
                CVARs:HideMMBtn("CVARs")
            end
        end
    })

    CVARs.WhatsNew:AddSettingsCheckbox(cvars_settings, ADDED)
    if CVARs:IsQuestSparkleSupported() then
        cvars_settings:AddCheckbox({
            ["label"] = "LID_QUESTSPARKLE",
            ["search"] = "QUESTSPARKLE",
            ["value"] = CVTAB["QUESTSPARKLE"] == true,
            ["func"] = function(value) CVARs:SetQuestSparkle(value) end
        })
    end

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
            cvars_settings:AddCategory({
                ["label"] = currentCategory == "CVARS" and "LID_CVARs" or "LID_" .. currentCategory,
                ["key"] = currentCategory,
                ["search"] = currentCategory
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
            local valueBox = nil
            AddCVarCategory(name, (entry.group and 3 or 2) + (entry.parent and 1 or 0))
            AddSetCVarCheckbox(name, "SETCVARS", set, function(checked) SetCheckboxEnabled(valueBox, checked) end)
            valueBox = cvars_settings:AddCheckbox({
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

            IndentOne(valueBox)
            SetCheckboxEnabled(valueBox, set == 1)
        else
            local set = CVTAB["Default"]["SETCVARSSLIDER"][name]
            local value = CVTAB["Default"]["CVARSDBSLIDER"][name]
            if set == nil then set = 1 end
            if value == nil then value = 1 end
            local label = CVARs:Trans("LID_SETVALUETO")
            local default = CVTAB["Default"]["DEFAULTVALUE"][name]
            if default ~= nil then label = format("%s (%s: %s)", label, CVARs:Trans("LID_DEFAULT"), default) end
            local valueSlider = nil
            AddCVarCategory(name, (entry.group and 3 or 2) + (entry.parent and 1 or 0))
            AddSetCVarCheckbox(name, "SETCVARSSLIDER", set, function(checked) SetSliderEnabled(valueSlider, checked) end)
            valueSlider = cvars_settings:AddSlider({
                ["label"] = label,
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
            })

            IndentOne(valueSlider)
            SetSliderEnabled(valueSlider, set == 1)
        end
    end

    cvars_settings:ResumeLayout()
    C_Timer.After(2, function() CVARs.WhatsNew:ShowIfNew() end)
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
        ["vTT"] = {{format("|T%s:16:16:0:0|t CVARs", CVARs:GetAddonIcon()),"v" .. CVARs:GetVersion()}, {CVARs:Trans("LID_LEFTCLICK"), CVARs:Trans("LID_OPENSETTINGS")}, {CVARs:Trans("LID_RIGHTCLICK"), CVARs:Trans("LID_OPENSETTINGS")}, {CVARs:Trans("LID_SHIFTRIGHTCLICK"), CVARs:Trans("LID_HIDEMINIMAPBUTTON")}},
        ["funcL"] = function() CVARs:ToggleSettings() end,
        ["funcR"] = function() CVARs:ToggleSettings() end,
        ["funcSR"] = function()
            CVTAB["MMBTN"] = false
            CVARs:HideMMBtn("CVARs")
        end,
        ["dbkey"] = "MMBTN"
    })

    CVARs:AddSlash("cvars", CVARs.ToggleSettings)
end
