-- Config-facing checks: wave formulas and upgrade cost growth.
-- Config itself cannot be required in Lune (it builds Vector3 constants), so
-- the same published constants and pure helpers are exercised here.
local WaveMath = require("../../src/Server/util/WaveMath")
local CostMath = require("../../src/Server/util/CostMath")

local spec = {}

function spec.testWaveFormulasAtKeyWaves()
	assert(WaveMath.Count(1, 5, 2) == 7, "count at wave 1")
	assert(WaveMath.Count(5, 5, 2) == 15, "count at wave 5")
	assert(WaveMath.Count(10, 5, 2) == 25, "count at wave 10")

	assert(WaveMath.HP(1, 30, 1.25) == 30, "HP at wave 1")
	local hp5 = WaveMath.HP(5, 30, 1.25)
	assert(hp5 > 70 and hp5 < 80, "HP at wave 5")
	assert(WaveMath.HP(10, 30, 1.25) > hp5, "HP at wave 10")

	assert(WaveMath.Damage(1, 8, 2) == 10, "damage at wave 1")
	assert(WaveMath.Damage(5, 8, 2) == 18, "damage at wave 5")
	assert(WaveMath.Damage(10, 8, 2) == 28, "damage at wave 10")

	assert(WaveMath.Speed(1, 14, 0.3) == 14.3, "speed at wave 1")
	assert(WaveMath.Speed(10, 14, 0.3) == 17, "speed at wave 10")
end

function spec.testBossDetection()
	assert(WaveMath.IsBoss(5, 5) == true, "wave 5 is boss")
	assert(WaveMath.IsBoss(10, 5) == true, "wave 10 is boss")
	assert(WaveMath.IsBoss(3, 5) == false, "wave 3 is not boss")
	assert(WaveMath.BossHP(100, 5) == 500, "boss HP multiplier")
	assert(WaveMath.BossDamage(10, 2) == 20, "boss damage multiplier")
end

function spec.testUpgradeCostsGrowAndCap()
	local previous = 0
	for rank = 0, 9 do
		local cost = CostMath.Cost(100, 1.7, rank, 10)
		assert(cost ~= nil, "cost exists below max")
		assert(cost > previous, "cost grows each rank")
		previous = cost
	end
	assert(CostMath.Cost(100, 1.7, 10, 10) == nil, "no cost at max rank")
	assert(CostMath.Cost(100, 1.7, 11, 10) == nil, "no cost above max rank")
	assert(CostMath.Cost(60, 1.6, 0, 10) == 60, "base cost at rank 0")
end

return spec
