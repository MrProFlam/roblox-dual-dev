-- Pure world layout checks.
local WorldMath = require("../../src/Server/util/WorldMath")

local spec = {}

function spec.testBuildingDimensionsVary()
	local heights = {}
	for i = 1, 28 do
		local h = WorldMath.BuildingHeight(i)
		assert(h >= 18 and h < 78, "height in expected range")
		assert(WorldMath.BuildingWidth(i) >= 8, "width positive")
		heights[h] = true
	end
	local unique = 0
	for _ in pairs(heights) do
		unique += 1
	end
	assert(unique > 5, "skyline has varied heights")
end

function spec.testBuildingRing()
	local x1, z1 = WorldMath.BuildingPosition(1, 28, 40, 20, 125)
	local x15, z15 = WorldMath.BuildingPosition(15, 28, 40, 20, 125)
	assert(math.abs(x1 - x15) > 1 or math.abs(z1 - z15) > 1, "buildings are spread around the ring")
end

return spec
