-- Pure cooldown math. No Roblox services: Lune can test these.
local Cooldown = {}

function Cooldown.Duration(slot, config, hero)
	if slot == "Punch" then
		return config.Punch.Cooldown or 0
	end
	if hero and hero.Powers and hero.Powers[slot] then
		return hero.Powers[slot].Cooldown or 0
	end
	return 0
end

function Cooldown.Remaining(readyAt, now)
	return math.max(0, (readyAt or 0) - (now or 0))
end

function Cooldown.CanUse(readyAt, now)
	return (now or 0) >= (readyAt or 0)
end

function Cooldown.Fraction(readyAt, now, duration)
	if not duration or duration <= 0 then
		return 0
	end
	return math.clamp(Cooldown.Remaining(readyAt, now) / duration, 0, 1)
end

return Cooldown
