local HeroCardData = require("../../src/Gui/HeroCardData.luau")

local function testPowerLines()
	local powers = {
		Slot1 = { Name = "Flight", Description = "Hold to ascend." },
		Slot2 = { Name = "Ground Slam", Description = "AoE shockwave." },
		Ultimate = { Name = "Meteor Dive", Description = "Dive from the sky." },
	}
	local lines = HeroCardData.PowerLines(powers)
	assert(#lines == 3)
	assert(lines[1] == "Slot1 - Flight: Hold to ascend.")
	assert(lines[2] == "Slot2 - Ground Slam: AoE shockwave.")
	assert(lines[3] == "Ultimate - Meteor Dive: Dive from the sky.")
end

local function testIsLocked()
	assert(HeroCardData.IsLocked(nil) == false)
	assert(HeroCardData.IsLocked({ hero = nil }) == false)
	assert(HeroCardData.IsLocked({ hero = "AegisPrime" }) == true)
end

local function testPhaseOf()
	assert(HeroCardData.PhaseOf("Prep") == "Prep")
	assert(HeroCardData.PhaseOf({ phase = "Wave" }) == "Wave")
	assert(HeroCardData.PhaseOf({}) == nil)
end

return {
	testPowerLines = testPowerLines,
	testIsLocked = testIsLocked,
	testPhaseOf = testPhaseOf,
}
