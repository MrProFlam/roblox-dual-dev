-- Pure combat formula checks.
local CombatMath = require("../../src/Server/util/CombatMath")

local spec = {}

function spec.testDamageScalesWithRank()
	assert(CombatMath.ScaledDamage(12, 0, 0.2) == 12, "base damage")
	assert(CombatMath.ScaledDamage(12, 5, 0.2) == 24, "rank 5 doubles damage")
	assert(CombatMath.ScaledDamage(12, 10, 0.2) == 36, "rank 10 triples damage")
end

function spec.testCooldown()
	assert(CombatMath.CooldownReady(10, nil, 0.55) == true, "first use ready")
	assert(CombatMath.CooldownReady(10.3, 10, 0.55) == false, "blocked during cooldown")
	assert(CombatMath.CooldownReady(10.6, 10, 0.55) == true, "ready after cooldown")
end

function spec.testHitboxCone()
	-- facing +Z, target 4 studs ahead
	assert(CombatMath.InFront(0, 0, 0, 1, 0, 4, 6, 0.5) == true, "target in front")
	-- target behind
	assert(CombatMath.InFront(0, 0, 0, 1, 0, -4, 6, 0.5) == false, "target behind")
	-- target too far
	assert(CombatMath.InFront(0, 0, 0, 1, 0, 10, 6, 0.5) == false, "target out of range")
	-- target to the side (90 degrees)
	assert(CombatMath.InFront(0, 0, 0, 1, 4, 0, 6, 0.5) == false, "target outside cone")
	-- target at same spot
	assert(CombatMath.InFront(0, 0, 0, 1, 0, 0, 6, 0.5) == true, "overlapping target")
end

return spec
