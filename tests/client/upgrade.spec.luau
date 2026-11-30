local Upgrade = require("../../src/Client/util/upgrade.luau")

local config = {
	UpgradeCost = function(_category, key, rank)
		local base = { dropperRate = 60, conveyorSpeed = 50, crateValue = 80, extraDropper = 120, baseTier = 200 }
		local powers = { Slot1 = 100, Slot2 = 150, Ultimate = 300 }
		local cost = _category == "Base" and base[key] or powers[key]
		if not cost or rank >= 10 then
			return nil
		end
		return math.ceil(cost * (1.5 ^ rank))
	end,
}

local powers = {
	Slot1 = { BaseDamage = 30, Cooldown = 3 },
	Slot2 = { BaseDamage = 12, Cooldown = 9 },
	Ultimate = { BaseDamage = 90, Cooldown = 30 },
}

local function testBaseRows()
	local rows = Upgrade.BaseRows({ cash = 100, baseUpgrades = { dropperRate = 1 } }, config)
	assert(#rows == 5)
	assert(rows[1].key == "dropperRate")
	assert(rows[1].rank == 1)
	assert(rows[1].cost == 90)
	assert(rows[1].affordable == true)
	assert(rows[2].affordable == true)
	assert(rows[1].locked == false)
end

local function testPowerRowsLocking()
	local rows = Upgrade.PowerRows({ cash = 500, unlockedSlots = 1, powerRanks = { Slot1 = 2 } }, config, powers)
	assert(#rows == 3)
	assert(rows[1].locked == false)
	assert(rows[1].rank == 2)
	assert(rows[1].affordable == true)
	assert(rows[2].locked == true)
	assert(rows[2].affordable == false)
	assert(rows[3].locked == true)
end

local function testRowText()
	local row = { label = "Dropper Rate", rank = 1, cost = 90, affordable = true, locked = false }
	assert(Upgrade.RowText(row) == "Dropper Rate - Rank 1 | Cost 90")
	local locked =
		{ label = "Slot2", rank = 0, cost = 150, affordable = false, locked = true, damage = 12, cooldown = 9 }
	assert(Upgrade.RowText(locked) == "Slot2 - Rank 0 | LOCKED | DMG 12 / CD 9.0s")
end

return {
	testBaseRows = testBaseRows,
	testPowerRowsLocking = testPowerRowsLocking,
	testRowText = testRowText,
}
