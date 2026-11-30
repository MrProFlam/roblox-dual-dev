-- Server-owned player persistence. Pure helpers are safe to require in Lune tests;
-- Roblox services are only touched inside functions that the server actually calls.

local STORE_NAME = "SuperheroTycoon_v1"
local SAVE_INTERVAL = 10

local DataService = {
	SAVE_INTERVAL = SAVE_INTERVAL,
}

local lastWrites: { [number]: number } = {}
local cache: { [number]: any } = {}
local started = false

function DataService.DefaultData()
	return {
		hero = nil,
		cash = 0,
		heroLevel = 1,
		baseUpgrades = {},
		powerRanks = {},
		unlockedSlots = 0,
		highestWave = 0,
	}
end

function DataService.KeyFor(userId: number): string
	return "player_" .. tostring(userId)
end

function DataService.ShouldWrite(now: number, lastWrite: number?, interval: number?): boolean
	if not lastWrite then
		return true
	end
	return (now - lastWrite) >= (interval or SAVE_INTERVAL)
end

function DataService.Sanitize(data: any)
	local clean = DataService.DefaultData()
	if type(data) ~= "table" then
		return clean
	end

	if type(data.hero) == "string" then
		clean.hero = data.hero
	end
	if type(data.cash) == "number" and data.cash >= 0 then
		clean.cash = math.floor(data.cash)
	end
	if type(data.heroLevel) == "number" and data.heroLevel >= 1 then
		clean.heroLevel = math.floor(data.heroLevel)
	end
	if type(data.highestWave) == "number" and data.highestWave >= 0 then
		clean.highestWave = math.floor(data.highestWave)
	end
	if type(data.unlockedSlots) == "number" then
		local slots = math.floor(data.unlockedSlots)
		if slots < 0 then
			slots = 0
		elseif slots > 3 then
			slots = 3
		end
		clean.unlockedSlots = slots
	end
	if type(data.baseUpgrades) == "table" then
		for key, value in pairs(data.baseUpgrades) do
			if type(key) == "string" and type(value) == "number" and value >= 0 then
				clean.baseUpgrades[key] = math.floor(value)
			end
		end
	end
	if type(data.powerRanks) == "table" then
		for key, value in pairs(data.powerRanks) do
			if type(key) == "string" and type(value) == "number" and value >= 0 then
				clean.powerRanks[key] = math.floor(value)
			end
		end
	end

	return clean
end

local function getStore()
	local ok, store = pcall(function()
		return game:GetService("DataStoreService"):GetDataStore(STORE_NAME)
	end)
	if not ok then
		warn("DataService: DataStore unavailable:", tostring(store))
		return nil
	end
	return store
end

function DataService.Load(player)
	local fallback = DataService.DefaultData()
	cache[player.UserId] = fallback

	local store = getStore()
	if not store then
		return fallback
	end

	local ok, result = pcall(function()
		return store:GetAsync(DataService.KeyFor(player.UserId))
	end)
	if not ok then
		warn("DataService: failed to load", player.UserId, tostring(result))
		return fallback
	end

	local data = DataService.Sanitize(result)
	cache[player.UserId] = data
	return data
end

function DataService.GetCached(player)
	return cache[player.UserId] or DataService.DefaultData()
end

function DataService.SetCached(player, data)
	cache[player.UserId] = DataService.Sanitize(data)
end

function DataService.Save(player, data)
	local store = getStore()
	if not store then
		return false
	end

	local now = os.clock()
	local userId = player.UserId
	if not DataService.ShouldWrite(now, lastWrites[userId]) then
		return false
	end
	lastWrites[userId] = now

	local clean = DataService.Sanitize(data)
	cache[userId] = clean
	local ok, err = pcall(function()
		store:SetAsync(DataService.KeyFor(userId), clean)
	end)
	if not ok then
		warn("DataService: failed to save", userId, tostring(err))
	end
	return ok
end

function DataService.ForceSave(player, data)
	local store = getStore()
	if not store then
		return false
	end

	lastWrites[player.UserId] = os.clock()
	local clean = DataService.Sanitize(data)
	local ok, err = pcall(function()
		store:SetAsync(DataService.KeyFor(player.UserId), clean)
	end)
	if not ok then
		warn("DataService: failed to force-save", player.UserId, tostring(err))
	end
	return ok
end

function DataService.Reset(player)
	local store = getStore()
	if store then
		pcall(function()
			store:RemoveAsync(DataService.KeyFor(player.UserId))
		end)
	end

	lastWrites[player.UserId] = nil
	local fresh = DataService.DefaultData()
	cache[player.UserId] = fresh
	return fresh
end

function DataService.Start()
	if started then
		return
	end
	started = true

	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	Players.PlayerRemoving:Connect(function(player)
		DataService.ForceSave(player, DataService.GetCached(player))
		cache[player.UserId] = nil
		lastWrites[player.UserId] = nil
	end)

	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local resetEvent = remotes:WaitForChild("RequestReset")
	resetEvent.OnServerEvent:Connect(function(player)
		local RunService = game:GetService("RunService")
		if not RunService:IsStudio() then
			return
		end

		DataService.Reset(player)
		local announcement = remotes:WaitForChild("Announcement")
		announcement:FireClient(player, {
			kind = "info",
			text = "Progress reset. Choose a hero again.",
			duration = 5,
		})
	end)
end

return DataService
