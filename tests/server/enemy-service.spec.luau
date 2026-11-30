-- Pure enemy helpers.
local EnemyMath = require("../../src/Server/util/EnemyMath")

local spec = {}

function spec.testKindRotation()
	assert(EnemyMath.KindFor(1, false) == "Thug", "first is thug")
	assert(EnemyMath.KindFor(2, false) == "Thug", "second is thug")
	assert(EnemyMath.KindFor(3, false) == "Drone", "third is drone")
	assert(EnemyMath.KindFor(4, false) == "Brute", "fourth is brute")
	assert(EnemyMath.KindFor(1, true) == "Boss", "boss wave lead is boss")
end

function spec.testClamp()
	assert(EnemyMath.Clamp(5, 0, 10) == 5, "inside range")
	assert(EnemyMath.Clamp(-3, 0, 10) == 0, "clamped low")
	assert(EnemyMath.Clamp(12, 0, 10) == 10, "clamped high")
end

function spec.testRangeAndHealth()
	assert(EnemyMath.InAttackRange(3, 4) == true, "in range")
	assert(EnemyMath.InAttackRange(5, 4) == false, "out of range")
	assert(EnemyMath.HealthFraction(50, 100) == 0.5, "half health")
	assert(EnemyMath.HealthFraction(-5, 100) == 0, "clamped low")
	assert(EnemyMath.HealthFraction(10, 0) == 0, "zero max")
end

return spec
