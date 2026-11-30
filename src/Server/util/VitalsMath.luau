-- Pure vitals helpers.

local VitalsMath = {}

function VitalsMath.ClampHealth(health: number, maxHealth: number): number
	if health < 0 then
		return 0
	elseif health > maxHealth then
		return maxHealth
	end
	return health
end

function VitalsMath.IsDead(health: number): boolean
	return health <= 0
end

function VitalsMath.DamageAfterInvuln(damage: number, invulnerable: boolean): number
	if invulnerable then
		return 0
	end
	return damage
end

return VitalsMath
