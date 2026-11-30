local Format = require("../../src/Client/util/format.luau")

local function testMinutesSeconds()
	assert(Format.MinutesSeconds(300) == "5:00")
	assert(Format.MinutesSeconds(65) == "1:05")
	assert(Format.MinutesSeconds(0) == "0:00")
	assert(Format.MinutesSeconds(-4) == "0:00")
end

local function testCash()
	assert(Format.Cash(0) == "0")
	assert(Format.Cash(1234) == "1,234")
	assert(Format.Cash(1234567) == "1,234,567")
	assert(Format.Cash(-250) == "-250")
end

local function testHealth()
	assert(Format.Health(75, 100) == "75 / 100")
	assert(Format.HealthFraction(50, 100) == 0.5)
	assert(Format.HealthFraction(150, 100) == 1)
	assert(Format.HealthFraction(10, 0) == 0)
end

local function testPhaseLabel()
	assert(Format.PhaseLabel("Prep", 0, 300) == "WAVE INCOMING IN 5:00")
	assert(Format.PhaseLabel("Wave", 3, 0) == "WAVE 3 - IN PROGRESS")
	assert(Format.PhaseLabel("Dead", 2, 0) == "DEFEATED - RESPAWNING")
	assert(Format.PhaseLabel("HeroSelect", 0, 0) == "CHOOSE A HERO")
end

local function testCooldownAndSlots()
	assert(Format.CooldownOverlay(0.25, 0.5) == 0.5)
	assert(Format.CooldownOverlay(1, 0) == 0)
	assert(Format.SlotEnabled(0, 1) == true)
	assert(Format.SlotEnabled(0, 2) == false)
	assert(Format.SlotEnabled(1, 2) == true)
	assert(Format.SlotEnabled(3, 4) == true)
end

return {
	testMinutesSeconds = testMinutesSeconds,
	testCash = testCash,
	testHealth = testHealth,
	testPhaseLabel = testPhaseLabel,
	testCooldownAndSlots = testCooldownAndSlots,
}
