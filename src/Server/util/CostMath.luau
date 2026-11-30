-- Pure upgrade cost formula. Config owns the data; this owns the calculation.

local CostMath = {}

function CostMath.Cost(base: number, growth: number, rank: number, max: number): number?
	if rank >= max then
		return nil
	end
	return math.ceil(base * (growth ^ rank))
end

return CostMath
