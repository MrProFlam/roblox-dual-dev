-- FROZEN CONTRACT - integrator-owned. Do not edit from a /pc1 or /pc2 run.
-- All balance knobs live here. Both sides require this module.

local Config = {
	PrepSeconds = 300,
	RespawnSeconds = 5,
	MaxHealth = 100,

	Punch = {
		Damage = 12,
		Cooldown = 0.55,
		Range = 6,
		Knockback = 28,
	},

	Wave = {
		BaseCount = 5,
		CountPerWave = 2,
		BaseHP = 30,
		HPGrowth = 1.25,
		BaseDamage = 8,
		DamagePerWave = 2,
		BaseSpeed = 14,
		SpeedPerWave = 0.3,
		BossEveryNWaves = 5,
		BossHPMultiplier = 5,
		BossDamageMultiplier = 2,
	},

	Tycoon = {
		BaseDropInterval = 2.0,
		BaseConveyorSpeed = 6,
		BaseCrateValue = 5,
		MaxDroppers = 6,
		ConveyorLength = 40,
		SellerPosition = Vector3.new(0, 2, 30),
	},

	Upgrade = {
		Base = {
			dropperRate = { BaseCost = 60, Growth = 1.6, Max = 10 },
			conveyorSpeed = { BaseCost = 50, Growth = 1.5, Max = 10 },
			crateValue = { BaseCost = 80, Growth = 1.8, Max = 10 },
			extraDropper = { BaseCost = 120, Growth = 2.0, Max = 5 },
			baseTier = { BaseCost = 200, Growth = 2.5, Max = 4 },
		},
		Powers = {
			Slot1 = { BaseCost = 100, Growth = 1.7, Max = 10 },
			Slot2 = { BaseCost = 150, Growth = 1.8, Max = 10 },
			Ultimate = { BaseCost = 300, Growth = 2.0, Max = 10 },
		},
	},

	PowerUnlockWave = {
		Slot1 = 1,
		Slot2 = 2,
		Ultimate = 3,
	},
}

function Config.WaveCount(wave: number): number
	return Config.Wave.BaseCount + wave * Config.Wave.CountPerWave
end

function Config.WaveHP(wave: number): number
	return Config.Wave.BaseHP * (Config.Wave.HPGrowth ^ (wave - 1))
end

function Config.WaveDamage(wave: number): number
	return Config.Wave.BaseDamage + wave * Config.Wave.DamagePerWave
end

function Config.WaveSpeed(wave: number): number
	return Config.Wave.BaseSpeed + wave * Config.Wave.SpeedPerWave
end

function Config.IsBossWave(wave: number): boolean
	return wave > 0 and wave % Config.Wave.BossEveryNWaves == 0
end

function Config.UpgradeCost(category: string, key: string, rank: number): number?
	local group = Config.Upgrade[category]
	if not group then return nil end
	local def = group[key]
	if not def then return nil end
	if rank >= def.Max then return nil end
	return math.ceil(def.BaseCost * (def.Growth ^ rank))
end

return Config
