-- Lune tests for the pure helpers in DataService. No Roblox services are used here.
local DataService = require("../../src/Server/services/DataService")

local spec = {}

function spec.testDefaultsAreComplete()
	local data = DataService.DefaultData()
	assert(data.hero == nil, "hero should start empty")
	assert(data.cash == 0, "cash should start at 0")
	assert(data.heroLevel == 1, "heroLevel should start at 1")
	assert(type(data.baseUpgrades) == "table", "baseUpgrades should be a table")
	assert(type(data.powerRanks) == "table", "powerRanks should be a table")
	assert(data.unlockedSlots == 0, "unlockedSlots should start at 0")
	assert(data.highestWave == 0, "highestWave should start at 0")
end

function spec.testSanitizeRejectsInvalidValues()
	local clean = DataService.Sanitize({
		hero = "AegisPrime",
		cash = -50,
		heroLevel = 0,
		highestWave = -3,
		unlockedSlots = 99,
		baseUpgrades = { dropperRate = 3, bad = -1 },
		powerRanks = { Slot1 = 2, nope = "x" },
	})

	assert(clean.hero == "AegisPrime", "valid hero kept")
	assert(clean.cash == 0, "negative cash rejected")
	assert(clean.heroLevel == 1, "heroLevel below 1 rejected")
	assert(clean.highestWave == 0, "negative wave rejected")
	assert(clean.unlockedSlots == 3, "unlocked slots clamped to 3")
	assert(clean.baseUpgrades.dropperRate == 3, "valid upgrade kept")
	assert(clean.baseUpgrades.bad == nil, "negative upgrade rejected")
	assert(clean.powerRanks.Slot1 == 2, "valid rank kept")
	assert(clean.powerRanks.nope == nil, "non-numeric rank rejected")
end

function spec.testSanitizeHandlesNil()
	local clean = DataService.Sanitize(nil)
	assert(clean.cash == 0 and clean.hero == nil, "nil input returns defaults")
end

function spec.testKeyFormat()
	assert(DataService.KeyFor(123) == "player_123", "key format is player_<UserId>")
end

function spec.testThrottle()
	assert(DataService.ShouldWrite(100, nil) == true, "first write always allowed")
	assert(DataService.ShouldWrite(100, 95) == false, "write inside interval blocked")
	assert(DataService.ShouldWrite(106, 95) == true, "write after interval allowed")
	assert(DataService.ShouldWrite(105, 95, 20) == false, "custom interval respected")
	assert(DataService.ShouldWrite(116, 95, 20) == true, "custom interval elapsed")
end

return spec
