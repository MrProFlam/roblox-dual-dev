local Cooldown = require("../../src/Client/util/cooldown.luau")

local config = { Punch = { Cooldown = 0.55 } }
local hero = { Powers = { Slot1 = { Cooldown = 3 }, Slot2 = { Cooldown = 9 }, Ultimate = { Cooldown = 30 } } }

local function testDuration()
	assert(Cooldown.Duration("Punch", config, hero) == 0.55)
	assert(Cooldown.Duration("Slot1", config, hero) == 3)
	assert(Cooldown.Duration("Slot2", config, hero) == 9)
	assert(Cooldown.Duration("Ultimate", config, hero) == 30)
	assert(Cooldown.Duration("Slot1", config, nil) == 0)
end

local function testRemainingAndReady()
	assert(Cooldown.Remaining(10, 4) == 6)
	assert(Cooldown.Remaining(10, 12) == 0)
	assert(Cooldown.CanUse(10, 9) == false)
	assert(Cooldown.CanUse(10, 10) == true)
	assert(Cooldown.CanUse(0, 0) == true)
end

local function testFraction()
	assert(Cooldown.Fraction(10, 7, 3) == 1)
	assert(Cooldown.Fraction(10, 8.5, 3) == 0.5)
	assert(Cooldown.Fraction(10, 12, 3) == 0)
	assert(Cooldown.Fraction(10, 8, 0) == 0)
end

return {
	testDuration = testDuration,
	testRemainingAndReady = testRemainingAndReady,
	testFraction = testFraction,
}
