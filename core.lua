local AddonName, CVARs = ...
-- https://wowpedia.fandom.com/wiki/Console_variables
local CVARS_DEBUG = false
--[[ Minimap Button ]]
CVARs.CVarAdded = {}
function CVARs:AddCVar(name, toggle, value, category, group, added)
	CVARs.CVarCategories = CVARs.CVarCategories or {}
	CVARs.CVarGroups = CVARs.CVarGroups or {}
	CVARs.CVarCategories[name] = category
	CVARs.CVarGroups[name] = group
	CVARs.CVarAdded[name] = added
	CVTAB = CVTAB or {}
	CVTAB["Default"] = CVTAB["Default"] or {}
	CVTAB["Default"]["SETCVARS"] = CVTAB["Default"]["SETCVARS"] or {}
	CVTAB["Default"]["CVARSDB"] = CVTAB["Default"]["CVARSDB"] or {}
	if CVTAB["Default"]["SETCVARS"][name] == nil or CVTAB["Default"]["CVARSDB"][name] == nil then
		CVTAB["Default"]["SETCVARS"][name] = toggle
		CVTAB["Default"]["CVARSDB"][name] = value
	end
end

function CVARs:AddCVarSlider(name, toggle, value, vmin, vmax, vdec, vste, defaultValue, category, group)
	CVARs.CVarCategories = CVARs.CVarCategories or {}
	CVARs.CVarGroups = CVARs.CVarGroups or {}
	CVARs.CVarCategories[name] = category
	CVARs.CVarGroups[name] = group
	CVTAB = CVTAB or {}
	CVTAB["Default"] = CVTAB["Default"] or {}
	CVTAB["Default"]["SETCVARSSLIDER"] = CVTAB["Default"]["SETCVARSSLIDER"] or {}
	CVTAB["Default"]["CVARSDBSLIDER"] = CVTAB["Default"]["CVARSDBSLIDER"] or {}
	CVTAB["Default"]["VMIN"] = CVTAB["Default"]["VMIN"] or {}
	CVTAB["Default"]["VMAX"] = CVTAB["Default"]["VMAX"] or {}
	CVTAB["Default"]["VDEC"] = CVTAB["Default"]["VDEC"] or {}
	CVTAB["Default"]["VSTE"] = CVTAB["Default"]["VSTE"] or {}
	CVTAB["Default"]["DEFAULTVALUE"] = CVTAB["Default"]["DEFAULTVALUE"] or {}
	if CVTAB["Default"]["SETCVARSSLIDER"][name] == nil or CVTAB["Default"]["CVARSDBSLIDER"][name] == nil or CVTAB["Default"]["VMIN"] == nil or CVTAB["Default"]["VMAX"] == nil or CVTAB["Default"]["VDEC"] == nil or CVTAB["Default"]["VSTE"] == nil then
		CVTAB["Default"]["SETCVARSSLIDER"][name] = toggle
		CVTAB["Default"]["CVARSDBSLIDER"][name] = value
		CVTAB["Default"]["VMIN"][name] = vmin or 0
		CVTAB["Default"]["VMAX"][name] = vmax or 1
		CVTAB["Default"]["VDEC"][name] = vdec or 0
		CVTAB["Default"]["VSTE"][name] = vste or 1
	end

	if CVTAB["Default"]["DEFAULTVALUE"][name] == nil then CVTAB["Default"]["DEFAULTVALUE"][name] = defaultValue or nil end
end

CVARs.OptionalCVars = {
	showInGameNavigation = true,
	nameplateShowFriends = true,
	nameplateShowFriendlyPlayers = true,
}

CVARs.VirtualCVars = {
	ALLNAMEPLATES = {"nameplateShowEnemies", "nameplateShowFriendlyPlayers", "nameplateShowFriends", "nameplateShowFriendlyNpcs"},
}

CVARs.RefreshCVars = {
	nameplateShowEnemies = true,
	nameplateShowFriendlyPlayers = true,
	nameplateShowFriends = true,
	nameplateShowFriendlyNpcs = true,
}

