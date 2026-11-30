local BaseVisual = require("../../src/Client/util/baseVisual.luau")

local function testTierParts()
	local none = BaseVisual.TierParts(0)
	assert(none.walls == false)
	assert(none.platformSize == 20)
	local full = BaseVisual.TierParts(4)
	assert(full.walls == true)
	assert(full.lights == true)
	assert(full.roof == true)
	assert(full.neon == true)
	assert(full.platformSize == 36)
	assert(BaseVisual.TierParts(99).platformSize == 36)
end

local function testDroppersAndBelt()
	assert(BaseVisual.DropperCount(0) == 1)
	assert(BaseVisual.DropperCount(2) == 3)
	assert(BaseVisual.DropperCount(99) == 6)
	assert(BaseVisual.BeltSpeed(0) == 6)
	assert(BaseVisual.BeltSpeed(2) == 9)
end

local function testSignature()
	assert(BaseVisual.Signature(nil) == "0|0|0|0|0")
	assert(BaseVisual.Signature({ baseTier = 2, extraDropper = 1 }) == "2|1|0|0|0")
end

return {
	testTierParts = testTierParts,
	testDroppersAndBelt = testDroppersAndBelt,
	testSignature = testSignature,
}
