-- FROZEN CONTRACT - integrator-owned. Do not edit from a /pc1 or /pc2 run.
-- Original archetypes inspired by superhero tropes. No copyrighted names or symbols.

export type PowerDef = {
	Name: string,
	Description: string,
	BaseDamage: number,
	Cooldown: number,
	Range: number,
}

export type HeroDef = {
	Name: string,
	Archetype: string,
	Description: string,
	Primary: Color3,
	Accent: Color3,
	VFXColor: Color3,
	Symbol: string,
	Powers: {
		Slot1: PowerDef,
		Slot2: PowerDef,
		Ultimate: PowerDef,
	},
}

local Heroes: { [string]: HeroDef } = {
	AegisPrime = {
		Name = "AEGIS PRIME",
		Archetype = "Flying Brick",
		Description = "Soar above the fight and crash down with overwhelming force.",
		Primary = Color3.fromRGB(40, 90, 160),
		Accent = Color3.fromRGB(240, 195, 70),
		VFXColor = Color3.fromRGB(120, 200, 255),
		Symbol = "shield",
		Powers = {
			Slot1 = { Name = "Flight", Description = "Hold to ascend; sprint in the air.", BaseDamage = 0, Cooldown = 0, Range = 0 },
			Slot2 = { Name = "Ground Slam", Description = "Slam the ground for an AoE shockwave.", BaseDamage = 35, Cooldown = 6, Range = 12 },
			Ultimate = { Name = "Meteor Dive", Description = "Dive from the sky as a meteor.", BaseDamage = 120, Cooldown = 30, Range = 20 },
		},
	},
	Velocity = {
		Name = "VELOCITY",
		Archetype = "Speedster",
		Description = "Blur past enemies with relentless rapid strikes.",
		Primary = Color3.fromRGB(30, 200, 220),
		Accent = Color3.fromRGB(245, 245, 255),
		VFXColor = Color3.fromRGB(90, 255, 255),
		Symbol = "bolt",
		Powers = {
			Slot1 = { Name = "Speed Boost", Description = "Run faster with a trailing blur.", BaseDamage = 0, Cooldown = 8, Range = 0 },
			Slot2 = { Name = "Dash", Description = "Burst forward with brief invulnerability.", BaseDamage = 18, Cooldown = 4, Range = 18 },
			Ultimate = { Name = "Time Blitz", Description = "Land a rapid flurry of AoE hits.", BaseDamage = 140, Cooldown = 35, Range = 14 },
		},
	},
	Inferno = {
		Name = "INFERNO",
		Archetype = "Elemental",
		Description = "Burn enemies down with fire and lingering flame fields.",
		Primary = Color3.fromRGB(220, 80, 40),
		Accent = Color3.fromRGB(255, 175, 60),
		VFXColor = Color3.fromRGB(255, 120, 40),
		Symbol = "flame",
		Powers = {
			Slot1 = { Name = "Fireball", Description = "Launch an explosive fire projectile.", BaseDamage = 30, Cooldown = 3, Range = 60 },
			Slot2 = { Name = "Flame Barrier", Description = "Create a damaging fire zone over time.", BaseDamage = 12, Cooldown = 9, Range = 10 },
			Ultimate = { Name = "Inferno Storm", Description = "Summon a lingering field of fire.", BaseDamage = 90, Cooldown = 30, Range = 25 },
		},
	},
	Techstriker = {
		Name = "TECHSTRIKER",
		Archetype = "Gadget/Tech",
		Description = "Control the battlefield with gadgets and precision strikes.",
		Primary = Color3.fromRGB(50, 190, 120),
		Accent = Color3.fromRGB(180, 100, 240),
		VFXColor = Color3.fromRGB(120, 255, 180),
		Symbol = "chip",
		Powers = {
			Slot1 = { Name = "Grapple Hook", Description = "Pull to a point or reel in an enemy.", BaseDamage = 10, Cooldown = 5, Range = 50 },
			Slot2 = { Name = "Recon Drone", Description = "Deploy a drone that auto-attacks nearby enemies.", BaseDamage = 14, Cooldown = 12, Range = 30 },
			Ultimate = { Name = "Orbital Strike", Description = "Call down a devastating beam from orbit.", BaseDamage = 160, Cooldown = 40, Range = 40 },
		},
	},
}

function Heroes.Get(id: string?): HeroDef?
	if not id then return nil end
	return Heroes[id]
end

return Heroes
