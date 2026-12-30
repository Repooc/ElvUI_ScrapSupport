local E = unpack(ElvUI)
local B = E:GetModule('Bags')
local AddOnName = ...
local SS = E:GetModule(AddOnName)

local Scrap2 = _G.Scrap2
local Spotlight = Scrap2 and Scrap2.Spotlight

function SS:UpdateSlot(_, frame, bagID, slotID)
	if not self.Initialized or not frame or not Spotlight.Buttons then return end
	local bag = frame.Bags[bagID]
	local slot = bag and bag[slotID]
	-- Spotlight tracks each button and refreshes it on LIST_CHANGED and TAGS_CHANGED.
	if slot then Spotlight:UpdateButton(slot) end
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
	if self.Initialized or not B.Initialized or not Spotlight then return end
	self:SecureHook(B, 'UpdateSlot')
	self.Initialized = true
	self:UpdateAll()
end

if Spotlight then
	-- ElvUI can initialize before Scrap2 has loaded its tags and button cache.
	local listener = Scrap2:NewModule(AddOnName)
	function listener:OnLoad()
		SS:UpdateAll()
	end
end
