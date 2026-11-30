-- Pure cosmetic decisions for the local base plot. No Roblox services: Lune can test these.
local BaseVisual = {}

local MAX_DROPPERS = 6

function BaseVisual.DropperCount(rank)
	return math.clamp(1 + math.floor(tonumber(rank) or 0), 1, MAX_DROPPERS)
end

function BaseVisual.BeltSpeed(rank)
	return 6 + (tonumber(rank) or 0) * 1.5
end

function BaseVisual.TierParts(tier)
	local level = math.clamp(math.floor(tonumber(tier) or 0), 0, 4)
	return {
		walls = level >= 1,
		lights = level >= 2,
		roof = level >= 3,
		neon = level >= 4,
		platformSize = 20 + level * 4,
	}
end

function BaseVisual.Signature(upgrades)
	upgrades = upgrades or {}
	return ("%d|%d|%d|%d|%d"):format(
		upgrades.baseTier or 0,
		upgrades.extraDropper or 0,
		upgrades.conveyorSpeed or 0,
		upgrades.dropperRate or 0,
		upgrades.crateValue or 0
	)
end

return BaseVisual
