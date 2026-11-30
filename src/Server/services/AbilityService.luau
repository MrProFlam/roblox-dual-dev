-- Server-authoritative power execution. Power stats come from the frozen hero
-- definitions; the client sends only an intent with a slot and optional aim.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Heroes = require(Shared:WaitForChild("heroes"))
local Enums = require(Shared:WaitForChild("enums"))

local DataService = require(script.Parent.DataService)
local WaveService = require(script.Parent.WaveService)
local AbilityMath = require(script.Parent.Parent.util.AbilityMath)

local AbilityService = {}
local lastUse = {}
local statuses = {}
local zones = {}
local started = false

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

local function getStatus(userId)
	local status = statuses[userId]
	if not status then
		status = {}
		statuses[userId] = status
	end
	return status
end

local function hitEnemy(player, enemy, damage, kind)
	local position = enemy.Position
	local health = (enemy:GetAttribute("Health") or 0) - damage
	enemy:SetAttribute("Health", health)
	container():WaitForChild("HitFeedback"):FireClient(player, {
		target = tostring(enemy:GetAttribute("EnemyId") or enemy.Name),
		amount = damage,
		critical = false,
		position = position,
		kind = kind,
	})
	if health <= 0 then
		local id = enemy:GetAttribute("EnemyId")
		if id then
			WaveService.NotifyEnemyDied(player, id)
		end
		enemy:Destroy()
	elseif kind == "Fireball" or kind == "Ignite" then
		enemy:SetAttribute("Burning", true)
	end
end

local function damageRadius(player, origin, radius, damage, kind)
	for _, enemy in ipairs(enemyFolder():GetChildren()) do
		if enemy:IsA("BasePart") and (enemy.Position - origin).Magnitude <= radius then
			hitEnemy(player, enemy, damage, kind)
		end
	end
end

local function damageInFront(player, root, range, damage, kind)
	local forward = root.CFrame.LookVector
	local origin = root.Position
	for _, enemy in ipairs(enemyFolder():GetChildren()) do
		if enemy:IsA("BasePart") then
			local offset = enemy.Position - origin
			local distance = offset.Magnitude
			if distance <= range and distance > 0 then
				local direction = offset / distance
				if direction:Dot(forward) >= 0.5 then
					hitEnemy(player, enemy, damage, kind)
				end
			end
		end
	end
end

local function addZone(player, position, radius, dps, duration)
	table.insert(zones, {
		player = player,
		position = position,
		radius = radius,
		dps = dps,
		untilTime = os.clock() + duration,
		nextTick = os.clock(),
	})
end

local EFFECTS = {
	Flight = function(player, _root, data, _damage, def)
		getStatus(player.UserId).speedUntil = os.clock() + 8
		container()
			:WaitForChild("AbilityActivated")
			:FireClient(player, { hero = data.hero, slot = "Slot1", origin = _root.Position, name = def.Name })
	end,
	SpeedBoost = function(player, _root, data, _damage, def)
		getStatus(player.UserId).speedUntil = os.clock() + 8
		container()
			:WaitForChild("AbilityActivated")
			:FireClient(player, { hero = data.hero, slot = "Slot1", origin = _root.Position, name = def.Name })
	end,
	Dash = function(player, root, _data, damage, def)
		root.CFrame = root.CFrame + root.CFrame.LookVector * def.Range
		getStatus(player.UserId).invulnUntil = os.clock() + 0.35
		damageInFront(player, root, def.Range, damage, "Dash")
	end,
	Fireball = function(player, root, _data, damage, def)
		damageInFront(player, root, def.Range, damage, "Fireball")
	end,
	Grapple = function(player, root, _data, damage, def)
		damageInFront(player, root, def.Range, damage, "Grapple")
	end,
}

-- Some hero power names contain spaces, so resolve by name explicitly.
local function effectFor(name)
	if name == "Grapple Hook" then
		return EFFECTS.Grapple
	elseif name == "Flame Barrier" or name == "Inferno Storm" then
		return function(player, root, _data, damage, def)
			addZone(player, root.Position, def.Range, math.max(1, damage / 5), def.Cooldown > 0 and 6 or 4)
		end
	elseif name == "Recon Drone" then
		return function(player, root, _data, damage, def)
			addZone(player, root.Position, def.Range, math.max(1, damage / 4), 8)
		end
	elseif name == "Energy Blast" then
		return function(player, root, _data, damage, def)
			damageInFront(player, root, def.Range, damage, "EnergyBlast")
		end
	end
	return EFFECTS[name]
end

function AbilityService.Handle(player, intent)
	if type(intent) ~= "table" then
		return false
	end
	local slot = intent.slot
	if slot == Enums.AbilitySlot.Punch or AbilityMath.SlotRank(slot) == 0 then
		return false
	end

	local data = DataService.GetCached(player)
	if not AbilityMath.IsUnlocked(data, slot) then
		return false
	end

	local hero = Heroes.Get(data.hero)
	if not hero then
		return false
	end
	local def = hero.Powers[slot]
	if not def then
		return false
	end

	local userId = player.UserId
	local now = os.clock()
	lastUse[userId] = lastUse[userId] or {}
	if not AbilityMath.CooldownReady(now, lastUse[userId][slot], def.Cooldown) then
		return false
	end
	lastUse[userId][slot] = now

	local rank = (data.powerRanks and data.powerRanks[slot]) or 0
	local damage = def.BaseDamage > 0 and AbilityMath.ScaledPower(def.BaseDamage, rank, 0.25) or 0
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end

	local effect = effectFor(def.Name)
	if effect then
		effect(player, root, data, damage, def)
	end

	container():WaitForChild("AbilityActivated"):FireClient(player, {
		hero = data.hero,
		slot = slot,
		origin = root.Position,
		name = def.Name,
		damage = damage,
	})
	return true
end

function AbilityService.Start()
	if started then
		return
	end
	started = true

	container():WaitForChild("UseAbility").OnServerEvent:Connect(function(player, intent)
		AbilityService.Handle(player, intent)
	end)

	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		for i = #zones, 1, -1 do
			local zone = zones[i]
			if now >= zone.untilTime then
				table.remove(zones, i)
			elseif now >= zone.nextTick then
				zone.nextTick = now + 0.5
				damageRadius(zone.player, zone.position, zone.radius, zone.dps, "Zone")
			end
		end

		for userId, status in pairs(statuses) do
			local humanoid = nil
			for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
				if player.UserId == userId then
					humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
					break
				end
			end
			if humanoid then
				humanoid.WalkSpeed = now < (status.speedUntil or 0) and 32 or 16
			end
		end
	end)
end

return AbilityService
