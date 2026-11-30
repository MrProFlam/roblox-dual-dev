-- FROZEN CONTRACT - integrator-owned. Do not edit from a /pc1 or /pc2 run.
-- R15 Action-priority animation specs. Id = 0 means no asset uploaded yet:
-- fall back to a tween/particle approximation so the prototype stays playable.
-- WALK / RUN / JUMP / IDLE / FALL / CLIMB deliberately omitted: use Roblox R15 defaults.

export type Keyframe = { t: number, pose: string }
export type AnimSpec = {
	Id: number,
	Loop: boolean,
	Priority: "Action",
	BlendIn: number,
	BlendOut: number,
	Keyframes: { Keyframe },
	Fallback: "tween" | "particle",
}

local Animations: { [string]: AnimSpec } = {
	Punch = {
		Id = 0, Loop = false, Priority = "Action", BlendIn = 0.1, BlendOut = 0.1, Fallback = "tween",
		Keyframes = {
			{ t = 0.0, pose = "windup: right arm pulled back, torso rotated right" },
			{ t = 0.18, pose = "strike: right arm fully extended forward, torso twist left" },
			{ t = 0.22, pose = "impact hold" },
			{ t = 0.5, pose = "recover to neutral" },
		},
	},
	Flight = {
		Id = 0, Loop = true, Priority = "Action", BlendIn = 0.2, BlendOut = 0.2, Fallback = "tween",
		Keyframes = {
			{ t = 0.0, pose = "superman pose: arms forward, legs together, slight root lift" },
			{ t = 0.6, pose = "gentle bob" },
			{ t = 1.2, pose = "return to bob" },
		},
	},
	GroundSlam = {
		Id = 0, Loop = false, Priority = "Action", BlendIn = 0.1, BlendOut = 0.15, Fallback = "tween",
		Keyframes = {
			{ t = 0.0, pose = "crouch, both arms raised" },
			{ t = 0.3, pose = "raise high" },
			{ t = 0.45, pose = "slam both fists down, root motion down" },
			{ t = 0.9, pose = "recover" },
		},
	},
	Dash = {
		Id = 0, Loop = false, Priority = "Action", BlendIn = 0.05, BlendOut = 0.1, Fallback = "tween",
		Keyframes = {
			{ t = 0.0, pose = "lean forward, arms back" },
			{ t = 0.12, pose = "full forward lean, trail" },
			{ t = 0.35, pose = "recover to run" },
		},
	},
	FireballCast = {
		Id = 0, Loop = false, Priority = "Action", BlendIn = 0.1, BlendOut = 0.1, Fallback = "particle",
		Keyframes = {
			{ t = 0.0, pose = "right arm drawn back, palm up" },
			{ t = 0.2, pose = "arm thrust forward, fingers splayed" },
			{ t = 0.5, pose = "recover" },
		},
	},
	FlameBarrier = {
		Id = 0, Loop = false, Priority = "Action", BlendIn = 0.1, BlendOut = 0.1, Fallback = "particle",
		Keyframes = {
			{ t = 0.0, pose = "hands at sides" },
			{ t = 0.3, pose = "both arms sweep outward and down" },
			{ t = 0.7, pose = "hold, then recover" },
		},
	},
	GrappleThrow = {
		Id = 0, Loop = false, Priority = "Action", BlendIn = 0.05, BlendOut = 0.1, Fallback = "tween",
		Keyframes = {
			{ t = 0.0, pose = "right arm cocked back" },
			{ t = 0.15, pose = "throw forward, shoulder follow-through" },
			{ t = 0.45, pose = "recover" },
		},
	},
	DroneDeploy = {
		Id = 0, Loop = false, Priority = "Action", BlendIn = 0.1, BlendOut = 0.1, Fallback = "particle",
		Keyframes = {
			{ t = 0.0, pose = "both hands together at chest" },
			{ t = 0.25, pose = "hands thrust forward and apart" },
			{ t = 0.6, pose = "recover" },
		},
	},
	SpeedBoost = {
		Id = 0, Loop = true, Priority = "Action", BlendIn = 0.15, BlendOut = 0.15, Fallback = "particle",
		Keyframes = {
			{ t = 0.0, pose = "running lean, arms tucked" },
			{ t = 0.5, pose = "stride cycle" },
		},
	},
	MeteorDive = {
		Id = 0, Loop = false, Priority = "Action", BlendIn = 0.1, BlendOut = 0.2, Fallback = "particle",
		Keyframes = {
			{ t = 0.0, pose = "rise, arms overhead" },
			{ t = 0.4, pose = "tuck into dive" },
			{ t = 0.75, pose = "impact, arms forward" },
			{ t = 1.2, pose = "recover" },
		},
	},
	TimeBlitz = {
		Id = 0, Loop = false, Priority = "Action", BlendIn = 0.05, BlendOut = 0.1, Fallback = "particle",
		Keyframes = {
			{ t = 0.0, pose = "crouch, both fists ready" },
			{ t = 0.15, pose = "rapid alternating punches" },
			{ t = 0.6, pose = "final heavy hit" },
			{ t = 0.9, pose = "recover" },
		},
	},
	InfernoStorm = {
		Id = 0, Loop = false, Priority = "Action", BlendIn = 0.2, BlendOut = 0.2, Fallback = "particle",
		Keyframes = {
			{ t = 0.0, pose = "arms raised overhead" },
			{ t = 0.5, pose = "arms slam down" },
			{ t = 1.0, pose = "hold pose" },
			{ t = 1.4, pose = "recover" },
		},
	},
	OrbitalStrike = {
		Id = 0, Loop = false, Priority = "Action", BlendIn = 0.1, BlendOut = 0.15, Fallback = "particle",
		Keyframes = {
			{ t = 0.0, pose = "right arm raised, finger pointed skyward" },
			{ t = 0.4, pose = "arm snaps down" },
			{ t = 0.9, pose = "brace" },
			{ t = 1.3, pose = "recover" },
		},
	},
	EnemyAttack = {
		Id = 0, Loop = false, Priority = "Action", BlendIn = 0.1, BlendOut = 0.1, Fallback = "tween",
		Keyframes = {
			{ t = 0.0, pose = "windup: arm back" },
			{ t = 0.2, pose = "strike forward" },
			{ t = 0.5, pose = "recover" },
		},
	},
}

function Animations.Get(name: string): AnimSpec?
	return Animations[name]
end

return Animations
