-- Server-owned health, death, respawn, and the authoritative GetState response.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("config"))
local Enums = require(Shared:WaitForChild("enums"))

local DataService = require(script.Parent.DataService)
local WaveService = require(script.Parent.WaveService)
local EnemyService = require(script.Parent.EnemyService)
local GameState = require(script.Parent.Parent.util.GameState)
local VitalsMath = require(script.Parent.Parent.util.VitalsMath)

local PlayerVitals = {}
local vitals = {}
local started = false

local RESPAWN_POSITION = Vector3.new(80, 3, 20)

local function container()
	return ReplicatedStorage:WaitForChild("Remotes")
end

local function stateFor(player)
	local data = DataService.GetCached(player)
	local phase, wave, remaining = WaveService.GetTiming(player)
	local health = vitals[player.UserId] and vitals[player.UserId].health or Config.MaxHealth
	return GameState.Build(data, phase, wave, remaining, health, Config.MaxHealth)
end

local function broadcast(player)
	local health = vitals[player.UserId] and vitals[player.UserId].health or Config.MaxHealth
	container():WaitForChild("StateUpdated"):FireClient(player, stateFor(player))
	container():WaitForChild("PlayerVitals"):FireClient(player, {
		health = health,
		maxHealth = Config.MaxHealth,
	})
end

function PlayerVitals.ApplyDamage(player, amount, _source)
	local record = vitals[player.UserId]
	if not record or not record.alive then
		return
	end
	local damage = VitalsMath.DamageAfterInvuln(amount, os.clock() < (record.invulnerableUntil or 0))
	record.health = VitalsMath.ClampHealth(record.health - damage, Config.MaxHealth)
	broadcast(player)

	if VitalsMath.IsDead(record.health) then
		record.alive = false
		record.respawnAt = os.clock() + Config.RespawnSeconds
		container():WaitForChild("PhaseChanged"):FireClient(player, {
			phase = Enums.Phase.Dead,
			secondsRemaining = Config.RespawnSeconds,
		})
		container():WaitForChild("Announcement"):FireClient(player, {
			kind = Enums.AnnouncementKind.Info,
			text = "Defeated! Respawning at base...",
			duration = Config.RespawnSeconds,
		})
	end
end

function PlayerVitals.SetInvulnerable(player, seconds)
	local record = vitals[player.UserId]
	if record then
		record.invulnerableUntil = os.clock() + seconds
	end
end

local function respawn(player)
	local record = vitals[player.UserId]
	if not record then
		return
	end
	record.health = Config.MaxHealth
	record.alive = true

	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then
		root.CFrame = CFrame.new(RESPAWN_POSITION)
	end

	local phase, wave, remaining = WaveService.GetTiming(player)
	container():WaitForChild("PhaseChanged"):FireClient(player, {
		phase = phase,
		wave = wave,
		secondsRemaining = remaining,
	})
	broadcast(player)
end

function PlayerVitals.Start()
	if started then
		return
	end
	started = true

	local function add(player)
		vitals[player.UserId] = { health = Config.MaxHealth, alive = true, respawnAt = 0 }
	end

	for _, player in ipairs(Players:GetPlayers()) do
		add(player)
	end
	Players.PlayerAdded:Connect(add)
	Players.PlayerRemoving:Connect(function(player)
		vitals[player.UserId] = nil
	end)

	EnemyService.SetAttackHandler(PlayerVitals.ApplyDamage)
	container():WaitForChild("GetState").OnServerInvoke = function(player)
		return stateFor(player)
	end

	RunService.Heartbeat:Connect(function()
		for _, player in ipairs(Players:GetPlayers()) do
			local record = vitals[player.UserId]
			if record and not record.alive and os.clock() >= record.respawnAt then
				respawn(player)
			end
		end
	end)
end

return PlayerVitals
