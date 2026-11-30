-- Pure upgrade validation checks.
local UpgradeValidation = require("../../src/Server/util/UpgradeValidation")

local spec = {}

function spec.testRequestShape()
	assert(UpgradeValidation.IsValidRequest({ category = "Base", key = "dropperRate" }) == true, "valid base request")
	assert(UpgradeValidation.IsValidRequest({ category = "Powers", key = "Slot1" }) == true, "valid powers request")
	assert(UpgradeValidation.IsValidRequest(nil) == false, "nil rejected")
	assert(UpgradeValidation.IsValidRequest({ category = "Other", key = "x" }) == false, "bad category rejected")
	assert(UpgradeValidation.IsValidRequest({ category = "Base" }) == false, "missing key rejected")
	assert(UpgradeValidation.IsValidRequest({ category = "Base", key = "" }) == false, "empty key rejected")
end

function spec.testAffordability()
	assert(UpgradeValidation.CanAfford(100, 60) == true, "can afford")
	assert(UpgradeValidation.CanAfford(59, 60) == false, "cannot afford")
	assert(UpgradeValidation.CanAfford(nil, 60) == false, "nil cash rejected")
end

function spec.testSlotUnlocks()
	assert(UpgradeValidation.IsSlotUnlocked({ unlockedSlots = 0 }, "Slot1") == false, "slot 1 locked")
	assert(UpgradeValidation.IsSlotUnlocked({ unlockedSlots = 1 }, "Slot1") == true, "slot 1 open")
	assert(UpgradeValidation.IsSlotUnlocked({ unlockedSlots = 2 }, "Slot2") == true, "slot 2 open")
	assert(UpgradeValidation.IsSlotUnlocked({ unlockedSlots = 2 }, "Ultimate") == false, "ultimate still locked")
	assert(UpgradeValidation.IsSlotUnlocked({ unlockedSlots = 3 }, "Ultimate") == true, "ultimate open")
end

function spec.testNextRank()
	assert(UpgradeValidation.NextRank(nil, "dropperRate") == 1, "first rank")
	assert(UpgradeValidation.NextRank({ dropperRate = 4 }, "dropperRate") == 5, "increments")
end

return spec
