-- Spawns waves of part-built enemies and ticks their AI. Enemies are registered
-- with WaveService so clear detection works.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local WaveService = require(script.Parent.WaveService)
local Enemy = require(script.Parent.Parent.entities.Enemy)
local EnemyMath = require(script.Parent.Parent.util.EnemyMath)

local EnemyService = {}
local active = {}
local attackHandler = nil
local snapshotTimer = 0
local started = false

function EnemyService.SetAttackHandler(handler)
	attackHandler = handler
end

local function spawnWave(player, spec)
	local list = active[player.UserId]
	if not list then
		list = {}
		active[player.UserId] = list
	end

	for i = 1, spec.count do
		local isBoss = spec.boss and i == 1
		local kind = EnemyMath.KindFor(i, isBoss)
		local enemySpec = {
			hp = spec.hp,
			damage = spec.damage,
			speed = spec.speed,
			owner = player,
			onAttack = function(owner, damage, source)
				if attackHandler then
					attackHandler(owner, damage, source)
				end
			end,
		}
		local angle = (i / math.max(1, spec.count)) * math.pi * 2
		local spawn = Vector3.new(80 + math.cos(angle) * 60, 3, 60 + math.sin(angle) * 20)
		local enemy = Enemy.new(kind, enemySpec, spawn)
		list[enemy.id] = enemy
		WaveService.RegisterEnemy(player, enemy.id)
	end
end

local function sendSnapshot(player)
	local list = active[player.UserId]
	if not list then
		return
	end
	local payload = {}
	for id, enemy in pairs(list) do
		local model = enemy.model
		if model and model.Parent then
			table.insert(payload, {
				id = id,
				kind = enemy.kind,
				position = model.Position,
				health = model:GetAttribute("Health") or 0,
				maxHealth = enemy.spec.hp,
			})
		end
	end
	ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("EnemySnapshot"):FireClient(player, payload)
end

function EnemyService.Start()
	if started then
		return
	end
	started = true

	WaveService.OnWaveStart(spawnWave)

	Players.PlayerRemoving:Connect(function(player)
		local list = active[player.UserId]
		if list then
			for _, enemy in pairs(list) do
				enemy:Destroy()
			end
			active[player.UserId] = nil
		end
	end)

	RunService.Heartbeat:Connect(function(dt)
		snapshotTimer += dt
		local doSnapshot = snapshotTimer >= 0.25
		if doSnapshot then
			snapshotTimer = 0
		end

		for _, player in ipairs(Players:GetPlayers()) do
			local list = active[player.UserId]
			if list then
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				local target = root and root.Position or Vector3.new(80, 0, 20)
				for id, enemy in pairs(list) do
					local alive = enemy:Update(dt, target)
					local health = enemy.model and enemy.model:GetAttribute("Health")
					if not alive or (health and health <= 0) then
						enemy:Destroy()
						list[id] = nil
						WaveService.NotifyEnemyDied(player, id)
					end
				end
				if doSnapshot then
					sendSnapshot(player)
				end
			end
		end
	end)
end

return EnemyService
