-- Pure tycoon formula checks.
local TycoonMath = require("../../src/Server/util/TycoonMath")

local spec = {}

function spec.testDropIntervalSpeedsUpWithRank()
	assert(TycoonMath.DropInterval(2, 0) == 2, "base interval")
	assert(TycoonMath.DropInterval(2, 2) < 2, "higher rank drops faster")
	assert(TycoonMath.DropInterval(2, 10) > 0, "interval stays positive")
end

function spec.testConveyorSpeedScales()
	assert(TycoonMath.ConveyorSpeed(6, 0) == 6, "base speed")
	assert(TycoonMath.ConveyorSpeed(6, 5) > 6, "higher rank moves faster")
end

function spec.testCrateValueAndPayout()
	assert(TycoonMath.CrateValue(5, 0) == 5, "base value")
	assert(TycoonMath.CrateValue(5, 2) == 10, "value multiplier")
	assert(TycoonMath.Payout(5, 0, 3) == 15, "payout counts crates")
	assert(TycoonMath.Payout(5, 2, 3) == 30, "payout uses value rank")
end

function spec.testDropperCountClamps()
	assert(TycoonMath.DropperCount(1, 0, 6) == 1, "base dropper")
	assert(TycoonMath.DropperCount(1, 3, 6) == 4, "extra droppers")
	assert(TycoonMath.DropperCount(1, 10, 6) == 6, "clamped to max")
end

return spec
