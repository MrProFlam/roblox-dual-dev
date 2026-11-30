-- Pure wave difficulty checks. Spread values mirror Config so no Roblox globals are needed.
local WaveMath = require("../../src/Server/util/WaveMath")

local BASE_COUNT, PER_WAVE_COUNT = 5, 2
local BASE_HP, HP_GROWTH = 30, 1.25
local BASE_DAMAGE, DAMAGE_PER_WAVE = 8, 2
local BASE_SPEED, SPEED_PER_WAVE = 14, 0.3

local spec = {}

function spec.testWaveCountAndDamageScale()
	assert(WaveMath.Count(1, BASE_COUNT, PER_WAVE_COUNT) == 7, "wave 1 count")
	assert(WaveMath.Count(5, BASE_COUNT, PER_WAVE_COUNT) == 15, "wave 5 count")
	assert(WaveMath.Count(10, BASE_COUNT, PER_WAVE_COUNT) == 25, "wave 10 count")
	assert(WaveMath.Damage(1, BASE_DAMAGE, DAMAGE_PER_WAVE) == 10, "wave 1 damage")
	assert(WaveMath.Damage(10, BASE_DAMAGE, DAMAGE_PER_WAVE) == 28, "wave 10 damage")
end

function spec.testWaveHPGrowsExponentially()
	assert(WaveMath.HP(1, BASE_HP, HP_GROWTH) == 30, "wave 1 HP")
	local hp5 = WaveMath.HP(5, BASE_HP, HP_GROWTH)
	assert(hp5 > 70 and hp5 < 80, "wave 5 HP ~73")
	assert(WaveMath.HP(10, BASE_HP, HP_GROWTH) > hp5, "HP keeps growing")
end

function spec.testWaveSpeedIncreases()
	assert(WaveMath.Speed(1, BASE_SPEED, SPEED_PER_WAVE) == 14.3, "wave 1 speed")
	assert(WaveMath.Speed(10, BASE_SPEED, SPEED_PER_WAVE) == 17, "wave 10 speed")
end

function spec.testBossWaves()
	assert(WaveMath.IsBoss(1, 5) == false, "wave 1 not boss")
	assert(WaveMath.IsBoss(4, 5) == false, "wave 4 not boss")
	assert(WaveMath.IsBoss(5, 5) == true, "wave 5 is boss")
	assert(WaveMath.IsBoss(10, 5) == true, "wave 10 is boss")
	assert(WaveMath.IsBoss(0, 5) == false, "wave 0 not boss")
	assert(WaveMath.BossHP(100, 5) == 500, "boss HP multiplier")
	assert(WaveMath.BossDamage(10, 2) == 20, "boss damage multiplier")
end

return spec
