local E = unpack(ElvUI)
local EP = E.Libs.EP
local AddOnName = ...

local SS = E:NewModule(AddOnName, 'AceHook-3.0')

local function GetVersion()
	local version = C_AddOns.GetAddOnMetadata(AddOnName, 'Version') or ''
	if version == '' or version:find('project%-version') then
		local previousVersion = C_AddOns.GetAddOnMetadata(AddOnName, 'X-PreviousVersion') or '0.0.0'
		return previousVersion..'-git'
	end

	return (version:gsub('^v(%d)', '%1'))
end

SS.Title = C_AddOns.GetAddOnMetadata(AddOnName, 'Title')
SS.Version = GetVersion()

local function Initialize()
	EP:RegisterPlugin(AddOnName, function() SS:GetOptions() end, nil, SS.Version)
	SS:Initialize()
end
EP:HookInitialize(SS, Initialize)
