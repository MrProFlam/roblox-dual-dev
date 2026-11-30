-- Pure animation-name mapping. No Roblox services: Lune can test these.
local Animation = {}

local POWER_TO_ANIMATION = {
	Flight = "Flight",
	["Ground Slam"] = "GroundSlam",
	["Meteor Dive"] = "MeteorDive",
	["Speed Boost"] = "SpeedBoost",
	Dash = "Dash",
	["Time Blitz"] = "TimeBlitz",
	Fireball = "FireballCast",
	["Flame Barrier"] = "FlameBarrier",
	["Inferno Storm"] = "InfernoStorm",
	["Grapple Hook"] = "GrappleThrow",
	["Recon Drone"] = "DroneDeploy",
	["Orbital Strike"] = "OrbitalStrike",
}

local HIT_TO_ANIMATION = {
	punch = "Punch",
	melee = "Punch",
}

function Animation.AbilityAnimationName(heroDef, slot)
	if not heroDef then
		return nil
	end
	if slot == "Punch" then
		return "Punch"
	end
	local power = heroDef.Powers and heroDef.Powers[slot]
	if not power then
		return nil
	end
	return POWER_TO_ANIMATION[power.Name]
end

function Animation.HitAnimationName(kind)
	if type(kind) ~= "string" then
		return nil
	end
	return HIT_TO_ANIMATION[kind:lower()]
end

function Animation.ShouldUseFallback(spec)
	return not spec or (spec.Id or 0) == 0
end

function Animation.FallbackDuration(spec)
	local duration = 0
	if spec and spec.Keyframes then
		for _, keyframe in spec.Keyframes do
			duration = math.max(duration, keyframe.t or 0)
		end
	end
	return duration
end

return Animation
