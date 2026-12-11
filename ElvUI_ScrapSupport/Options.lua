local E, L = unpack(ElvUI)
local AddOnName = ...
local SS = E:GetModule(AddOnName)
local B = E:GetModule('Bags')
local ACH = E.Libs.ACH

local function GetMainCategory()
	local rrp = E.Options.args.rrp
	if not rrp then
		rrp = ACH:Group('|cff00FF98Repooc Reforged|r |cffA330C9'..L["Plugins"]..'|r', nil, 6)
		E.Options.args.rrp = rrp
	end

	-- Share the legacy library's category without replacing other plugins or Help.
	if not rrp.args.help then
		local help = ACH:Group(L["Help"], nil, 99)
		rrp.args.help = help
		help.args.support = ACH:Group(L["Support"], nil, 1)
		help.args.support.inline = true
		local links = {
			{ 'curse', L["Addons on CurseForge"], 'https://legacy.curseforge.com/members/repooc/projects' },
			{ 'wago', L["Addons on Wago"], 'https://addons.wago.io/user/Repooc' },
			{ 'discord', L["Discord"], 'https://discord.com/channels/1162274244487561216/1168228923411284048' }
		}
		for index, link in ipairs(links) do
			local url = link[3]
			help.args.support.args[link[1]] = ACH:Execute(link[2], nil, index, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, url) end, nil, nil, 140)
		end

		local supporters = {
			'|cFF08E8DEBotanica|r',
			E:TextGradient('Eltreum', 0.50, 0.70, 1, 0.67, 0.95, 1),
			'Jiberish',
			E:TextGradient('Simpy but my name needs to be longer.', 0.18, 1.00, 0.49, 0.32, 0.85, 1.00, 0.55, 0.38, 0.85, 1.00, 0.55, 0.71, 1.00, 0.68, 0.32),
			'|cFFb8bb26Thurin|r',
			'Tsxy'
		}
		table.sort(supporters, function(a, b) return E:StripString(a) < E:StripString(b) end)
		help.args.supporters = ACH:Group(L["Supporters"], nil, 8)
		help.args.supporters.inline = true
		help.args.supporters.args.string = ACH:Description('|cff00FF98Repooc Reforged|r |cffA330C9'..L["Community"]..'|r|n'..table.concat(supporters, '|n'), 1, 'medium')
	end

	return rrp
end

function SS:GetOptions()
	local rrp = GetMainCategory()
	local title = SS.Title:gsub('^.-|r%s', '')
	local options = ACH:Group(title, nil, 7, 'tab')
	rrp.args.scrapsupport = options

	options.args.version = ACH:Header(title..' — |cff99ff33'..SS.versionString..'|r', 0)
	options.args.description = ACH:Description(L["Scrap Support displays Scrap's junk icons and glow in ElvUI bags and banks. Configure junk rules and markers in Scrap."], 1, 'medium')
	options.args.bagsDisabled = ACH:Description(L["Enable ElvUI's bag module and reload your UI to display Scrap markers. Help and download links remain available."], 2, 'medium', nil, nil, nil, nil, 'full', function() return B.Initialized end)
	options.args.spotlightDisabled = ACH:Description(L["Scrap's item markers are unavailable. If Bagnon or Bagnonium is enabled, disable it and reload your UI to use Scrap Support."], 3, 'medium', nil, nil, nil, nil, 'full', function() return _G.Scrap and _G.Scrap.Spotlight end)
	options.args.scrapSettings = ACH:Execute(L["Open Scrap Settings"], L["Configure Scrap's junk rules, icons, and glow."], 4, function()
		if C_AddOns.LoadAddOn('Scrap_Config') and _G.Scrap and _G.Scrap.Options then
			_G.Scrap.Options:Open()
		end
	end, nil, nil, 240)
	options.args.bagSettings = ACH:Execute(L["Open ElvUI Bag Settings"], nil, 5, function() E.Libs.AceConfigDialog:SelectGroup('ElvUI', 'bags') end, nil, nil, 240)

	local help = ACH:Group(L["Help"], nil, 99)
	options.args.help = help
	local support = ACH:Group(L["Support"], nil, 1)
	help.args.support = support
	support.inline = true
	local links = {
		{ 'wago', L["Wago Page"], 'https://addons.wago.io/addons/scrap-support-elvui-plugin' },
		{ 'curse', L["CurseForge Page"], 'https://www.curseforge.com/wow/addons/scrap-support-elvui-plugin' },
		{ 'git', L["Ticket Tracker"], 'https://github.com/Repooc/ElvUI_ScrapSupport/issues' },
		{ 'discord', L["Discord"], 'https://discord.com/channels/1162274244487561216/1168228923411284048' }
	}
	for index, link in ipairs(links) do
		local url = link[3]
		support.args[link[1]] = ACH:Execute(link[2], nil, index, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, url) end, nil, nil, 140)
	end
	local download = ACH:Group(L["Download"], nil, 2)
	help.args.download = download
	download.inline = true
	download.args.development = ACH:Execute(L["Development Version"], L["Link to the latest development version."], 1, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, 'https://github.com/Repooc/ElvUI_ScrapSupport/archive/refs/heads/main.zip') end, nil, nil, 140)
end