function CVARs:WriteCVar(name, val, refresh)
	if refresh and CVARs.RefreshCVars[name] and GetCVar(name) ~= nil then
		local other = "1"
		if tostring(val) == "1" then other = "0" end
		SetCVar(name, other)
	end

	SetCVar(name, val)
end

function CVARs:SetCVarValue(name, val, refresh)
	local members = CVARs.VirtualCVars[name]
	if members == nil then
		CVARs:WriteCVar(name, val, refresh)

		return
	end

	for _, member in ipairs(members) do
		if CVTAB["Default"]["SETCVARS"][member] ~= 1 and GetCVar(member) ~= nil then CVARs:WriteCVar(member, val, refresh) end
	end
end

function CVARs:ApplyCVars(refresh)
	for name, val in pairs(CVTAB["Default"]["CVARSDB"]) do
		local enabled = CVTAB["Default"]["SETCVARS"][name]
		if enabled == 1 and not CVARs.VirtualCVars[name] and CVARs:IsCVarAvailable(name) then CVARs:WriteCVar(name, val, refresh) end
	end

	for name in pairs(CVARs.VirtualCVars) do
		if CVTAB["Default"]["SETCVARS"][name] == 1 then CVARs:SetCVarValue(name, CVTAB["Default"]["CVARSDB"][name], refresh) end
	end

	for name, val in pairs(CVTAB["Default"]["CVARSDBSLIDER"]) do
		local enabled = CVTAB["Default"]["SETCVARSSLIDER"][name]
		if enabled == 1 and CVARs:IsCVarAvailable(name) then SetCVar(name, val) end
	end
end

function CVARs:QueueApplyCVars()
	C_Timer.After(1, function()
		if InCombatLockdown() then
			CVARs.EventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")

			return
		end

		CVARs:ApplyCVars(true)
	end)
end

function CVARs:IsCVarAvailable(name)
	if CVARs.CVarGroups[name] ~= "HDR" and not CVARs.OptionalCVars[name] then return true end

	return GetCVar(name) ~= nil
end

CVARs.QuestSparkle = {
	["SPARKLES"] = {
		outlineModeShowLootEffectWhenDisabled = "1",
		graphicsOutlineMode = "0",
		OutlineEngineMode = "0",
		raidGraphicsOutlineMode = "0",
		RAIDOutlineEngineMode = "0",
	},
	["DISABLED"] = {
		outlineModeShowLootEffectWhenDisabled = "0",
		graphicsOutlineMode = "2",
		OutlineEngineMode = "2",
		raidGraphicsOutlineMode = "2",
		RAIDOutlineEngineMode = "2",
	},
	["SPARKLEWATCH"] = {
		graphicsquality = true,
		raidgraphicsquality = true,
	},
}

for name in pairs(CVARs.QuestSparkle["SPARKLES"]) do
	CVARs.QuestSparkle["SPARKLEWATCH"][strlower(name)] = true
end

function CVARs:IsQuestSparkleSupported()
	return GetCVar("outlineModeShowLootEffectWhenDisabled") ~= nil
end

function CVARs:ApplyQuestSparkleTable(tab)
	for name, val in pairs(tab) do
		local current = GetCVar(name)
		if current ~= nil and current ~= val then SetCVar(name, val) end
	end
end

function CVARs:UpdateQuestSparkle()
	if CVTAB == nil or not CVTAB["QUESTSPARKLE"] then return end
	if not CVARs:IsQuestSparkleSupported() then return end
	CVARs:ApplyQuestSparkleTable(CVARs.QuestSparkle["SPARKLES"])
end

function CVARs:SetQuestSparkle(enabled)
	CVTAB["QUESTSPARKLE"] = enabled
	if enabled then
		CVARs:UpdateQuestSparkle()
	elseif CVARs:IsQuestSparkleSupported() then
		CVARs:ApplyQuestSparkleTable(CVARs.QuestSparkle["DISABLED"])
	end
end

