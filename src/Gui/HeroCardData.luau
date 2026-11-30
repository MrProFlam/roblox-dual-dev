-- Pure helpers for the hero select screen. No Roblox services: Lune can test these.
local HeroCardData = {}

local SLOT_ORDER = { "Slot1", "Slot2", "Ultimate" }

function HeroCardData.PowerLines(powers)
	local lines = {}
	for _, slot in SLOT_ORDER do
		local power = powers[slot]
		if power then
			table.insert(lines, ("%s - %s: %s"):format(slot, power.Name, power.Description))
		end
	end
	return lines
end

function HeroCardData.IsLocked(state)
	return type(state) == "table" and state.hero ~= nil
end

function HeroCardData.PhaseOf(payload)
	if type(payload) == "table" then
		return payload.phase
	end
	return payload
end

return HeroCardData
