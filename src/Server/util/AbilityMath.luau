-- Pure ability gating helpers. No Roblox globals.

local AbilityMath = {}

function AbilityMath.SlotRank(slot: string): number
	if slot == "Ultimate" then
		return 3
	elseif slot == "Slot2" then
		return 2
	elseif slot == "Slot1" then
		return 1
	end
	return 0
end

function AbilityMath.IsUnlocked(data, slot: string): boolean
	local rank = AbilityMath.SlotRank(slot)
	if rank == 0 then
		return true
	end
	return type(data) == "table" and (data.unlockedSlots or 0) >= rank
end

function AbilityMath.CooldownReady(now: number, lastUse: number?, cooldown: number): boolean
	if not lastUse then
		return true
	end
	return (now - lastUse) >= cooldown
end

function AbilityMath.ScaledPower(base: number, rank: number, perRank: number): number
	return base * (1 + perRank * rank)
end

return AbilityMath
