-- Pure cosmetic-effect decisions. No Roblox services: Lune can test these.
local Vfx = {}

local HERO_EFFECT = {
	AegisPrime = "aura",
	Velocity = "speedTrail",
	Inferno = "fire",
	Techstriker = "glints",
}

local EMITTER_SETTINGS = {
	aura = { speed = 2, size = 0.8, count = 8 },
	speedTrail = { speed = 1, size = 0.5, count = 14 },
	fire = { speed = 6, size = 0.6, count = 12 },
	glints = { speed = 9, size = 0.3, count = 10 },
	burst = { speed = 5, size = 0.5, count = 8 },
}

function Vfx.EffectForHero(heroId)
	return HERO_EFFECT[heroId] or "burst"
end

function Vfx.EmitterSettings(effect)
	return EMITTER_SETTINGS[effect] or EMITTER_SETTINGS.burst
end

function Vfx.IsBigHit(amount)
	return (tonumber(amount) or 0) >= 30
end

function Vfx.HealthFraction(health, max)
	if not max or max <= 0 then
		return 0
	end
	return math.clamp((health or 0) / max, 0, 1)
end

function Vfx.DamageText(amount, critical)
	local value = math.floor(tonumber(amount) or 0)
	if critical then
		return ("CRIT %d"):format(value)
	end
	return ("-%d"):format(value)
end

return Vfx
