-- Pure combat helpers. Numbers only so Lune can test them.

local CombatMath = {}

function CombatMath.ScaledDamage(base: number, rank: number, perRank: number): number
	return math.floor(base * (1 + perRank * rank))
end

function CombatMath.CooldownReady(now: number, lastUse: number?, cooldown: number): boolean
	if not lastUse then
		return true
	end
	return (now - lastUse) >= cooldown
end

function CombatMath.InFront(ox, oz, fx, fz, tx, tz, range, cosHalfAngle)
	local dx, dz = tx - ox, tz - oz
	local distance = math.sqrt(dx * dx + dz * dz)
	if distance > range then
		return false
	end
	if distance < 0.001 then
		return true
	end
	local dot = (dx * fx + dz * fz) / distance
	return dot >= cosHalfAngle
end

return CombatMath
