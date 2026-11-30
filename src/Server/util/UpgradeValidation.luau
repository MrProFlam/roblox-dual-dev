-- Pure validation helpers for upgrade purchases. No Roblox globals.

local UpgradeValidation = {}

function UpgradeValidation.IsValidRequest(request)
	if type(request) ~= "table" then
		return false
	end
	if request.category ~= "Base" and request.category ~= "Powers" then
		return false
	end
	return type(request.key) == "string" and request.key ~= ""
end

function UpgradeValidation.CanAfford(cash, cost)
	return type(cash) == "number" and type(cost) == "number" and cash >= cost
end

function UpgradeValidation.IsSlotUnlocked(data, key)
	local needed = if key == "Ultimate" then 3 elseif key == "Slot2" then 2 else 1
	return type(data) == "table" and (data.unlockedSlots or 0) >= needed
end

function UpgradeValidation.NextRank(ranks, key)
	local current = (type(ranks) == "table" and ranks[key]) or 0
	return current + 1
end

return UpgradeValidation
