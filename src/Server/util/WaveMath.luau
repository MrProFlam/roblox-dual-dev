-- Pure wave difficulty math. Inputs come from Config; kept separate so Lune can test it.

local WaveMath = {}

function WaveMath.Count(wave: number, base: number, perWave: number): number
	return base + wave * perWave
end

function WaveMath.HP(wave: number, base: number, growth: number): number
	return base * (growth ^ (wave - 1))
end

function WaveMath.Damage(wave: number, base: number, perWave: number): number
	return base + wave * perWave
end

function WaveMath.Speed(wave: number, base: number, perWave: number): number
	return base + wave * perWave
end

function WaveMath.IsBoss(wave: number, everyNWaves: number): boolean
	return wave > 0 and wave % everyNWaves == 0
end

function WaveMath.BossHP(hp: number, multiplier: number): number
	return hp * multiplier
end

function WaveMath.BossDamage(damage: number, multiplier: number): number
	return damage * multiplier
end

return WaveMath
