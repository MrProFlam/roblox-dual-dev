-- Server-owned wave loop: 5-minute prep, spawning schedule, clear detection,
-- stacking of uncleared waves, difficulty scaling, and power unlocks.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("config"))
local Enums = require(Shared:WaitForChild("enums"))

local DataService = require(script.Parent.DataService)
local GameState = require(script.Parent.Parent.util.GameState)
local WaveMath = require(script.Parent.Parent.util.WaveMath)

local WaveService = {}
local sessions = {}
local spawnListeners = {}
local started = false

local function container()
	return ReplicatedStorage:WaitForChild("Remotes")
end

local function announce(player, kind, text, duration)
	container():WaitForChild("Announcement"):FireClient(player, {
		kind = kind,
		text = text,
		duration = duration or 4,
	})
end

local function broadcast(player, session)
	local data = DataService.GetCached(player)
	local state = GameState.Build(
		data,
		session.phase,
		session.wave,
		math.max(0, math.floor(session.secondsRemaining)),
		Config.MaxHealth,
		Config.MaxHealth
	)
	container():WaitForChild("StateUpdated"):FireClient(player, state)
	container():WaitForChild("PhaseChanged"):FireClient(player, {
		phase = session.phase,
		secondsRemaining = session.secondsRemaining,
		wave = session.wave,
	})
end

local function unlockPowers(player, wave)
	local data = DataService.GetCached(player)
	local unlocked = data.unlockedSlots or 0

	for slot, requiredWave in pairs(Config.PowerUnlockWave) do
		if wave >= requiredWave then
			local rank = if slot == "Ultimate" then 3 elseif slot == "Slot2" then 2 else 1
			if rank > unlocked then
				unlocked = rank
				container():WaitForChild("PowerUnlocked"):FireClient(player, slot)
				announce(player, Enums.AnnouncementKind.PowerUnlocked, ("%s unlocked!"):format(slot), 5)
			end
		end
	end

	if unlocked ~= data.unlockedSlots then
		data.unlockedSlots = unlocked
		DataService.SetCached(player, data)
		DataService.Save(player, data)
	end
end

local function startWave(player, session)
	session.wave += 1
	session.phase = Enums.Phase.Wave
	session.waveElapsed = 0
	session.secondsRemaining = 0
	session.awaitingSpawn = true

	local wave = session.wave
	local spec = {
		wave = wave,
		count = WaveMath.Count(wave, Config.Wave.BaseCount, Config.Wave.CountPerWave),
		hp = WaveMath.HP(wave, Config.Wave.BaseHP, Config.Wave.HPGrowth),
		damage = WaveMath.Damage(wave, Config.Wave.BaseDamage, Config.Wave.DamagePerWave),
		speed = WaveMath.Speed(wave, Config.Wave.BaseSpeed, Config.Wave.SpeedPerWave),
		boss = WaveMath.IsBoss(wave, Config.Wave.BossEveryNWaves),
	}

	if spec.boss then
		spec.hp = WaveMath.BossHP(spec.hp, Config.Wave.BossHPMultiplier)
		spec.damage = WaveMath.BossDamage(spec.damage, Config.Wave.BossDamageMultiplier)
		announce(player, Enums.AnnouncementKind.Boss, ("BOSS WAVE %d incoming!"):format(wave), 6)
	else
		announce(player, Enums.AnnouncementKind.WaveIncoming, ("Wave %d incoming!"):format(wave), 5)
	end

	for _, listener in ipairs(spawnListeners) do
		listener(player, spec)
	end
	broadcast(player, session)
end

local function clearWave(player, session)
	local wave = session.wave
	announce(player, Enums.AnnouncementKind.WaveCleared, ("Wave %d cleared! Prep phase."):format(wave), 5)
	unlockPowers(player, wave)
	session.phase = Enums.Phase.Prep
	session.secondsRemaining = Config.PrepSeconds
	session.waveElapsed = 0
	broadcast(player, session)
end

local function ensureSession(player)
	local existing = sessions[player.UserId]
	if existing then
		return existing
	end

	local data = DataService.GetCached(player)
	if data.hero == nil then
		return nil
	end

	local session = {
		phase = Enums.Phase.Prep,
		wave = 0,
		secondsRemaining = Config.PrepSeconds,
		waveElapsed = 0,
		enemies = {},
		awaitingSpawn = false,
	}
	sessions[player.UserId] = session
	broadcast(player, session)
	return session
end

-- EnemyService registers spawned enemies here and reports deaths here.
function WaveService.OnWaveStart(listener)
	table.insert(spawnListeners, listener)
end

function WaveService.RegisterEnemy(player, id)
	local session = sessions[player.UserId]
	if session then
		session.awaitingSpawn = false
		session.enemies[id] = true
	end
end

function WaveService.NotifyEnemyDied(player, id)
	local session = sessions[player.UserId]
	if session then
		session.enemies[id] = nil
	end
end

function WaveService.CurrentWave(player)
	local session = sessions[player.UserId]
	return session and session.wave or 0
end

function WaveService.GetTiming(player)
	local session = sessions[player.UserId]
	if not session then
		return Enums.Phase.HeroSelect, 0, Config.PrepSeconds
	end
	return session.phase, session.wave, session.secondsRemaining
end

function WaveService.Start()
	if started then
		return
	end
	started = true

	Players.PlayerRemoving:Connect(function(player)
		sessions[player.UserId] = nil
	end)

	RunService.Heartbeat:Connect(function(dt)
		for _, player in ipairs(Players:GetPlayers()) do
			local session = ensureSession(player)
			if not session then
				continue
			end

			if session.phase == Enums.Phase.Prep then
				session.secondsRemaining -= dt
				if session.secondsRemaining <= 0 then
					startWave(player, session)
				end
			elseif session.phase == Enums.Phase.Wave then
				session.waveElapsed += dt
				if not session.awaitingSpawn and next(session.enemies) == nil then
					clearWave(player, session)
				elseif session.waveElapsed >= Config.PrepSeconds then
					announce(player, Enums.AnnouncementKind.Info, "Uncleared wave! Next wave is stacking.", 5)
					startWave(player, session)
				end
			end
		end
	end)
end

return WaveService
