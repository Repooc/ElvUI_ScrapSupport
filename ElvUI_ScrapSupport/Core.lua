local E = unpack(ElvUI)
local B = E:GetModule('Bags')
local AddOnName = ...
local SS = E:GetModule(AddOnName)

local _G = _G
local GetContainerItemID = C_Container and C_Container.GetContainerItemID or _G.GetContainerItemID
local Scrap = _G.Scrap

function SS:UpdateSlot(_, frame, bagID, slotID)
	if not self.Initialized or not frame then return end
	local Spotlight = Scrap and Scrap.Spotlight
	if not (Scrap and Scrap.sets and Spotlight and Spotlight.Icons and Spotlight.Glows) then return end
	local bag = frame.Bags[bagID]
	local slot = bag and bag[slotID]
	if not slot then return end

	local itemID = GetContainerItemID(bagID, slotID)
	local isJunk = itemID and Scrap:IsJunk(itemID, bagID, slotID)

	local showIcon = isJunk and Scrap.sets.icons
	local icon = slot.JunkIcon or Spotlight.Icons[slot]
	if not icon and showIcon then icon = Spotlight:NewIcon(slot) end
	if icon then icon:SetShown(showIcon) end

	local showGlow = isJunk and Scrap.sets.glow
	local glow = Spotlight.Glows[slot]
	if not glow and showGlow then glow = Spotlight:NewGlow(slot) end
	if glow then glow:SetShown(showGlow) end
end

function SS:UpdateAll()
	if not self.Initialized then return end
	for _, container in pairs(B.BagFrames) do
		for bagID in pairs(container.Bags) do
			local numSlots = B:GetContainerNumSlots(bagID)
			for slotID = 1, numSlots do
				self:UpdateSlot(nil, container, bagID, slotID)
			end
		end
	end
end

function SS:Initialize()
	if self.Initialized or not B.Initialized or not Scrap then return end
	self:SecureHook(B, 'UpdateSlot')
	self.Initialized = true
	self:UpdateAll()
end

if Scrap then
	-- WildAddon loads this module after Scrap's settings and Spotlight caches.
	local listener = Scrap:NewModule(AddOnName)
	function listener:OnLoad()
		self:RegisterSignal('LIST_CHANGED', function() SS:UpdateAll() end)
		SS:UpdateAll()
	end
end
