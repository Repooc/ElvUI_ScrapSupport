-- English (also used for enGB) localization.
local L = ElvUI[1].Libs.ACL:NewLocale('ElvUI', 'enUS', true, true)
if not L then return end

-- Plugin strings only; shared labels use ElvUI translations.
-- Replace true with a translated string. Keep every key unchanged.
-- Untranslated entries display their English key.

L["Addons on CurseForge"] = true
L["Addons on Wago"] = true
L["Community"] = true
L["Configure Scrap's junk rules, icons, and glow."] = true
L["CurseForge Page"] = true
L["Enable ElvUI's bag module and reload your UI to display Scrap markers. Help and download links remain available."] = true
L["Link to the latest development version."] = true
L["Open ElvUI Bag Settings"] = true
L["Open Scrap Settings"] = true
L["Scrap Support displays Scrap's junk icons and glow in ElvUI bags and banks. Configure junk rules and markers in Scrap."] = true
L["Scrap's item markers are unavailable. If Bagnon or Bagnonium is enabled, disable it and reload your UI to use Scrap Support."] = true
L["Scrap Support requires ElvUI %s or later. Update ElvUI, then reload your UI."] = true
L["Support"] = true
L["Supporters"] = true
L["Wago Page"] = true

-- Shared keys supplied by ElvUI and ElvUI_Options; do not redefine them here.
-- L["Development Version"]
-- L["Discord"]
-- L["Download"]
-- L["Help"]
-- L["Plugins"]
-- L["Ticket Tracker"]
