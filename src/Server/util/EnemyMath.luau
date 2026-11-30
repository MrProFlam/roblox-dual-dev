-- Pure enemy helpers. Numbers and strings only so Lune can test them.

local EnemyMath = {}

function EnemyMath.KindFor(index: number, isBoss: boolean): string
	if isBoss then
		return "Boss"
	end
	local cycle = (index - 1) % 4
	if cycle == 2 then
		return "Drone"
	elseif cycle == 3 then
		return "Brute"
	end
	return "Thug"
end

function EnemyMath.Clamp(value: number, min: number, max: number): number
	if value < min then
		return min
	elseif value > max then
		return max
	end
	return value
end

function EnemyMath.InAttackRange(distance: number, range: number): boolean
	return distance <= range
end

function EnemyMath.HealthFraction(health: number, maxHealth: number): number
	if maxHealth <= 0 then
		return 0
	end
	return EnemyMath.Clamp(health / maxHealth, 0, 1)
end

return EnemyMath
