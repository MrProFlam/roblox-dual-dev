-- Server-authoritative melee. The client sends a Punch intent; this module
-- computes the hitbox, damage, knockback, and feedback.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("config"))
local Enums = require(Shared:WaitForChild("enums"))

local DataService = require(script.Parent.DataService)
local WaveService = require(script.Parent.WaveService)
local CombatMath = require(script.Parent.Parent.util.CombatMath)

local CombatService = {}
local lastPunch = {}
local started = false

local HITBOX_COS = 0.5 -- 60 degree half-angle cone

local function container()
	return ReplicatedStorage:WaitForChild("Remotes")
end

local function enemyFolder()
	local folder = workspace:FindFirstChild("Enemies")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Enemies"
		folder.Parent = workspace
	end
	return folder
end

local function damageEnemy(player, enemy, amount)
	local health = enemy:GetAttribute("Health") or 0
	health -= amount
	enemy:SetAttribute("Health", health)

	if health <= 0 then
		local id = enemy:GetAttribute("EnemyId")
		if id then
			WaveService.NotifyEnemyDied(player, id)
		end
		enemy:Destroy()
		return true
	end
	return false
end

function CombatService.HandlePunch(player)
	local now = os.clock()
	if not CombatMath.CooldownReady(now, lastPunch[player.UserId], Config.Punch.Cooldown) then
		return false
	end
	lastPunch[player.UserId] = now

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end

	local data = DataService.GetCached(player)
	local punchRank = (data.powerRanks and data.powerRanks.Punch) or 0
	local damage = CombatMath.ScaledDamage(Config.Punch.Damage, punchRank, 0.2)

	local origin = root.Position
	local forward = root.CFrame.LookVector
	local fx, fz = forward.X, forward.Z
	local hits = 0

	for _, enemy in ipairs(enemyFolder():GetChildren()) do
		if enemy:IsA("BasePart") then
			local position = enemy.Position
			if
				CombatMath.InFront(origin.X, origin.Z, fx, fz, position.X, position.Z, Config.Punch.Range, HITBOX_COS)
			then
				damageEnemy(player, enemy, damage)
				hits += 1
				container():WaitForChild("HitFeedback"):FireClient(player, {
					target = tostring(enemy:GetAttribute("EnemyId") or enemy.Name),
					amount = damage,
					critical = false,
					position = position,
					kind = "Punch",
				})
				if enemy.Parent then
					enemy.Velocity += Vector3.new(fx, 0, fz) * Config.Punch.Knockback
				end
			end
		end
	end

	container():WaitForChild("AbilityActivated"):FireClient(player, {
		hero = data.hero,
		slot = Enums.AbilitySlot.Punch,
		origin = origin,
		hits = hits,
	})
	return true
end

function CombatService.Start()
	if started then
		return
	end
	started = true

	container():WaitForChild("UseAbility").OnServerEvent:Connect(function(player, intent)
		if type(intent) == "table" and intent.slot == Enums.AbilitySlot.Punch then
			CombatService.HandlePunch(player)
		end
	end)
end

return CombatService
