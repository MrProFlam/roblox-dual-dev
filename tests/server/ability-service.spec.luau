-- Pure ability gating checks.
local AbilityMath = require("../../src/Server/util/AbilityMath")

local spec = {}

function spec.testSlotRanking()
	assert(AbilityMath.SlotRank("Punch") == 0, "punch is not a power slot")
	assert(AbilityMath.SlotRank("Slot1") == 1, "slot 1")
	assert(AbilityMath.SlotRank("Slot2") == 2, "slot 2")
	assert(AbilityMath.SlotRank("Ultimate") == 3, "ultimate")
end

function spec.testUnlockGating()
	assert(AbilityMath.IsUnlocked({ unlockedSlots = 0 }, "Punch") == true, "punch always available")
	assert(AbilityMath.IsUnlocked({ unlockedSlots = 0 }, "Slot1") == false, "slot 1 locked")
	assert(AbilityMath.IsUnlocked({ unlockedSlots = 1 }, "Slot1") == true, "slot 1 open")
	assert(AbilityMath.IsUnlocked({ unlockedSlots = 2 }, "Ultimate") == false, "ultimate locked")
	assert(AbilityMath.IsUnlocked({ unlockedSlots = 3 }, "Ultimate") == true, "ultimate open")
end

function spec.testCooldownAndScaling()
	assert(AbilityMath.CooldownReady(10, nil, 3) == true, "first use")
	assert(AbilityMath.CooldownReady(12, 10, 3) == false, "still cooling")
	assert(AbilityMath.CooldownReady(13, 10, 3) == true, "ready")
	assert(AbilityMath.ScaledPower(100, 0, 0.25) == 100, "base power")
	assert(AbilityMath.ScaledPower(100, 4, 0.25) == 200, "rank 4 doubles")
end

return spec
