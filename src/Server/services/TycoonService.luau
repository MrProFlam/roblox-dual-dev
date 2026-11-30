-- Server-owned tycoon: droppers spawn crates, conveyors move them, seller pays cash.
-- All payouts are computed here; the client only renders the result.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("config"))

local DataService = require(script.Parent.DataService)
local TycoonMath = require(script.Parent.Parent.util.TycoonMath)

local TycoonService = {}
local plots = {}
local started = false

local PLOT_ORIGIN = Vector3.new(80, 0, 0)
local BASE_DROPPERS = 1

local function container()
	return ReplicatedStorage:WaitForChild("Remotes")
end

local function makePart(name, size, position, color, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = true
	part.Parent = parent
	return part
end

local function clearChildren(folder, namePrefix)
	for _, child in ipairs(folder:GetChildren()) do
		if child.Name:sub(1, #namePrefix) == namePrefix then
			child:Destroy()
		end
	end
end

local function updatePlot(plot, data)
	local upgrades = data.baseUpgrades or {}
	local rateRank = upgrades.dropperRate or 0
	local speedRank = upgrades.conveyorSpeed or 0
	local valueRank = upgrades.crateValue or 0
	local dropperRank = upgrades.extraDropper or 0
	local tier = upgrades.baseTier or 0

	local dropperCount = TycoonMath.DropperCount(BASE_DROPPERS, dropperRank, Config.Tycoon.MaxDroppers)
	if dropperCount ~= plot.dropperCount then
		clearChildren(plot.folder, "Dropper")
		for i = 1, dropperCount do
			local x = -12 + (i - 1) * 6
			makePart(
				"Dropper" .. i,
				Vector3.new(4, 4, 4),
				PLOT_ORIGIN + Vector3.new(x, 4, -6),
				Color3.fromRGB(90, 140, 220),
				plot.folder
			)
		end
		plot.dropperCount = dropperCount
	end

	if tier ~= plot.tier then
		clearChildren(plot.folder, "Wall")
		plot.plate.Color = Color3.fromRGB(40 + tier * 25, 50 + tier * 20, 70 + tier * 15)
		for i = 1, tier do
			makePart(
				"Wall" .. i,
				Vector3.new(1, 6, 60),
				PLOT_ORIGIN + Vector3.new(-24 + i * 3, 3, 20),
				Color3.fromRGB(220, 190, 90),
				plot.folder
			)
		end
		plot.tier = tier
	end

	plot.dropInterval = TycoonMath.DropInterval(Config.Tycoon.BaseDropInterval, rateRank)
	plot.conveyorSpeed = TycoonMath.ConveyorSpeed(Config.Tycoon.BaseConveyorSpeed, speedRank)
	plot.valueRank = valueRank
end

local function ensurePlot(player)
	local existing = plots[player.UserId]
	if existing then
		return existing
	end

	local data = DataService.GetCached(player)
	if data.hero == nil then
		return nil
	end

	local folder = Instance.new("Folder")
	folder.Name = "Tycoon_" .. player.UserId
	folder.Parent = workspace

	local plate = makePart(
		"Plate",
		Vector3.new(50, 1, 60),
		PLOT_ORIGIN + Vector3.new(0, 0, 20),
		Color3.fromRGB(40, 50, 70),
		folder
	)
	makePart(
		"Conveyor",
		Vector3.new(10, 1, Config.Tycoon.ConveyorLength),
		PLOT_ORIGIN + Vector3.new(0, 1, Config.Tycoon.ConveyorLength / 2),
		Color3.fromRGB(80, 80, 90),
		folder
	)
	makePart(
		"Seller",
		Vector3.new(8, 6, 8),
		PLOT_ORIGIN + Vector3.new(0, 3, Config.Tycoon.ConveyorLength + 4),
		Color3.fromRGB(70, 200, 100),
		folder
	)

	local plot = {
		folder = folder,
		plate = plate,
		dropperCount = -1,
		tier = -1,
		crates = {},
		dropTimer = 0,
		dropIndex = 1,
	}
	updatePlot(plot, data)
	plots[player.UserId] = plot
	return plot
end

local function spawnCrate(plot)
	local x = -12 + ((plot.dropIndex - 1) % plot.dropperCount) * 6
	plot.dropIndex = plot.dropIndex + 1

	local crate = makePart(
		"Crate",
		Vector3.new(2, 2, 2),
		PLOT_ORIGIN + Vector3.new(x, 2.5, 0),
		Color3.fromRGB(230, 190, 80),
		plot.folder
	)
	crate.Anchored = false
	table.insert(plot.crates, { part = crate, progress = 0, x = x })
end

local function tickPlot(player, plot, dt, data)
	updatePlot(plot, data)

	plot.dropTimer += dt
	if plot.dropTimer >= plot.dropInterval then
		plot.dropTimer -= plot.dropInterval
		spawnCrate(plot)
	end

	for i = #plot.crates, 1, -1 do
		local crate = plot.crates[i]
		crate.progress += plot.conveyorSpeed * dt
		crate.part.Position = PLOT_ORIGIN + Vector3.new(crate.x, 2.5, crate.progress)
		if crate.progress >= Config.Tycoon.ConveyorLength then
			crate.part:Destroy()
			table.remove(plot.crates, i)

			local payout = TycoonMath.Payout(Config.Tycoon.BaseCrateValue, plot.valueRank, 1)
			data.cash = (data.cash or 0) + payout
			DataService.SetCached(player, data)
			DataService.Save(player, data)
			container():WaitForChild("CashChanged"):FireClient(player, data.cash)
		end
	end
end

function TycoonService.Start()
	if started then
		return
	end
	started = true

	Players.PlayerRemoving:Connect(function(player)
		local plot = plots[player.UserId]
		if plot then
			plot.folder:Destroy()
			plots[player.UserId] = nil
		end
	end)

	RunService.Heartbeat:Connect(function(dt)
		for _, player in ipairs(Players:GetPlayers()) do
			local plot = ensurePlot(player)
			if plot then
				tickPlot(player, plot, dt, DataService.GetCached(player))
			end
		end
	end)
end

return TycoonService
