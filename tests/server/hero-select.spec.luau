-- Pure helper tests for hero selection. No Roblox services required.
local HeroValidation = require("../../src/Server/util/HeroValidation")
local GameState = require("../../src/Server/util/GameState")

local spec = {}

function spec.testCanSelectRequiresNoHero()
	assert(HeroValidation.CanSelect({ hero = nil }) == true, "fresh data can select")
	assert(HeroValidation.CanSelect({ hero = "Velocity" }) == false, "existing hero blocks selection")
	assert(HeroValidation.CanSelect(nil) == false, "nil data blocks selection")
	assert(HeroValidation.CanSelect({}) == true, "empty table can select")
end

function spec.testIsAllowedChecksBothArguments()
	local allowed = { AegisPrime = true, Velocity = true }
	assert(HeroValidation.IsAllowed("Velocity", allowed) == true, "allowed id accepted")
	assert(HeroValidation.IsAllowed("Unknown", allowed) == false, "unknown id rejected")
	assert(HeroValidation.IsAllowed(nil, allowed) == false, "nil id rejected")
	assert(HeroValidation.IsAllowed("Velocity", nil) == false, "nil allowed set rejected")
end

function spec.testGameStateBuildUsesSafeDefaults()
	local state = GameState.Build({ cash = 42, hero = "Inferno" }, "Prep", 0, 300, 100, 100)
	assert(state.cash == 42, "cash carried through")
	assert(state.hero == "Inferno", "hero carried through")
	assert(state.phase == "Prep", "phase carried through")
	assert(state.secondsRemaining == 300, "timer carried through")
	assert(state.heroLevel == 1, "default level")
	assert(state.unlockedSlots == 0, "default slots")
	assert(type(state.powerRanks) == "table", "power ranks table")
	assert(type(state.baseUpgrades) == "table", "base upgrades table")

	local empty = GameState.Build(nil, "HeroSelect")
	assert(empty.cash == 0 and empty.maxHealth == 100, "nil data uses defaults")
end

return spec
