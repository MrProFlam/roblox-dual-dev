-- Pure layout math for the runtime-built world. No Roblox globals.

local WorldMath = {}

function WorldMath.BuildingHeight(index: number): number
	return 18 + ((index * 37) % 60)
end

function WorldMath.BuildingWidth(index: number): number
	return 8 + ((index * 13) % 10)
end

function WorldMath.BuildingPosition(index: number, count: number, centerX: number, centerZ: number, radius: number)
	local angle = (index / count) * math.pi * 2
	local r = radius + ((index * 11) % 25)
	return centerX + math.cos(angle) * r, centerZ + math.sin(angle) * r
end

return WorldMath
