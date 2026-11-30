local Format = require("../../src/Client/util/format.luau")

-- Countdown formatting (task 019 acceptance criteria).
local function testCountdownFormatting()
	assert(Format.MinutesSeconds(300) == "5:00")
	assert(Format.MinutesSeconds(65) == "1:05")
	assert(Format.MinutesSeconds(0) == "0:00")
end

local function testCountdownRoundingAndNegatives()
	assert(Format.MinutesSeconds(59) == "0:59")
	assert(Format.MinutesSeconds(600) == "10:00")
	assert(Format.MinutesSeconds(-1) == "0:00")
end

local function testCashAndHealthFormatting()
	assert(Format.Cash(1234) == "1,234")
	assert(Format.Health(75, 100) == "75 / 100")
	assert(Format.HealthFraction(50, 100) == 0.5)
end

return {
	testCountdownFormatting = testCountdownFormatting,
	testCountdownRoundingAndNegatives = testCountdownRoundingAndNegatives,
	testCashAndHealthFormatting = testCashAndHealthFormatting,
}
