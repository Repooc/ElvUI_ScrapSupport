local E, L = unpack(ElvUI)
local EP = E.Libs.EP
local AddOnName = ...

local SS = E:NewModule(AddOnName, 'AceHook-3.0')
SS.RequiredVersion = 16.04

function SS:ParseVersionString()
	local version = C_AddOns.GetAddOnMetadata(AddOnName, 'Version') or ''
	local previousVersion = C_AddOns.GetAddOnMetadata(AddOnName, 'X-PreviousVersion') or '0.0.0'
	if version == '' or version:find('project%-version') then
		return previousVersion, previousVersion..'-git', nil, true
	end

	local release, extra = version:match('^v?(%d[%d.]*)(.*)')
	if release and not release:find('%.%.') and not release:find('%.$') and (extra == '' or extra:find('^[-+]')) then
		return release, release..extra, extra ~= ''
	end

	-- Untagged packages can use a bare commit hash as their version.
	return previousVersion, version, true
end

SS.Title = C_AddOns.GetAddOnMetadata(AddOnName, 'Title')
SS.version, SS.versionString, SS.versionDev, SS.versionGit = SS:ParseVersionString()

local function Initialize()
	if (E.version or 0) < SS.RequiredVersion then
		E:Print(string.format(L["Scrap Support requires ElvUI %s or later. Update ElvUI, then reload your UI."], SS.RequiredVersion))
		return
	end
	EP:RegisterPlugin(AddOnName, function() SS:GetOptions() end, nil, SS.versionString)
	SS:Initialize()
end
EP:HookInitialize(SS, Initialize)
