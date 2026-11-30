-- Pure tycoon formulas. Testable in Lune without Roblox globals.

local TycoonMath = {}

function TycoonMath.DropInterval(base: number, rateRank: number): number
	return base / (1 + 0.15 * rateRank)
end

function TycoonMath.ConveyorSpeed(base: number, speedRank: number): number
	return base * (1 + 0.12 * speedRank)
end

function TycoonMath.CrateValue(base: number, valueRank: number): number
	return base * (1 + 0.5 * valueRank)
end

function TycoonMath.DropperCount(base: number, extraRank: number, max: number): number
	local count = base + extraRank
	if count > max then
		return max
	end
	return count
end

function TycoonMath.Payout(base: number, valueRank: number, count: number): number
	return math.floor(TycoonMath.CrateValue(base, valueRank) * count)
end

return TycoonMath
