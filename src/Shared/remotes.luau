-- FROZEN CONTRACT - integrator-owned. Do not edit from a /pc1 or /pc2 run.
-- Canonical remote names. Server creates them in src/Remotes/init.luau.

local Remotes = {
	Events = {
		-- client -> server (intents only)
		SelectHero = "SelectHero",
		RequestUpgrade = "RequestUpgrade",
		UseAbility = "UseAbility",
		RequestReset = "RequestReset",

		-- server -> client (state / feedback)
		StateUpdated = "StateUpdated",
		PhaseChanged = "PhaseChanged",
		Announcement = "Announcement",
		CashChanged = "CashChanged",
		PowerUnlocked = "PowerUnlocked",
		HitFeedback = "HitFeedback",
		AbilityActivated = "AbilityActivated",
		EnemySnapshot = "EnemySnapshot",
		PlayerVitals = "PlayerVitals",
	},
	Functions = {
		GetState = "GetState",
	},
}

return Remotes