function CVARs:QueueQuestSparkleUpdate()
	if CVARs.QuestSparkle["PENDING"] then return end
	CVARs.QuestSparkle["PENDING"] = true
	C_Timer.After(0.1, function()
		CVARs.QuestSparkle["PENDING"] = false
		CVARs:UpdateQuestSparkle()
	end)
end

function CVARs:OnInitialize(event, ...)
	if event == "ADDON_LOADED" then
		local addonName = select(1, ...)
		if addonName == AddonName then
			CVARs:SetVersion()
			for i = 1, 100 do
				if GetCVar("nameplateMaxDistance") ~= nil then
					local currentDist = tonumber(GetCVar("nameplateMaxDistance"))
					if i > currentDist then
						SetCVar("nameplateMaxDistance", i)
						currentDist = tonumber(GetCVar("nameplateMaxDistance"))
						if currentDist ~= i then break end
					end
				end
			end

			CVTAB = CVTAB or {}
			CVTAB["Default"] = CVTAB["Default"] or {}
			CVTAB["Default"]["SETCVARS"] = CVTAB["Default"]["SETCVARS"] or {}
			CVTAB["Default"]["CVARSDB"] = CVTAB["Default"]["CVARSDB"] or {}
			--[[INIT CVARS]]
			CVARs:AddCVar("autoLootDefault", 1, 1, "GAME") -- Fast looting
			CVARs:AddCVar("enableFloatingCombatText", 1, 1, "GAME", "FLOATINGCOMBATTEXT") -- Combattext
			CVARs:AddCVar("floatingCombatTextCombatHealing", 1, 1, "GAME", "FLOATINGCOMBATTEXT") -- Combattext:Healing
			CVARs:AddCVar("floatingCombatTextReactives", 1, 1, "GAME", "FLOATINGCOMBATTEXT") -- Combattext:Reactives
			CVARs:AddCVar("xpBarText", 1, 1, "GAME") -- Show XP Text
			CVARs:AddCVar("showTargetCastbar", 1, 1, "GAME") -- Show Target Castbar
			CVARs:AddCVar("windowResizeLock", 0, 0, "GRAPHICS") -- Game Window Mode Resize Lock
			CVARs:AddCVar("ALLNAMEPLATES", 0, 1, "GAME", "NAMEPLATES", "2026-12-02")
			CVARs:AddCVar("nameplateMotion", 1, 1, "GAME", "NAMEPLATES") -- Nameplate stacking
			CVARs:AddCVar("nameplateShowEnemies", 0, 0, "GAME", "NAMEPLATES") -- Show Nameplates: Enemies
			CVARs:AddCVar("nameplateShowFriends", 0, 0, "GAME", "NAMEPLATES") -- Show Nameplates: Friends
			CVARs:AddCVar("nameplateShowFriendlyNpcs", 0, 0, "GAME", "NAMEPLATES") -- Show Nameplates: Friendly Npcs
			CVARs:AddCVar("nameplateShowFriendlyPlayers", 0, 0, "GAME", "NAMEPLATES", "2026-12-02")
			CVARs:AddCVar("ActionButtonUseKeyDown", 0, 1, "GAME")
			CVARs:AddCVar("ResampleAlwaysSharpen", 1, 1, "GRAPHICS")
			CVARs:AddCVar("cameraReduceUnexpectedMovement", 0, 1, "GAME")
			CVARs:AddCVar("showPartyPets", 0, 1, "GAME")
			CVARs:AddCVar("threatShowNumeric", 0, 1, "GAME")
			CVARs:AddCVar("showInGameNavigation", 0, 1, "GAME")
			CVARs:AddCVar("volumeFog", 0, 0, "GRAPHICS", "FOG")
			CVARs:AddCVar("volumeFogInterior", 0, 1, "GRAPHICS", "FOG")
			CVARs:AddCVar("RAIDVolumeFog", 0, 0, "GRAPHICS", "FOG")
			--CVARs:AddCVarSlider(name, toggle, value, vmin, vmax, vdec, vste)
			CVARs:AddCVarSlider("cameraDistanceMaxZoomFactor", 0, 4.0, 0, 4.0, 1, 0.1, 1.900000, "GAME")
			CVARs:AddCVarSlider("nameplateOverlapH", 0, 0.8, 0, 10, 2, 0.01, 0.8, "GAME", "NAMEPLATES")
			CVARs:AddCVarSlider("nameplateOverlapV", 0, 1.1, 0, 10, 2, 0.01, 1.1, "GAME", "NAMEPLATES")
			CVARs:AddCVarSlider("nameplateOtherTopInset", 0, 0.08, 0, 0.50, 2, 0.01, 0.08, "GAME", "NAMEPLATES")
			CVARs:AddCVarSlider("nameplateOtherBottomInset", 0, 0.10, 0, 0.50, 2, 0.01, 0.10, "GAME", "NAMEPLATES")
			CVARs:AddCVarSlider("cameraFov", 0, 90, 50, 90, 0, 1, 90, "GRAPHICS")
			CVARs:AddCVarSlider("WorldTextScale", 0, 1.0, 0.01, 4.00, 2, 0.01, 1.0, "GAME", "FLOATINGCOMBATTEXT")
			CVARs:AddCVarSlider("WorldTextScreenY", 0, 0.015, 0.001, 2.000, 3, 0.001, 0.015, "GAME", "FLOATINGCOMBATTEXT")
			CVARs:AddCVarSlider("WorldTextCritScreenY", 0, 0.0275, 0.0001, 2.0000, 4, 0.0001, 0.0275, "GAME", "FLOATINGCOMBATTEXT")
			CVARs:AddCVarSlider("SoftTargetInteractRange", 0, 10, 1, 40, 1, 1, 1, "GAME")
			CVARs:AddCVarSlider("SpellQueueWindow", 0, 400, 0, 400, 0, 1, 400, "GAME")
			CVARs:AddCVarSlider("volumeFogLevel", 0, 2, 0, 3, 0, 1, 2, "GRAPHICS", "FOG")
			CVARs:AddCVarSlider("RAIDVolumeFogLevel", 0, 2, 0, 3, 0, 1, 2, "GRAPHICS", "FOG")
			CVARs:AddCVar("HDROutput", 0, 0, "GRAPHICS", "HDR")
			CVARs:AddCVar("useHDRBrightness", 0, 0, "GRAPHICS", "HDR")
			CVARs:AddCVar("useHDRPeakBrightness", 0, 0, "GRAPHICS", "HDR")
			CVARs:AddCVarSlider("HDRFactor", 0, 2, 1, 10, 2, 0.01, 2, "GRAPHICS", "HDR")
			CVARs:AddCVarSlider("HDRBrightness", 0, 203, 1, 1000, 0, 1, 203, "GRAPHICS", "HDR")
			CVARs:AddCVarSlider("HDRPeakBrightness", 0, 400, 1, 4000, 0, 1, 400, "GRAPHICS", "HDR")
			--[[SETTING CVARS]]
			CVARs:ApplyCVars(false)
			CVARs:UpdateQuestSparkle()
			CVARs:InitMinimapButton()
			CVARs:InitSettings()
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
		local isInitialLogin, isReloadingUi = ...
		if isInitialLogin or isReloadingUi then CVARs:QueueApplyCVars() end
		CVARs:QueueQuestSparkleUpdate()
	elseif event == "PLAYER_REGEN_ENABLED" then
		CVARs.EventFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
		CVARs:ApplyCVars(true)
	elseif event == "CVAR_UPDATE" then
		local name = ...
		if CVARS_DEBUG then print("CVARS", event, ...) end
		if type(name) == "string" and CVARs.QuestSparkle["SPARKLEWATCH"][strlower(name)] then CVARs:QueueQuestSparkleUpdate() end
	end
end

local f = CreateFrame("FRAME")
CVARs.EventFrame = f
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("CVAR_UPDATE")
f:SetScript("OnEvent", CVARs.OnInitialize)
