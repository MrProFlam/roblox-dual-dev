-- Pure upgrade-row helpers. No Roblox services: Lune can test these.
local Upgrade = {}

local BASE_KEYS = { "dropperRate", "conveyorSpeed", "crateValue", "extraDropper", "baseTier" }
local POWER_KEYS = { "Slot1", "Slot2", "Ultimate" }
local BASE_LABELS = {
	dropperRate = "Dropper Rate",
	conveyorSpeed = "Conveyor Speed",
	crateValue = "Crate Value",
	extraDropper = "Extra Dropper",
	baseTier = "Base Tier",
}
local SLOT_INDEX = { Slot1 = 1, Slot2 = 2, Ultimate = 3 }

function Upgrade.BaseRows(state, config)
	state = state or {}
	local upgrades = state.baseUpgrades or {}
	local cash = state.cash or 0
	local rows = {}
	for _, key in BASE_KEYS do
		local rank = upgrades[key] or 0
		local cost = config.UpgradeCost("Base", key, rank)
		table.insert(rows, {
			key = key,
			label = BASE_LABELS[key],
			rank = rank,
			cost = cost,
			affordable = cost ~= nil and cash >= cost,
			locked = false,
		})
	end
	return rows
end

function Upgrade.PowerRows(state, config, powerDefs)
	state = state or {}
	local ranks = state.powerRanks or {}
	local unlocked = state.unlockedSlots or 0
	local cash = state.cash or 0
	local rows = {}
	for _, key in POWER_KEYS do
		local rank = ranks[key] or 0
		local cost = config.UpgradeCost("Powers", key, rank)
		local locked = unlocked < (SLOT_INDEX[key] or 0)
		local def = powerDefs[key]
		table.insert(rows, {
			key = key,
			label = key,
			rank = rank,
			cost = cost,
			affordable = not locked and cost ~= nil and cash >= cost,
			locked = locked,
			damage = def and def.BaseDamage or 0,
			cooldown = def and def.Cooldown or 0,
		})
	end
	return rows
end

function Upgrade.RowText(row)
	local parts = { ("%s - Rank %d"):format(row.label, row.rank) }
	if row.locked then
		table.insert(parts, "LOCKED")
	elseif row.cost == nil then
		table.insert(parts, "MAX")
	else
		table.insert(parts, ("Cost %d%s"):format(row.cost, row.affordable and "" or " (need cash)"))
	end
	if row.damage and row.damage > 0 then
		table.insert(parts, ("DMG %d / CD %.1fs"):format(row.damage, row.cooldown or 0))
	end
	return table.concat(parts, " | ")
end

return Upgrade
