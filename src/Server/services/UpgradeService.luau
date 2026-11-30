-- Server-authoritative upgrade purchases. The client sends only category and key;
-- all costs, ranks, and affordability are resolved here.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("config"))
local Enums = require(Shared:WaitForChild("enums"))

local DataService = require(script.Parent.DataService)
local WaveService = require(script.Parent.WaveService)
local GameState = require(script.Parent.Parent.util.GameState)
local UpgradeValidation = require(script.Parent.Parent.util.UpgradeValidation)
local CostMath = require(script.Parent.Parent.util.CostMath)

local UpgradeService = {}
local started = false

local function container()
	return ReplicatedStorage:WaitForChild("Remotes")
end

local function reject(player, text)
	container():WaitForChild("Announcement"):FireClient(player, {
		kind = Enums.AnnouncementKind.Info,
		text = text,
		duration = 4,
	})
end

function UpgradeService.HandleRequest(player, request)
	if not UpgradeValidation.IsValidRequest(request) then
		reject(player, "Invalid upgrade request.")
		return false
	end

	local group = Config.Upgrade[request.category]
	local def = group and group[request.key]
	if not def then
		reject(player, "Unknown upgrade.")
		return false
	end

	local data = DataService.GetCached(player)
	if request.category == Enums.UpgradeCategory.Powers and not UpgradeValidation.IsSlotUnlocked(data, request.key) then
		reject(player, "That power slot is still locked.")
		return false
	end

	local ranks = if request.category == Enums.UpgradeCategory.Powers then data.powerRanks else data.baseUpgrades
	local rank = ranks[request.key] or 0
	local cost = CostMath.Cost(def.BaseCost, def.Growth, rank, def.Max)
	if not cost then
		reject(player, "That upgrade is already maxed.")
		return false
	end
	if not UpgradeValidation.CanAfford(data.cash or 0, cost) then
		reject(player, "Not enough cash.")
		return false
	end

	data.cash -= cost
	ranks[request.key] = UpgradeValidation.NextRank(ranks, request.key)
	DataService.SetCached(player, data)
	DataService.Save(player, data)

	container():WaitForChild("CashChanged"):FireClient(player, data.cash)
	local phase, wave, remaining = WaveService.GetTiming(player)
	container()
		:WaitForChild("StateUpdated")
		:FireClient(player, GameState.Build(data, phase, wave, remaining, Config.MaxHealth, Config.MaxHealth))
	return true
end

function UpgradeService.Start()
	if started then
		return
	end
	started = true

	container():WaitForChild("RequestUpgrade").OnServerEvent:Connect(function(player, request)
		UpgradeService.HandleRequest(player, request)
	end)
end

return UpgradeService
