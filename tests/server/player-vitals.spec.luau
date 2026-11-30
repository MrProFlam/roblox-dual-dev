-- Pure vitals checks.
local VitalsMath = require("../../src/Server/util/VitalsMath")

local spec = {}

function spec.testHealthClamp()
	assert(VitalsMath.ClampHealth(50, 100) == 50, "inside range")
	assert(VitalsMath.ClampHealth(-10, 100) == 0, "clamped low")
	assert(VitalsMath.ClampHealth(150, 100) == 100, "clamped high")
end

function spec.testDeath()
	assert(VitalsMath.IsDead(0) == true, "zero is dead")
	assert(VitalsMath.IsDead(-1) == true, "negative is dead")
	assert(VitalsMath.IsDead(1) == false, "positive is alive")
end

function spec.testInvulnerability()
	assert(VitalsMath.DamageAfterInvuln(20, false) == 20, "damage applies")
	assert(VitalsMath.DamageAfterInvuln(20, true) == 0, "invulnerable blocks damage")
end

return spec
