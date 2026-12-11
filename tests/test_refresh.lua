-- Run from the repository root: lua tests/test_refresh.lua (Lua 5.1+).
local hooks, visited = {}, {}
local B = {}
local E = { GetModule = function() return B end }
ElvUI = { E }
unpack = unpack or table.unpack

local function texture()
	return { SetShown = function(self, shown) self.shown = not not shown end }
end

Scrap = {
	sets = { icons = true, glow = true },
	Spotlight = { Icons = {}, Glows = {} },
	IsJunk = function(_, itemID, bagID, slotID)
		visited[bagID..':'..slotID] = true
		return itemID == 100
	end,
	RegisterSignal = function(_, _, callback) hooks.signal = callback end,
}
function Scrap.Spotlight:NewGlow(slot)
	local glow = texture()
	self.Glows[slot] = glow
	return glow
end
function hooksecurefunc(object, method, callback)
	hooks[object == B and 'slot' or 'toggle'] = callback
end
local empty = false
C_Container = { GetContainerItemID = function(bagID, slotID)
	if empty then return nil end
	return bagID == 0 and slotID == 1 and 100 or 200
end }

assert(loadfile('ElvUI_ScrapSupport/init.lua'))()
assert(pcall(hooks.signal), 'Refresh before bag creation should do nothing')

local function slot() return { JunkIcon = texture() } end
local backpack, laterSlot, lastBag = slot(), slot(), slot()
ElvUI_ContainerFrame = { Bags = {
	[0] = { numSlots = '1', [1] = backpack },
	[1] = {}, -- Not initialized yet; must not stop other bags.
	[2] = { numSlots = 2, [2] = laterSlot }, -- Missing first slot.
	[5] = { numSlots = 1, [1] = lastBag }, -- Modern reagent bag.
} }

for _, flavor in ipairs({ 'Retail', 'Forever', 'Classic', 'TBC', 'Wrath', 'Mists' }) do
	E.Retail = flavor == 'Retail'
	E.Modern = E.Retail or flavor == 'Forever'
	visited = {}
	hooks.signal()
	assert(visited['0:1'] and visited['2:2'] and visited['5:1'], flavor..': incomplete refresh')
	assert(backpack.JunkIcon.shown, flavor..': junk marker missing')
	assert(not laterSlot.JunkIcon.shown, flavor..': non-junk marker shown')
end

-- Empty slots must clear both markers, even after a prior junk result.
empty = true
hooks.toggle()
assert(not backpack.JunkIcon.shown, 'Empty slot retained junk icon')
assert(not Scrap.Spotlight.Glows[backpack].shown, 'Empty slot retained junk glow')
print('Refresh regression checks passed (six flavor configurations).')
